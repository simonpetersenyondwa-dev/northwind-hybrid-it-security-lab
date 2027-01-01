
<#
.SYNOPSIS
    Automates Active Directory domain account policy hardening.

.DESCRIPTION
    Compares current domain account policy against an expected
    security baseline, applies only necessary changes, exports
    pre-change configuration and validates the final state.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory

[CmdletBinding(
    SupportsShouldProcess = $true,
    ConfirmImpact = "High"
)]
param(
    [string]$ExpectedDomain = "corp.nexatechit.com",

    [string]$ExpectedServer = "DC01",

    [ValidateRange(14,14)]
    [int]$MinPasswordLength = 14,

    [ValidateRange(1,24)]
    [int]$PasswordHistoryCount = 24,

    [ValidateRange(1,999)]
    [int]$LockoutThreshold = 10,

    [ValidateRange(1,99999)]
    [int]$LockoutDurationMinutes = 15,

    [ValidateRange(1,99999)]
    [int]$LockoutObservationMinutes = 15,

    [string]$ReportPath = "C:\Lab\Reports",

    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Server = $env:COMPUTERNAME
$Prefix = "$Server-AccountPolicy-$Timestamp"

# 1. Validate execution environment

if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

if ($Server -ne $ExpectedServer) {
    throw "Unauthorized execution server."
}

if ($LockoutObservationMinutes -gt $LockoutDurationMinutes) {
    throw "Observation window cannot exceed lockout duration."
}

# Prevent WhatIf from interfering with module initialization

& {
    $WhatIfPreference = $false
    Import-Module ActiveDirectory
}

$Domain = Get-ADDomain -Server $Server

if ($Domain.DNSRoot -ne $ExpectedDomain) {
    throw "Unexpected Active Directory domain."
}

# 2. Define expected security baseline

$DesiredPolicy = [ordered]@{
    MinPasswordLength = $MinPasswordLength
    PasswordHistoryCount = $PasswordHistoryCount
    ComplexityEnabled = $true
    ReversibleEncryptionEnabled = $false
    LockoutThreshold = $LockoutThreshold

    LockoutDuration = (
        New-TimeSpan -Minutes $LockoutDurationMinutes
    )

    LockoutObservationWindow = (
        New-TimeSpan -Minutes $LockoutObservationMinutes
    )
}

# 3. Discover current policy

$Before = Get-ADDefaultDomainPasswordPolicy `
    -Identity $Domain.DNSRoot `
    -Server $Server

# 4. Identify configuration differences

$Changes = @{}

$Comparison = foreach ($Setting in $DesiredPolicy.Keys) {

    $Current = $Before.$Setting
    $Expected = $DesiredPolicy[$Setting]

    $Compliant = $Current -eq $Expected

    if (-not $Compliant) {
        $Changes[$Setting] = $Expected
    }

    [PSCustomObject]@{
        Setting  = $Setting
        Current  = $Current
        Expected = $Expected
        Status   = if ($Compliant) {
            "COMPLIANT"
        }
        else {
            "CHANGE REQUIRED"
        }
    }
}

Write-Host "`n===== POLICY COMPARISON =====" `
    -ForegroundColor Cyan

$Comparison | Format-Table -AutoSize

Write-Host "Required changes: $($Changes.Count)"

# 5. Non-destructive preview

if ($WhatIfPreference) {

    if ($Changes.Count -gt 0) {

        [void]$PSCmdlet.ShouldProcess(
            $Domain.DNSRoot,
            "Update domain account policy: " +
            ($Changes.Keys -join ", ")
        )
    }
    else {
        Write-Host "No configuration changes required."
    }

    return
}

# 6. Initialize evidence directories

foreach ($Path in @($ReportPath, $LogPath)) {

    if (-not (Test-Path -LiteralPath $Path)) {

        New-Item -Path $Path `
            -ItemType Directory | Out-Null
    }
}

$LogFile = Join-Path $LogPath "$Prefix.log"

Start-Transcript -Path $LogFile

