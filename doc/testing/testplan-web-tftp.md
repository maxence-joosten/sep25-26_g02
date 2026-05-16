# Test Plan — Web-TFTP Combined Server

- Test plan author(s): Maxence Joosten, Kobe Tollenaere, Tuur Lammens
- Date: `<date>`
- Version: 2.0

---

## Overview of the Test Environment

This test plan validates the **web-tftp** combined server, which spans two VLANs:

| Service | Interface | VLAN | IP | Port |
| :--- | :--- | :--- | :--- | :--- |
| Apache/WordPress | `enp0s8` | 33 | `192.168.102.203/27` | 80, 443 |
| TFTP/PXE | `enp0s8.1` | 1 | `192.168.102.229/29` | UDP 69 |

---

## Test 1: Network Interface Configuration

### Procedure:

1. Log in to the web-tftp server via SSH.
2. Run `ip -br addr`.
3. Run `nmcli con show`.

### Expected Result:

- `enp0s8` has IP `192.168.102.203/27`.
- `enp0s8.1` (VLAN 1) has IP `192.168.102.229/29`.
- Both interfaces are in state `UP`.

---

## Test 2: Apache (httpd) Service Status

### Procedure:

1. Log in to the web-tftp server via SSH.
2. Run `systemctl status httpd`.

### Expected Result:

- The status of the Apache service is `active (running)`.

---

## Test 3: PHP and Required Dependencies

### Procedure:

1. Log in to the web-tftp server via SSH.
2. Run `php -v`.
3. Run `dnf list installed | grep php`.

### Expected Result:

- The terminal shows the installed PHP version without error messages.
- All required PHP modules (`mysqlnd`, `gd`, `xml`, `mbstring`, `json`) are listed.

---

## Test 4: TFTP Service Status

### Procedure:

1. Run:

   ```bash
   systemctl status tftp.socket
   systemctl status tftp.service
   ```

### Expected Result:

- Both services are **active (running)**.
- No errors are displayed.

---

## Test 5: TFTP Port Binding (UDP 69 on VLAN 1 only)

### Procedure:

1. Run:

   ```bash
   ss -uln | grep :69
   ```

### Expected Result:

- UDP port **69** is listening on `192.168.102.229` (VLAN 1 IP), **not** on `0.0.0.0`.

---

## Test 6: TFTP Directory and Permissions

### Procedure:

1. Run:

   ```bash
   ls -ld /var/lib/tftpboot
   ls /var/lib/tftpboot
   ```

### Expected Result:

- Directory exists with permissions `drwxrwxrwx`.
- Contains: router/switch config files, `pxelinux.cfg/`, `images/`.

---

## Test 7: Local TFTP File Retrieval

### Procedure:

1. On the web-tftp server, run:

   ```bash
   tftp 192.168.102.229
   ```

2. Inside TFTP prompt:

   ```
   get router_config.txt
   ```

### Expected Result:

- File is downloaded successfully.
- No timeout or access errors.

---

## Test 8: Firewall Zones and Services

### Procedure:

1. Run:

   ```bash
   sudo firewall-cmd --zone=public --list-all
   sudo firewall-cmd --zone=internal --list-all
   ```

### Expected Result:

- **public zone** (enp0s8): services include `http`, `https`, `ssh`. Interface: `enp0s8`.
- **internal zone** (enp0s8.1): services include `tftp`. Interface: `enp0s8.1`.

---

## Test 9: IP Forwarding Disabled

### Procedure:

1. Run:

   ```bash
   sysctl net.ipv4.ip_forward
   ```

### Expected Result:

- `net.ipv4.ip_forward = 0`.

---

## Test 10: SELinux Status, Policies, and File Contexts

### Procedure:

1. Run `sestatus`.
2. Run `getsebool httpd_can_network_connect_db`.
3. Run `getsebool tftp_home_dir`.
4. Run `ls -laZ /var/www/html/`.

### Expected Result:

- SELinux status is `enabled`, current mode is `enforcing`.
- `httpd_can_network_connect_db --> on`.
- `tftp_home_dir --> on`.
- Web files have context `httpd_sys_content_t`; `wp-content` has `httpd_sys_rw_content_t`.

---

## Test 11: WordPress Installation and Configuration

### Procedure:

1. Check WordPress files: `ls /var/www/html/`.
2. Check config ownership: `ls -l /var/www/html/wp-config.php`.
3. Navigate to `https://www.g02-syndus.internal` in a browser.

### Expected Result:

- `/var/www/html/` contains WordPress core files.
- All files owned by `apache:apache` with `755` permissions.
- `wp-config.php` exists with correct DB host (`192.168.102.199`).
- Website loads in browser without database or permission errors.

---

<!-- ## Test 12: PXE Boot Files Present

### Procedure:

1. Run:

   ```bash
   ls /var/lib/tftpboot/images/
   ls /var/lib/tftpboot/pxelinux.cfg/default
   ```

### Expected Result:

- `vmlinuz` and `initrd.img` exist in `images/`.
- `pxelinux.cfg/default` exists and contains the boot menu.

--- -->

## Test 13: Router Backup to TFTP

### Procedure:

1. On the router CLI:

   ```
   copy running-config tftp
   ```

2. Enter TFTP server IP: `192.168.102.229`
3. Enter a filename.

### Expected Result:

- Configuration is successfully uploaded to the TFTP server.

---

## Test 14: Restore Configuration from TFTP

### Procedure:

1. On the router CLI:

   ```
   copy tftp running-config
   ```

### Expected Result:

- Configuration is successfully restored.
- No transfer errors.

---

## Conclusion

- [ ] Web-TFTP server fully operational
- [ ] Web-TFTP server partially operational
- [ ] Web-TFTP server not operational
