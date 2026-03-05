# Setup Network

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
 ip address 192.168.102.218 255.255.255.248
 no shutdown
exit
# Ensure the physical ports are active
interface g0/1
 no shutdown
 spanning-tree portfast
exit

```

### 3. Configure the Router

Now that the switch is passing traffic, set up the router's management IP.

> **Note:** Ensure the `source-interface` matches the physical port connected to the switch.

```bash
enable
conf t
interface g0/0/1
 ip address 192.168.102.217 255.255.255.248
 no shutdown
exit
# Match the source-interface to the active g0/0/1 link
ip tftp source-interface GigabitEthernet0/0/1
exit

```

### 4. Verify Connectivity

Before pulling the config, ensure the path is clear.

```bash
ping 192.168.102.219

```

### 5. Deploy Configurations

Once the ping is successful, pull the specific configuration files from the TFTP server (`192.168.102.219`).

**For the Router:**

```bash
copy tftp: running-config
Address or name of remote host []? 192.168.102.219
Source filename []? router_config.txt
Destination filename []? running-config

```

**For the Switch:**

```bash
copy tftp: running-config
Address or name of remote host []? 192.168.102.219
Source filename []? switch_config.txt
Destination filename []? running-config

```