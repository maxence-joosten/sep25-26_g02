# Webserver Documentation: Apache & WordPress Frontend

## 1. Role & Function

This server acts as the **Frontend Application Server**, hosting a WordPress environment on an Apache (`httpd`) webserver. 

- **Application Hosting:** Serves the WordPress core files, themes, and plugins via PHP.
- **Remote Database Connection:** Designed to operate as a decoupled frontend, querying a dedicated, remote MariaDB/MySQL database rather than hosting it locally.
- **Security & Access:** Secured via firewalld (HTTP/HTTPS) and strictly confined using SELinux file contexts and network booleans.

---

## 2. Infrastructure Overview


### Network Mapping

| Service Name | Internal IP / Host | Port | Role |
| :--- | :--- | :--- | :--- |
| **Local Webserver** | `localhost` | 80, 443 | Apache Web Frontend |
| **Remote Database** | `192.168.102.195` | 3306 | WordPress Backend DB |

### Security Hardening

- **Firewall:** Only ports `80/tcp` (http) and `443/tcp` (https) are permitted through `firewalld`.
- **SELinux Boolean:** `httpd_can_network_connect_db` is enabled to allow Apache to communicate with the remote database at `.195`.
- **SELinux Contexts:**
  - Base web directory (`/var/www/html`): `httpd_sys_content_t` (Read-only for Apache).
  - Uploads/Content directory (`/var/www/html/wp-content`): `httpd_sys_rw_content_t` (Read/Write for Apache).
- **Ownership:** All web files are strictly owned by the `apache:apache` user and group with `755` permissions.

---

## 3. Deployment & Setup

### Initial Provisioning

The server is automatically provisioned via a Bash script (`/vagrant/provisioning/`) upon booting the environment. 

1. **System Preparation:** Enables EPEL repository and updates core packages.
2. **Dependency Installation:** Installs Apache (`httpd`), PHP, required PHP extensions (`mysqlnd`, `gd`, `xml`, `mbstring`, `json`), and utilities (`tar`, `wget`).
3. **Application Setup:** Downloads the latest WordPress release, extracts it to the document root, and applies the necessary configurations.

---

## 4. Configuration Details

### WordPress (`wp-config.php`)

During provisioning, the base `wp-config-sample.php` is copied and modified with the following predefined environment variables:

- **Database Name:** `wordpress_db`
- **Database User:** `wp_user`
- **Database Password:** `password`
- **Database Host:** `192.168.102.195`

### File Locations

- **Document Root:** `/var/www/html/`
- **Configuration File:** `/var/www/html/wp-config.php`
- **Provisioning Scripts:** `/vagrant/provisioning/`

---

## 5. Maintenance & Troubleshooting

### Common Commands

| Task | Command |
| :--- | :--- |
| **Check Apache Status** | `sudo systemctl status httpd` |
| **Restart Apache** | `sudo systemctl restart httpd` |
| **View Error Logs** | `sudo tail -f /var/log/httpd/error_log` |
| **View Access Logs** | `sudo tail -f /var/log/httpd/access_log` |

### Troubleshooting

- **Database Connection Errors:** If WordPress shows an "Error establishing a database connection," verify that the remote database at `192.168.102.195` is online, accepting remote connections, and that the `httpd_can_network_connect_db` SELinux boolean is active (`getsebool httpd_can_network_connect_db`).
