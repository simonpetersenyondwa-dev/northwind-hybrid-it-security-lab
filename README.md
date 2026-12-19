# Northwind Traders – Hybrid IT & Cybersecurity Home Lab

## Project Overview

This project documents the design, configuration, administration, and security of a simulated business IT environment using Microsoft Windows Server, Hyper-V, Active Directory, and Microsoft hybrid identity technologies.

The lab represents a fictional company, Northwind Traders, with multiple departments and a hybrid IT infrastructure.

The objective is to demonstrate practical skills in IT systems administration, technical support, identity management, cybersecurity, and PowerShell automation.

## Lab Environment

**Virtualization:** Microsoft Hyper-V  
**Host Memory:** 16 GB RAM  
**Environment:** Windows Server and Windows client virtual machines

### Current Virtual Machines

| Virtual Machine | Purpose | Status |
|---|---|---|
| DC01 | Domain Controller | Installed |
| SYNC01 | Hybrid identity server | Installed |
| LT-REMOTE01 | Remote workstation | Installed |
| PC-HR01 | HR workstation | Planned / to verify |
| PC-FIN01 | Finance workstation | Planned / to verify |

### Current Configuration

- Active Directory configured on DC01.
- SYNC01 joined to the domain.
- DNS configured.
- DHCP configured.
- Organizational Units created.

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

Each stage will include relevant configuration documentation, PowerShell scripts, screenshots, validation results and troubleshooting notes.

## Project Status
### Milestone 2: Active Directory Deployment

- [x] Windows Server installation
- [x] Active Directory Domain Services installation
- [x] Domain controller promotion (DC01)
- [x] Forest and domain creation
- [x] DNS configuration
- [x] DHCP installation and configuration
- [x] Organizational Units, users and groups
- [x] SYSVOL and NETLOGON verification
- [x] DFSR Service Startup verified
- [x] SYSVOL share previously confirmed
- [x] NETLOGON share previously confirmed
- [ ] DFSR error and warning investigation
- [ ] Complete DCDIAG validation
- [ ] Final domain controller health validation

**In progress.** This repository is updated as new lab activities are completed.


