# Web-TFTP Server Documentation

## 1. Role & Function

This server is a **combined Webserver and TFTP/PXE server** that spans two VLANs via a trunk interface. It acts as the **trunk-to-bridge adapter** between VLAN 33 (internal servers) and VLAN 1 (network management).

- **Web Frontend (VLAN 33):** Hosts a WordPress environment on Apache (`httpd`), serving as the frontend application server. WordPress connects to a remote MariaDB database cluster via a load balancer.
- **TFTP Configuration Server (VLAN 1):** Stores and distributes configuration files for network devices (routers, switches). Also provides PXE boot capabilities for thin client deployment.
- **VLAN Isolation:** IP forwarding is explicitly disabled so the server cannot route traffic between the two VLANs.

### Why a combined server?

In a real Cisco environment, the physical server's NIC is connected to a trunk switch port that carries both VLAN 33 and VLAN 1. The Linux VM replicates this using an `802.1Q` VLAN sub-interface. This avoids needing a separate VM for TFTP while keeping both services on their correct broadcast domains.

---

## 2. Infrastructure Overview

### Network Mapping

| Service Name | Interface | VLAN | IP Address | Port | Role |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Webserver (Apache)** | `enp0s8` | 33 | `192.168.102.203/27` | 80, 443 | WordPress Frontend |
| **TFTP/PXE Server** | `enp0s8.1` | 1 | `192.168.102.229/29` | UDP 69 | Config backup/restore & PXE boot |
| **Remote Database (LB)** | — | 33 | `192.168.102.199` | 3306 | WordPress Backend DB |

### Interface Layout

```
┌───────────────────────────────────────────────────┐
│                   web-tftp VM                     │
│                                                   │
│  enp0s8 (trunk, VLAN 33 untagged)                 │
│    ├── IP: 192.168.102.203/27                     │
│    ├── Gateway: 192.168.102.193                   │
│    ├── Firewall zone: public (http, https, ssh)   │
│    └── Apache / WordPress                         │
│                                                   │
│  enp0s8.1 (VLAN 1 tagged)                         │
│    ├── IP: 192.168.102.229/29                     │
│    ├── Firewall zone: internal (tftp)             │
│    └── TFTP daemon + PXE boot                     │
│                                                   │
│  IP forwarding: DISABLED                          │
└───────────────────────────────────────────────────┘
```

### Security Hardening

#### Firewall (firewalld)

Two separate zones are used to enforce VLAN-level access control:

- **`public` zone (enp0s8 – VLAN 33):** Only `http`, `https`, and `ssh` services are allowed. All default services are stripped.
- **`internal` zone (enp0s8.1 – VLAN 1):** Only `tftp` service is allowed. All default services are stripped.
- **IP forwarding** is disabled (`net.ipv4.ip_forward = 0`) to prevent the VM from acting as a router between VLANs.

#### SELinux

- **SELinux mode:** Enforcing
- **Web-related booleans:** `httpd_can_network_connect_db` → `on` (allows Apache to connect to remote DB)
- **TFTP-related booleans:** `tftp_home_dir` → `on`, `tftp_anon_write` → `on`
- **File contexts:**
  - `/var/www/html/` → `httpd_sys_content_t` (read-only for Apache)
  - `/var/www/html/wp-content/` → `httpd_sys_rw_content_t` (read/write for Apache)
- **Ownership:** All web files owned by `apache:apache` with `755` permissions.

---

## 3. Deployment & Provisioning

### Initial Provisioning

The server is automatically provisioned using the script [`web-tftp.sh`](../../src/vagrant/provisioning/web-tftp.sh) when the Vagrant machine boots. The provisioning steps are executed in this order:

#### Step 1: Interface Configuration (`config_interfaces`)

Uses `nmcli` to set up the trunk and VLAN sub-interface:

```bash
# Physical interface on VLAN 33 (untagged/trunk)
nmcli con add type ethernet con-name enp0s8 ifname enp0s8 \
    ip4 192.168.102.203/27 gw4 192.168.102.193

# VLAN 1 sub-interface (tagged 802.1Q)
nmcli con add type vlan con-name enp0s8.1 dev enp0s8 id 1 \
    ip4 192.168.102.229/29
```

> **Note:** In `vagrant-hosts.yml`, the `web-tftp` VM has `auto_config: false` to prevent Vagrant from overwriting the manually configured interfaces.

#### Step 2: Web Server Setup (`install_web`)

1. Installs Apache (`httpd`), PHP, and required PHP extensions (`mysqlnd`, `gd`, `xml`, `mbstring`, `json`).
2. Downloads and extracts the latest WordPress to `/var/www/html/`.
3. Configures SELinux contexts and file ownership.
4. Installs `wp-config.php` from provisioning files.
5. Enables and starts `httpd`.

#### Step 3: TFTP Server Setup (`install_tftp`)

1. Installs `tftp-server`, `tftp` client, and `syslinux`.
2. Configures systemd service/socket to bind **only** to the VLAN 1 IP (`192.168.102.229:69`).
3. Creates TFTP directory structure (`/var/lib/tftpboot`, `pxelinux.cfg/`, `images/`).
4. Applies SELinux booleans for TFTP access.
5. Copies router/switch config files from `/vagrant/cisco/`.

#### Step 4: PXE Boot Setup (`install_pxe`)

1. Copies kernel (`vmlinuz`) and initramfs to `/var/lib/tftpboot/images/`.
2. Copies syslinux bootloader files to TFTP root.
3. Creates PXE boot menu at `/var/lib/tftpboot/pxelinux.cfg/default`.

#### Step 5: Firewall Configuration (`firewall_config`)

