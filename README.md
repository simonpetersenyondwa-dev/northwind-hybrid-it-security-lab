# Northwind Traders – Hybrid IT Administration & Cybersecurity Lab

## Project Overview

The Northwind Traders Hybrid IT Administration & Cybersecurity Lab is a hands-on infrastructure project designed to simulate the IT environment of a fictional 60-user organization.

The project documents the design, deployment, configuration, administration, troubleshooting and security assessment of an enterprise-style Windows infrastructure using Microsoft Windows Server, Hyper-V, Active Directory, PowerShell and Microsoft hybrid identity technologies.

The environment is hosted on Microsoft Hyper-V and is being developed incrementally. Each implementation stage includes relevant technical documentation, PowerShell scripts, screenshots, diagnostic reports, validation results and security assessments.

This project demonstrates practical skills in:

- Windows Server administration
- Active Directory and identity management
- DNS and DHCP administration
- PowerShell automation
- Group Policy management
- Windows security and endpoint protection
- Network and infrastructure troubleshooting
- Microsoft Entra ID and hybrid identity
- Security monitoring and incident response
- IT support and technical documentation

## Project Objectives

- Build and administer a simulated enterprise Windows infrastructure.
- Implement centralized identity and access management.
- Design an enterprise Active Directory organizational structure.
- Configure and troubleshoot Active Directory, DNS and DHCP.
- Implement security groups and role-based access control.
- Develop PowerShell administration and diagnostic automation.
- Assess and improve Windows Server security configurations.
- Explore Microsoft Entra ID and hybrid identity integration.
- Implement endpoint security and management practices.
- Document practical troubleshooting, investigation and remediation scenarios.

## Lab Architecture

The lab represents a fictional company with approximately 60 employees distributed across HR, Finance, Sales, IT and Management.

### Virtual Machine Inventory

| Virtual Machine | Role | Operating System | Status |
|---|---|---|---|
| DC01 | Domain Controller, AD DS, DNS and DHCP | Windows Server 2022 | Installed and configured |
| SYNC01 | Member Server and planned identity synchronization | Windows Server 2022 | Installed and domain joined |
| PC-HR01 | HR Department Workstation | Windows 11 | Installed |
| PC-FIN01 | Finance Department Workstation | Windows 11 | Installed |
| LT-REMOTE01 | Remote Workstation | Windows 11 | Installed |

### Network Configuration

| Component | Configuration |
|---|---|
| Domain | corp.nexatechit.com |
| NetBIOS | CORP |
| Domain Controller | DC01 |
| DC01 IPv4 Address | 192.168.50.10 |
| Default Gateway | 192.168.50.1 |
| DNS Server | 192.168.50.10 |
| Network | 192.168.50.0/24 |
| DHCP Scope | 192.168.50.100–192.168.50.200 |
| Virtualization | Microsoft Hyper-V |
| Host Memory | 16 GB RAM |

### Active Directory Organizational Structure

The Northwind Traders domain uses a departmental and administrative OU structure.

```text
corp.nexatechit.com
│
├── Northwind
│   │
│   ├── Users
│   │   ├── HR
│   │   ├── Finance
│   │   ├── Sales
│   │   ├── IT
│   │   └── Management
│   │
│   ├── Computers
│   │   ├── Workstations
│   │   └── Servers
│   │       └── SYNC01
│   │
│   ├── Groups
│   │   ├── Security
│   │   └── Distribution
│   │
│   ├── ServiceAccounts
│   ├── AdminAccounts
│   └── Disabled
│
└── Domain Controllers
    └── DC01
```

The Management and AdminAccounts OUs have been created and verified. SYNC01 has been moved from the default Computers container into the Northwind Servers OU.

The built-in Domain Controllers OU remains at the domain root.

## Technologies and Tools

### Infrastructure and Virtualization
- Microsoft Hyper-V
- Microsoft Windows Server 2022
- Windows 11
- Hyper-V virtual networking

### Identity and Network Services
- Active Directory Domain Services
- Active Directory Users and Computers
- DNS
- DHCP
- Group Policy
- Microsoft Entra ID (planned)
- Hybrid identity synchronization (planned)

### Administration and Automation
- Windows PowerShell
- Active Directory PowerShell module
- DNS Server PowerShell module
- DHCP Server PowerShell module
- Git
- GitHub

### Cybersecurity and Endpoint Protection
- Microsoft Defender
- Windows Defender Firewall
- Windows Security Auditing
- Windows security policies
- Endpoint security
- Microsoft Intune (planned)
- Windows LAPS (planned)

## Implementation Progress

### Phase 1 – Infrastructure and Virtual Machine Deployment

