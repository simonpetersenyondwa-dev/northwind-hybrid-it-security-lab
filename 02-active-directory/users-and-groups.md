# Active Directory Users and Security Groups

## 1. Overview

This document describes the implementation of user accounts, departmental security groups and role-based access control within the Northwind Traders Hybrid IT Administration & Cybersecurity Lab.

The simulated organization consists of 60 employees across five departments. An initial set of 10 fictional employee accounts has been provisioned for identity management, authentication, Group Policy and resource access testing.

**Domain:** `corp.nexatechit.com`  
**Domain Controller:** DC01  
**NetBIOS Name:** CORP

## 2. Departmental User Inventory

| Employee | Username | Department | Account Status |
|---|---|---|---|
| Olivia Carter | olivia.carter | HR | Enabled |
| Emma Wilson | emma.wilson | HR | Enabled |
| Daniel Brooks | daniel.brooks | Finance | Enabled |
| Sophia Miller | sophia.miller | Finance | Enabled |
| Ethan Parker | ethan.parker | IT | Enabled |
| Liam Anderson | liam.anderson | IT | Enabled |
| Noah Thompson | noah.thompson | Sales | Enabled |
| Ava Robinson | ava.robinson | Sales | Enabled |
| James Mitchell | james.mitchell | Management | Enabled |
| Charlotte Davis | charlotte.davis | Management | Enabled |

### Departmental Distribution

| Department | Number of Users |
|---|---:|
| HR | 2 |
| Finance | 2 |
| IT | 2 |
| Sales | 2 |
| Management | 2 |
| **Total** | **10** |

## 3. User Provisioning Method

The initial HR employee account, Olivia Carter, was created manually using Active Directory Users and Computers (ADUC).

Subsequent employee accounts were provisioned using a CSV-based PowerShell automation script.

### Automation Files

- `Create-ADUsers.ps1`
- `users.csv`

The CSV-based approach separates employee information from the provisioning script, allowing additional employees to be onboarded without hardcoding their names into the PowerShell script.

### Provisioning Objectives

- Reduce repetitive administrative tasks.
- Standardize user account creation.
- Populate departmental attributes.
- Place users in appropriate organizational units.
- Assign departmental security group memberships.
- Prevent duplicate account creation.
- Improve administrative efficiency.

## 4. Security Group Implementation

All custom security groups are located within:

`OU=Security,OU=Groups,OU=Northwind,DC=corp,DC=nexatechit,DC=com`

### Global Security Groups

| Group Name | Purpose |
|---|---|
| GG-Dept-HR | HR department membership |
| GG-Dept-Finance | Finance department membership |
| GG-Dept-Sales | Sales department membership |
| GG-Dept-IT | IT department membership |
| GG-Dept-Management | Management department membership |
| GG-Helpdesk-Admins | Planned delegated helpdesk administration |
| GG-Server-Admins | Planned member server administration |

### Domain Local Security Groups

| Group Name | Intended Permission |
|---|---|
| DL-FS-HR-RW | HR file-share read/write access |
| DL-FS-Finance-RW | Finance file-share read/write access |
| DL-FS-Sales-RW | Sales file-share read/write access |
| DL-FS-IT-RW | IT file-share read/write access |

A total of 11 custom security groups have been created.

## 5. AGDLP Access Control Model

The project uses the AGDLP model to implement scalable role-based resource access.

AGDLP represents:

- **A – Accounts:** Individual employee accounts.
- **G – Global Groups:** Departmental or role-based membership.
- **DL – Domain Local Groups:** Resource-specific security groups.
- **P – Permissions:** Permissions assigned to resources.

### Access Control Flow

```text
Employee Account
       |
       v
Global Security Group
       |
       v
Domain Local Security Group
       |
       v
Share and NTFS Permissions
```

### Verified Group Nesting

| Global Security Group | Domain Local Security Group | Status |
|---|---|---|
| GG-Dept-HR | DL-FS-HR-RW | Verified |
| GG-Dept-Finance | DL-FS-Finance-RW | Verified |
| GG-Dept-Sales | DL-FS-Sales-RW | Verified |
| GG-Dept-IT | DL-FS-IT-RW | Verified |

Management resource permissions will be defined separately according to business requirements.

Actual share and NTFS permissions will be configured during the file services implementation phase.

## 6. Validation and Verification

The following PowerShell commands are used to validate user accounts, security groups and group memberships.

### User Account Inventory

```powershell
Get-ADUser -Filter * `
    -SearchBase "OU=Users,OU=Northwind,DC=corp,DC=nexatechit,DC=com" `
    -Properties Department |
    Select-Object Name,SamAccountName,Department,Enabled |
    Format-Table -AutoSize
```

### Security Group Inventory

```powershell
Get-ADGroup -Filter * `
    -SearchBase "OU=Security,OU=Groups,OU=Northwind,DC=corp,DC=nexatechit,DC=com" |
    Select-Object Name,GroupScope,GroupCategory |
    Sort-Object Name |
    Format-Table -AutoSize
```

### Departmental Group Membership

```powershell
$Departments = @("HR","Finance","Sales","IT","Management")

foreach ($Dept in $Departments) {

    Write-Host "`nDepartment: $Dept"

    Get-ADGroupMember -Identity "GG-Dept-$Dept" |
        Select-Object Name,SamAccountName,ObjectClass
}
```

## 7. Troubleshooting and Remediation

During the execution of the user provisioning script, PowerShell blocked execution because the script was not digitally signed.

The issue was identified as a PowerShell execution policy restriction.

The remediation guidance was to use a temporary, process-scoped execution policy rather than permanently weakening the server's execution policy.

Following troubleshooting, the employee inventory confirmed that all 10 planned user accounts existed and were enabled.

## 8. Security Considerations

- Apply the principle of least privilege.
- Separate standard employee accounts from privileged administrative accounts.
- Assign resource permissions through security groups rather than directly to individual users.
- Avoid storing passwords in CSV files or PowerShell scripts.
- Protect privileged security groups.
- Validate account and group membership after provisioning.
- Use fictional employee information for lab activities.
- Exclude credentials and sensitive information from the public GitHub repository.

## 9. Implementation Status

| Activity | Status |
|---|---|
| Departmental OU creation | Completed |
| Global Security Group creation | Completed |
| Domain Local Security Group creation | Completed |
| AGDLP group nesting | Verified |
| Manual user provisioning | Completed |
| CSV-based bulk user provisioning | Completed |
| Ten employee accounts | Verified |
| Department attributes | Verified |
| Account enabled status | Verified |
| All user OU placements | Pending validation |
| All departmental group memberships | Pending validation |
| Delegated administration | Planned |
| File-share and NTFS permissions | Planned |
| Resource access testing | Planned |

## 10. Implementation Evidence

### Bulk User Provisioning

![Active Directory Bulk User Creation](screenshots/AD-Bulk-User-Creation.png)

The screenshot demonstrates the successful provisioning of 10 employee accounts across the five Northwind Traders departments.

Additional group membership reports, user inventory reports, and configuration evidence will be added following validation.

## 11. Next Steps

1. Validate departmental user OU placement.
2. Verify departmental security group memberships.
3. Export user and group membership inventory reports.
4. Implement delegated administration.
5. Configure Group Policy Objects.
6. Configure departmental file shares and NTFS permissions.
7. Test authorized and unauthorized resource access.

---

**Project:** Northwind Traders – Hybrid IT Administration & Cybersecurity Lab

**Implementation Status:** In progress

**Technical Workstream:** Active Directory Identity and Access Management
