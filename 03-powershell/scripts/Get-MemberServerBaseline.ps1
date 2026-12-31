 
<#
.SYNOPSIS
    Collects member server security baseline information.

.DESCRIPTION
    Validates server role, domain membership, local
    administrator membership and remote management status.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
    Type: Read-only security assessment
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding()]
param(
    [string]$ReportPath = "C:\Lab\Reports",
    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ServerName = $env:COMPUTERNAME

# Validate PowerShell architecture
if (-not [Environment]::Is64BitProcess) {
    throw "Run this script using 64-bit PowerShell."
}

# Initialize output directories
foreach ($Path in @($ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

$LogFile = Join-Path $LogPath `
    "$ServerName-Baseline-$Timestamp.log"

Start-Transcript -Path $LogFile

try {
    # Discover server configuration
    $Computer = Get-CimInstance Win32_ComputerSystem
    $OS = Get-CimInstance Win32_OperatingSystem

    # Prevent execution on domain controllers
    if ($Computer.DomainRole -in @(4, 5)) {
        throw "Domain controller detected. Assessment stopped."
    }

    if ($Computer.DomainRole -ne 3) {
        throw "The target is not a domain member server."
    }

    Import-Module Microsoft.PowerShell.LocalAccounts

    # Resolve local Administrators group by SID
    $AdminGroup = Get-LocalGroup `
        -SID "S-1-5-32-544"

    $Administrators = @(Get-LocalGroupMember `
        -Group $AdminGroup)

    # Assess domain connectivity
    $SecureChannel = Test-ComputerSecureChannel

    # Assess remote management
    $WinRM = Get-Service -Name WinRM

    $Listeners = @(
        Get-ChildItem WSMan:\localhost\Listener
    )

    # Build structured baseline
    $Baseline = [PSCustomObject]@{
        ServerName          = $ServerName
        Domain              = $Computer.Domain
        DomainJoined        = $Computer.PartOfDomain
        DomainRole          = $Computer.DomainRole
        OperatingSystem     = $OS.Caption
        OSVersion           = $OS.Version
        PowerShellVersion   = $PSVersionTable.PSVersion.ToString()
        Is64BitProcess      = [Environment]::Is64BitProcess
        SecureChannel       = $SecureChannel
        WinRMStatus         = $WinRM.Status.ToString()
        WinRMListenerCount  = $Listeners.Count
        AdministratorCount  = $Administrators.Count
        AssessmentDate      = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }

    # Export baseline evidence
    $BaselineFile = Join-Path $ReportPath `
        "$ServerName-Security-Baseline-$Timestamp.csv"

    $AdminFile = Join-Path $ReportPath `
        "$ServerName-Local-Administrators-$Timestamp.csv"

    $TextFile = Join-Path $ReportPath `
        "$ServerName-Security-Baseline-$Timestamp.txt"

    $Baseline | Export-Csv `
        -Path $BaselineFile `
        -NoTypeInformation `
        -Encoding UTF8

    $Administrators |
        Select-Object Name,ObjectClass,PrincipalSource,
            @{Name="SID";Expression={$_.SID.Value}} |
        Export-Csv -Path $AdminFile `
            -NoTypeInformation -Encoding UTF8

    $Baseline | Format-List |
        Out-File -FilePath $TextFile -Width 200

    "`n===== LOCAL ADMINISTRATORS =====" |
        Add-Content -Path $TextFile

    $Administrators |
        Format-Table Name,ObjectClass,PrincipalSource,SID `
            -AutoSize |
        Out-String -Width 200 |
        Add-Content -Path $TextFile

    # Display assessment results
    $Baseline | Format-List

    Write-Host "`nLocal Administrators:" `
        -ForegroundColor Cyan

    $Administrators |
        Format-Table Name,ObjectClass,PrincipalSource `
            -AutoSize

    Write-Host "`nBaseline assessment completed." `
        -ForegroundColor Green

    Write-Host "Baseline report: $BaselineFile"
    Write-Host "Administrators report: $AdminFile"
    Write-Host "Text report: $TextFile"
    Write-Host "Execution log: $LogFile"
}
catch {
    Write-Host "Assessment failed: $($_.Exception.Message)" `
        -ForegroundColor Red
    throw
}
finally {
    Stop-Transcript
}