- [x] Hyper-V environment prepared
- [x] Virtual machine deployment
- [x] Windows Server installation
- [x] Windows client installation
- [x] Initial virtual machine configuration
- [x] Lab network preparation

**Status: Completed**

### Phase 2 – Core Infrastructure and Active Directory Deployment

- [x] Active Directory Domain Services installation
- [x] Domain controller promotion (DC01)
- [x] Forest and domain creation
- [x] DNS configuration
- [x] DHCP installation and configuration
- [x] DHCP scope creation and activation
- [x] DHCP gateway, DNS and domain suffix options verified
- [x] Member server domain joining
- [x] Initial organizational unit creation
- [x] DNS forward lookup validation
- [x] DNS reverse lookup zone creation and validation
- [x] SYSVOL and NETLOGON verification
- [x] DFSR service startup verified
- [x] DFSR error and warning investigation
- [x] DCDIAG validation
- [x] Domain controller health validation
- [x] AD DS connectivity, advertising and services tests passed

**Status: Validated**

### Phase 3 – Security Baseline Assessment

- [x] Microsoft Defender baseline assessment
- [x] Defender security intelligence update
- [x] Before-and-after remediation evidence
- [x] Windows Firewall profile assessment
- [x] Active firewall rule inventory
- [x] Inbound firewall rule review
- [x] WinRM firewall rule investigation
- [ ] Complete firewall hardening assessment
- [ ] Advanced audit policy improvements
- [ ] Windows Server patch assessment

**Status: In progress**

### Phase 4 – Enterprise Active Directory Administration
- [x] Enterprise organizational unit hierarchy established
- [x] HR, Finance, Sales, IT and Management OUs created
- [x] Computers, Workstations and Servers OUs established
- [x] AdminAccounts and ServiceAccounts OUs created
- [x] Security and Distribution group OUs created
- [x] SYNC01 moved into the Northwind Servers OU
- [x] Existing AD users, groups and computers audited
- [x] Seven Global Security Groups created
- [x] Four Domain Local resource groups created
- [x] AGDLP group nesting configured and validated
- [x] CSV-based PowerShell user provisioning implemented
- [x] Ten employee accounts created across five departments
- [x] Employee account status verified
- [x] Departmental OU placement validated
- [x] Departmental security group memberships validated
- [x] User and security group implementation documented
- [x] Separate privileged administrative accounts created
- [x] Administrative security group memberships validated
- [x] Helpdesk password reset permissions delegated
- [x] Helpdesk account unlocking permissions delegated
- [x] Active Directory ACL configuration validated
- [x] RSAT installed and validated on SYNC01
- [x] Delegated administrator authentication verified
- [x] Delegated employee password reset successfully tested
- [x] Forced password change at next logon validated
- [x] Default domain password policy assessed
- [x] Account lockout configuration gap identified
- [x] Effective password policy verified for test account
- [ ] Default Domain Policy backup
- [ ] Account lockout policy remediation
- [ ] Delegated account unlocking functional test
- [ ] Unauthorized administrative access testing
- [ ] Member server administration delegation
- [ ] Distribution groups created
- [ ] Account and password policy hardening
- [ ] Baseline Group Policy implementation
- [ ] Workstation domain joining and validation
- [ ] File shares and NTFS permissions
- [ ] AGDLP resource access testing
- [ ] CSV duplicate handling and provisioning report validation
- [ ] Week 2 completion report

**Status: In progress**

**Current implementation week:** Week 2

**Current milestone:** Account lockout policy hardening and
functional validation of delegated administrative permissions.

**Next action:** Back up the Default Domain Policy before
implementing account lockout settings.

**Next milestone:** Complete least-privilege testing, Group Policy
implementation and departmental resource access management.

**Status: In progress**

**Current milestone:** Departmental identity and security group configuration validated.

**Next milestone:** Delegated administration and least-privilege access.

### Phase 5 – Hybrid Identity

- [ ] Microsoft Entra ID tenant configuration
- [ ] Identity synchronization
- [ ] Hybrid identity validation
- [ ] Endpoint identity integration

**Status: Planned**

### Phase 6 – Endpoint Security and Management

- [ ] Microsoft Intune exploration
- [ ] Endpoint security policies
- [ ] MFA and Conditional Access
- [ ] Windows LAPS
- [ ] Device compliance assessment

**Status: Planned**

### Phase 7 – Troubleshooting and Security Scenarios

- [ ] Active Directory troubleshooting
- [ ] DNS and DHCP troubleshooting
- [ ] Account lockout investigation
- [ ] Access permission troubleshooting
- [ ] Security event investigation
- [ ] Incident documentation and remediation
- [ ] Helpdesk and technical support scenarios

**Status: Planned**

