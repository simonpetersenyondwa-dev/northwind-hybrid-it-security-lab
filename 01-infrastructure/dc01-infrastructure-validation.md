# DC01 Infrastructure Validation

## Project
Northwind Traders – Hybrid IT Administration & Cybersecurity Lab

## Phase
Phase 1 – Virtual Machine Installation: Completed

Phase 2 – Core Infrastructure Configuration and Validation: Completed

## 1. Domain Controller Information

| Property | Configuration |
|---|---|
| Computer Name | DC01 |
| Active Directory Domain | corp.nexatechit.com |
| NetBIOS Name | CORP |
| IPv4 Address | 192.168.50.10 |
| Default Gateway | 192.168.50.1 |
| DNS Server | 192.168.50.10 |
| Network | 192.168.50.0/24 |

## 2. Active Directory Validation

The following diagnostic tests were performed:

- `dcdiag /test:dns` – Passed
- `dcdiag /test:advertising` – Passed
- `dcdiag /test:services` – Passed

DC01 successfully passed the reported connectivity, DNS, advertising and services tests.

## 3. DNS Configuration

The following DNS zones were verified:

- corp.nexatechit.com
- _msdcs.corp.nexatechit.com

Both primary Active Directory DNS zones use secure dynamic updates.

A reverse lookup zone was created for:

`192.168.50.0/24`

Reverse DNS verification:

```powershell
Resolve-DnsName 192.168.50.10
```

Expected and observed hostname:

`DC01.corp.nexatechit.com`

The PTR lookup returned successfully.

## 4. DHCP Configuration

DHCP scope: `LabClients`

| Property | Value |
|---|---|
| Network | 192.168.50.0/24 |
| Subnet Mask | 255.255.255.0 |
| Start Address | 192.168.50.100 |
| End Address | 192.168.50.200 |
| Default Gateway | 192.168.50.1 |
| DNS Server | 192.168.50.10 |
| DNS Domain | corp.nexatechit.com |
| Lease Duration | 8 days |
| Scope Status | Active |

DHCP scope statistics at validation:

- Available addresses: 99
- Addresses in use: 2
- Reserved addresses: 0

## 5. Validation Summary

The following infrastructure components were verified:

- Active Directory domain and forest
- Domain controller connectivity
- DNS forward lookup
- DNS reverse lookup
- DHCP scope and options
- Domain controller advertising
- Essential domain controller services

## 6. Next Phase

Phase 3 – Enterprise Active Directory Design:

- Departmental organizational units
- User accounts and departmental placement
- Security and distribution groups
- Administrative account separation
- Delegated administration
- Group Policy planning

## Lab Notes

This is a controlled Hyper-V lab environment built for systems administration, identity management and cybersecurity practice.

All configurations and results documented here relate to the lab environment.