1. Strips all default services from `public` and `internal` zones.
2. Adds `http`, `https`, `ssh` to `public` (enp0s8).
3. Adds `tftp` to `internal` (enp0s8.1).
4. Disables IP forwarding.
5. Reloads firewalld.

#### Step 6: Verification (`verify`)

Prints an overview of service statuses, firewall zone assignments, and IP forwarding state.

---

## 4. Configuration Details

### WordPress (`wp-config.php`)

| Setting | Value |
| :--- | :--- |
| Database Name | `wordpress_db` |
| Database User | `wp_user` |
| Database Password | `password` |
| Database Host | `192.168.102.199` (DB load balancer) |
| Site URL | `https://www.g02-syndus.internal` |

The config includes SSL detection for reverse proxy forwarded connections (`HTTP_X_FORWARDED_PROTO`).

### TFTP Server Configuration

**Systemd service file** (`/etc/systemd/system/tftp.service`):

```ini
[Service]
ExecStart=/usr/sbin/in.tftpd -c -p -a 192.168.102.229 -s /var/lib/tftpboot
```

| Option | Meaning |
| :--- | :--- |
| `-c` | Allow new file creation |
| `-p` | Enable permission checks |
| `-a 192.168.102.229` | Bind only to VLAN 1 IP |
| `-s /var/lib/tftpboot` | Chroot to TFTP root |

**Systemd socket file** (`/etc/systemd/system/tftp.socket`):

```ini
[Socket]
ListenDatagram=192.168.102.229:69
```

This ensures TFTP only listens on the VLAN 1 interface, not on VLAN 33.

### TFTP Directory Structure

```
/var/lib/tftpboot/
├── pxelinux.cfg/
│   └── default          # PXE boot menu
├── images/
│   ├── vmlinuz          # Boot kernel
│   └── initrd.img       # Initial RAM disk
├── router_config.txt    # Router config (from /vagrant/cisco/)
├── switch_config.txt    # Switch config (from /vagrant/cisco/)
└── ... (syslinux files)
```

### File Locations

| Item | Path |
| :--- | :--- |
| Document Root | `/var/www/html/` |
| WordPress Config | `/var/www/html/wp-config.php` |
| TFTP Root | `/var/lib/tftpboot` |
| PXE Boot Menu | `/var/lib/tftpboot/pxelinux.cfg/default` |
| Provisioning Script | `/vagrant/provisioning/web-tftp.sh` |
| WP Config Source | `/vagrant/provisioning/files/web-tftp/wp-config.php` |

### Vagrant Host Config

```yaml
- name: web-tftp
  box: bento/almalinux-10
  ip: 192.168.102.203
  netmask: 255.255.255.224
  intnet: vlan33
  auto_config: false   # Interfaces are configured manually in provisioning
```

---

## 5. Service Management

### Web Server (Apache)

| Task | Command |
| :--- | :--- |
| Check Apache status | `sudo systemctl status httpd` |
| Restart Apache | `sudo systemctl restart httpd` |
| View error logs | `sudo tail -f /var/log/httpd/error_log` |
| View access logs | `sudo tail -f /var/log/httpd/access_log` |

### TFTP Server

| Task | Command |
| :--- | :--- |
| Check TFTP status | `systemctl status tftp tftp.socket` |
| Restart TFTP | `sudo systemctl restart tftp` |
| Reload systemd | `sudo systemctl daemon-reload` |
| List TFTP files | `ls /var/lib/tftpboot` |
| Check UDP port 69 | `ss -uln \| grep :69` |

### Network Interfaces

| Task | Command |
| :--- | :--- |
| Show interfaces | `ip -br addr` |
| Check VLAN interface | `nmcli con show enp0s8.1` |
| Check firewall zones | `sudo firewall-cmd --get-zones --permanent` |
| Check IP forwarding | `sysctl net.ipv4.ip_forward` |

---

## 6. Maintenance & Troubleshooting

### Troubleshooting

#### Database Connection Errors

If WordPress shows "Error establishing a database connection":

1. Verify the DB load balancer at `192.168.102.199` is online.
2. Check that the DB cluster is accepting remote connections.
3. Verify the SELinux boolean: `getsebool httpd_can_network_connect_db` → should be `on`.

#### TFTP Not Responding on VLAN 1

1. Verify the VLAN sub-interface is up: `ip addr show enp0s8.1`.
2. Check TFTP is bound to the correct IP: `ss -uln | grep :69`.
3. Verify firewall zone assignment: `sudo firewall-cmd --zone=internal --list-all`.
4. Check SELinux: `getsebool tftp_home_dir` → should be `on`.

#### TFTP Files Cannot Be Downloaded

1. Check file permissions: `ls -l /var/lib/tftpboot`.
2. Restore SELinux contexts: `sudo restorecon -Rv /var/lib/tftpboot`.

#### VLAN Sub-interface Not Created

1. Verify the physical interface exists: `ip link show enp0s8`.
2. Manually create the VLAN: `sudo nmcli con up enp0s8.1`.
3. Check the provisioning log for `config_interfaces` errors.

#### Router Backup to TFTP

From a Cisco router CLI:

```
copy running-config tftp
Address or name of remote host []? 192.168.102.229
Source filename []? router_config.txt
```

#### Restore Configuration from TFTP

```
copy tftp running-config
Address or name of remote host []? 192.168.102.229
Source filename []? router_config.txt
```

### Important Notes

- **Do NOT enable IP forwarding** on this server — it must not act as a router between VLAN 33 and VLAN 1.
- **The TFTP service is bound exclusively to `192.168.102.229`** (VLAN 1). It will not respond on the VLAN 33 interface.
- **Firewall zones must match interfaces:** `public` → `enp0s8`, `internal` → `enp0s8.1`. If these get swapped, services will be unreachable.
