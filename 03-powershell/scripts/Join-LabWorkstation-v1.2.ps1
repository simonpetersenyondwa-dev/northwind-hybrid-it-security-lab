
<#
.SYNOPSIS
    Automates secure workstation domain integration.

.DESCRIPTION
    Validates workstation identity, DNS configuration,
    domain controller discovery and service connectivity
    before joining the approved Active Directory domain.

.NOTES
    Project: Northwind Hybrid IT and Security Lab
    Author: Simon Peter Senyondwa
    Version: 1.2
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding(
    SupportsShouldProcess = $true,
    ConfirmImpact = "High"
)]
param(
    [string[]]$ApprovedComputers = @(
        "PC-HR01",
        "PC-FIN01"
    ),

    [string]$Domain = "corp.nexatechit.com",

    [string]$DomainController =
        "DC01.corp.nexatechit.com",

    [string]$DNSServer = "192.168.50.10",

    [string]$TargetOU =
        "OU=Workstations,OU=Computers,OU=Northwind,DC=corp,DC=nexatechit,DC=com",

    [string]$ReportPath = "C:\Lab\Reports",

    [string]$LogPath = "C:\Lab\Logs"
)

$ErrorActionPreference = "Stop"
$Computer = $env:COMPUTERNAME
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Prefix = "$Computer-DomainJoin-$Timestamp"

# 1. Validate execution environment

if (-not [Environment]::Is64BitProcess) {
    throw "64-bit PowerShell is required."
}

if ($Computer -notin $ApprovedComputers) {
    throw "Computer $Computer is not an approved target."
}

# Initialize diagnostic modules without inheriting preview prompts.
# Child scope preserves the parent ShouldProcess preferences.
& {
    $WhatIfPreference = $false
    $ConfirmPreference = 'None'
    Import-Module CimCmdlets -ErrorAction Stop
    Import-Module NetTCPIP -ErrorAction Stop
    Import-Module DnsClient -ErrorAction Stop
    Import-Module Microsoft.PowerShell.Management -ErrorAction Stop
}

$CS = Get-CimInstance Win32_ComputerSystem
$OS = Get-CimInstance Win32_OperatingSystem

if ($OS.ProductType -ne 1) {
    throw "This script supports workstations only."
}

if ($OS.Caption -notmatch "Pro|Enterprise|Education") {
    throw "Unsupported Windows edition."
}

# 2. Check existing domain membership

