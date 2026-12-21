# Northwind Traders – Hybrid IT & Cybersecurity Home Lab

## Project Overview

This project documents the design, deployment, configuration, administration, and security of a simulated business IT environment using Microsoft Windows Server, Hyper-V, Active Directory, PowerShell, and Microsoft hybrid identity technologies.

The lab represents a fictional company, Northwind Traders, with approximately 60 employees across multiple departments and a hybrid IT infrastructure.

This project demonstrates practical skills in:

- Windows Server administration
- Active Directory and Group Policy
- DNS and DHCP administration
- Microsoft Entra ID and hybrid identity
- PowerShell automation
- IT infrastructure security
- Endpoint administration
- Security monitoring and incident response
- IT support and troubleshooting

## Lab Environment

**Virtualization:** Microsoft Hyper-V  
**Host Memory:** 16 GB RAM  
**Domain:** corp.nexatechit.com  
**Network:** 192.168.50.0/24  
**Environment:** Windows Server 2022 and Windows client virtual machines

### Current Virtual Machines

| Virtual Machine | Purpose | Status |
|---|---|---|
| DC01 | Active Directory Domain Controller, DNS and DHCP | Installed and configured |
| SYNC01 | Hybrid identity and member server | Installed and domain joined |
| LT-REMOTE01 | Remote workstation | Installed |
| PC-HR01 | HR workstation | Installed |
| PC-FIN01 | Finance workstation | Installed |

### Network Configuration

| Component | Configuration |
|---|---|
| Domain Controller | DC01 |
| DC01 IPv4 Address | 192.168.50.10 |
| Default Gateway | 192.168.50.1 |
| DNS Server | 192.168.50.10 |
| DHCP Scope | 192.168.50.100–192.168.50.200 |
| Subnet Mask | 255.255.255.0 |
| DNS Domain | corp.nexatechit.com |

## Current Infrastructure Configuration

- Hyper-V virtual machines deployed.
- Active Directory Domain Services configured on DC01.
- Forest and domain established.
- SYNC01 joined to the Active Directory domain.
- DNS forward lookup zones configured.
- DNS reverse lookup zone configured and tested.
- DHCP scope configured and activated.
- DHCP gateway, DNS and domain suffix options verified.
- Active Directory DNS diagnostics passed.
- Domain controller advertising and services diagnostics passed.
- SYNC01 computer account moved into the Northwind Servers OU.

## Active Directory Organizational Structure

The Northwind Traders OU structure currently includes:

```text
corp.nexatechit.com
│
├── Northwind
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

The Management and AdminAccounts OUs have been created and verified.

The built-in Domain Controllers OU remains at the domain root.

## Project Workstreams

1. Hyper-V infrastructure and network configuration.
2. Active Directory administration.
3. Organizational Units, users and security groups.
4. DNS and DHCP administration.
5. Group Policy management.
6. PowerShell administration and automation.
7. Hybrid identity and Microsoft Entra ID.
8. Windows security and endpoint protection.
9. Security monitoring and incident response.
10. IT support and troubleshooting scenarios.

## Documentation and Evidence

Each stage includes relevant configuration documentation, PowerShell scripts, screenshots, validation results and troubleshooting notes.

## Project Progress

| Phase | Description | Status |
|---|---|---|
| 1 | Hyper-V VM installation | Completed |
| 2 | Core infrastructure: AD DS, DNS and DHCP | Validated |
| 3 | Enterprise Active Directory design | In progress |
| 4 | Group Policy and file services | Planned |
| 5 | Microsoft Entra ID integration | Planned |
| 6 | Hybrid identity and Intune | Planned |
| 7 | Security hardening and monitoring | Planned |
| 8 | Incident response and helpdesk scenarios | Planned |
| 9 | Final documentation and portfolio publication | Planned |

### Milestone 1: Virtual Infrastructure Deployment

- [x] Hyper-V environment prepared
- [x] Virtual machines created
- [x] Windows operating systems installed

### Milestone 2: Active Directory Deployment

- [x] Windows Server installation
- [x] Active Directory Domain Services installation
- [x] Domain controller promotion (DC01)
- [x] Forest and domain creation
- [x] DNS configuration
- [x] DHCP installation and configuration
- [x] Reverse DNS configuration and verification
- [x] SYSVOL and NETLOGON verification
- [x] DFSR service startup verified
- [x] DFSR error and warning investigation
- [x] DCDIAG validation
- [x] Domain controller health validation

### Milestone 3: Enterprise Active Directory Design

- [x] Departmental OUs created
- [x] Management OU created
- [x] Computers OU structure created
- [x] Servers OU created
- [x] AdminAccounts OU created
- [x] SYNC01 moved into the Servers OU
- [x] Existing AD users, groups and computers audited
- [ ] Departmental employee accounts created
- [ ] Security groups created
- [ ] Distribution groups created
- [ ] AGDLP access model implemented
- [ ] Delegated administration configured

## Project Documentation

This repository is updated incrementally as each lab activity is completed. Configuration changes are validated and documented with supporting evidence.

**Environment note:** This is a controlled, fictional business environment built for hands-on IT systems administration and cybersecurity training.
