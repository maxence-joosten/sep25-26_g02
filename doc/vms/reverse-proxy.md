# Network Documentation: Reverse Proxy & Backend Services

## 1. Role & Function

The Reverse Proxy acts as the **"Secure Wall"** between the external (https) network and the internal (http) network.

- **SSL Termination:** Handles HTTPS (443) encryption, allowing backend servers to run on standard HTTP (80).
- **Security Masking:** Spoofs server headers to hide the tech stack from scanners.
- **Traffic Routing:** Directs requests to the correct backend server based on the Host header (FQDN).

---

## 2. Infrastructure Overview

### Network Mapping

| Service Name     | External FQDN                   | Internal IP (VLAN 33) | Port |
| :--------------- | :------------------------------ | :-------------------- | :--- |
| **Main Web/CMS** | `g02-syndus.internal`           | `192.168.102.194`     | 80   |
| **Web (WWW)**    | `www.g02-syndus.internal`       | `192.168.102.194`     | 80   |
| **Nextcloud**    | `nextcloud.g02-syndus.internal` | `192.168.102.197`     | 80   |

### Security Hardening

- **SSL Protocols:** TLSv1.2, TLSv1.3 only.
- **Fingerprinting:** Server banner is spoofed to `Microsoft-IIS/10.0`.
- **SELinux:** Managed via `httpd_can_network_connect` boolean.
- **Firewall:** Only ports `80/tcp` and `443/tcp` are exposed.

---

## 3. Deployment & Setup

### Initial Provisioning

Navigate to the project root and start the Vagrant environment:

```bash
cd src/vagrant
vagrant up

```

### Network Switch (Physical Hardware Testing)

When moving to physical hardware, Adapter 2 must be changed from `host-only` to `bridged`.

**Option A: VirtualBox GUI**

1. Select VM -> Settings (`Ctrl+S`).
2. Go to **Network** -> **Adapter 2**.
3. Change "Attached to" to **Bridged Adapter**.
4. Select the physical network card under **Name**.

**Option B: Command Line (VBoxManage)**

```bash
# Get VM Name: VBoxManage list vms
# Get Interface: VBoxManage list bridgedifs
VBoxManage modifyvm "VM Name" --nic2 bridged --bridgeadapter2 "Your Physical Interface Name"

```

---

## 4. Configuration Details

### Vagrant host config

- In `src/vagrant/vagrant-hosts.yml`

```yml
- name: reverse-proxy
  box: bento/almalinux-10
  ip: 192.168.102.210
  netmask: 255.255.255.248
```

### SSL Certificates

Self-signed wildcard certificates are generated automatically during provisioning:

- **Path:** `/etc/nginx/ssl/`
- **Scope:** `*.g02-syndus.internal`
- **Validity:** 365 Days

### Nginx Logic

The configuration is split into three main blocks:

1. **Global Redirect:** Port 80 traffic is automatically upgraded to Port 443 (HTTPS).
2. **Main Site:** Proxies traffic to the CMS at `.194`.
3. **Nextcloud:** Proxies traffic to the app server at `.197`.

---

## 5. Maintenance & Troubleshooting

### Common Commands

| Task                    | Command                                     |
| ----------------------- | ------------------------------------------- |
| **Check Config Syntax** | `sudo nginx -t`                             |
| **Reload Nginx**        | `sudo systemctl reload nginx`               |
| **View Access Logs**    | `tail -f /var/log/nginx/reverse_access.log` |
| **View Error Logs**     | `tail -f /var/log/nginx/reverse_error.log`  |

### Important "Gotchas"

- **SELinux:** If you get a **502 Bad Gateway**, ensure the SELinux boolean is active:
  `getsebool httpd_can_network_connect`
- **Headers:** The proxy is configured to pass the real client IP via `X-Real-IP`. Ensure backend apps are configured to trust these headers for accurate logging.
