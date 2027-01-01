
<#
.SYNOPSIS
    Performs automated Group Policy backup and verification.

.DESCRIPTION
    Backs up all domain GPOs, validates backup completeness,
    generates SHA-256 integrity hashes and creates audit reports.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.0
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator
#Requires -Modules ActiveDirectory, GroupPolicy

[CmdletBinding()]
param(
    [string]$ExpectedDomain = "corp.nexatechit.com",

    [string]$ExpectedServer = "DC01",

    [string]$BackupRoot = "C:\Lab\GPO-Backups",

    [string]$ReportPath = "C:\Lab\Reports",

    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Server = $env:COMPUTERNAME

# 1. Validate execution environment

if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

if ($Server -ne $ExpectedServer) {
    throw "Unauthorized execution server: $Server"
}

Import-Module ActiveDirectory
Import-Module GroupPolicy

$Domain = Get-ADDomain

if ($Domain.DNSRoot -ne $ExpectedDomain) {
    throw "Unexpected domain: $($Domain.DNSRoot)"
}

# 2. Initialize backup and reporting directories

$BackupPath = Join-Path $BackupRoot $Timestamp
$Prefix = "$Server-GPOBackup-$Timestamp"

foreach ($Path in @($BackupRoot, $ReportPath, $LogPath)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -ItemType Directory |
            Out-Null
    }
}

New-Item -Path $BackupPath -ItemType Directory |
    Out-Null

$LogFile = Join-Path $LogPath "$Prefix.log"

Start-Transcript -Path $LogFile

try {

    # 3. Discover existing GPOs

    Write-Host "`n[1] Discovering Group Policy Objects" `
        -ForegroundColor Cyan

    $GPOs = @(Get-GPO -All `
        -Domain $Domain.DNSRoot `
        -Server $Server)

    if ($GPOs.Count -eq 0) {
        throw "No Group Policy Objects discovered."
    }

    $GPOs |
        Select-Object DisplayName, Id, GpoStatus |
        Format-Table -AutoSize

    # 4. Back up all GPOs

    Write-Host "`n[2] Backing up Group Policy Objects" `
        -ForegroundColor Cyan

    $Backups = @(Backup-GPO -All `
        -Domain $Domain.DNSRoot `
        -Server $Server `
        -Path $BackupPath `
        -Comment "Pre-security-hardening backup $Timestamp")

    # 5. Verify backup completeness

    Write-Host "`n[3] Validating backup completeness" `
        -ForegroundColor Cyan

    $Manifest = foreach ($GPO in $GPOs) {

        $Matches = @($Backups | Where-Object {
            $_.GpoId -eq $GPO.Id
        })

        $Backup = $Matches | Select-Object -First 1

        $FolderExists = $false
        $FileCount = 0
        $BackupId = $null

        if ($Matches.Count -eq 1) {

            $BackupId = $Backup.Id

            $FolderName = "{$($Backup.Id)}"
            $FolderPath = Join-Path $BackupPath $FolderName

            $FolderExists = Test-Path `
                -LiteralPath $FolderPath `
                -PathType Container

            if ($FolderExists) {
                $FileCount = @(Get-ChildItem `
                    -LiteralPath $FolderPath `
                    -File -Recurse -Force).Count
            }
        }

        $Status = if (
            $Matches.Count -eq 1 -and
            $FolderExists -and
            $FileCount -gt 0
        ) {
            "PASS"
        }
        else {
            "FAIL"
        }

        [PSCustomObject]@{
            GPOName      = $GPO.DisplayName
            GPOId        = $GPO.Id
            BackupId     = $BackupId
            FolderExists = $FolderExists
            FileCount    = $FileCount
            Status       = $Status
        }
    }

    $Manifest | Format-Table -AutoSize

    $ManifestFile = Join-Path $ReportPath `
        "$Prefix-Manifest.csv"

    $Manifest | Export-Csv `
        -Path $ManifestFile `
        -NoTypeInformation -Encoding UTF8

    $Failed = @($Manifest | Where-Object {
        $_.Status -eq "FAIL"
    })

    if ($Failed.Count -gt 0 -or
        $Backups.Count -ne $GPOs.Count) {

        throw "GPO backup completeness validation failed."
    }

    # 6. Generate SHA-256 integrity hashes

    Write-Host "`n[4] Generating SHA-256 file hashes" `
        -ForegroundColor Cyan

    $Files = @(Get-ChildItem `
        -LiteralPath $BackupPath `
        -File -Recurse -Force)

    $Hashes = foreach ($File in $Files) {

        $Hash = Get-FileHash `
            -LiteralPath $File.FullName `
            -Algorithm SHA256

        [PSCustomObject]@{
            RelativePath = $File.FullName.Substring(
                $BackupPath.Length + 1
            )
            SizeBytes = $File.Length
            Algorithm = $Hash.Algorithm
            SHA256    = $Hash.Hash
        }
    }

    $HashFile = Join-Path $ReportPath `
        "$Prefix-SHA256.csv"

    $Hashes | Export-Csv `
        -Path $HashFile `
        -NoTypeInformation -Encoding UTF8

    # 7. Independently re-read and verify hashes

    Write-Host "`n[5] Verifying backup file integrity" `
        -ForegroundColor Cyan

    $IntegrityResults = foreach ($Entry in (
        Import-Csv -Path $HashFile
    )) {

        $FilePath = Join-Path `
            $BackupPath $Entry.RelativePath

        $ActualHash = (Get-FileHash `
            -LiteralPath $FilePath `
            -Algorithm SHA256).Hash

        [PSCustomObject]@{
            RelativePath = $Entry.RelativePath
            ExpectedHash = $Entry.SHA256
            ActualHash   = $ActualHash
            Status       = if (
                $ActualHash -eq $Entry.SHA256
            ) {
                "PASS"
            }
            else {
                "FAIL"
            }
        }
    }

    $IntegrityResults | Export-Csv `
        -Path (Join-Path $ReportPath `
            "$Prefix-IntegrityValidation.csv") `
        -NoTypeInformation -Encoding UTF8

    $IntegrityFailures = @(
        $IntegrityResults | Where-Object {
            $_.Status -eq "FAIL"
        }
    )

    if ($IntegrityFailures.Count -gt 0) {
        throw "Backup file integrity validation failed."
    }

    # 8. Generate final summary

    $Summary = [PSCustomObject]@{
        Server            = $Server
        Domain            = $Domain.DNSRoot
        ExpectedGPOs      = $GPOs.Count
        BackedUpGPOs      = $Backups.Count
        FailedGPOs        = $Failed.Count
        FilesHashed       = $Files.Count
        IntegrityFailures = $IntegrityFailures.Count
        BackupLocation    = $BackupPath
        BackupStatus      = "PASS"
        Timestamp         = Get-Date
    }

    Write-Host "`n===== GPO BACKUP SUMMARY =====" `
        -ForegroundColor Cyan

    $Summary | Format-List

    $Summary | Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath `
                "$Prefix-Summary.txt") `
            -Width 200

    Write-Host "All GPO backup checks passed." `
        -ForegroundColor Green
}
catch {

    Write-Host "Backup failed: $($_.Exception.Message)" `
        -ForegroundColor Red

    throw
}
finally {
    Stop-Transcript
}
