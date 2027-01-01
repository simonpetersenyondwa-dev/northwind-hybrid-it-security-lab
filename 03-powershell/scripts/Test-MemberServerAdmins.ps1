
<#
.SYNOPSIS
    Validates member server administrative security controls.

.DESCRIPTION
    Independently evaluates domain membership, local
    administrator membership, secure channel health
    and unauthorized administrative principals.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
    Type: Read-only security validation
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding()]
param(
    [string]$ExpectedServer = "SYNC01",

    [string]$ExpectedDomain = "corp.nexatechit.com",

    [string]$ServerAdminGroup = "CORP\GG-Server-Admins",

    [string]$HelpdeskGroup = "CORP\GG-Helpdesk-Admins",

    [string]$DomainAdminGroup = "CORP\Domain Admins",

    [string]$ReportPath = "C:\Lab\Reports",

    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ServerName = $env:COMPUTERNAME

if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

foreach ($Path in @($ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

$Results = New-Object System.Collections.Generic.List[object]

function Resolve-AccountSID {
    param(
        [Parameter(Mandatory)]
        [string]$AccountName
    )

    $Account = [System.Security.Principal.NTAccount]::new(
        $AccountName
    )

    return $Account.Translate(
        [System.Security.Principal.SecurityIdentifier]
    ).Value
}

function Add-TestResult {
    param(
        [string]$TestID,
        [string]$Control,
        [bool]$Passed,
        [string]$Details
    )

    $Status = if ($Passed) { "PASS" } else { "FAIL" }
    $Color = if ($Passed) { "Green" } else { "Red" }

    $Results.Add([PSCustomObject]@{
        TestID    = $TestID
        Server    = $ServerName
        Control   = $Control
        Status    = $Status
        Details   = $Details
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    })

    Write-Host "[$Status] $TestID - $Control" `
        -ForegroundColor $Color
}

$LogFile = Join-Path $LogPath `
    "$ServerName-AdminValidation-$Timestamp.log"

Start-Transcript -Path $LogFile

try {

    Import-Module Microsoft.PowerShell.LocalAccounts

    $Computer = Get-CimInstance Win32_ComputerSystem

    if ($Computer.DomainRole -ne 3) {
        throw "Validation restricted to domain member servers."
    }

    $LocalAdmins = @(Get-LocalGroupMember `
        -SID "S-1-5-32-544")

    $MemberSIDs = @($LocalAdmins | ForEach-Object {
        $_.SID.Value
    })

    # Resolve authorized and restricted principals
    $ServerAdminSID = Resolve-AccountSID $ServerAdminGroup
    $HelpdeskSID = Resolve-AccountSID $HelpdeskGroup
    $DomainAdminSID = Resolve-AccountSID $DomainAdminGroup

    # Identify built-in local Administrator by RID
    $LocalAdministrator = Get-LocalUser |
        Where-Object { $_.SID.Value -match "-500$" }

    if (-not $LocalAdministrator) {
        throw "Built-in local Administrator not found."
    }

    $LocalAdminSID = $LocalAdministrator.SID.Value

    $AuthorizedSIDs = @(
        $ServerAdminSID
        $DomainAdminSID
        $LocalAdminSID
    )

    # MS-001: Authorized server
    Add-TestResult `
        -TestID "MS-001" `
        -Control "Authorized member server" `
        -Passed ($ServerName -eq $ExpectedServer) `
        -Details "Actual server: $ServerName"

    # MS-002: Domain membership
    Add-TestResult `
        -TestID "MS-002" `
        -Control "Expected domain membership" `
        -Passed (
            $Computer.PartOfDomain -and
            $Computer.Domain -eq $ExpectedDomain
        ) `
        -Details "Domain: $($Computer.Domain)"

    # MS-003: Domain trust
    $SecureChannel = Test-ComputerSecureChannel

    Add-TestResult `
        -TestID "MS-003" `
        -Control "Domain secure channel" `
        -Passed $SecureChannel `
        -Details "Secure channel: $SecureChannel"

    # MS-004: Delegated server administrators
    Add-TestResult `
        -TestID "MS-004" `
        -Control "Server administrator group membership" `
        -Passed ($ServerAdminSID -in $MemberSIDs) `
        -Details "Expected group: $ServerAdminGroup"

    # MS-005: Helpdesk direct membership restriction
    Add-TestResult `
        -TestID "MS-005" `
        -Control "Helpdesk direct membership restriction" `
        -Passed ($HelpdeskSID -notin $MemberSIDs) `
        -Details "Restricted group: $HelpdeskGroup"

    # MS-006: Preserve Domain Admins
    Add-TestResult `
        -TestID "MS-006" `
        -Control "Domain Admins membership preserved" `
        -Passed ($DomainAdminSID -in $MemberSIDs) `
        -Details "Expected group: $DomainAdminGroup"

    # MS-007: Preserve local Administrator
    Add-TestResult `
        -TestID "MS-007" `
        -Control "Local Administrator membership preserved" `
        -Passed ($LocalAdminSID -in $MemberSIDs) `
        -Details "Account: $($LocalAdministrator.Name)"

    # MS-008: Unexpected direct administrators
    $Unexpected = @($LocalAdmins | Where-Object {
        $_.SID.Value -notin $AuthorizedSIDs
    })

    Add-TestResult `
        -TestID "MS-008" `
        -Control "Unauthorized direct administrator membership" `
        -Passed ($Unexpected.Count -eq 0) `
        -Details "Unexpected members: $($Unexpected.Name -join ', ')"

    # Generate validation reports
    $CsvFile = Join-Path $ReportPath `
        "$ServerName-AdminValidation-$Timestamp.csv"

    $TextFile = Join-Path $ReportPath `
        "$ServerName-AdminValidation-$Timestamp.txt"

    $Results | Export-Csv `
        -Path $CsvFile `
        -NoTypeInformation `
        -Encoding UTF8

    $Results | Format-List * |
        Out-File -FilePath $TextFile -Width 250

    $Passed = @($Results |
        Where-Object Status -eq "PASS").Count

    $Failed = @($Results |
        Where-Object Status -eq "FAIL").Count

    $Compliance = [math]::Round(
        ($Passed / $Results.Count) * 100, 2
    )

    $Summary = @"

========== VALIDATION SUMMARY ==========
Server         : $ServerName
Total controls : $($Results.Count)
Passed         : $Passed
Failed         : $Failed
Compliance     : $Compliance%
========================================
"@

    Write-Host $Summary
    Add-Content -Path $TextFile -Value $Summary

    Write-Host "CSV report: $CsvFile"
    Write-Host "Text report: $TextFile"
    Write-Host "Execution log: $LogFile"

    if ($Failed -gt 0) {
        throw "$Failed security control(s) failed."
    }
}
catch {
    Write-Host "Validation failed: $($_.Exception.Message)" `
        -ForegroundColor Red
    throw
}
finally {
    Stop-Transcript
}
