# Northwind Traders – Network Design

## 1. Network Overview

The Northwind Traders lab uses an isolated Hyper-V virtual network to simulate an enterprise environment.

| Component | Configuration |
|---|---|
| Network | 192.168.50.0/24 |
| Subnet Mask | 255.255.255.0 |
| Default Gateway | 192.168.50.1 |
| Hyper-V Switch | LabNAT |
| Domain | corp.nexatechit.com |
| DNS Server | 192.168.50.10 |
| DHCP Server | DC01 |

## 2. IP Address Allocation

| Device | IP Address | Assignment |
|---|---|---|
| Hyper-V virtual gateway | 192.168.50.1 | Static |
| DC01 | 192.168.50.10 | Static |
| SYNC01 | 192.168.50.11 | Static |
| Client workstations | 192.168.50.100–200 | DHCP |

## 3. DHCP Configuration

DHCP is configured on DC01.

| Setting | Value |
|---|---|
| Scope Name | LabClients |
| Network | 192.168.50.0/24 |
| Start Address | 192.168.50.100 |
| End Address | 192.168.50.200 |
| Subnet Mask | 255.255.255.0 |
| Router Option | 192.168.50.1 |
| DNS Option | 192.168.50.10 |
| DNS Domain | corp.nexatechit.com |
| Lease Duration | 8 days |

## 4. DNS Configuration

DC01 provides internal DNS services for the Active Directory domain.

Configured DNS zones include:

- corp.nexatechit.com
- _msdcs.corp.nexatechit.com
- Reverse lookup zone for 192.168.50.0/24

DNS uses Active Directory-integrated zones with secure dynamic updates for the domain zones.

## 5. Network Connectivity

The Hyper-V virtual network connects the lab virtual machines.

DC01 provides DNS and DHCP services. Domain-joined systems use DC01 for internal name resolution and receive network configuration from the DHCP scope where applicable.

## 6. Validation and Testing

The following tests are used to validate the network:

- IP address configuration using Get-NetIPConfiguration.
- DNS resolution using Resolve-DnsName.
- DHCP scope status using Get-DhcpServerv4Scope.
- DHCP option verification using Get-DhcpServerv4OptionValue.
- Domain controller DNS health using dcdiag /test:dns.
- Reverse DNS resolution.

## 7. Implementation Status

| Component | Status |
|---|---|
| Hyper-V virtual network | Configured |
| DC01 static addressing | Configured |
| DNS | Configured and validated |
| DHCP | Configured and validated |
| Reverse DNS | Configured and tested |
| Client connectivity | To be documented with endpoint testing |

**Documentation status:** Updated as network services and testing progress.
