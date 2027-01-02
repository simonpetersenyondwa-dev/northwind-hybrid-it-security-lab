# Case 001: Active Directory DNS and DFSR Troubleshooting

## Environment
- Server: DC01
- Operating System: Windows Server 2022 Standard Evaluation
- Domain: corp.nexatechit.com
- Server IP: 192.168.50.10

## Initial Diagnostic Results

DCDIAG identified successful operation of several core Active Directory components:

- LDAP and Kerberos
- Domain Controller advertising
- SYSVOL and NETLOGON
- RID Manager
- Active Directory object replication

## Issues Identified

1. DNS dynamic registration failures.
2. DNS socket error 10065.
3. DFS Replication WMI provider registration failure.
4. DFSR domain controller communication error 1355.

## Troubleshooting Approach

- Review network adapter configuration.
- Verify DNS client settings.
- Test DNS connectivity on TCP port 53.
- Verify DNS Server service status.
- Investigate DFS Replication event logs.
- Repeat DCDIAG after remediation.

## Status

Investigation ongoing. No configuration changes made during initial diagnosis.
## Week 2 – Workstation troubleshooting and remediation

### INC-WS-002 – Intermittent machine account secure channel failure

**System:** PC-HR01 | **Domain:** corp.nexatechit.com | **Priority:** High | **Status:** Resolved, monitoring recommended

#### Symptoms and impact

Repeated `Test-ComputerSecureChannel` tests returned `False`, despite successful domain controller discovery and existing domain membership. Persistent trust failure could interfere with authentication and Group Policy processing. No actual GPO outage was demonstrated.

#### Diagnostic assessment

- DNS client and DC01 resolution: 192.168.50.10.
- LDAP TCP 389 and SMB TCP 445: successful.
- DC locator: successful; Netlogon running.
- Secure channel results alternated between healthy and broken.
- Five clock offset samples averaged approximately 4.84 ms. Windows Time reported an unsynchronized status, tracked separately as INF-001. No causal link was established.
- Independent elevated secure channel tests confirmed failure outside the validation script.

The January 2 validation CSV recorded 9/10 passing controls, with DJ-004 (secure channel) the sole failure. SYSVOL and NETLOGON both passed.

#### Corrective action

Executed on PC-HR01 in elevated PowerShell, with DC01 online:

```powershell
$Credential = Get-Credential -UserName 'CORP\Administrator' -Message 'Enter domain administrator credentials'
Test-ComputerSecureChannel -Repair -Server 'DC01.corp.nexatechit.com' -Credential $Credential -Verbose
```

The repair returned `True`. No domain removal or rejoin was required.

#### Validation

```powershell
Test-ComputerSecureChannel -Server 'DC01.corp.nexatechit.com' -Verbose
nltest /sc_query:corp.nexatechit.com
```

Immediate verification reported a healthy secure channel, trusted DC01 and `0x0 NERR_Success`. Following the workstation restart on January 2, 2027, screenshot evidence confirmed the verbose secure channel message "in good condition", trusted DC01, Netlogon authentication and `0x0 NERR_Success`. The Boolean output was piped into nltest and is not separately displayed. Trust restoration persisted across the reported restart. Root cause remains unconfirmed; successful repair does not prove a machine password mismatch or checkpoint rollback caused the failure.

#### Prevention and monitoring

Avoid reverting individual domain members or DCs to stale checkpoints. Verify trust before GPO deployment and investigate Netlogon events and machine account history if failures recur. Review INF-001 before hybrid identity deployment.

#### Evidence

- `PC-HR01-SecureChannel-Troubleshooting.txt`
- `PC-HR01-DomainJoinValidation-20270102-012346-Validation.csv`
- `PC-HR01-SecureChannel-Repair.png`
- `PC-HR01-TimeOffset-Validation.png`
- `PC-HR01-SecureChannel-PostRestart.png` — successful post-restart verification

### Related troubleshooting records

| ID | Finding | Action and status |
|---|---|---|
| INC-WS-001 | SYSVOL and NETLOGON checks failed under initial local account context | Domain-user retest as Olivia passed; operator confirmed; authentication context is the probable cause. |
| INC-PS-001 | WhatIf and Confirm preferences propagated to diagnostic operations | Join-LabWorkstation v1.2 preview and two normal executions passed on an existing domain member. New join path pending PC-FIN01. |
| INC-PS-002 | Unsupported Confirm parameter during workstation validation | Error observed; revised validation script awaits successful runtime verification. |
| INC-PS-003 | Deployed script version mismatch | Inventory showed canonical v1.0 and separate v1.1; v1.3 not listed. Deployment and verification pending. |
| INF-001 | Windows Time unsynchronized status | Deferred; see infrastructure issues register. |

### Lessons learned

Separate machine trust from user access tests; validate independently of automation; preserve failed evidence; verify deployed script versions; prefer targeted remediation over domain rejoin. Do not treat successful remediation as proof of root cause.

