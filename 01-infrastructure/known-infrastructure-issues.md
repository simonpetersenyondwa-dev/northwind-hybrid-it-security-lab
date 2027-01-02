# Known Infrastructure Issues

**Project:** Northwind Traders Hybrid IT & Security Lab  
**Implementation phase:** Week 2  
**Assessment date:** January 1, 2027

## Issue register

| ID | Finding | Priority | Status | Remediation milestone |
|---|---|---|---|---|
| INF-001 | Windows Time reports an unsynchronized state on DC01 and PC-HR01 | Medium | Open — deferred | Before hybrid identity deployment |

## INF-001 — Windows Time synchronization warning

### Affected systems

- DC01 — domain controller and PDC Emulator.
- PC-HR01 — domain-joined HR workstation.

### Observed configuration

| Parameter | DC01 | PC-HR01 |
|---|---|---|
| Synchronization type | NTP | NT5DS |
| Active time source | VM IC Time Synchronization Provider | VM IC Time Synchronization Provider |
| Leap indicator | 3 (not synchronized) | 3 (not synchronized) |
| NTP client | Enabled | Enabled |
| NTP server | Enabled | Disabled |
| Hyper-V time provider | Enabled | Enabled |

DC01 has external peers `time.cloudflare.com,0x8` and `time.google.com,0x8` configured. Successful synchronization with these peers has not been established.

### Investigation and operational evidence

- DC01 passed DCDIAG Connectivity and Advertising tests.
- PC-HR01 resolved DC01 to 192.168.50.10 and successfully connected to LDAP TCP 389 and SMB TCP 445.
- Domain controller discovery succeeded and Netlogon was running.
- An initial secure channel test returned False; a subsequent explicit test against DC01 returned True without a reported trust repair.
- The workstation-to-DC clock offset test returned five samples, with an average absolute offset of approximately 4.84 ms and a maximum of approximately 5.00 ms, as recorded in the prior screenshot assessment.
- The lab operator confirmed successful domain sign-in, SYSVOL and NETLOGON access, and Kerberos ticket acquisition.

The earlier secure channel failure has not been conclusively attributed to time synchronization. Clock alignment is a point-in-time relative measurement and does not establish accurate absolute time or sustained synchronization.

### Risk assessment

| Area | Potential consequence if time synchronization deteriorates |
|---|---|
| Active Directory and Kerberos | Authentication failures and impaired domain operations |
| Group Policy and file services | Authentication-dependent policy or resource access failures |
| Hybrid identity | Token, certificate or synchronization failures |
| Security monitoring | Inconsistent timestamps and unreliable event correlation |

**Current impact:** No ongoing operational impairment demonstrated by the latest tests.  
**Priority:** Medium, based on current lab evidence; reassess if symptoms recur.  
**Decision:** Defer remediation and continue Week 2 implementation. This is not a claim that the time service is healthy.

### Interim controls and reopening criteria

- Retain current time configuration; avoid unnecessary domain rejoin, account resets or firewall changes.
- Recheck clock offset and secure channel if authentication problems recur or after significant VM pause/resume events.
- Reopen if absolute workstation-to-DC offset exceeds the lab threshold of five seconds, persistent trust or Kerberos failures occur, or inconsistent event timestamps are observed.
- Review and resolve before hybrid identity deployment and before relying on SIEM event correlation for final validation.

### Planned remediation and acceptance criteria

1. Verify external NTP peer reachability and Windows Time event logs on DC01.
2. Assess host time accuracy and Hyper-V time provider interaction with the PDC Emulator.
3. Back up relevant configuration before any justified changes.
4. Establish a reliable approved time source for DC01 and validate domain member synchronization.
5. Confirm synchronized status (Leap Indicator 0), appropriate active time sources, accurate absolute time and relative offset below five seconds.
6. Retest secure channel, Kerberos authentication and event timestamp consistency; document changes and close the finding only after evidence is recorded.

### Evidence inventory

| Evidence | Purpose |
|---|---|
| `PC-HR01-SecureChannel-Troubleshooting.txt` | Network, domain discovery and successful trust retest |
| `PC-HR01-TimeService-Validation.txt` | Initial time status and diagnostic access errors |
| `PC-HR01-TimeService-Validation(1).txt` | Successful configuration query and NT5DS settings |
| `PC-HR01-TimeOffset-Validation.png` | Relative clock offset samples |
| `DC01-TimeService-Assessment.txt` | PDC time configuration and DCDIAG results |

Evidence names identify the lab records; this document does not imply they have all been committed to GitHub. Review diagnostic reports for sensitive internal details before public publication.
