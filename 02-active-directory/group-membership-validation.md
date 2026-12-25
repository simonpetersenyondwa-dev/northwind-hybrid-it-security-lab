# Active Directory Group Membership Validation

## 1. Objective

Validate departmental user account placement, security group memberships and group nesting within the Northwind Traders enterprise Active Directory environment.

## 2. Environment

- Domain: `corp.nexatechit.com`
- Domain Controller: DC01
- Operating System: Windows Server 2022
- Validation Tools: Windows PowerShell and Active Directory Users and Computers

## 3. Departmental OU Validation

All 10 employee accounts were verified against their assigned departmental Organizational Units.

| Department | Expected Accounts | Verified Accounts | Result |
|---|---:|---:|---|
| HR | 2 | 2 | Passed |
| Finance | 2 | 2 | Passed |
| IT | 2 | 2 | Passed |
| Sales | 2 | 2 | Passed |
| Management | 2 | 2 | Passed |
| **Total** | **10** | **10** | **Passed** |

All accounts are enabled, with correctly populated department attributes and OU placement.

### Validation Evidence

![Departmental OU Validation](screenshots/AD-User-OU-Validation.png)

## 4. Security Group Membership Validation

| Security Group | Verified Members | Result |
|---|---|---|
| GG-Dept-HR | Olivia Carter, Emma Wilson | Passed |
| GG-Dept-Finance | Daniel Brooks, Sophia Miller | Passed |
| GG-Dept-IT | Ethan Parker, Liam Anderson | Passed |
| GG-Dept-Sales | Noah Thompson, Ava Robinson | Passed |
| GG-Dept-Management | James Mitchell, Charlotte Davis | Passed |

### PowerShell Validation Script

```powershell
$Departments = @("HR","Finance","IT","Sales","Management")

$Results = foreach ($Dept in $Departments) {
    Get-ADGroupMember "GG-Dept-$Dept" |
    Select-Object @{Name="Group";Expression={"GG-Dept-$Dept"}},
        Name,SamAccountName,ObjectClass
}

$Results | Format-Table -AutoSize
```

### Validation Evidence

![Security Group Membership Validation](screenshots/AD-Group-Membership-Validation.png)

## 5. AGDLP Group Nesting Validation

| Global Security Group | Domain Local Security Group | Result |
|---|---|---|
| GG-Dept-HR | DL-FS-HR-RW | Passed |
| GG-Dept-Finance | DL-FS-Finance-RW | Passed |
| GG-Dept-IT | DL-FS-IT-RW | Passed |
| GG-Dept-Sales | DL-FS-Sales-RW | Passed |

The group nesting configuration supports centralized, role-based resource access management.

Actual share and NTFS permission assignment remains pending.

## 6. Validation Summary

| Metric | Result |
|---|---|
| Employee accounts validated | 10 |
| Departmental OUs validated | 5 |
| Departmental groups validated | 5 |
| Correct OU placement | 100% |
| Correct departmental membership | 100% |
| Unexpected departmental memberships | 0 |
| AGDLP group mappings verified | 4 |

## 7. Security Assessment

The implemented configuration supports the following security principles:

- Role-based access control (RBAC).
- Principle of least privilege.
- Departmental identity separation.
- Centralized security group administration.
- Scalable employee onboarding.
- Auditable identity and access management.

Resource-level authorization and privileged administrative delegation require further implementation and testing.

## 8. Implementation Status

- [x] Employee account validation
- [x] Departmental OU placement validation
- [x] Departmental security group membership validation
- [x] AGDLP group nesting validation
- [ ] Delegated administration
- [ ] Group Policy implementation
- [ ] File-share and NTFS permissions
- [ ] Authorized and unauthorized resource access testing

## 9. Conclusion

All 10 employee accounts were successfully validated against the Northwind Traders departmental identity design.

The validation confirms that the initial Active Directory user provisioning, organizational structure and departmental security group assignments meet the defined lab requirements.

**Validation Status:** Passed

**Project Phase:** Phase 3 – Enterprise Active Directory Administration

**Next Implementation Activity:** Delegated administration and least-privilege access.
