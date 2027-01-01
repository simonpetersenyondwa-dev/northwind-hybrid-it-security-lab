# Domain Password Policy Hardening

## Project
Northwind Hybrid IT and Security Lab — Week 2
Author: Simon Peter Senyondwa
Validation date: January 1, 2027

## Objective
Strengthen domain password requirements while preserving the validated account lockout policy.

## Environment
- Domain: `corp.nexatechit.com`
- Domain controller: `DC01`
- Policy: Default Domain Policy
- Automation: Windows PowerShell 5.1

## Configuration and validation

| Control | Initial baseline | Target | GPO | AD | Result |
|---|---|---|---|---|---|
| Minimum password length | 7 | 14 | 14 | 14 | PASS |
| Password history | 24 | 24 | 24 | 24 | PASS |
| Complexity | Enabled | Enabled | Enabled | Enabled | PASS |
| Reversible encryption | Disabled | Disabled | Disabled | Disabled | PASS |
| Minimum password age | 1 day | 1 day | 1 day | 1 day | PASS |
| Maximum password age | 42 days | 42 days | 42 days | 42 days | PASS |
| Lockout threshold | 10 | 10 | 10 | 10 | PASS |
| Lockout duration | 15 minutes | 15 minutes | 15 minutes | 15 minutes | PASS |
| Observation window | 15 minutes | 15 minutes | 15 minutes | 15 minutes | PASS |

## Implementation
1. Assess the initial domain security baseline.
2. Back up existing GPOs using `Backup-DomainGPOs.ps1`; two GPOs backed up and ten recorded file hashes matched.
3. Preview the desired configuration using `Set-DomainAccountPolicy.ps1 -WhatIf`.
4. Configure the minimum password length in the authoritative Default Domain Policy through GPMC.
5. Run `Set-DomainAccountPolicy.ps1 -Confirm` to compare and validate the domain attributes.
6. Export the GPO XML and compare it with the AD account policy.

The recorded script execution found zero required changes and passed nine of nine checks. It did not perform the original password-length modification. The final preview independently displayed seven compliant settings and zero required changes.

## GPO verification
- Computer configuration enabled.
- Domain link enabled; not enforced.
- AD and SYSVOL computer version numbers: 24/24 (initial baseline: 23/23).
- AllowAdministratorLockout remains configured as enabled.

## Evidence
- `DC01-AccountPolicy-20270101-025815-Before.json`
- `DC01-AccountPolicy-20270101-025815-Comparison.csv`
- `DC01-AccountPolicy-20270101-025815-Validation.csv`
- `DC01-AccountPolicy-20270101-025815-After.txt`
- `DC01-AccountPolicy-20270101-025815-Summary.txt`
- `DC01-AccountPolicy-20270101-025815.log`
- `DC01-DefaultDomainPolicy-After.xml`
- Final PowerShell preview screenshot.

Retain original reports and GPO backups in protected storage. Publish only sanitized evidence.

## Limitations and follow-up
- Nine of nine lab configuration controls passed; this is not certification against an external standard.
- Successful Group Policy refresh output has not been supplied. Persistence after a documented refresh remains pending.
- Functional password rejection testing has not been performed for the new length.
- Existing passwords are not immediately invalidated by the new minimum.
- The script's before-state JSON already contains 14, so it is not the original pre-hardening rollback state. Use the original baseline and protected GPO backup for rollback planning.
- Backup restoration has not been tested.
- Reporting cmdlets inherited confirmation prompts; suppress these selectively in a future script revision.

## Status
Configuration and GPO consistency: PASS. Formal milestone closure pending documented Group Policy refresh and final validation.
