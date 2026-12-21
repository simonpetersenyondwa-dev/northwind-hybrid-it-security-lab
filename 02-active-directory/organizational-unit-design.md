# Northwind Traders – Active Directory Organizational Unit Design

## 1. Overview

This document describes the Active Directory Organizational Unit (OU) structure implemented for the simulated Northwind Traders organization.

The design separates departmental users, computers, administrative accounts, service accounts and security groups to support centralized administration, Group Policy management and delegated access control.

**Active Directory Domain:** `corp.nexatechit.com`  
**NetBIOS Name:** `CORP`  
**Domain Controller:** `DC01`

## 2. Organizational Unit Hierarchy

The following structure has been implemented:

```text
corp.nexatechit.com
│
├── Domain Controllers
│
└── Northwind
    │
    ├── AdminAccounts
    │
    ├── Computers
    │   ├── Workstations
    │   └── Servers
    │
    ├── Disabled
    │
    ├── Groups
    │   ├── Distribution
    │   └── Security
    │
    ├── ServiceAccounts
    │
    └── Users
        ├── Finance
        ├── HR
        ├── IT
        ├── Management
        └── Sales
```

## 3. OU Design and Purpose

| Organizational Unit | Purpose |
|---|---|
| Northwind | Main organizational container |
| AdminAccounts | Privileged administrative accounts |
| Computers | Computer account management |
| Workstations | Departmental workstation accounts |
| Servers | Member server accounts |
| Disabled | Disabled user and computer accounts |
| Groups | Centralized security and distribution groups |
| Security | Security group management |
| Distribution | Distribution group management |
| ServiceAccounts | Dedicated service identities |
| Users | Departmental employee accounts |
| Finance | Finance department employees |
| HR | Human Resources employees |
| IT | IT department employees |
| Management | Management employees |
| Sales | Sales department employees |

The built-in Domain Controllers OU remains at the domain root to preserve the standard domain controller management structure.

## 4. Security Group Design

The following Global Security Groups have been created:

- GG-Dept-HR
- GG-Dept-Finance
- GG-Dept-Sales
- GG-Dept-IT
- GG-Dept-Management
- GG-Helpdesk-Admins
- GG-Server-Admins

The following Domain Local Security Groups have also been created:

- DL-FS-HR-RW
- DL-FS-Finance-RW
- DL-FS-Sales-RW
- DL-FS-IT-RW

## 5. AGDLP Group Membership

The departmental Global Security Groups have been nested into their corresponding Domain Local Security Groups.

| Global Security Group | Domain Local Security Group |
|---|---|
| GG-Dept-HR | DL-FS-HR-RW |
| GG-Dept-Finance | DL-FS-Finance-RW |
| GG-Dept-Sales | DL-FS-Sales-RW |
| GG-Dept-IT | DL-FS-IT-RW |

This implements the Global-to-Domain Local portion of the AGDLP model.

The complete access model will be finalized when file-share and NTFS permissions are configured on SYNC01.

## 6. User Account Implementation

The first departmental test account has been created:

| Employee | Username | Department | Status |
|---|---|---|---|
| Olivia Carter | olivia.carter | HR | Created and verified |

Olivia Carter has been added to `GG-Dept-HR`, and group membership has been verified.

Additional departmental test accounts will be added as implementation progresses.

## 7. Administrative and Security Considerations

- Separate standard and privileged accounts.
- Apply least-privilege access.
- Use security groups instead of assigning permissions directly to individual users.
- Keep service accounts separate from normal employee accounts.
- Apply Group Policy according to organizational responsibilities.
- Move disabled accounts into the designated Disabled OU.
- Protect privileged groups and administrative accounts.

## 8. Implementation Status

| Activity | Status |
|---|---|
| Main Northwind OU | Completed |
| Departmental user OUs | Completed |
| Computer OUs | Completed |
| Administrative and service account OUs | Completed |
| Security and distribution group OUs | Completed |
| Global Security Groups | Created |
| Domain Local Security Groups | Created |
| AGDLP departmental nesting | Verified |
| First HR employee account | Created and verified |
| Remaining departmental users | In progress |
| Group Policy implementation | Planned |
| File-share permissions | Planned |

## 9. Next Implementation Activities

1. Create Finance, Sales, IT and Management employee accounts.
2. Assign employees to departmental Global Security Groups.
3. Verify all user and group memberships.
4. Implement departmental Group Policy Objects.
5. Configure file shares and NTFS permissions on SYNC01.

**Project:** Northwind Traders – Hybrid IT Administration & Cybersecurity Lab  
**Documentation:** Active Directory organizational design
