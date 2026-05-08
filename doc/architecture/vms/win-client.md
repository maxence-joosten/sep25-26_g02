# Windows Documentation: Windows Client

## 1. Role & Function

This machine acts as a **domain workstation** for administrators and employees within the organization's network. It operates in **VLAN 22 – Workstation Employees** and serves as the primary management interface for Windows-based infrastructure.

The client machine is in the Active Directory domain `g02-syndus.internal`, allowing domain users to authenticate and access resources.

Key roles of this system include:

- Domain user authentication
- Administrative management using **Remote Server Administration Tools (RSAT)**
- Access to shared resources hosted on domain servers
- Testing domain policies, permissions, and login restrictions

Using RSAT tools installed on this client, administrators can manage:

- Active Directory Users and Computers
- DNS configuration
- Group Policy Objects
- Organizational Units and user accounts
- Shared folders and domain services

The services managed through this client are documented in the **server documentation**.

## 2. Infrastructure Overview

### Network Configuration

| Property        | Value                            | Note                                                                           |
| :-------------- | :------------------------------- | :----------------------------------------------------------------------------- |
| **IP**          | 192.168.102.132                  | Configured via DHCP, but the listed IP is preferred                            |
| **DNS servers** | 192.168.102.196, 192.168.102.197 | server1 is set as DNS server, 8.8.8.8 will later be replaced with server2's IP |
| **Gateway**     | 192.168.102.129                  | Router for VLAN 22                                                             |

The primary DNS server (`192.168.102.196) is the **Domain Controller**, which resolves all internal domain queries.

### User Credentials

The following domain users are configured and can authenticate through Active Directory.

| **Username** | **Password** |
| :----------- | :----------- |
| Matthias     | Pass@123     |
| Mauro        | Pass@123     |
| Maxence      | Pass@123     |
| Kobe         | Pass@123     |
| Tuur         | Pass@123     |
| Messi        | Pass@123     |
| Ronaldo      | Pass@123     |
| Neymar       | Pass@123     |
| Suarez       | Pass@123     |
| Mbappe       | Pass@123     |
| Haaland      | Pass@123     |

## 3. Deployment & Setup

### Requirements

- Clone of the project's Github Repository
- Windows 10 ISO image (available via Academic Software)
- VirtualBox

### Setup Guide

Execute the following steps to deploy and configure the client machine:

- Run src/windows/client/client-0.ps1
  - Before running check that the network settings in VirtualBox are appropriate for use case (Bridged for use on school hardware)
  - Fill in the folder location of the github repo, containing the rest of the required scripts (this will be used as shared folder).
  - Fill in the file location of the Windows 10 .iso file.
- After the VM has been created, restart it
  - This is again to make sure that Guest Additions is functional, in turn, allowing the shared folder to be mounted.
- Run Z:\src\windows\client\client-1.ps1
  - This script configures IP settings and joins server1's domain.
- Run Z:\src\windows\client\client-2.ps1
  - This script installs RSAT tools, which enables us to configure the domain and services with a GUI.
- Once RSAT tools are downloaded, the GPO must be configured
  - Open Server Manager
  - Select Manage -> add servers -> Find now -> double click server1 -> OK
  - Select Tools -> Group Policy Management
  - Right click the domain (g02-syndus.internal) and select 'Create a GPO...'
  - Remove Authenticated Users from Security filtering and Add g02-syndus.internal\client
  - Right click the domain under location and check 'Enforced'
  - Right click the gpo and select 'Edit'
  - Computer configuration -> Policies -> Windows Settings -> Security Settings -> Local Policies -> User Rights Assignment -> Deny log on locally
  - Optionally you can also select the other deny log on options
  - Select the given setting and check 'Define these policy settings' -> Add User or Group -> Browse ... -> search for 'haaland' -> OK -> OK -> OK
  - Once all settings are configured go to terminal / powershell and execute the following: `gpupdate /force`
- client should now be succesfully configured.

## 4. Configuration Details

### Domain Membership

The client is joined to the following Active Directory domain:

`g02-syndus.internal`

Domain membership enables:

- Centralized authentication
- Group policy enforcement
- Acces to shared domain resources

### RSAT Tools

The following adminstrative tools are installed through RSAT:

| Tool                                     | Purpose                                  |
| :--------------------------------------- | :--------------------------------------- |
| **Active Directory Users and Computers** | Manage users, groups, and OUs            |
| **DNS Manager**                          | Manage DNS zones and records             |
| **Group Policy Management**              | Configure domain-wide policies           |
| **Server Manager**                       | Remote administration of Windows servers |

These tools allow administrators to manage the entire Windows infrastructure from this workstation.

### Shared Folders

Users loggin into the workstation automatically receive a personal home directory mapped as drive:

`H:`

This drive maps to:

`\\g02-syndus.internal\users$\username`

Each user has access only to their own folder, ensuring proper data isolation.

Domain adminstrators retain full access for management and backup purposes.

## 5. Maintenance & Troubleshooting

### Common Commands

**Verify Domain Connection**

`whomai`

Displays the currently logged-in user.

Example output:

`g02-syndus\matthias`

---

**Verify DNS Resolution**

`nslookup server1.g02-syndus.internal`

Confirms the client can resolve internal DNS records.

---

**Check Domain Controller Connectivity**

`nltest /dsgetdc:g02-syndus.internal`

Returns the active Domain controller

---

**Check Network Configuration**

`ipconfig /all`

Used to verify:

- DNS server configuration
- IP address assignment
- Domain membership

---

**Verify Home Drive Mapping**

`net use`

This command lists active network dirves and should display the user's **H:drive mapping**.

---

### Common Issues

**Cannot Log Into Domain**

Possible causes:

- DNS misconfiguration
- Domain Controller unavailable
- Network connectivity issues

Check DNS settings using:

`ipconfig /all`

The primary DNS server must be the Domain Controller.

---

**RSAT Tools Missing**

If RSAT tools are unavailable, rerun:

`client-2.ps1`

Alternatively install manually via:

`Add-WindowsCapability -Online -Name Rsat*`

---

**Shared Folder Access Issues**

1. If the home drive is not mapped automatically:
2. Verify the user has a HomeDirectory attribute in Active Directory.
3. Confirm the shared folder users$ exists on the Domain Controller.

Test manual access:

`\\g02-syndus.internal\users$`
