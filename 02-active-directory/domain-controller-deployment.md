# Active Directory Domain Controller Deployment

## Project: Northwind Traders Hybrid IT Administration & Cybersecurity Lab

### Implementation Status

**Completed:**
- Installed Windows Server on DC01.
- Promoted DC01 to an Active Directory Domain Controller.
- Created the forest and domain: `corp.nexatechit.com`.
- Configured Active Directory Domain Services.
- Configured DNS services.
- Configured DHCP services.
- Created Organizational Units, users and security groups.
- Configured SYSVOL and NETLOGON shares.
- Verified domain and forest configuration using PowerShell.

### Infrastructure Validation

Tools and commands used:
- `Get-ADDomain`
- `Get-ADForest`
- `dcdiag /q`
- `Get-Service DFSR`
- `Get-SmbShare`
- `Get-DhcpServerInDC`
- `Test-NetConnection`

### Issues Identified

Initial DCDIAG testing identified:
- DFS Replication event warnings.
- DHCP authorization warning.
- DFSR configuration and WMI provider errors requiring investigation.

### Next Steps
1. Complete DFSR and SYSVOL health validation.
2. Resolve outstanding DCDIAG warnings.
3. Verify DNS and DHCP functionality.
4. Implement Group Policy security configurations.
5. Integrate cybersecurity monitoring and auditing.

**Status:** Domain controller promotion completed; infrastructure validation and troubleshooting ongoing.
