# Hyper-V Virtual Machine Inventory

## Project: Northwind Traders – Hybrid IT Administration & Cybersecurity Lab

## 1. Environment Overview

| Item | Configuration |
|---|---|
| Hypervisor | Microsoft Hyper-V |
| Host RAM | 16 GB |
| Domain | corp.nexatechit.com |
| NetBIOS | CORP |
| Network | 192.168.50.0/24 |
| Virtual Switch | LabNAT |

## 2. Virtual Machine Inventory

| VM Name | Operating System | Role | IP Address | Status |
|---|---|---|---|---|
| DC01 | Windows Server 2022 Standard Evaluation | AD DS, DNS, DHCP | 192.168.50.10 | Installed and configured |
| SYNC01 | Windows Server 2022 Standard Evaluation | Member server, planned Entra synchronization | 192.168.50.11 | Installed and domain joined |
| PC-HR01 | Windows 11 | HR workstation | DHCP | Installed |
| PC-FIN01 | Windows 11 | Finance workstation | DHCP | Installed |
| LT-REMOTE01 | Windows 11 | Remote workstation | DHCP | Installed |

## 3. Server Responsibilities

### DC01 – Domain Controller
- Active Directory Domain Services
- DNS Server
- DHCP Server
- Centralized identity management
- Group Policy administration

### SYNC01 – Member Server
- Planned Microsoft Entra Connect Sync
- Planned departmental file services
- Hybrid identity infrastructure

### PC-HR01 – HR Workstation
- HR department user testing
- Domain authentication
- Group Policy testing
- Departmental resource access

### PC-FIN01 – Finance Workstation
- Finance department user testing
- Domain authentication
- Group Policy testing
- Departmental resource access

### LT-REMOTE01 – Remote Workstation
- Remote user testing
- Microsoft Entra ID integration
- Endpoint security and management testing

## 4. Resource Management

The Hyper-V host has 16 GB of RAM. Virtual machines are started selectively to maintain sufficient memory for the host operating system.

## 5. Implementation Notes

VM installation and initial infrastructure configuration have been completed. Additional services and endpoint configurations will be documented as implementation progresses.

**Documentation status:** Updated incrementally.
