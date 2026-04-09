# Windows Documentation: Windows Server 1

## 1. Role & Function

Server1 functions as the **Domain Controller (DC)** for the organization's internal Windows infrastructure.

Its primary responsibility is to provide **centralized authentication**, **authorization**, and **directory services** through **Active Directory Domain Services (AD DS)**.

All Windows systems within the environment authenticate against this server to access network resources.

The server provides the following core services:

- **Active Directory Domain Services (AD DS)**:
Centralized identity management for users, groups, and computers.

- **DNS Server**:
Handles internal domain name resolution for all machines within the g02-syndus.internal domain.

- **User Home Directories**:
Provides a centralized storage location for user files through network shares.

- **Group Policy Management**:
Enforces login restrictions and system configuration across domain devices.

This server is deployed using Windows Server 2022 and **does not include a graphical interface**. All configuration and maintenance tasks are performed via PowerShell or remote management tools (RSAT).

---

## 2. Infrastructure Overview

### Network Configuration

| Property     | Value                           |
| :----------- | :------------------------------ |
| **Hostname** | `server1`                       |
| **FQDN**     | `server1.g02-syndus.internal`   |
| **IP**       | `192.168.102.194`               |
| **DNS**      | `127.0.0.1` / `192.168.102.194` |
| **Gateway**  | `192.168.102.129`               |

The Domain controller always maintains a **static IP address**, as other domain machines rely on it for DNS authentication services.

### Active Directory Domain

The Active Directory domain used for this environment is:

`g02-syndus.internal`

The domain structure organizes users into **Organizational Units (OUs)** according to their department.

### AD Structure

```text
g02-syndus.internal
├── Domain Admins
│   ├── Matthias
│   ├── Mauro
│   ├── Maxence
│   ├── Kobe
│   └── Tuur
└── Domain Users
    ├── Management
    │   └── Messi
    ├── Development
    │   └── Ronaldo
    ├── HR
    │   └── Neymar
    ├── Sales
    │   └── Suarez
    ├── PublicRelations
    │   └── Mbappe
    └── Extern
        └── Haaland
```

This structure allows admins to apply Group Policies and permissions at the department level.

### DNS Configuration

The Domain Controller also functions as the internal DNS server.

It manages DNS records required for domain functionality, including:

| Record Type       | Purpose                        |
| :---------------- | :----------------------------- |
| **A Records**     | Maps hostnames to IP addresses |
| **PTR Records**   | Reverse DNS lookup             |
| **CNAME Records** | Hostname aliases               |

### Shared Folder Structure

The server provides **home directories** for domain users.

```text
C:\ActiveDirectory\shares\users
│
├── matthias
├── mauro
├── maxence
├── kobe
├── tuur
├── messi
├── ronaldo
├── neymar
├── suarez
├── mbappe
└── haaland
```

This directory is shared as:

`\\g02-syndus.internal\users$`

Each user automatically receives a mapped drive:

`H: -> \\g02-syndus.internal\users$\username`

Users only have access to their own folder, while Domain Admins retain full access.

---

## 3. Deployment & Setup

### Requirements

- Clone of the project's Github Repository
- Windows Server 2022 ISO image (available via Academic Software)
- VirtualBox

### Setup Guide

- Run src/windows/server1/server1-0.ps1 to create the server1 VM
  - Before running check that the network settings in VirtualBox are appropriate for use case (Bridged for use on school hardware)
  - Fill in the folder location of the github repo, containing the rest of the required scripts (this will be used as shared folder).
  - Fill in the file location of the Windows Server 2022 .iso file.
- After the VM has been created, restart it
  - This is to make sure that Guest Additions is functional, in turn, allowing the shared folder to be mounted.
- Run Z:\src\windows\server1\server1-1.ps1
  - This script sets the static IP of the server, installs the required packages, and promotes the server to Domain Controller.
- Run Z:\src\windows\server1\server1-2.ps1
  - This script configures the various services running on the server, namely: AD users, AD OUs, shares per user, and DNS.
- server1 should now be succesfully configured.

---

## 4. Configuration Details

### Active Directory Services

Active Directory is used to manage:

- Users
- Groups
- Organizational Units
- Computer accounts
- Group policies

All authentication requests from domain devices are processed by this server.

### DNS Server

The DNS service is responsible for resolving all domain names within the internal netework.

Example record lookup:
`nslookup server1.g02-syndus.internal`

DNS records for domain services are automatically generated during Domain Controller promotion.

### Group Policy

Group Policies are used to control access and behavior of domain machines.

Examples include:

- Restricting certain users from logging into specific workstations
- Applying security policies
- Configuring domain-wide settings

Group Policies are managed remotely from the Windows client using RSAT tool.

### File Sharing

User home directories are automatically created and assigned through a PowerShell automation script.

Each user folder has the following permissions:

| User          | Permission   |
| :------------ | :----------- |
| User          | Modify       |
| Domain Admins | Full Control |

This ensures secure file storage and administrative oversight.

## 5. Maintenance & Troubleshooting

### Common Commands

**Check Domain Controller Status**

`dcdiag`

Performs diagnostic checks on the Domain Controller.

---

**Verify DNS Configuration**

`Get-DnsServerZone`

Lists DNS zones configured on the server.

---

**List Active Directory Users**

`Get-ADUser -Filter *`

Displays all domain users.

---

**Verify Shared Folder**

`Get-SmbShare`

Lists all SMB shares on the server.

---

**Check Network Configuration**

`ipconfig /all`

Displays detailed network configuration

### Troubleshooting

Note: These are all also able to be done via RSAT tools on the client

**Domain Login Issues**

If users cannot log in:

1. Verify DNS configuration on the client.
2. Ensure the Domain Controller is reachable.
3. Confirm the user exists in Active Directory.

---

**DNS Resolution Issues**

Test DNS resolution using:

`nslookup g02-syndus.internal`

If resolution fails, verify the DNS service is running.

---

**Home Drive Not Mapping**

Check the user's Active Directory attributes:

`Get-ADUser username -Properties HomeDrive,HomeDirectory`

The output should contain:

```txt
HomeDrive      : H:
HomeDirectory  : \\g02-syndus.internal\users$\username
```
