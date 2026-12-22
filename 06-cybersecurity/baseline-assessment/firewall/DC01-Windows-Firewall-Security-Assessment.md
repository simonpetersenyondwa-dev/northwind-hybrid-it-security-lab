# DC01 – Windows Firewall Security Assessment and WinRM Hardening

**Project:** Northwind Traders – Hybrid IT Administration & Cybersecurity Lab  
**System:** DC01  
**Operating System:** Windows Server  
**Assessment date:** December 21, 2026  
**Assessment type:** Windows Firewall Baseline Assessment and Security Hardening  
**Status:** Implementation and connectivity validation completed

---

## 1. Executive Summary

A Windows Firewall security assessment was conducted on DC01, the domain controller in the Northwind Traders hybrid IT lab.

The assessment examined firewall profiles, enabled inbound rules, Windows Remote Management (WinRM) listener configuration, TCP listening status, and remote-address restrictions.

The investigation identified an overly broad remote-address scope on the Domain/Private WinRM firewall rule and an enabled Public-profile WinRM allowance.

Security hardening was implemented by restricting Domain/Private WinRM access to the designated management server, SYNC01 (`192.168.50.11`), and disabling the Public-profile WinRM inbound rule.

Connectivity testing from SYNC01 confirmed that remote management continued to work after the changes.

## 2. Lab Environment

| Component | Configuration |
|---|---|
| Domain Controller | DC01 |
| DC01 IPv4 address | 192.168.50.10 |
| Management server | SYNC01 |
| SYNC01 IPv4 address | 192.168.50.11 |
| Lab subnet | 192.168.50.0/24 |
| Management protocol | WinRM |
| Transport | HTTP |
| TCP port | 5985 |

## 3. Initial Firewall Assessment

The three Windows Firewall profiles were enabled.

| Profile | Enabled | Default inbound | Default outbound |
|---|---|---|---|
| Domain | True | Block | Allow |
| Private | True | Block | Allow |
| Public | True | Block | Allow |

The Ethernet interface was identified as DomainAuthenticated.

The firewall inventory identified:
- 194 enabled firewall rules.
- 117 inbound allow rules.
- 77 outbound allow rules.

The inbound rules were reviewed to identify services requiring further security assessment.

## 4. WinRM Listener Assessment

The WinRM listener configuration was collected using:

```powershell
winrm enumerate winrm/config/listener
```

Observed configuration:

| Setting | Result |
|---|---|
| Address | * |
| Transport | HTTP |
| Port | 5985 |
| Enabled | True |
| URL prefix | wsman |
| Certificate thumbprint | None |
| Listening addresses | 127.0.0.1, 192.168.50.10, ::1 and link-local IPv6 |

The TCP listening status was examined using:

```powershell
Get-NetTCPConnection -LocalPort 5985 -State Listen
```

The observed output showed TCP 5985 listening on the IPv6 unspecified address (`::`).

## 5. Initial WinRM Firewall Findings

Two inbound WinRM firewall rules were identified.

| Rule | Profile | Initial remote address | Enabled |
|---|---|---|---|
| WINRM-HTTP-In-TCP | Domain, Private | Any | True |
| WINRM-HTTP-In-TCP-PUBLIC | Public | LocalSubnet | True |

### Identified risks

**Finding 1 – Broad Domain/Private remote-address scope**

The Domain/Private WinRM rule allowed inbound TCP 5985 without restricting the remote source IP address.

**Finding 2 – Public-profile WinRM allowance**

The Public-profile WinRM rule was enabled and permitted connections from LocalSubnet.

Both configurations warranted review and hardening.

## 6. Security Remediation

### 6.1 Restrict Domain/Private WinRM access

The Domain/Private firewall rule was modified to permit inbound WinRM connections only from SYNC01.

Command:

