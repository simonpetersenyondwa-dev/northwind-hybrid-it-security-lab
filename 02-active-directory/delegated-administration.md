# Active Directory Delegated Administration

## 1. Objective

Implement and validate role-based access control (RBAC) and least-privilege administration within the Northwind Traders enterprise Active Directory environment.

## 2. Environment

| Component | Configuration |
|---|---|
| Domain | corp.nexatechit.com |
| Domain Controller | DC01 |
| Platform | Windows Server 2022 |
| Automation | Windows PowerShell 5.1 |
| Departments | HR, Finance, IT, Sales, Management |
| Employee accounts | 10 |
| Validation date | December 31, 2026 |

## 3. Administrative Role Separation

| Security Group | Intended Responsibility |
|---|---|
| GG-Helpdesk-Admins | Employee account recovery |
| GG-Server-Admins | Member server administration |

Dedicated administrative accounts were separated from standard employee accounts to support least-privilege administration.

Member server administrative privileges are scheduled for subsequent implementation.

## 4. Helpdesk Delegation

Delegation was configured on the Northwind Users organizational unit and scoped to descendant user objects.

Authorized permissions:

- Reset Password
- Read and Write pwdLastSet
- Read and Write lockoutTime

These permissions support employee password recovery, mandatory password changes and account unlocking.

## 5. Security Automation

Two reusable PowerShell scripts were developed and executed:

### Get-ADDelegationAudit.ps1

- Automated Active Directory object discovery.
- Access control entry enumeration.
- Security identifier resolution.
- Permission GUID resolution.
- Permission inheritance analysis.
- Structured CSV and text reporting.
- Execution logging and exception handling.

### Test-ADDelegation.ps1

- Data-driven security control validation.
- Expected permission baseline comparison.
- Recursive privileged group membership assessment.
- Automated PASS/FAIL reporting.
- Compliance score calculation.

## 6. Audit Results

| Metric | Result |
|---|---:|
| AD objects discovered | 40 |
| Delegated ACEs identified | 48 |
| Explicit ACEs | 3 |
| Inherited ACEs | 45 |
| Employee accounts covered | 10 |
| Departments covered | 5 |
| Unexpected Helpdesk ACEs | 0 |

## 7. Security Validation Results

| Control | Result |
|---|---|
| AD-001: Password reset delegation | PASS |
| AD-002: Account unlock delegation | PASS |
| AD-003: Force password change delegation | PASS |
| AD-004: Administrative account delegation protection | PASS |
| AD-005: Departmental group delegation protection | PASS |
| AD-006: Unexpected delegated permissions | PASS |
| AD-007: Helpdesk privileged group membership | PASS |
| AD-008: Server administrator privileged group membership | PASS |

**Validation score: 100% (8/8 defined controls).**

Functional testing also demonstrated successful employee password reset and account unlocking using delegated Helpdesk administration.

## 8. Evidence

- AD-Delegation-Audit-20261231-002143.csv
- AD-Delegation-Audit-20261231-002143.txt
- AD-Delegation-Audit-20261231-002143.log
- AD-Delegation-Validation-20261231-023158.csv
- AD-Delegation-Validation-20261231-023158.txt
- AD-Delegation-Validation-20261231-023158.log
- DC01-AD-Delegation-Validation.png

## 9. Assessment Limitations

The automated validation evaluates exported delegation ACL evidence and selected live privileged group memberships. It does not constitute a comprehensive effective-access assessment or an enterprise-wide Active Directory security certification.

Additional permissions arising from other security principals, group memberships and security descriptor configurations require separate assessment.

## 10. Conclusion

The implementation successfully demonstrated scoped Helpdesk delegation, administrative role separation, automated ACL auditing and repeatable security control validation.

All eight defined automated security controls passed.

The next implementation milestone is member server administrative access configuration and validation.
