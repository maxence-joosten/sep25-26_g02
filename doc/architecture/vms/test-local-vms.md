# Network Documentation: Local Simulation Suite

## 1. Role & Function

- **Sim-Router:** The "All-in-One" service provider. It replaces the Cisco R1 by handling Inter-VLAN routing, NAT, DHCP for employees, and DNS for the `g02-syndus.internal` domain.
- **Router-Minimal:** A "Transparent" Layer 3 gateway. It performs routing and NAT but leaves DHCP and DNS tasks to the Windows AD Server, allowing for full Active Directory integration testing.
- **GUI Client (Employee Host):** A Debian-based workstation used to verify end-user connectivity, browser-based access to the Reverse Proxy, and internal DNS resolution.

---

## 2. Infrastructure Overview

### Network Mapping (Simulation Gateways)

| Service Name       | Hostname             | Role                 | IP Address(es)           |
| :----------------- | :------------------- | :------------------- | :----------------------- |
| **Sim-Router**     | `sim-router`         | DHCP/DNS/NAT/Routing | .129, .193, .209, .217   |
| **Router-Minimal** | `sim-router-minimal` | NAT/Routing Only     | .129, .193, .209, .217   |
| **GUI Client**     | `emp-client`         | VLAN 22 Test Station | DHCP (from Router or AD) |

### Security Hardening

- **IP Masquerading:** Both routers use `iptables` NAT (Masquerade) on `eth0` to allow internal VLANs to access the internet safely.
- **Interface Binding:** `dnsmasq` is configured to bind only to specific VLAN interfaces, preventing DNS leakage or conflicts with the Vagrant management network.
- **Route Isolation:** The GUI Client is provisioned to drop the default Vagrant NAT route (`10.0.2.2`), forcing all traffic through the simulation routers to ensure accurate Cisco-style testing.

---

## 3. Deployment & Setup

### Initial Provisioning

Navigate to your local testing directory and choose your simulation mode:

**Mode 1: Linus VM Testing**

```bash
# starts the router with built-in DNS/DHCP
vagrant up router client
```

**Mode 2: Active Directory & Windows Testing**

```bash
# starts the router in 'pass-through' mode
vagrant up router-minimal client
```

### Network Switch (Physical Hardware Testing)

When moving from this simulation to a physical Cisco Router and Switch, you must bridge the VM adapters to the physical NIC.

**Option A: VirtualBox GUI**

1. Select **emp-client** -> Settings -> **Network**.
2. Change **Adapter 2** from "Internal Network" to **Bridged Adapter**.
3. Select your physical Ethernet controller.

**Option B: Command Line (VBoxManage)**

```bash
# Change the client to use the physical network card
VBoxManage modifyvm "emp-client" --nic2 bridged --bridgeadapter2 "YourPhysicalNICName"
```

---

## 4. Configuration Details

### Vagrant host config

Both routers and the client are defined in the central [`Vagrantfile`](../../src/local-setup/Vagrantfile). The routers share the same internal network names (`vlan1`, `vlan11`, `vlan22`, `vlan33`) to ensure they can plug into your existing backend VMs.

```ruby
# Example Bridge Configuration for vlan22
router.vm.network "private_network",
  virtualbox__intnet: "vlan22",
  ip: "192.168.102.129",
  netmask: "255.255.255.192"
```

### Service Info

- **Domain:** `g02-syndus.internal` (points to `.210` via Sim-Router).
- **DHCP Pool:** `192.168.102.141 - .190` (Managed by Sim-Router).
- **User Credentials:** `vagrant` / `vagrant` (applies to both CLI and XFCE Desktop).

---

## 5. Maintenance & Troubleshooting

### Common Commands

| Task                   | Command (on Router)                  |
| :--------------------- | :----------------------------------- |
| Check NAT/Forwarding   | `sudo iptables -L -n -v`             |
| Verify DHCP Leases     | `cat /var/lib/misc/dnsmasq.leases`   |
| Test DNS Mapping       | `dig @localhost g02-syndus.internal` |
| View Active Interfaces | `ip -br addr`                        |

### Important "Gotchas"

- **Port 53 Conflict:** If `dnsmasq` fails to start, ensure `systemd-resolved` is disabled (`sudo systemctl disable --now systemd-resolved`).
- **DHCP Lag:** The GUI Client may take up to 10 seconds after boot to receive its DHCP address and update its routing table.
- **IP Conflict:** **NEVER** run `router` and `router-minimal` simultaneously. They use identical IP addresses and will cause an ARP conflict on the internal network.
