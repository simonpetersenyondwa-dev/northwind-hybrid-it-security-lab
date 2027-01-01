
<#
.SYNOPSIS
    Collects Active Directory and Group Policy security baselines.

.DESCRIPTION
    Discovers domain password policies, account lockout
    settings, fine-grained password policies, GPO inventory,
    GPO permissions and organizational unit inheritance.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
    Type: Read-only security assessment
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory, GroupPolicy

[CmdletBinding()]
param(
    [string]$ExpectedDomain = "corp.nexatechit.com",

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

Import-Module ActiveDirectory
Import-Module GroupPolicy

$Domain = Get-ADDomain

if ($Domain.DNSRoot -ne $ExpectedDomain) {
    throw "Unexpected Active Directory domain."
}

# Initialize output directories
foreach ($Path in @($ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

$Prefix = "$ServerName-DomainSecurityBaseline-$Timestamp"

$LogFile = Join-Path $LogPath "$Prefix.log"

Start-Transcript -Path $LogFile

try {

    # 1. Domain password and lockout policy
    Write-Host "`n[1] Domain account policy" `
        -ForegroundColor Cyan

    $PasswordPolicy = Get-ADDefaultDomainPasswordPolicy `
        -Identity $Domain.DNSRoot

    $PasswordPolicy | Format-List

    $PasswordPolicy |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-AccountPolicy.csv") `
            -NoTypeInformation -Encoding UTF8

    # 2. Fine-grained password policies
    Write-Host "`n[2] Fine-grained password policies" `
        -ForegroundColor Cyan

    $FGPP = @(Get-ADFineGrainedPasswordPolicy -Filter *)

    $FGPP | Format-Table Name,Precedence,MinPasswordLength

    $FGPP |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-FGPP.csv") `
            -NoTypeInformation -Encoding UTF8

    # 3. Group Policy inventory
    Write-Host "`n[3] Group Policy inventory" `
        -ForegroundColor Cyan

    $GPOs = @(Get-GPO -All -Domain $Domain.DNSRoot)

    $GPOInventory = $GPOs | Select-Object `
        DisplayName,Id,GpoStatus,Owner,
        CreationTime,ModificationTime

    $GPOInventory | Format-Table -AutoSize

    $GPOInventory |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-GPOInventory.csv") `
            -NoTypeInformation -Encoding UTF8

    # 4. Group Policy permissions
    Write-Host "`n[4] Group Policy permissions" `
        -ForegroundColor Cyan

    $Permissions = foreach ($GPO in $GPOs) {

        Get-GPPermission -Guid $GPO.Id `
            -Domain $Domain.DNSRoot -All |
            ForEach-Object {

                [PSCustomObject]@{
                    GPO        = $GPO.DisplayName
                    GPOId      = $GPO.Id
                    Trustee    = $_.Trustee.Name
                    TrusteeType = $_.Trustee.SidType
                    Permission = $_.Permission
                    Inherited  = $_.Inherited
                }
            }
    }

    $Permissions |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-GPOPermissions.csv") `
            -NoTypeInformation -Encoding UTF8

    # 5. Group Policy inheritance
    Write-Host "`n[5] Group Policy inheritance" `
        -ForegroundColor Cyan

    $NorthwindOU = "OU=Northwind,$($Domain.DistinguishedName)"

    $OUs = @(Get-ADOrganizationalUnit `
        -Filter * -SearchBase $NorthwindOU)

    $Targets = @($Domain.DistinguishedName) +
        @($OUs.DistinguishedName)

    $Inheritance = foreach ($Target in $Targets) {

        $GP = Get-GPInheritance `
            -Target $Target -Domain $Domain.DNSRoot

        [PSCustomObject]@{
            Target             = $Target
            InheritanceBlocked = $GP.GpoInheritanceBlocked
            DirectLinks        = (
                $GP.GpoLinks.DisplayName -join "; "
            )
            InheritedLinks     = (
                $GP.InheritedGpoLinks.DisplayName -join "; "
            )
        }
    }

    $Inheritance |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-Inheritance.csv") `
            -NoTypeInformation -Encoding UTF8

    # 6. Export detailed GPO configuration
    Write-Host "`n[6] Detailed GPO configuration" `
        -ForegroundColor Cyan

    Get-GPOReport -All `
        -Domain $Domain.DNSRoot `
        -ReportType Html `
        -Path (Join-Path $ReportPath "$Prefix-GPOReport.html")

    Get-GPOReport -All `
        -Domain $Domain.DNSRoot `
        -ReportType Xml `
        -Path (Join-Path $ReportPath "$Prefix-GPOReport.xml")

    # 7. Generate assessment summary
    $Summary = [PSCustomObject]@{
        Server                  = $ServerName
        Domain                  = $Domain.DNSRoot
        MinimumPasswordLength   = $PasswordPolicy.MinPasswordLength
        PasswordComplexity      = $PasswordPolicy.ComplexityEnabled
        PasswordHistory         = $PasswordPolicy.PasswordHistoryCount
        MaximumPasswordAge      = $PasswordPolicy.MaxPasswordAge
        MinimumPasswordAge      = $PasswordPolicy.MinPasswordAge
        ReversibleEncryption    = $PasswordPolicy.ReversibleEncryptionEnabled
        LockoutThreshold        = $PasswordPolicy.LockoutThreshold
        LockoutDuration         = $PasswordPolicy.LockoutDuration
        LockoutObservationWindow = $PasswordPolicy.LockoutObservationWindow
        FineGrainedPolicies     = $FGPP.Count
        TotalGPOs               = $GPOs.Count
        OrganizationalUnits     = $OUs.Count
        AssessmentDate          = Get-Date
    }

    Write-Host "`n===== SECURITY BASELINE SUMMARY =====" `
        -ForegroundColor Cyan

    $Summary | Format-List

    $Summary | Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath "$Prefix-Summary.txt") `
            -Width 200

    Write-Host "`nBaseline assessment completed successfully." `
        -ForegroundColor Green

    Write-Host "Reports: $ReportPath"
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
