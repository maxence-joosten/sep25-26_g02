# Test Plan Windows Client

- Test plan author(s): Matthias Schoubben

## Test: Creation and Installation of the Windows client VM

**Test procedure:**
1. Run the script `client-0.ps1`
2. Enter a valid shared folder path
3. Enter a valid Windows 10 ISO path
4. Wait for the installation to complete
5. Log in using:
   - Username: Administrator
   - Password: Password@123
6. Verify the system opens a graphical desktop environment

**Expected result:**

- A VM named “client” is created
- Windows 10 is installed successfully
- The system boots into a GUI (desktop environment)
- Login with Administrator works

---

## Test: DHCP configuration and network connectivity

**Test procedure:**
1. Run the script `client-1.ps1`
2. After reboot, log in
3. Open Command Prompt and run:
```ps1
ipconfig /all
```
4. Verify DHCP lease information
5. Test connectivity:
```ps1
ping 8.8.8.8
ping www.belnet.be
```

**Expected result:**
- The client receives a valid IP address via DHCP
- A DHCP server is listed
- Ping to 8.8.8.8 is successful
- Ping to www.belnet.be is successful (DNS resolution works)

---

## Test: Domain join verification

**Test procedure:**
1. After reboot, log in as local Administrator
2. Open System Properties: `Win + R → sysdm.cpl`
3. Check domain membership
4. Alternatively run:
```ps1
whoami
```

**Expected result:**
- The client is joined to the domain `g02-syndus.internal`
- Domain login format is available (e.g., `user@g02-syndus.internal`)

---

## Test: Login with domain user and domain administrator

**Test procedure:**
1. Log out of the client
2. Log in with a normal domain user: `g02-syndus\username`
3. Log out again
4. Log in with a domain administrator account

**Expected result:**
- Login as a normal domain user is successful
- Login as a domain administrator is successful
- User profiles are created on first login

---

## Test: Network share access and permissions

**Test procedure:**
1. Log in as a domain user
2. Open File Explorer
3. Navigate to: `\\g02-syndus.internal\users$`
4. Open the user’s personal folder
5. Attempt:
   - Create a file in own folder
   - Access another user’s folder

**Expected result:**
- User can access their own folder
- User can create/edit files in their folder
- User cannot access other users’ folders
- Permissions are correctly enforced

---

## Test: Group Policy restriction (deny logon)

**Test procedure:** 
1. Identify the user that should be denied logon
2. Log out of the client
3. Attempt to log in with that user account

**Expected result:**
- Login is denied
- An error message appears indicating logon is not allowed
- Other users can still log in normally

---

## Test: Connectivity to internal servers and DNS resolution

**Test procedure:**
1. Open Command Prompt
2. Ping internal systems:
```ps1
ping reverse-proxy
ping web
```
(or their IPs if required)

3. Run:
```ps1
nslookup g02-syndus.internal
```

**Expected result:**
- The client can reach:
  - Reverse proxy
  - Web server
- nslookup returns the correct IP address for the domain
- Internal DNS resolution works

---

## Test: HTTPS access to internal website

**Test procedure:**
1. Open a web browser (Edge/Chrome)
2. Navigate to: `https://g02-syndus.internal`
3. Observe the page loading behavior

**Expected result:**
- The website loads successfully over HTTPS
- No blocking errors occur (except certificate warning)
- The correct website (via reverse proxy) is displayed

---

## Test: CMS login and content creation

**Test procedure:**
1. Open the browser
2. Navigate to the CMS website: `https://g02-syndus.internal`
3. Log in with a valid CMS user account
4. Create a new post or page
5. Publish the content

**Expected result:**
- Login to the CMS is successful
- A new post/page can be created
- The content is saved and visible on the website

---

## Test: RSAT tools installation

**Test procedure:**
1. Run the script `client-2.ps1`
2. Open:
   - Active Directory Users and Computers
   - DNS Manager
   - Group Policy Management
3. Alternatively, run:
```ps1
Get-WindowsCapability -Online | Where-Object Name -like "RSAT*"
```

**Expected result:**
- RSAT tools are installed successfully
- Administrative tools open without errors
- RSAT features show as “Installed”

---

## Test: Basic AD management via RSAT

**Test procedure:**
1. Open Active Directory Users and Computers
2. Create a test user
3. Modify user properties
4. Delete the test user

**Expected result:**

- AD objects can be created, modified, and deleted
- Changes are applied immediately
- No permission issues occur (when using admin account)