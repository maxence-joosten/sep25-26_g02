# TFTP Server Test Plan

**Author(s):** Kobe Tollenaere
**Date:** 19/03/2026
**Version:** 1.0

---

## Overview of the Test Environment

This test plan validates the correct operation of a TFTP server configured using:

* `tftp-server` (systemd socket-based)
* Directory: `/var/lib/tftpboot`
* Configuration files:

  * `router_config_safe.txt`
  * `switch_config.txt`
* SELinux enabled
* Firewall disabled

---

## Test 1: TFTP Service Status

### Procedure:

1. Open a terminal on the TFTP server.
2. Execute:

   ```bash
   systemctl status tftp.socket
   systemctl status tftp.service
   ```

### Expected Result:

* Both services are **active (running)**.
* No errors are displayed.

---

## Test 2: TFTP Port Availability (UDP 69)

### Procedure:

1. Execute:

   ```bash
   ss -uln | grep :69
   ```

### Expected Result:

* UDP port **69** is listening.

---

## Test 3: TFTP Directory and Permissions

### Procedure:

1. Execute:

   ```bash
   ls -ld /var/lib/tftpboot
   ```

### Expected Result:

* Directory exists.
* Permissions are:

  ```bash
  drwxrwxrwx
  ```
* Path is accessible.

---

## Test 4: Configuration Files Presence

### Procedure:

1. Execute:

   ```bash
   ls /var/lib/tftpboot
   ```

### Expected Result:

* The following files exist:

  * `router_config_safe.txt`
  * `switch_config.txt`

---

## Test 5: Local TFTP File Retrieval

### Procedure:

1. On the TFTP server, execute:

   ```bash
   tftp localhost
   ```
2. Inside TFTP prompt:

   ```
   get router_config_safe.txt
   ```

### Expected Result:

* File is downloaded successfully.
* No timeout or access errors.

---


## Test 6: SELinux Configuration

### Procedure:

1. Execute:

   ```bash
   getenforce
   getsebool tftp_home_dir
   ```

### Expected Result:

* SELinux is **Enforcing**
* `tftp_home_dir --> on`

---

## Test 7: Router Backup to TFTP

### Procedure:

1. On the router CLI:

   ```bash
   copy running-config tftp
   ```
2. Enter:

   * TFTP server IP
   * Filename

### Expected Result:

* Configuration is successfully uploaded to the TFTP server.

---

## Test 8: Restore Configuration from TFTP

### Procedure:

1. On the router CLI:

   ```bash
   copy tftp running-config
   ```

### Expected Result:

* Configuration is successfully restored.
* No transfer errors.

---

## Conclusion

* [ ] TFTP server fully operational
* [ ] TFTP server partially operational
* [ ] TFTP server not operational

---

## Optional Improvements (Recommended)

* Add logging verification (`journalctl -u tftp`)
* Test with firewall enabled (UDP 69 open)
* Restrict permissions (avoid `777` in production)
