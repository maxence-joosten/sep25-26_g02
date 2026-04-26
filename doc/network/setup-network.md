# Setup Network

## Physical setup

![](../img/network-2026-03-05.png)

### "Ingredients"

- 10+6 ethernet cables
  - 10 for server-room
  - 6 for at table
- 2 console cable

### Setup cables

1. connect _ethernet cable_ **isp_switch** (`port 2`) to **R1** (`ge0/0/0`)
2. connect _ethernet cable_ **R1** (`ge0/0/1`) to **main_switch** (`ge0/1`)
3. connect _ethernet cable_ **main_switch** to **table** connections

- `fe0/1` -> `t/9` (VLAN 1)
- `fe0/7` -> `t/10` (VLAN 11)
- `fe0/19` -> `t/11` (VLAN 22)
- `fe0/13` -> `t/12` (VLAN 33)
- `fe0/14` -> `t/13` (VLAN 33)
- `fe0/15` -> `t/14` (VLAN 33)

1. connect _ethernet cable_ for console lines

- **R1** -> `t/7`
- **main_switch** -> `t/8`

## Configuration setup

### 1. Provision the Services

Start the TFTP server environment.

```bash
vagrant up TFTP

```

> [!important] **Don't forget to change host-only adapter to bridged!**

### 2. Configure the Switch (The Bridge)

The switch must be active first to allow the Router to communicate with the TFTP server.

```bash
enable
conf t
interface vlan 1
 ip address 192.168.102.228 255.255.255.248
 no shutdown
exit
# Ensure the physical ports are active
interface g0/1
 no shutdown
 spanning-tree portfast
exit

```

### 3. Configure router 1

Now that the switch is passing traffic, set up the router's management IP.

> **Note:** Ensure the `source-interface` matches the physical port connected to the switch.

```bash
enable
conf t
interface g0/0/1
 ip address 192.168.102.226 255.255.255.248
 no shutdown
exit
# Match the source-interface to the active g0/0/1 link
ip tftp source-interface GigabitEthernet0/0/1
exit

```

### 4. Configure router 2

> **Note:** Ensure the `source-interface` matches the physical port connected to the switch.

```bash
enable
conf t
interface g0/0/1
 ip address 192.168.102.227 255.255.255.248
 no shutdown
exit
# Match the source-interface to the active g0/0/1 link
ip tftp source-interface GigabitEthernet0/0/1
exit

```


### 5. Verify Connectivity

Before pulling the config, ensure the path is clear.

```bash
ping 192.168.102.220

```

### 6. Deploy Configurations

Once the ping is successful, pull the specific configuration files from the TFTP server (`192.168.102.229`).

**For the Routers:**

```bash
copy tftp: running-config
Address or name of remote host []? 192.168.102.229
Source filename []? router_r(1/2).txt
Destination filename []? running-config

```

**For the Switch:**

```bash
copy tftp: running-config
Address or name of remote host []? 192.168.102.229
Source filename []? switch_config.txt
Destination filename []? running-config

```

## IPv6 Additions

After loading the base configs, verify that the following IPv6-related features are active:

1. Router dual-stack

- `ipv6 unicast-routing` is enabled on both routers.
- WAN IPv6 addresses are configured on `g0/0/0`.
- VLAN subinterfaces (`g0/0/1.{1,11,22,33}`) have IPv6 addresses.
- Default IPv6 route points to ISP gateway:

```bash
ipv6 route ::/0 2001:470:5269:02ff::1
```

2. First-hop redundancy for IPv6 (HSRP)

- VLAN virtual gateways are configured as:
  - VLAN 1: `2001:470:5269:0201::1`
  - VLAN 11: `2001:470:5269:020b::1`
  - VLAN 22: `2001:470:5269:0216::1`
  - VLAN 33: `2001:470:5269:0221::1`

3. VLAN 22

- IPv4: split DHCP scope across R1 and R2.
- IPv6: SLAAC + stateless DHCPv6 (`other-config-flag`) for DNS/domain options.

4. Switch security extras

- `interface vlan 1` has an IPv6 management address.
- RA Guard and DHCPv6 Guard policies are configured on access/trunk ports.

5. Validation commands

On routers:

```bash
show ipv6 interface brief
show standby brief
show ipv6 route
```

On clients/servers:

```bash
ipconfig /all
nslookup google.com
ping 2001:470:5269:0221::1
```
