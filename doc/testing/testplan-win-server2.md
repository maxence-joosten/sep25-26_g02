# Test Plan Windows Server 2 (Redundant Domain Controller)

- Test plan author(s): Matthias Schoubben

## Test: Redundant Domain Controller replication (server2)

**Test procedure:**
1. Start both `server1` and `server2`
2. On `server2`, run:
```ps1
Get-ADDomainController -Filter *
```
3. Verify replication status:
```ps1
repadmin /replsummary
```
4. Verify DNS zones on `server2`:
```ps1
Get-DnsServerZone
```
5. Verify users replicated:
```ps1
Get-ADUser -Filter *
```

**Expected result:**
- Both Domain Controllers are visible
- Replication succeeds without errors
- DNS forward and reverse lookup zones exist on `server2`
- AD users and OUs from server1 are present on `server2`
- repadmin reports successful replication

---

## Test: Domain functionality during primary DC outage

**Test procedure:**
1. Ensure both server1 and `server2` are running
2. Shut down `server1`
3. On a client machine, log in using a domain account
4. Verify DNS resolution:
```ps1
Resolve-DnsName server2.g02-syndus.internal
```
5. Verify internet/domain connectivity:
```ps1
ping www.g02-syndus.internal
```
6. On server2, verify AD functionality:
```ps1
Get-ADUser -Filter *
```

**Expected result:**
- Domain users can still authenticate
- DNS queries continue to function
- AD queries succeed on `server2`
- Network services remain operational despite `server1` being offline

---

## Test: DNS redundancy on server2

**Test procedure:**
1. Shut down `server1`
2. On a client machine, run:
```ps1
nslookup server2.g02-syndus.internal
```
3. Query AD SRV records:
```ps1
nslookup -type=SRV _ldap._tcp.dc._msdcs.g02-syndus.internal
```
4. Verify DNS service on server2:
```ps1
Get-Service DNS
```

**Expected result:**
- DNS queries are answered by `server2`
- SRV records resolve correctly
- DNS service is running
- Clients continue to locate a Domain Controller

---

## Test: Active Directory replication consistency

**Test procedure:**
1. On `server1`, create a test user:
```ps1
New-ADUser `
    -Name "ReplicationTest" `
    -SamAccountName "ReplicationTest" `
    -Enabled $true `
    -AccountPassword (ConvertTo-SecureString "Pass@123" -AsPlainText -Force)
```

2. Force replication:
```ps1
repadmin /syncall /AdeP
```

3. On `server2`, verify user existence:
```ps1
Get-ADUser ReplicationTest
```

**Expected result:**
- The user created on server1 appears on server2
- Replication completes successfully
- No replication errors occur