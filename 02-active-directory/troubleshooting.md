# Case 001: Active Directory DNS and DFSR Troubleshooting

## Environment
- Server: DC01
- Operating System: Windows Server 2022 Standard Evaluation
- Domain: corp.nexatechit.com
- Server IP: 192.168.50.10

## Initial Diagnostic Results

DCDIAG identified successful operation of several core Active Directory components:

- LDAP and Kerberos
- Domain Controller advertising
- SYSVOL and NETLOGON
- RID Manager
- Active Directory object replication

## Issues Identified

1. DNS dynamic registration failures.
2. DNS socket error 10065.
3. DFS Replication WMI provider registration failure.
4. DFSR domain controller communication error 1355.

## Troubleshooting Approach

- Review network adapter configuration.
- Verify DNS client settings.
- Test DNS connectivity on TCP port 53.
- Verify DNS Server service status.
- Investigate DFS Replication event logs.
- Repeat DCDIAG after remediation.

## Status

Investigation ongoing. No configuration changes made during initial diagnosis.
