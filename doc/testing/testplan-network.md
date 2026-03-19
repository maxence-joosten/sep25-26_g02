
# Network Configuration Test Plan

**Author(s):** [Kobe Tollenaere]**Date:** [19/03/2026]**Version:** 1.0

---

## Overview of the Test Environment

This test report validates the correct functioning of a network built with VLAN segmentation, router-on-a-stick, DHCP, and NAT.

IP range: 192.168.102.128/25

---

## Test 1: Ping localhost (IPv4)

### Procedure:

1. Connect an end device to any port on the switch between ports 19-24.
2. Set the internet settings to automatic/DHCP.
3. Execute the command `ping 127.0.0.1` in a PowerShell window. Do not use `localhost`, as this may test IPv6 (`::1`) instead of IPv4.

### Expected Result:

- All pings should be successful.
- Round trip times should be nearly instant (less than 1 ms).

---

## Test 2: IP Configuration (DHCP)

### Procedure:

1. Open the console connection of the router.
2. Execute the command `show ip dhcp pool`.

### Expected Result:
```bash
Pool EMPLOYEES :
...
 1 subnet is currently in the pool :
 Current index        IP address range                    Leased/Excluded/Total
 192.168.102.144      192.168.102.129  - 192.168.102.190   x     / 12    / 62
```

---

## Test 3: NAT Check

### Procedure:

1. Execute the command `show ip nat translations` in the router console.

### Expected Result:
```bash
Pro  Inside global         Inside local          Outside local         Outside global
tcp  192.168.102.253:5780  192.168.102.199:35842 20.190.160.27:443     20.190.160.27:443
```

---

## Test 4: Gateway Reachability

### Procedure:

1. From the end device, run `ping 192.168.102.129` in PowerShell.

### Expected Result:

- Ping successful

---

## Test 5: Inter-VLAN Routing

### Procedure:

1. From the end device, run `ping 192.168.102.194` in PowerShell.

### Expected Result:

- Ping successful

---

## Test 6: DMZ Reachability

### Procedure:

1. From the end device, run `ping 192.168.102.210` in PowerShell.

### Expected Result:

- Ping successful

---

## Test 7: Internet Connectivity

### Procedure:

1. From the end device, run `ping 8.8.8.8` in PowerShell.

### Expected Result:

- Ping successful

---

## Test 8: VLAN Verification

### Procedure:

1. Open the switch console.
2. Run the command `show vlan brief`.

### Expected Result:
```bash
VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    Fa0/1, Fa0/2, Fa0/3, Fa0/4
                                                Fa0/5, Fa0/6, Gi0/2
11   DMZ                              active    Fa0/7, Fa0/8, Fa0/9, Fa0/10
                                                Fa0/11, Fa0/12
22   USERS                            active    Fa0/19, Fa0/20, Fa0/21, Fa0/22
                                                Fa0/23, Fa0/24
33   SERVERS                          active    Fa0/13, Fa0/14, Fa0/15, Fa0/16
                                                Fa0/17, Fa0/18
```

---

## Test 9: Trunk Verification

### Procedure:

1. Execute `show interfaces trunk` in the switch console.

### Expected Result:
```bash
Port        Mode             Encapsulation  Status        Native vlan
Gi0/1       on               802.1q         trunking      1

Port        Vlans allowed on trunk
Gi0/1       1,11,22,33

Port        Vlans allowed and active in management domain
Gi0/1       1,11,22,33

Port        Vlans in spanning tree forwarding state and not pruned
Gi0/1       1,11,22,33
```

---

## Conclusion

- [ ] Network fully operational
- [ ] Partially operational
- [ ] Not operational