try {

    # 7. Export pre-change configuration

    $BackupFile = Join-Path $ReportPath `
        "$Prefix-Before.json"

    $Backup = [ordered]@{
        Domain = $Domain.DNSRoot
        Server = $Server

        MinPasswordLength = $Before.MinPasswordLength
        PasswordHistoryCount = $Before.PasswordHistoryCount
        ComplexityEnabled = $Before.ComplexityEnabled

        ReversibleEncryptionEnabled =
            $Before.ReversibleEncryptionEnabled

        MaxPasswordAge = $Before.MaxPasswordAge.ToString()
        MinPasswordAge = $Before.MinPasswordAge.ToString()

        LockoutThreshold = $Before.LockoutThreshold

        LockoutDuration =
            $Before.LockoutDuration.ToString()

        LockoutObservationWindow =
            $Before.LockoutObservationWindow.ToString()

        Timestamp = Get-Date -Format "o"
    }

    $Backup | ConvertTo-Json -Depth 4 |
        Set-Content -Path $BackupFile -Encoding UTF8

    $Comparison | Export-Csv `
        -Path (Join-Path $ReportPath "$Prefix-Comparison.csv") `
        -NoTypeInformation -Encoding UTF8

    # 8. Apply only required changes

    $Action = "No change required"

    if ($Changes.Count -gt 0) {

        if ($PSCmdlet.ShouldProcess(
            $Domain.DNSRoot,
            "Apply domain account security policy"
        )) {

            Set-ADDefaultDomainPasswordPolicy `
                -Identity $Domain.DNSRoot `
                -Server $Server `
                @Changes `
                -Confirm:$false

            $Action = "Policy updated"

            Write-Host "Account policy updated." `
                -ForegroundColor Green
        }
        else {

            Write-Warning "Configuration change declined."
            return
        }
    }

    # 9. Independently query final policy

    $After = Get-ADDefaultDomainPasswordPolicy `
        -Identity $Domain.DNSRoot `
        -Server $Server

    # 10. Validate security controls

    $Results = @(foreach ($Setting in $DesiredPolicy.Keys) {

        $Actual = $After.$Setting
        $Expected = $DesiredPolicy[$Setting]

        [PSCustomObject]@{
            Setting  = $Setting
            Expected = $Expected
            Actual   = $Actual

            Status = if ($Actual -eq $Expected) {
                "PASS"
            }
            else {
                "FAIL"
            }
        }
    })

    # Verify unchanged password age settings

    foreach ($Setting in @(
        "MinPasswordAge",
        "MaxPasswordAge"
    )) {

        $Results += [PSCustomObject]@{
            Setting  = $Setting
            Expected = $Before.$Setting
            Actual   = $After.$Setting

            Status = if (
                $After.$Setting -eq $Before.$Setting
            ) {
                "PASS"
            }
            else {
                "FAIL"
            }
        }
    }

    $Results | Format-Table -AutoSize

    $Results | Export-Csv `
        -Path (Join-Path $ReportPath "$Prefix-Validation.csv") `
        -NoTypeInformation -Encoding UTF8

    # 11. Export final configuration

    $After |
        Select-Object MinPasswordLength,
            PasswordHistoryCount,
            ComplexityEnabled,
            ReversibleEncryptionEnabled,
            MinPasswordAge,
            MaxPasswordAge,
            LockoutThreshold,
            LockoutDuration,
            LockoutObservationWindow |
        Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath "$Prefix-After.txt") `
            -Width 200

    # 12. Generate summary

    $Passed = @(
        $Results | Where-Object Status -eq "PASS"
    ).Count

    $Failed = @(
        $Results | Where-Object Status -eq "FAIL"
    ).Count

    $Summary = [PSCustomObject]@{
        Server = $Server
        Domain = $Domain.DNSRoot
        Action = $Action
        RequiredChanges = $Changes.Count
        TotalControls = $Results.Count
        Passed = $Passed
        Failed = $Failed

        Compliance = (
            [math]::Round(
                ($Passed / $Results.Count) * 100, 2
            )
        )

        BackupFile = $BackupFile
        Timestamp = Get-Date
    }

    Write-Host "`n===== VALIDATION SUMMARY =====" `
        -ForegroundColor Cyan

    $Summary | Format-List

    $Summary | Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath "$Prefix-Summary.txt") `
            -Width 200

    if ($Failed -gt 0) {
        throw "Post-change validation failed."
    }

    Write-Host "All account policy checks passed." `
        -ForegroundColor Green
}
catch {

    Write-Host "Configuration failed: $($_.Exception.Message)" `
        -ForegroundColor Red

    throw
}
finally {
    Stop-Transcript
}
