# Test Plan Windows Server 1

- Test plan author(s): Matthias Schoubben

## Test: No Graphical Interface

**Test procedure:**
1. Start server1 machine

**Expected result:**
![](..\img\server-cli.png)

---

## Test: Creation of the server1 virtual machine

**Test procedure:**
1. Run the script `server1-0.ps1`.
2. Enter a valid shared folder path when prompted.
3. Enter a valid Windows Server 2022 ISO path when prompted.
4. Open VirtualBox and verify that the VM "server1" exists.
5. Check VM settings (RAM, CPU, storage, network).
6. Start the VM (if not already running).
7. Verify that the unattended installation starts.

**Expected result:**
- A VM named "server1" is created in VirtualBox.
- The VM has:
  - 2 CPUs
  - 2048 MB RAM
  - 32 GB virtual disk
- The shared folder is attached.
- The OS installation starts automatically
- No manual installation steps are required.

---

## Test: Successful installation of Windows Server 2022

**Test procedure:**
1. Wait for the unattended installation to complete
2. Log in using:
   - Username: Administrator
   - Password: Password@123
3. Verify the hostname of the machine.
4. Check if VirtualBox Additions are installed

**Expected result:**
- Windows Server 2022 is installed succesfully
- The systems logs in with the provided Administrator credentials
- The hostname is set to: `server.g02-syndus.internal`
- Guest Additions are installed and functional

---

## Test: Network Configuration and static IP setup

**Test procedure:**
1. Run the script `server1-1.ps1`
2. Open PowerShell and run: 
    ```ps1
    ipconfig /all
    ```
3. Verify IP address, subnet mask, and gateway
4. Check DNS settings

**Expected result:**
- The server has:
  - IP: 192.168.102.196
  - Subnet mask: /28
  - Default gateway: 192.168.102.193
- DNS server is set to itself (192.168.102.196 / 127.0.0.1)
- No DHCP address is assigned

---

## Test: Installation of Active Directory Domain Services and DNS

**Test procedure:**
1. After running `server1-1.ps1`, run: 
    ```ps1
    Get-WindowFeature AD-Domain-Services, DNS
    ```

**Expected result:**
- Both features show:  
    ```ps1
    Installed State : Installed
    ```
- No errors during installation.

---

## Test: Promotion to Domain Controller

**Test procedure:**
1. Let script `server1-1.ps1` finish and allow automatic reboot
2. Log in again
3. Run: 
    ```ps1
    hostname
    ```
4. Run: 
    ```ps1
    Get-ADDomain
    ```
5. Run: 
    ```ps1
    Get-ADForest
    ```

**Expected result:**
- Server is part of domain `g02-syndus.internal`
- Domain and forest information is returned
- No errors occur when querying AD

---

## Test: DNS zone and record configuration (CLI)

**Test procedure:**
1. Run `server1-2.ps1`
2. Verify forward zone: 
    ```ps1
    Get-DnsServerZone
    ```
3. Verify A records: 
    ```ps1
    Get-DnsServerResourceRecord -ZoneName g02-syndus.internal
    ```
4. Verfiy reverse zone: 
    ```ps1
    Get-DnsServerZone | Where-Object ($_.IsReverseLookupZone -eq $true)
    ```
5. Test name resolution:
    ```bash
    Resolve-DnsName server1.g02-syndus.internal
    Resolve-DnsName www.g02-syndus.internal
    ```

**Expected result:**
- Forward and reverse zones exist
- A records for server1, db, and web exist
- CNAME record `www` resolve to `web`
- DNS resolution works correctly

--- 

## Test: User creation and group assignment 

**Test procedure:**
1. Run: 
    ```ps1
    Get-ADUser -Filter * | Select Name, SamAccountName
    ```
2. Check a specific user: 
    ```ps1
    Get-ADUser <username> -Properties Department
    ```
1. Check group membership: 
    ```ps1
    Get-ADGroupMember "Domain Admins"
    ```

**Expected result:**
- All users from `users.csv` exist
- Users are assigned correct attributes
- Admin users are members of "Domain Admins"

---

## Test: Home directory and shared folder configuration (CLI)

**Test procedure:**
1. Check if base folder exists: 
    ```ps1
    Test-Path C:\ActiveDirectory\shares\users
    ```
2. Check SMB share: 
    ```ps1
    Get-SmbShare
    ```
3. Check permissions: 
    ```ps1
    Get-Acl C:\ActiveDirectory\shares\users\<username>
    ```
4. Check user home directory: 
    ```ps1
    Get-ADUser <username> -Properties HomeDirectory, HomeDrive
    ```

**Expected result:**
- Base directory exists
- Share `users$` exists
- User folders are created
- Correct NTFS permissions are applied:
  - User has Modify rights
  - Domain Admins have Full Control
- Home drive is set to H: