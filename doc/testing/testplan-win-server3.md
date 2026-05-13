# Test Plan Windows Server 3 (Trusted Domain)

- Test plan author(s): Matthias Schoubben

## Test: Forest trust creation between Syndus and Nexus

**Test procedure:**
1. Ensure both `server1` and `server3` are running
2. On `server1`, run:
```ps1
Get-ADTrust -Filter *
```
3. Verify trust visibility:
```ps1
nltest /domain_trusts
```
4. Verify secure channel:
```ps1
nltest /sc_verify:g02-nexus.internal
```

**Expected result:**
- The trust between `g02-syndus.internal` and `g02-nexus.internal` exists
- The trust direction is bidirectional
- nltest reports successful trust validation
- Secure channel verification succeeds

---

## Test: Cross-forest DNS resolution

**Test procedure:**
1. On `server1`, run:
```ps1
Resolve-DnsName server3.g02-nexus.internal
```
2. On `server3`, run:
```ps1
Resolve-DnsName server1.g02-syndus.internal
```
3. Verify conditional forwarders:
```ps1
Get-DnsServerConditionalForwarderZone
```

**Expected result:**
- Both servers resolve each other correctly
- Conditional forwarders exist for both domains
- Cross-forest DNS queries succeed

---

## Test: Cross-forest SMB share access

**Test procedure:**
1. On `server3`, log in to the Nexus domain account: `g02-nexus\Confucius`
2. From `server3`, access the share:
net use Z: \\server1.g02-syndus.internal\nexusshare 

3. Create a file:
```ps1
echo TRUST WORKS > Z:\test.txt
```

**Expected result:**
- The Nexus user successfully authenticates to the Syndus share
- The shared folder is accessible across forests
- File creation succeeds
- Cross-forest authentication and authorization function correctly