```powershell
$Rule = Get-NetFirewallRule -PolicyStore PersistentStore -Name "WINRM-HTTP-In-TCP"

$AddressFilter = $Rule | Get-NetFirewallAddressFilter

$AddressFilter | Set-NetFirewallAddressFilter -RemoteAddress 192.168.50.11
```

### 6.2 Disable Public-profile WinRM allowance

The Public-profile rule was disabled.

Command:

```powershell
Set-NetFirewallRule -PolicyStore PersistentStore `
-Name "WINRM-HTTP-In-TCP-PUBLIC" `
-Enabled False
```

### 6.3 Final firewall configuration

| Rule | Profile | Remote address | Enabled |
|---|---|---|---|
| WINRM-HTTP-In-TCP | Domain, Private | 192.168.50.11 | True |
| WINRM-HTTP-In-TCP-PUBLIC | Public | LocalSubnet | False |

The Domain/Private rule remained enabled, preserving remote administration from SYNC01.

The Public-profile rule was disabled rather than deleted, preserving the ability to restore it if required.

## 7. Post-Remediation Validation

Connectivity tests were performed from SYNC01.

### Test 1 – TCP connectivity

Command:

```powershell
Test-NetConnection DC01 -Port 5985
```

Observed results:

| Property | Result |
|---|---|
| Destination | DC01 |
| Destination IP | 192.168.50.10 |
| Destination port | 5985 |
| Source IP | 192.168.50.11 |
| TcpTestSucceeded | True |

**Result: PASS**

### Test 2 – WinRM service communication

Command:

```powershell
Test-WSMan DC01
```

The command successfully returned WS-Management identity information from DC01.

**Result: PASS**

### Validation conclusion

SYNC01 successfully established TCP connectivity to DC01 and received a WinRM service response after the firewall hardening changes.

## 8. Security Improvements Achieved

1. Restricted Domain/Private WinRM inbound access to the designated management server.
2. Disabled the Public-profile WinRM inbound allowance.
3. Preserved WinRM functionality for authorized management.
4. Collected before-and-after firewall configuration evidence.
5. Validated remote management connectivity after remediation.

## 9. Evidence and Supporting Files

The following evidence files are maintained in the GitHub firewall assessment folder:

- `DC01-Firewall-Configuration.txt`
- `DC01-Active-Firewall-Rules.csv`
- `DC01-Inbound-Allow-Rules.csv`
- `DC01-WinRM-Firewall-Review.csv`
- `DC01-WinRM-Listener-Configuration.txt`
- `DC01-WinRM-Listening-Ports.txt`
- `DC01-WinRM-Firewall-Before-Hardening.txt`
- `DC01-WinRM-Firewall-After-Hardening.txt`
- `DC01-WinRM-Final-Effective-Policy.txt`
- `DC01-WinRM-Connectivity-Test.txt`

## 10. Further Security Recommendations

The following improvements remain candidates for future assessment:

- Evaluate whether WinRM HTTPS on TCP 5986 is appropriate for the lab's management architecture.
- Review WinRM authentication and authorization settings.
- Verify that only approved administrative accounts can perform remote management.
- Review other inbound firewall rules, particularly SMB, WMI, and remote administration services.
- Continue monitoring firewall configuration changes and Windows security events.
- Validate access restrictions from an unauthorized test workstation in the isolated lab.

## 11. Final Assessment

**Implementation status: Completed**

**Connectivity validation: Passed**

The DC01 WinRM firewall configuration was hardened by restricting Domain/Private inbound access to SYNC01 and disabling the Public-profile WinRM allowance.

Post-remediation testing confirmed that authorized remote management from SYNC01 remained functional.

This assessment demonstrates practical experience in Windows Server firewall administration, WinRM configuration, security baseline assessment, risk identification, controlled remediation, and technical evidence documentation.

---

**Project:** Northwind Traders – Hybrid IT Administration & Cybersecurity Lab  
**Assessment:** DC01 Windows Firewall and WinRM Security Hardening  
**Environment:** Isolated Hyper-V lab
