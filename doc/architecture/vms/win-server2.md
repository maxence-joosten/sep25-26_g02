# Windows Documentation: Windows Server 2

## 1. Role & Function

Server2 functions as a **redundant Domain Controller** for the primary domain:

```ps1
g02-syndus.internal
```

Its purpose is to maintain service availability if **Server1 becomes unavailable**.

Server2 replicates the following services from Server1:

- Active Directory Domain Services
- DNS zone data
- User authentication
- Group Policy objects
- Domain replication data

By introducing a second Domain Controller, the environment avoids a single point of failure.

If Server1 is offline:

- Users can still authenticate
- DNS queries continue to resolve
- Group Policies remain available
- Domain resources remain accessible

Server2 is deployed as a **replica Domain Controller**, not as a separate independent server.

## 2. Infrastructure Overview
### Network Configuration
| Property   | Value                         | Note                        |
| ---------- | :---------------------------- | :-------------------------- |
| Hostname   | `server2`                     | Secondary Domain Controller |
| FQDN       | `server2.g02-syndus.internal` | Internal DNS                |
| IP Address | 192.168.102.197               | Static                      |
| Primary DC | 192.168.102.196               | Server1                     |
| Gateway    | 192.168.102.193               | VLAN router                 |

Server2 uses both Domain Controllers as DNS servers to ensure continuous name resolution.

---

### Redundancy Design

The server is configured to replicate from:

```ps1
server1.g02-syndus.internal
```

Replication includes:

- User accounts
- OUs
- Group membership
- DNS zones
- SYSVOL
- Group Policies

This ensures both Domain Controllers remain synchronized.

## 3. Deployment & Setup
### Requirements
- Windows Server 2022 ISO
- VirtualBox VM
- Existing primary Domain Controller
- Network connectivity to Server1

---

### Setup Guide
**Step 1 — Create the VM**

Run:

```ps1
src/windows/server2/server2-0.ps1
```

This creates the virtual machine and installs Windows Server.

**Step 2 — Configure Server2**

Run:
```ps1
Z:\src\windows\server2\server2-1.ps1
```
This script performs:
- Static IP configuration
- DNS configuration
- AD DS installation
- DNS role installation
- Firewall disablement
- Domain Controller promotion
- Active Directory replication setup

---

### Domain Replication

The script promotes the server using:
```ps1
Install-ADDSDomainController
```

Replication source:
```ps1
server1.g02-syndus.internal
```
This creates a fully synchronized secondary controller.

## 4. Configuration Details
### Active Directory Replication

Replication status can be checked with:
```ps1
repadmin /replsummary
```

This confirms synchronization between Domain Controllers.

---

### DNS Redundancy

Server2 hosts a copy of the internal DNS zone:
```ps1
g02-syndus.internal
```

This ensures internal DNS remains available during failure scenarios.

---

### Failover Purpose

If Server1 becomes unavailable:
- Clients can still authenticate
- Home folders remain accessible
- DNS continues functioning
- Group Policies remain available

This improves overall domain resilience.

## 5. Maintenance & Troubleshooting
### Common Commands
**Check replication status**
```ps1
repadmin /showrepl
```
**Verify DNS zones**
```ps1
Get-DnsServerZone
```
**Check DC health**
```ps1
dcdiag
```

---

### Common Issues
**Replication failures**

Verify connectivity between Domain Controllers:
```ps1
Test-NetConnection server1 -Port 135
```

**DNS mismatch**

Check configured DNS servers:
```ps1
Get-DnsClientServerAddress
```