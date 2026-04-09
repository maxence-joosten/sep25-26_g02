# Database Documentation: High Availability MariaDB Galera Cluster

## 1. Role & Function

This backend architecture replaces the single-node database with a **High Availability (HA) Database Cluster**, ensuring maximum uptime, redundancy, and load distribution for the WordPress frontend.

- **Data Redundancy:** Utilizes a 3-node MariaDB Galera Cluster with synchronous replication. Data written to any node is instantly replicated to all others.
- **Load Balancing & Failover:** An HAProxy instance acts as the single point of entry. It distributes database queries across healthy nodes and automatically reroutes traffic if a node fails.

---

## 2. Infrastructure Overview

### Network Mapping

| Service Name | Internal IP | Port | Role |
| :--- | :--- | :--- | :--- |
| **HAProxy Load Balancer** | `192.168.102.195` | 3306 | Traffic distributor & Failover manager |
| **Galera Node 1 (Primary)** | `192.168.102.200` | 3306, 4567, 4568, 4444 | Database replica / Bootstrap node |
| **Galera Node 2** | `192.168.102.201` | 3306, 4567, 4568, 4444 | Database replica |
| **Galera Node 3** | `192.168.102.202` | 3306, 4567, 4568, 4444 | Database replica |

*(Note: The HAProxy Load Balancer inherits the original single DB IP (.195) to act as a drop-in replacement. Ports 4567, 4568, and 4444 are specifically required for Galera cluster communication and state transfer via rsync).*

### Security Hardening

- **Load Balancer Isolation:** The Web Frontend (`.194`) only communicates with the HAProxy Load Balancer (`.195`). It has no direct access to the individual database nodes.
- **Node-Level Firewalls:** The Galera nodes enforce rich rules to only accept MySQL queries (3306) routed through the HAProxy IP (`.195`).
- **Database User Restriction:** The WordPress database user (`wp_user`) is locked down to authenticate exclusively from the HAProxy Load Balancer IP (`.195`).

---

## 3. Deployment & Setup

### Initial Provisioning (Bootstrapping)

1. **HAProxy Deployment:** The Load Balancer is provisioned first, configuring the backend server pool and health checks.
2. **Primary Node Bootstrapping:** `Node 1` is provisioned and executed with the `galera_new_cluster` command. This forces the node to declare itself as the cluster leader and initialize the primary database state.
3. **Joining Nodes:** `Node 2` and `Node 3` are provisioned sequentially. They start the standard MariaDB service, detect the existing cluster on the network, and automatically sync the data via State Snapshot Transfer (SST).

---

## 4. Configuration Details

### Database Credentials & Schema

- **Database Name:** `wordpress_db`
- **Application User:** `wp_user`@`192.168.102.195`
- **Application Password:** `password`
- **Root Password:** `root_secure_password`

### HAProxy Load Balancing Logic

The proxy uses the `leastconn` balancing algorithm. This ensures that new database connections are forwarded to the Galera node that currently has the fewest active connections, preventing any single node from being overwhelmed.

