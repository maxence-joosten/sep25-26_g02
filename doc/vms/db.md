# Database Documentation: MariaDB Backend

## 1. Role & Function

This server acts as the **Backend Database Server**, providing a dedicated MariaDB environment for the WordPress frontend.

- **Data Storage:** Stores all dynamic content, user data, and site configurations for the WordPress installation.
- **Isolated Environment:** Decoupled from the web application, running on its own dedicated host to improve performance and security.
- **Strict Access Control:** Network and database-level rules ensure that only the authorized webserver can establish a connection.

---

## 2. Infrastructure Overview



### Network Mapping

| Service Name | Internal IP / Host | Port | Role |
| :--- | :--- | :--- | :--- |
| **Local Database** | `localhost` | 3306 | MariaDB Backend |
| **Web Frontend** | `192.168.102.194` | N/A | Authorized Client |

### Security Hardening

- **Firewall:** A rich rule is configured in `firewalld` to explicitly accept TCP traffic on port `3306` **only** from the Web Frontend IP (`192.168.102.194`). All other external traffic to 3306 is dropped.
- **Database User Restriction:** The WordPress database user (`wp_user`) is locked down to authenticate only from the `.194` IP address.
- **MySQL Secure Installation Equivalent:** - Root password is explicitly set.
  - Anonymous users are removed.
  - Remote root login is disabled.
  - Default `test` database is dropped.

---

## 3. Deployment & Setup

### Initial Provisioning

The server is automatically provisioned via a Bash script (`/vagrant/provisioning/`) upon booting the environment.

1. **System Preparation:** Enables the EPEL repository and updates core packages.
2. **Dependency Installation:** Installs the core `mariadb-server` package.
3. **Service Activation:** Enables and starts the MariaDB service.
4. **Security & Configuration:** Applies network firewall rules and executes automated SQL commands to secure the root account and prepare the WordPress database schema.

---

## 4. Configuration Details

### Database Credentials & Schema

During provisioning, the automated SQL payload configures the following:

- **Database Name:** `wordpress_db`
- **Application User:** `wp_user`@`192.168.102.194`
- **Application Password:** `password`
- **Root Password:** `root_secure_password`

### Access Control Logic

The database operates on a zero-trust network model. If the Webserver (`.194`) changes its IP, both the `firewalld` rich rule and the MariaDB `GRANT` privileges must be updated to reflect the new IP address, otherwise the connection will be refused.

---

## 5. Maintenance & Troubleshooting

### Common Commands

| Task | Command |
| :--- | :--- |
| **Check MariaDB Status** | `sudo systemctl status mariadb` |
| **Restart MariaDB** | `sudo systemctl restart mariadb` |
| **Check Firewall Rules** | `sudo firewall-cmd --list-rich-rules` |

