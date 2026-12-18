# PowerShell Automation

## Project Overview

This section documents PowerShell automation developed for the Northwind Traders hybrid IT and Cybersecurity home lab.

The objective is to automate infrastructure deployment and demonstrate practical Windows systems administration skills.

## Script 1: New-LabVM.ps1

### Purpose

Automates the creation and initial configuration of the Hyper-V virtual machines.

### Key Functions

- Creates an internal Hyper-V virtual switch.
- Configures host virtual network addressing.
- Configures NAT for the lab network.
- Creates Generation 2 virtual machines.
- Creates 60 GB virtual hard disks.
- Configures virtual processors and dynamic memory.
- Attaches Windows Server and Windows 11 ISO files.
- Configures VM boot devices.
- Enables virtual TPM where required.
- Enables Hyper-V Guest Service Interface.

### Technologies

- Windows PowerShell
- Hyper-V
- Windows Server
- Windows 11
- Hyper-V NAT networking

### Skills Demonstrated

- PowerShell functions and parameters.
- Hyper-V infrastructure provisioning.
- Virtual networking.
- Dynamic memory configuration.
- Conditional configuration.
- Infrastructure automation.

## Project Status

The initial VM provisioning script has been uploaded to GitHub. The virtual machines were subsequently installed and configured as part of the Northwind Traders lab.

Further scripts will be added as the project progresses.

## Future Improvements

- Add error handling and deployment logging.
- Validate VM configurations.
- Automate infrastructure health checks.
- Develop Active Directory administration scripts.
- Develop security monitoring and reporting scripts.
