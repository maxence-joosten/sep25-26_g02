# Windows Documentation: Windows Server 3
## 1. Role & Function

Server3 functions as the Domain Controller for a **second Active Directory forest**:

```ps1
g02-nexus.internal
```
Its purpose is to provide a separate administrative domain while maintaining communication with the primary domain:

```ps1   
g02-syndus.internal
```

A **trust** relationship is configured between both domains, allowing:
- Cross-domain authentication
- Controlled resource access
- Separate administration
- Multi-domain testing

This simulates a multi-domain enterprise environment.

## 2. Infrastructure Overview
### Network Configuration
| Property              | Value                        | Note                |
| --------------------- | :--------------------------- | :------------------ |
| Hostname              | `server3`                    | Secondary forest DC |
| FQDN                  | `server3.g02-nexus.internal` | Internal DNS        |
| IP Address            | 192.168.102.210              | Static              |
| Primary DNS           | 192.168.102.210              | Local DNS           |
| Conditional Forwarder | 192.168.102.194              | For syndus domain   |

---

### Domain Relationship

The server maintains a trust relationship between:
```txt
g02-nexus.internal
↔
g02-syndus.internal
```

This allows selected users from one domain to access resources in the other.

## 3. Deployment & Setup
### Requirements
- Windows Server 2022 ISO
- Existing Server1 domain
- Shared repository
- Network connectivity between domains

---

### Setup Guide
**Step 1 — Create the VM**

Run:
```txt
src/windows/server3/server3-0.ps1
```

Creates the Windows Server virtual machine.

**Step 2 — Promote to Domain Controller**

Run:

```txt
Z:\src\windows\server3\server3-1.ps1
```

This creates the new domain:
``txt
g02-nexus.internal
```

**Step 3 — Configure DNS and AD**

Run:

```txt
Z:\src\windows\server3\server3-2.ps1
```

This script configures:
- DNS zones
- Conditional forwarders
- OUs
- Users
- Home directories
- SMB shares


## 4. Configuration Details
### DNS Configuration

Server3 hosts the DNS zone:

```txt
g02-nexus.internal
```

It also forwards queries for:

```txt
g02-syndus.internal
```

to:

```txt
192.168.102.194
```

Configured using:

```ps1
Add-DnsServerConditionalForwarderZone
```

This allows both domains to resolve each other's hosts.

---

### Shared Folders

User folders are stored at:

```txt
C:\ActiveDirectory\shares\users
```

Shared as:

```txt
\\g02-nexus.internal\users$
```

Mapped automatically to:
```txt
H:
```

---

### Trust Relationship

A trust relationship enables authentication between:

```txt
g02-nexus.internal
g02-syndus.internal
```

This can be verified with:
```ps1
Get-ADTrust -Filter *
```

## 5. Maintenance & Troubleshooting
### Common Commands
**View trusts**

```ps1
Get-ADTrust -Filter *
```

**Check DNS forwarding**

```ps1
Get-DnsServerConditionalForwarderZone
```

**List users**

```ps1
Get-ADUser -Filter *
```

**Verify home folders**

```ps1
Get-SmbShare
```

---
### Common Issues

**Trust problems**

Verify domain communication:

```ps1
nltest /domain_trusts
```

**DNS resolution between domains**

Test with:

```ps1
nslookup server1.g02-syndus.internal
```

and:

```ps1
nslookup server3.g02-nexus.internal
```