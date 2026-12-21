# 01 – Infrastructure

## Objective

Document the Hyper-V infrastructure supporting the Northwind Traders hybrid IT and cybersecurity home lab.

## Environment

- Virtualization platform: Microsoft Hyper-V
- Host memory: 16 GB RAM
- Network: Lab virtual network (configuration to be documented)
- Operating environment: Windows Server and Windows client VMs

## Virtual Machine Inventory

| VM Name | Purpose | Status |
|---|---|---|
| DC01 | Active Directory Domain Controller | Installed |
| SYNC01 | Hybrid identity server | Installed |
| LT-REMOTE01 | Remote workstation | Installed |
| PC-HR01 | HR workstation | To verify |
| PC-FIN01 | Finance workstation | To verify |

## Infrastructure Tasks

- [ ] Document Hyper-V virtual switches.
- [ ] Document VM hardware and memory allocation.
- [ ] Verify network configuration.
- [ ] Document IP addressing.
- [ ] Capture Hyper-V Manager screenshots.
- [ ] Validate virtual machine connectivity.


## Project Progress

| Phase | Description | Status |
|---|---|---|
| 1 | Hyper-V VM installation | Completed |
| 2 | Core infrastructure: AD DS, DNS and DHCP | Validated |
| 3 | Enterprise Active Directory design | In progress |

### Infrastructure Validation

DC01 successfully passed the reported Active Directory DNS, advertising, connectivity, and services diagnostic tests.

DHCP scope options and DNS forward/reverse resolution were also verified.

See [DC01 Infrastructure Validation](dc01-infrastructure-validation.md) for the validation details.

Infrastructure documentation is in progress. Configuration details will be added as they are verified.
