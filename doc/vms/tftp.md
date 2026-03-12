# Network Documentation: TFTP Configuration Server

## 1. Role & Function

This server acts as a **TFTP Configuration Server** used to store and
distribute configuration files for network devices such as routers and
switches.

-   **Configuration Backup:** Stores `.txt` configuration files exported
    from Cisco routers and switches.
-   **Configuration Restore:** Allows network devices to retrieve
    configuration files during deployment or recovery.
-   **Lightweight File Transfer:** Uses the TFTP protocol (UDP port 69)
    which is simple and commonly supported by networking hardware.

Because TFTP does not provide authentication or encryption, it is
typically used **only inside trusted internal networks**.

------------------------------------------------------------------------

## 2. Infrastructure Overview

### Network Mapping

  -----------------------------------------------------------------------
  Service Name            Path                    Role
  ----------------------- ----------------------- -----------------------
  **TFTP Root Directory** `/var/lib/tftpboot`     Stores device
                                                  configuration files

  **Shared Vagrant        `/vagrant/cisco`        Source of router/switch
  Folder**                                        config files

  **TFTP Service**        `tftp.service`          Handles TFTP requests

  **TFTP Socket**         `tftp.socket`           Listens on UDP port 69
  -----------------------------------------------------------------------

### Security Configuration

-   **SELinux:** Enabled and configured to allow TFTP access to the
    directory.
-   **Firewall:** `firewalld` is stopped in the provisioning script to
    simplify connectivity in the lab environment.
-   **Permissions:** TFTP directory is set to `777` to allow read/write
    access for network devices.

------------------------------------------------------------------------

## 3. Deployment & Provisioning

### Initial Provisioning

The server is automatically provisioned using a **Bash script** when the
Vagrant machine boots.

Provisioning performs the following steps:

1.  **System Preparation**
    -   SELinux enforcing mode is enabled.
2.  **Package Installation**

``` bash
dnf install -y tftp-server tftp
```

This installs:

-   `tftp-server` → TFTP daemon (`in.tftpd`)
-   `tftp` → client tool for testing transfers

3.  **Service Configuration**

Systemd service files are copied and modified:

    /etc/systemd/system/tftp.service
    /etc/systemd/system/tftp.socket

The TFTP daemon is started with:

    /usr/sbin/in.tftpd -c -p -s /var/lib/tftpboot

Options explained:

  Option   Meaning
  -------- ---------------------------------------------
  `-c`     Allows new files to be created
  `-p`     Enables permission checks
  `-s`     Restricts access to the TFTP root directory

------------------------------------------------------------------------

## 4. Configuration Details

### TFTP Root Directory

All files served by the TFTP server are located in:

    /var/lib/tftpboot

The provisioning script creates the directory and assigns open
permissions:

``` bash
mkdir -p /var/lib/tftpboot
chmod 777 /var/lib/tftpboot
```

### SELinux Configuration

To allow TFTP to access the directory while **SELinux is enforcing**,
the following settings are applied:

``` bash
setsebool -P tftp_home_dir 1
restorecon -R /var/lib/tftpboot
```

This allows the TFTP service to read and write files in the TFTP
directory.

### Configuration File Import

Router and switch configuration files are automatically copied from the
shared Vagrant folder:

    /vagrant/cisco

Example provisioning logic:

``` bash
cp /vagrant/cisco/*.txt /var/lib/tftpboot/
```

This allows network devices to immediately download their configuration
files after provisioning.

------------------------------------------------------------------------

## 5. Service Management

### Starting the TFTP Service

``` bash
sudo systemctl start tftp
```

### Enable Service at Boot

``` bash
sudo systemctl enable tftp.socket
sudo systemctl enable tftp.service
```

### Check Service Status

``` bash
systemctl status tftp.socket
```

------------------------------------------------------------------------

## 6. Maintenance & Troubleshooting

### Common Commands

  Task                    Command
  ----------------------- --------------------------------
  **Check TFTP Status**   `systemctl status tftp`
  **Restart TFTP**        `sudo systemctl restart tftp`
  **Reload systemd**      `sudo systemctl daemon-reload`
  **List TFTP Files**     `ls /var/lib/tftpboot`

### Testing TFTP Connectivity

From another host or network device:

``` bash
copy tftp: running-config
Address or name of remote host []? <server-ip>
Source filename []? filename.txt
Destination filename []? running-config
```

Example:

``` bash
copy tftp: running-config
Address or name of remote host []? 192.168.102.219
Source filename []? router_config.txt
Destination filename []? running-config
```

### Troubleshooting

**Files cannot be downloaded**

Check if the file exists and permissions:

    ls -l /var/lib/tftpboot

**TFTP service not responding**

Check socket status:

    systemctl status tftp.socket

**SELinux blocking access**

Verify SELinux booleans:

    getsebool tftp_home_dir

**Configuration files missing**

Ensure the shared folder exists:

    ls /vagrant/cisco
