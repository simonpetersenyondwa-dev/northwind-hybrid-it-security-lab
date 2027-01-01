
<#
.SYNOPSIS
    Configures delegated member server administration.

.DESCRIPTION
    Adds an authorized domain security group to the local
    Administrators group, with safety checks, configuration
    backups, WhatIf support and post-change verification.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding(SupportsShouldProcess = $true,
               ConfirmImpact = "Medium")]
param(
    [string]$AdminGroup = "CORP\GG-Server-Admins",

    [string]$ExpectedDomain = "corp.nexatechit.com",

    [string[]]$AuthorizedServers = @("SYNC01"),

    [string]$ReportPath = "C:\Lab\Reports",

    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ServerName = $env:COMPUTERNAME

# Validate execution environment
if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

$Computer = Get-CimInstance Win32_ComputerSystem

if ($Computer.DomainRole -ne 3) {
    throw "Execution permitted only on domain member servers."
}

if ($Computer.Domain -ne $ExpectedDomain) {
    throw "Unexpected Active Directory domain."
}

if ($ServerName -notin $AuthorizedServers) {
    throw "Server is not authorized for this configuration."
}

if (-not (Test-ComputerSecureChannel)) {
    throw "Domain secure channel validation failed."
}

Import-Module Microsoft.PowerShell.LocalAccounts

# Resolve local Administrators group
$LocalAdminGroup = Get-LocalGroup -SID "S-1-5-32-544"

# Resolve target domain principal
$Account = New-Object `
    System.Security.Principal.NTAccount($AdminGroup)

$TargetSID = $Account.Translate(
    [System.Security.Principal.SecurityIdentifier]
)

# Validate that target is a domain security group
$GroupEntry = [ADSI]"LDAP://<SID=$($TargetSID.Value)>"

$GroupType = [int]$GroupEntry.Properties["groupType"].Value

if (
    $GroupEntry.SchemaClassName -ne "group" -or
    ($GroupType -band [int]::MinValue) -eq 0
) {
    throw "Target must be an Active Directory security group."
}

# Discover current administrator membership
$Before = @(Get-LocalGroupMember -Group $LocalAdminGroup)

$AlreadyMember = @($Before | Where-Object {
    $_.SID.Value -eq $TargetSID.Value
}).Count -gt 0

Write-Host "Server: $ServerName" -ForegroundColor Cyan
Write-Host "Target group: $AdminGroup"
Write-Host "Current administrators: $($Before.Count)"
Write-Host "Already a member: $AlreadyMember"

# Preview without changing configuration
if ($WhatIfPreference) {

    if (-not $AlreadyMember) {
        [void]$PSCmdlet.ShouldProcess(
            "$ServerName\$($LocalAdminGroup.Name)",
            "Add $AdminGroup"
        )
    }
    else {
        Write-Host "No change required."
    }

    return
}

# Initialize report directories
foreach ($Path in @($ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

$LogFile = Join-Path $LogPath `
    "$ServerName-AdminConfiguration-$Timestamp.log"

Start-Transcript -Path $LogFile

try {

    # Export pre-change membership
    $BeforeFile = Join-Path $ReportPath `
        "$ServerName-Administrators-Before-$Timestamp.csv"

    $Before |
        Select-Object Name,ObjectClass,PrincipalSource,
            @{Name="SID";Expression={$_.SID.Value}} |
        Export-Csv -Path $BeforeFile `
            -NoTypeInformation -Encoding UTF8

    $Action = "No change required"

    # Apply configuration only when required
    if (-not $AlreadyMember) {

        if ($PSCmdlet.ShouldProcess(
            "$ServerName\$($LocalAdminGroup.Name)",
            "Add $AdminGroup"
        )) {

            Add-LocalGroupMember `
                -Group $LocalAdminGroup `
                -Member $AdminGroup `
                -Confirm:$false

            $Action = "Group added"

            Write-Host "Group added successfully." `
                -ForegroundColor Green
        }
        else {
            Write-Warning "Configuration change declined."
            return
        }
    }

    # Perform post-change verification
    $After = @(Get-LocalGroupMember -Group $LocalAdminGroup)

    $Verified = @($After | Where-Object {
        $_.SID.Value -eq $TargetSID.Value
    }).Count -gt 0

    $AfterSIDs = @($After | ForEach-Object {
        $_.SID.Value
    })

    $RemovedMembers = @($Before | Where-Object {
        $_.SID.Value -notin $AfterSIDs
    })

    $ValidationPassed = (
        $Verified -and $RemovedMembers.Count -eq 0
    )

    # Export post-change membership
    $AfterFile = Join-Path $ReportPath `
        "$ServerName-Administrators-After-$Timestamp.csv"

    $After |
        Select-Object Name,ObjectClass,PrincipalSource,
            @{Name="SID";Expression={$_.SID.Value}} |
        Export-Csv -Path $AfterFile `
            -NoTypeInformation -Encoding UTF8

    # Generate structured change report
    $Result = [PSCustomObject]@{
        ServerName          = $ServerName
        Domain              = $Computer.Domain
        TargetGroup         = $AdminGroup
        TargetSID           = $TargetSID.Value
        Action              = $Action
        BeforeCount         = $Before.Count
        AfterCount          = $After.Count
        MembershipVerified  = $Verified
        RemovedMembers      = $RemovedMembers.Count
        ValidationPassed    = $ValidationPassed
        Timestamp           = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }

    $ResultFile = Join-Path $ReportPath `
        "$ServerName-AdminConfiguration-$Timestamp.csv"

    $Result | Export-Csv -Path $ResultFile `
        -NoTypeInformation -Encoding UTF8

    $Result | Format-List

    if (-not $ValidationPassed) {
        throw "Post-change validation failed. Review membership."
    }

    Write-Host "Configuration validation: PASS" `
        -ForegroundColor Green

    Write-Host "Before report: $BeforeFile"
    Write-Host "After report: $AfterFile"
    Write-Host "Change report: $ResultFile"
}
catch {
    Write-Host "Configuration failed: $($_.Exception.Message)" `
        -ForegroundColor Red

    throw
}
finally {
    Stop-Transcript
}
