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
2. connect _ethernet cable_ **isp_switch** (`port 12`) to **R2** (`ge0/0/0`)
3. connect _ethernet cable_ **R1** (`ge0/0/1`) to **main_switch** (`ge0/1`)
4. connect _ethernet cable_ **R2** (`ge0/0/1`) to **main_switch** (`ge0/2`)
5. connect _ethernet cable_ **main_switch** to **table** connections

- `fe0/1` -> `t/9` (VLAN 1)
- `fe0/7` -> `t/10` (VLAN 11)
- `fe0/19` -> `t/11` (VLAN 22)
- `fe0/13` -> `t/12` (VLAN 33 & 1)
- `fe0/14` -> `t/13` (VLAN 33)
- `fe0/15` -> `t/14` (VLAN 33)
- `fe0/16` -> `t/16` (VLAN 33)

1. connect _ethernet cable_ for console lines

- **R1** -> `t/6`
- **R2** -> `t/7`
- **main_switch** -> `t/8`

## Configuration setup

### 1. Provision the Services

Start the TFTP server environment.

```bash
vagrant up web-tftp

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
interface fa0/13
  switchport mode trunk
  switchport trunk native vlan 33
  switchport trunk allowed vlan 1,33
  spanning-tree portfast trunk
exit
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
ping 192.168.102.229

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
