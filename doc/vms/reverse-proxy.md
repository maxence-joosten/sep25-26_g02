# Network Documentation: Reverse Proxy & Backend Services

## 1. Role & Function

The Reverse Proxy VM is the public entrypoint for web traffic and currently runs NGINX.

- HTTPS termination on port `443`
- HTTP to HTTPS redirect on port `80`
- Host-based routing to internal backend services
- Basic hardening (SELinux boolean, hidden server tokens, firewall restrictions)

---

## 2. Infrastructure Overview

### Network Mapping

| Service Name     | External FQDN                   | Internal IP (VLAN 33) | Port |
| :--------------- | :------------------------------ | :-------------------- | :--- |
| **Windows Server 1** | `server1.g02-syndus.internal` | `192.168.102.194` | 80 |
| **Windows Server 2** | `server2.g02-syndus.internal` | `192.168.102.195` | 80 |
| **Windows Server 3** | `server3.g02-syndus.internal` | `192.168.102.196` | 80 |
| **Main Web/CMS** | `g02-syndus.internal`           | `192.168.102.201`     | 80   |
| **Web (WWW)**    | `www.g02-syndus.internal`       | `192.168.102.201`     | 80   |
| **Nextcloud**    | `nextcloud.g02-syndus.internal` | `192.168.102.202`     | 80   |

### Reverse Proxy VM

```yml
- name: reverse-proxy
  box: bento/almalinux-10
  ip: 192.168.102.210
  netmask: 255.255.255.248
  intnet: vlan11
```

---

## 3. Security Hardening

- TLS: `TLSv1.2` and `TLSv1.3`
- Server fingerprinting reduction: `server_tokens off`
- SELinux boolean: `httpd_can_network_connect` enabled
- Firewall:
  - `HTTP` and `HTTPS` enabled
  - `cockpit` removed

---

## 4. Deployment & Provisioning

### Start environment

From project root:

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

### Provisioning behavior (current)

The reverse proxy provisioning script:

1. Installs prerequisites
2. Compiles and installs `NGINX 1.26.0` from source
3. Generates self-signed certificate and key
4. Installs `nginx.conf`
5. Configures firewall and SELinux
6. Installs and enables a `systemd` service for NGINX

Reference:

- [`src/vagrant/provisioning/reverse-proxy.sh`](../../src/vagrant/provisioning/reverse-proxy.sh)

---

## 5. Certificates

Self-signed certificate material is generated during provisioning.

- Directory: `/etc/nginx/ssl`
- Certificate: `/etc/nginx/ssl/proxy.crt`
- Key: `/etc/nginx/ssl/proxy.key`
- Validity: `3650` days
- CN: `g02-syndus.internal`

---

## 6. NGINX Routing Logic

Current expected behavior:

1. Port `80` receives HTTP and redirects to HTTPS
2. Port `443` terminates TLS
3. Requests are routed by Host header:

- `g02-syndus.internal` and `www.g02-syndus.internal` -> `192.168.102.201:80`
- `nextcloud.g02-syndus.internal` -> `192.168.102.202:80`

Config source:

- [`src/vagrant/provisioning/files/reverse-proxy/nginx.conf`](../../src/vagrant/provisioning/files/reverse-proxy/nginx.conf)

---

## 7. Operations & Troubleshooting

### Common Commands

| Task                    | Command                                     |
| ----------------------- | ------------------------------------------- |
| **Check Config Syntax** | `sudo nginx -t`                             |
| **Reload Nginx**        | `sudo systemctl reload nginx`               |
| **View Access Logs**    | `tail -f /var/log/nginx/access.log`         |
| **View Error Logs**     | `tail -f /var/log/nginx/error.log`          |

### Important "Gotchas"

- `502 Bad Gateway`:
  - check backend service reachability
  - confirm SELinux boolean:
    `getsebool httpd_can_network_connect`
- TLS warnings in browsers:
  - expected with self-signed certificates
- Service fails to start:
  - run syntax check and inspect systemd logs:
    `sudo journalctl -u nginx -xe`
