# Network Documentation: Nextcloud Application Server

## 1. Role & Architecture

The Nextcloud server acts as a backend application node. It does **not** handle SSL directly; it relies on the Reverse Proxy for HTTPS termination and security.

- **Application Stack:** Apache (httpd) + PHP 8.x + SQLite (Default/Testing).
- **Authentication:** Integrated with Active Directory (LDAP) for centralized user management.
- **Trust Logic:** Configured to recognize the Reverse Proxy (`192.168.102.236`) as a trusted source to prevent "Access through untrusted domain" errors.

---

## 2. Infrastructure Overview

### Network Identity

| Property          | Value                                |
| ----------------- | ------------------------------------ |
| **Internal FQDN** | `nextcloud.g02-syndus.internal`      |
| **Internal IP**   | `192.168.102.204`                    |
| **Primary Proxy** | `192.168.102.236`                    |
| **LDAP/AD Hosts** | `192.168.102.196`, `192.168.102.198` |

### PHP Configuration (`99-nextcloud.ini`)

To handle large file syncs, the following PHP limits are enforced:

- **Memory Limit:** 512M
- **Max Upload Size:** 512M
- **Post Max Size:** 512M

---

## 3. Deployment & Provisioning

### Setup Instructions

1. Navigate to `src/vagrant`.
2. Run `vagrant up <hostname>` (or ensure the node is defined in the Vagrantfile).
3. The provisioning script automates the download of Nextcloud, package installation, and SELinux policy application.

### SELinux & Permissions

The script applies specific security contexts to allow Apache to write to the data directory and connect to the network:

- **Context:** `httpd_sys_rw_content_t` applied to `/var/www/nextcloud`.
- **Booleans:** `httpd_can_network_connect` and `httpd_unified` set to `1`.

---

## 4. Configuration Details

### Vagrant host config

- In `src/vagrant/vagrant-hosts.yml`

```yml
- name: nextcloud
  box: bento/almalinux-10
  ip: 192.168.102.204
  netmask: 255.255.255.224
  intnet: vlan33
```

### LDAP / Active Directory Integration

The server is configured with two LDAP backends via the `user_ldap` app:

- `g02-syndus.internal` on `192.168.102.196`
- `g02-nexus.internal` on `192.168.102.198`

- **Base DN:** `DC=g02-syndus,DC=internal` and `DC=g02-nexus,DC=internal`
- **Bind User:** dedicated `nextcloud-bind` accounts in each forest
- **Login Filter:** Users are matched via their `sAMAccountName`.
- **UUID Attribute:** `objectGUID` is used to ensure persistent user IDs even if usernames change.

Users are created in Nextcloud on first successful login rather than being pre-created as local Nextcloud accounts.

---

## 5. Maintenance & CLI Operations

### The `occ` Command

A helper function `occ` is defined in the provisioning script to run Nextcloud commands as the `apache` user. To use it manually:

```bash
sudo -u apache php /var/www/nextcloud/occ <command>

```

### Essential Maintenance Commands

| Task                       | Command                                                                       |
| -------------------------- | ----------------------------------------------------------------------------- |
| **Check LDAP Status**      | `sudo -u apache php /var/www/nextcloud/occ ldap:show-config`                  |
| **List Users**             | `sudo -u apache php /var/www/nextcloud/occ user:list`                         |
| **Maintenance Mode**       | `sudo -u apache php /var/www/nextcloud/occ maintenance:mode --on`             |
| **Update Trusted Domains** | `sudo -u apache php /var/www/nextcloud/occ config:system:get trusted_domains` |

### Troubleshooting

- **Permission Denied:** Check SELinux status with `ls -Z /var/www/nextcloud`.
- **LDAP Login Failure:** Verify connectivity to both AD hosts on port `389` using `nc -vz 192.168.102.196 389` and `nc -vz 192.168.102.198 389`.
- **Proxy Errors:** If the UI shows "Untrusted Domain," ensure the `trusted_proxies` IP matches the current Reverse Proxy IP.
