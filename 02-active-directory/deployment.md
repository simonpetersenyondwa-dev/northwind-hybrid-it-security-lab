# Active Directory Domain Controller Deployment

## Environment

- Server: DC01
- Domain: corp.nexatechit.com
- NetBIOS name: CORP
- Platform: Windows Server
- Directory service: Active Directory Domain Services

## Implementation

Active Directory Domain Services was installed and configured using Windows PowerShell.

The deployment included:

- Installation of AD DS management tools.
- Installation of DNS and DHCP server roles.
- Creation of a new Active Directory forest.
- Configuration of the domain namespace.
- Promotion of DC01 to Domain Controller.

## PowerShell Technologies

- Install-WindowsFeature
- Install-ADDSForest
- ADDSDeployment module
- ActiveDirectory module

## Troubleshooting Experience

During initial deployment scripting, PowerShell returned a parameter recognition error involving SafeModeAdministratorPassword.

Troubleshooting included:

- Inspecting the ADDSDeployment module.
- Importing the module.
- Reviewing Install-ADDSForest command syntax.
- Confirming that the parameter was supported.

## Current Status

DC01 has been promoted to Domain Controller. Further domain health, DNS, DHCP and Active Directory security validation is ongoing.
