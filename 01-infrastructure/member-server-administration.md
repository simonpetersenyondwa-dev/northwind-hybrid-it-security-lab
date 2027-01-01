# Member Server Administration and Privileged Access Management

## Objective

Implement and validate role-based administrative access on a domain-joined Windows Server using repeatable PowerShell automation and least-privilege principles.

## Environment

| Component | Configuration |
|---|---|
| Server | SYNC01 |
| Operating system | Windows Server 2022 Standard Evaluation |
| Domain | corp.nexatechit.com |
| Automation | Windows PowerShell 5.1 (64-bit) |
| Authorized role | GG-Server-Admins |
| Restricted role | GG-Helpdesk-Admins |

SYNC01 was used temporarily for this exercise before its planned Microsoft Entra Connect deployment.

## PowerShell deliverables

| Script | Purpose |
|---|---|
| `Get-MemberServerBaseline.ps1` | Discover server configuration, domain trust and local administrator membership. |
| `Set-MemberServerAdmins.ps1` | Controlled, idempotent local administrator configuration. |
| `Test-MemberServerAdmins.ps1` | Independently validate eight configuration controls. |
| `Test-MemberServerEffectiveAccess.ps1` | Evaluate Windows security tokens and functional resource authorization. |

## Engineering controls

- Parameterized configuration and server allowlisting.
- Domain role and secure channel validation.
- SID-based principal resolution.
- WhatIf deployment preview.
- Before-and-after membership exports for manual rollback.
- Idempotency, exception handling and structured execution reporting.

## Administrative membership lifecycle

| Principal | Original baseline | During testing | After cleanup |
|---|---|---|---|
| CORP\\Domain Admins | Present | Present | Present |
| SYNC01\\Administrator | Present | Present | Present |
| CORP\\GG-Server-Admins | Absent | Present | Removed |
| CORP\\GG-Helpdesk-Admins | Absent | Absent | Absent |
| Total direct members | 2 | 3 | 2 |

The configuration script detected the existing delegated membership and completed without changes. The original addition was not captured in the configuration execution evidence.

## Independent configuration validation

| Control | Result |
|---|---|
| MS-001: Authorized member server | PASS |
| MS-002: Expected domain membership | PASS |
| MS-003: Domain secure channel | PASS |
| MS-004: Server administrator group membership | PASS |
| MS-005: Helpdesk direct membership restriction | PASS |
| MS-006: Domain Admins membership preserved | PASS |
| MS-007: Local Administrator membership preserved | PASS |
| MS-008: No unexpected direct administrators | PASS |

## Functional authorization testing

| Control | Server administrator (adm.liam.anderson) | Helpdesk administrator (adm.ethan.parker) |
|---|---|---|
| Administrator SID present | True | False |
| Effective administrator token | True | False |
| Security event log access | Allowed | Denied |
| EA-001: Effective administrator token | PASS | PASS |
| EA-002: Security event log access | PASS | PASS |

**Result: 12 of 12 valid member server security control evaluations passed.**

## Troubleshooting and lessons learned

### WhatIf preference propagation

The initial preview suppressed the secure channel test. The script was corrected to explicitly permit read-only secure channel validation during preview execution. The corrected preview completed successfully.

### Execution identity

An initial negative test ran under the Domain Administrator identity and returned two failures. This was an invalid test context, not evidence of a Helpdesk privilege escalation. The test was repeated under the intended Helpdesk identity and passed.

Future revisions should enforce an ExpectedAccount parameter and distinguish authorization failures from unrelated resource errors.

## Security cleanup and post-implementation validation

Temporary general server administrator privileges were removed after functional testing. The post-cleanup membership report confirmed restoration of the original two direct local Administrators group members.

- Domain Admins: preserved.
- Built-in local Administrator: preserved.
- GG-Server-Admins: removed from local Administrators.
- GG-Helpdesk-Admins: absent.
- Unexpected direct administrators: none.

**Cleanup validation: PASS.**

The Active Directory security groups remain available for future authorized member servers. General server administrator access must not be reapplied to SYNC01 without reviewing its identity infrastructure security requirements.

## Evidence inventory

Evidence is maintained in the existing repository evidence and screenshot directories.

- SYNC01 security baseline and local administrator reports.
- SYNC01 administrator configuration before-and-after reports and execution log.
- `SYNC01-AdminValidation-20261231-202243.csv` and corresponding TXT and LOG reports.
- `SYNC01-ServerAdmin-EffectiveAccess-PASS.png`.
- `SYNC01-Helpdesk-EffectiveAccess-PASS.png`.
- Functional access CSV and TXT reports for both test identities.
- `SYNC01-Administrators-AfterCleanup.csv`.

Review evidence for sensitive identifiers before public publication.

## Assessment limitations

The configuration checks assess direct local group membership. Functional tests establish access outcomes for the tested Windows tokens and Security event log, not every possible administrative access path. The cleanup report does not independently establish termination of previously issued tokens or complete Entra Connect deployment readiness. The original group-add operation was not captured in the execution evidence.

## Conclusion

The exercise demonstrated PowerShell infrastructure automation, privileged access management, RBAC, controlled configuration changes, idempotency, troubleshooting, functional authorization testing and privilege revocation. All 12 valid member server control evaluations passed within the defined assessment scope, and the original direct administrator membership baseline was restored.
