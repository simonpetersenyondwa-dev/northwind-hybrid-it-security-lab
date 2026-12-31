# Account Lockout Policy Hardening

## Implementation Details

- Date: December 30, 2026
- Implementation week: Week 2
- Domain: corp.nexatechit.com
- Domain Controller: DC01
- Management Server: SYNC01

## Security Finding

The default domain account lockout threshold was configured
as zero, disabling automatic account lockout after repeated
failed authentication attempts.

## Risk Assessment

The absence of an account lockout threshold increases
exposure to repeated password-guessing attempts.

## Security Remediation

The Default Domain Policy was backed up before implementing
the following security settings:

| Policy | Previous Value | New Value |
|---|---|---|
| Account lockout threshold | 0 | 10 attempts |
| Account lockout duration | 30 minutes | 15 minutes |
| Reset account lockout counter | 30 minutes | 15 minutes |

## Implementation Procedure

1. Assessed the default domain password policy.
2. Verified the effective password policy for Emma Wilson.
3. Backed up the Default Domain Policy.
4. Configured account lockout settings using GPMC.
5. Applied Group Policy using gpupdate /force.
6. Validated the effective policy using PowerShell.
7. Performed a controlled account lockout test.
8. Performed account unlocking through ADUC.
9. Independently verified the account unlock status.

## Functional Test Results

| Test | Result |
|---|---|
| Group Policy application | Passed |
| Effective policy validation | Passed |
| Account lockout after 10 failed attempts | Passed |
| Employee account unlocking | Passed |
| Lockout attribute reset to zero | Passed |

## Evidence

- [Default Domain Policy backup](screenshots/DC01-Default-Domain-Policy-Backup.png)
- [Account lockout configuration](screenshots/DC01-Account-Lockout-Policy-Configuration.png)
- [Effective policy validation](screenshots/DC01-Account-Lockout-Policy-Validation.png)
- [Controlled account lockout](screenshots/DC01-Emma-Controlled-Account-Lockout.png)
- [Helpdesk unlocking operation](screenshots/SYNC01-Helpdesk-Emma-Account-Unlock.png)
- [Account unlock validation](screenshots/DC01-Emma-Account-Unlock-Validation.png)

## Security Outcome

Automatic account lockout has been enabled and functionally
validated. Employee account recovery has also been tested.

Account lockout provides an additional security control
against repeated password-guessing attempts but must be
supported by other identity protection controls.

## Remaining Activities

- Confirm delegated operator identity.
- Validate unauthorized administrative access restrictions.
- Implement security event monitoring.
- Review privileged account protection.

## Implementation Status

Account lockout policy remediation: Completed.
Delegated administration security validation: In progress.
