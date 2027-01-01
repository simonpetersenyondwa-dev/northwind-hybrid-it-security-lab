
#Requires -Version 5.1
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory, GroupPolicy

[CmdletBinding()]
param(
    [string]$ExpectedDomain = "corp.nexatechit.com",
    [string]$ExpectedServer = "DC01",
    [string]$ReportPath = "C:\Lab\Reports",
    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Server = $env:COMPUTERNAME
$Prefix = "$Server-GPOReadiness-$Timestamp"

if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

if ($Server -ne $ExpectedServer) {
    throw "Unauthorized execution server."
}

Import-Module ActiveDirectory
Import-Module GroupPolicy

$Domain = Get-ADDomain -Server $Server

if ($Domain.DNSRoot -ne $ExpectedDomain) {
    throw "Unexpected domain."
}

foreach ($Path in @($ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

Start-Transcript -Path (
    Join-Path $LogPath "$Prefix.log"
)

try {

    # 1. Identify deployment OUs

    $NorthwindOU = "OU=Northwind,$($Domain.DistinguishedName)"
    $ComputerOU = "OU=Computers,$NorthwindOU"
    $WorkstationOU = "OU=Workstations,$ComputerOU"
    $ServerOU = "OU=Servers,$ComputerOU"

    $Targets = @(
        $NorthwindOU
        $ComputerOU
        $WorkstationOU
        $ServerOU
    )

    $OUResults = foreach ($Target in $Targets) {

        $OU = Get-ADOrganizationalUnit `
            -Identity $Target -Server $Server

        $Inheritance = Get-GPInheritance `
            -Target $Target `
            -Domain $Domain.DNSRoot `
            -Server $Server

        [PSCustomObject]@{
            Name = $OU.Name
            DistinguishedName = $OU.DistinguishedName
            ProtectedFromAccidentalDeletion =
                $OU.ProtectedFromAccidentalDeletion
            InheritanceBlocked =
                $Inheritance.GpoInheritanceBlocked
            DirectGPOs = (
                $Inheritance.GpoLinks.DisplayName -join "; "
            )
            InheritedGPOs = (
                $Inheritance.InheritedGpoLinks.DisplayName -join "; "
            )
        }
    }

    $OUResults | Export-Csv `
        -Path (Join-Path $ReportPath "$Prefix-OUs.csv") `
        -NoTypeInformation -Encoding UTF8

    # 2. Discover domain computer accounts

    $Computers = @(Get-ADComputer `
        -Filter * `
        -Server $Server `
        -Properties OperatingSystem,
            DNSHostName,
            LastLogonDate,
            Enabled)

    $Inventory = foreach ($Computer in $Computers) {

        $Scope = if (
            $Computer.DistinguishedName.EndsWith(
                ",$WorkstationOU",
                [StringComparison]::OrdinalIgnoreCase
            )
        ) {
            "Workstation"
        }
        elseif (
            $Computer.DistinguishedName.EndsWith(
                ",$ServerOU",
                [StringComparison]::OrdinalIgnoreCase
            )
        ) {
            "Member Server"
        }
        else {
            "Outside Deployment Scope"
        }

        [PSCustomObject]@{
            Name = $Computer.Name
            DNSHostName = $Computer.DNSHostName
            OperatingSystem = $Computer.OperatingSystem
            Enabled = $Computer.Enabled
            LastLogonDate = $Computer.LastLogonDate
            Scope = $Scope
            DistinguishedName =
                $Computer.DistinguishedName
        }
    }

    $Inventory |
        Format-Table Name, OperatingSystem,
            Enabled, Scope -AutoSize

    $Inventory | Export-Csv `
        -Path (Join-Path $ReportPath "$Prefix-Computers.csv") `
        -NoTypeInformation -Encoding UTF8

    # 3. Discover existing GPOs

    $GPOs = @(Get-GPO -All `
        -Domain $Domain.DNSRoot `
        -Server $Server)

    $GPOs |
        Select-Object DisplayName, Id, GpoStatus |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-GPOs.csv") `
            -NoTypeInformation -Encoding UTF8

    # 4. Evaluate deployment scope

    $Workstations = @(
        $Inventory | Where-Object {
            $_.Scope -eq "Workstation" -and
            $_.Enabled
        }
    )

    $UnexpectedTargets = @(
        $Workstations | Where-Object {
            $_.Name -in @("DC01", "SYNC01") -or
            $_.OperatingSystem -notmatch "^Windows (10|11)"
        }
    )

    $Readiness = if ($UnexpectedTargets.Count -gt 0) {
        "BLOCKED - Unexpected workstation targets"
    }
    elseif ($Workstations.Count -eq 0) {
        "PENDING - No enabled workstation accounts"
    }
    else {
        "READY FOR TARGET REVIEW"
    }

    # 5. Generate readiness summary

    $Summary = [PSCustomObject]@{
        Server = $Server
        Domain = $Domain.DNSRoot
        DeploymentOUs = @($OUResults).Count
        DomainComputers = $Computers.Count
        WorkstationTargets = $Workstations.Count
        UnexpectedTargets = $UnexpectedTargets.Count
        ExistingGPOs = $GPOs.Count
        DeploymentReadiness = $Readiness
        AssessmentDate = Get-Date
    }

    Write-Host "`n===== GPO DEPLOYMENT READINESS =====" `
        -ForegroundColor Cyan

    $Summary | Format-List

    $Summary | Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath "$Prefix-Summary.txt") `
            -Width 200

}
catch {
    Write-Host "Assessment failed: $($_.Exception.Message)" `
        -ForegroundColor Red
    throw
}
finally {
    Stop-Transcript
}