### Phase 8 – Final Documentation and Portfolio Publication

- [ ] Consolidate implementation documentation
- [ ] Publish PowerShell automation scripts
- [ ] Organize diagnostic reports and screenshots
- [ ] Document troubleshooting and remediation
- [ ] Complete final infrastructure assessment
- [ ] Update project README and portfolio evidence

**Status: Planned**

## Repository Structure

```text
northwind-hybrid-it-security-lab/
│
├── 01-infrastructure/
│   ├── README.md
│   ├── vm-inventory.md
│   ├── network-design.md
│   ├── dc01-infrastructure-validation.md
│   └── screenshots/
│
├── 02-active-directory/
│   ├── deployment.md
│   ├── domain-controller-deployment.md
│   ├── organizational-unit-design.md
│   ├── users-and-groups.md
│   ├── group-membership-validation.md
│   ├── troubleshooting.md
│   ├── reports/
│   │   ├── AD-User-Inventory.csv
│   │   ├── AD-Security-Group-Inventory.csv
│   │   └── AD-Group-Membership.csv
│   └── screenshots/
│       ├── AD-Bulk-User-Creation.png
│       ├── AD-User-OU-Validation.png
│       └── AD-Group-Membership-Validation.png
│
├── 03-powershell/
│   ├── README.md
│   └── scripts/
│
├── 06-cybersecurity/
│   └── baseline-assessment/
│       ├── defender/
│       └── firewall/
│
└── documentation/
    └── week-1-completion-report.md
    ```

The repository structure will evolve as additional lab stages and technical workstreams are completed.

## Security and Documentation Approach

Security is incorporated throughout the project rather than treated as a separate final activity.

Activities include:

- Reviewing security configurations before remediation.
- Collecting diagnostic and audit evidence.
- Applying controlled security improvements.
- Implementing least-privilege access principles.
- Separating standard and privileged administrative identities.
- Validating services after configuration changes.
- Documenting findings, risks and remediation results.
- Protecting credentials, secrets and sensitive configuration information.

All activities are conducted within a controlled educational lab environment.

## Learning Outcomes

This project provides practical exposure to:

- Windows Server and enterprise infrastructure administration.
- Active Directory deployment and administration.
- Enterprise organizational unit design.
- Identity and access management.
- Network services and troubleshooting.
- PowerShell administration and reporting.
- Endpoint security and firewall configuration.
- Security baseline assessment and remediation.
- Hybrid identity and cloud integration.
- Technical documentation and change validation.

## Project Status

**Currently in development — Week 2 of the six-week implementation roadmap.**

Last updated: December 30, 2026.

| Week | Implementation milestone | Status |
|---|---|---|
| 1 | Infrastructure, networking and Windows Server security | Nearly complete |
| 2 | Active Directory user, group and resource administration | In progress |
| 3 | Microsoft Entra ID and hybrid identity | Planned |
| 4 | Hybrid device identity and endpoint management | Planned |
| 5 | Identity security and endpoint protection | Planned |
| 6 | Monitoring, vulnerability management and incident response | Planned |

### Latest Implementation Achievements

- Operational Hyper-V and Windows Server infrastructure.
- Validated Active Directory, DNS and DHCP services.
- Enterprise organizational unit hierarchy.
- Ten fictional employee accounts across five departments.
- Seven Global Security Groups.
- Four Domain Local Security Groups.
- Validated AGDLP security group nesting.
- CSV-based PowerShell user provisioning.
- Separate standard and privileged administrative identities.
- Scoped Helpdesk administrative delegation.
- Active Directory ACL validation.
- Remote Active Directory administration using RSAT.
- Successful delegated employee password reset.
- Successful forced password change validation.
- Domain password and account lockout policy assessment.

### Current Security Finding

The default domain account lockout threshold is configured as zero, meaning automatic account lockout is disabled for
accounts governed by this policy.

Controlled remediation is in progress.

### Outstanding Implementation Activities

- Windows Server patch assessment and audit policy review.
- Final reconciliation of WinRM firewall evidence.
- Account lockout policy hardening.
- Delegated account unlocking and least-privilege testing.
- Group Policy implementation.
- Departmental file shares and NTFS permissions.
- Permitted and denied resource access validation.
- Week 2 implementation completion report.

Implementation evidence, PowerShell scripts, screenshots, diagnostic reports and technical findings are added incrementally
as each milestone is validated.

This repository serves as a practical technical portfolio demonstrating enterprise IT systems administration, identity
and access management, infrastructure security, automation and cybersecurity.

---

**Author:** Personal IT Administration & Cybersecurity Portfolio

**Repository:** Northwind Traders – Hybrid IT Administration & Cybersecurity Lab