if ($CS.PartOfDomain) {

    if ($CS.Domain -eq $Domain) {

        Write-Host "Already joined to $Domain." `
            -ForegroundColor Green

        $SecureChannel = Test-ComputerSecureChannel `
            -Server $DomainController `
            -WhatIf:$false `
            -Confirm:$false `
            -ErrorAction Stop

        if (-not $SecureChannel) {
            throw "Existing secure channel is unhealthy."
        }

        Write-Host "Secure channel verified."
        Write-Host "No domain join required."
        return
    }

    throw "Computer belongs to another domain."
}

# 3. Validate DNS client configuration

$Adapters = @(
    Get-NetIPConfiguration |
        Where-Object {
            $_.IPv4DefaultGateway
        }
)

if ($Adapters.Count -ne 1) {
    throw "Expected one active IPv4 gateway interface."
}

$ConfiguredDNS = @(
    (Get-DnsClientServerAddress `
        -InterfaceIndex $Adapters[0].InterfaceIndex `
        -AddressFamily IPv4).ServerAddresses
)

if (
    $ConfiguredDNS.Count -ne 1 -or
    $ConfiguredDNS[0] -ne $DNSServer
) {
    throw "Unexpected DNS client configuration."
}

Write-Host "DNS configuration verified." `
    -ForegroundColor Green

# 4. Validate domain controller discovery

$DCRecord = Resolve-DnsName `
    -Name $DomainController `
    -Type A `
    -Server $DNSServer `
    -DnsOnly

if ($DNSServer -notin $DCRecord.IPAddress) {
    throw "Unexpected domain controller IP address."
}

$SRVRecords = Resolve-DnsName `
    -Name "_ldap._tcp.dc._msdcs.$Domain" `
    -Type SRV `
    -Server $DNSServer `
    -DnsOnly

$DiscoveredDCs = @(
    $SRVRecords |
        Where-Object { $_.Type -eq "SRV" } |
        ForEach-Object {
            $_.NameTarget.TrimEnd(".")
        }
)

if ($DomainController -notin $DiscoveredDCs) {
    throw "Expected domain controller not discovered."
}

Write-Host "Domain controller discovery passed." `
    -ForegroundColor Green

# 5. Validate required TCP services

$Ports = [ordered]@{
    DNS = 53
    Kerberos = 88
    RPC = 135
    LDAP = 389
    SMB = 445
    KerberosPassword = 464
}

$Checks = foreach ($Service in $Ports.Keys) {

    $Result = Test-NetConnection `
        -ComputerName $DNSServer `
        -Port $Ports[$Service] `
        -WarningAction SilentlyContinue

    [PSCustomObject]@{
        Service = $Service
        Port = $Ports[$Service]
        Reachable = $Result.TcpTestSucceeded
    }
}

$Checks | Format-Table -AutoSize

$FailedChecks = @(
    $Checks | Where-Object {
        -not $_.Reachable
    }
)

if ($FailedChecks.Count -gt 0) {
    throw "Required network connectivity checks failed."
}

# 6. Display proposed deployment

Write-Host "`n===== DOMAIN JOIN PLAN =====" `
    -ForegroundColor Cyan

[PSCustomObject]@{
    Computer = $Computer
    OperatingSystem = $OS.Caption
    CurrentDomain = $CS.Domain
    TargetDomain = $Domain
    DomainController = $DomainController
    TargetOU = $TargetOU
    DNSServer = $DNSServer
    ConnectivityPassed = @($Checks).Count
    AutomaticRestart = $false
} | Format-List

# 7. Respect WhatIf and confirmation

if (-not $PSCmdlet.ShouldProcess(
    $Computer,
    "Join domain $Domain in $TargetOU"
)) {
    return
}

# 8. Initialize reporting directories

foreach ($Path in @($ReportPath, $LogPath)) {

    if (-not (Test-Path -LiteralPath $Path)) {

        New-Item `
            -Path $Path `
            -ItemType Directory `
            -Confirm:$false |
            Out-Null
    }
}

Start-Transcript -Confirm:$false -Path (
    Join-Path $LogPath "$Prefix.log"
)

try {

    # 9. Export pre-join evidence

    $CS |
        Select-Object Name, Domain, PartOfDomain |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-Before.csv") `
            -NoTypeInformation `
            -Encoding UTF8 `
            -Confirm:$false

    $Checks |
        Export-Csv `
            -Path (Join-Path $ReportPath "$Prefix-Connectivity.csv") `
            -NoTypeInformation `
            -Encoding UTF8 `
            -Confirm:$false

    # 10. Request authorized credentials

    $Credential = Get-Credential `
        -Message "Enter authorized domain-join credentials"

    if (-not $Credential) {
        throw "Credential entry cancelled."
    }

    # 11. Join the domain

    $JoinResult = Add-Computer `
        -DomainName $Domain `
        -Server $DomainController `
        -OUPath $TargetOU `
        -Credential $Credential `
        -PassThru `
        -Confirm:$false `
        -ErrorAction Stop

    if (-not $JoinResult.HasSucceeded) {
        throw "Domain join operation failed."
    }

    # 12. Generate deployment report

    $Summary = [PSCustomObject]@{
        Computer = $Computer
        TargetDomain = $Domain
        TargetOU = $TargetOU
        DomainController = $DomainController
        JoinOperationSucceeded = $true
        RestartRequired = $true
        PostJoinValidation = "Pending"
        DeploymentDate = Get-Date
    }

    $Summary | Format-List

    $Summary | Format-List |
        Out-File `
            -FilePath (Join-Path $ReportPath "$Prefix-Summary.txt") `
            -Width 200 `
            -Confirm:$false

    Write-Host "`nDomain join operation succeeded." `
        -ForegroundColor Green

    Write-Host "Restart required. Save all work first." `
        -ForegroundColor Yellow
}
catch {

    Write-Host "Deployment failed: $($_.Exception.Message)" `
        -ForegroundColor Red

    throw
}
finally {

    Remove-Variable Credential `
        -ErrorAction SilentlyContinue `
        -Confirm:$false

    Stop-Transcript -Confirm:$false
}

