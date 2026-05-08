# System Engineering Project - Source Code

This directory contains the automation and configuration logic for the entire infrastructure. The project is split into three main functional areas:

## [local-setup](./local-setup/)
**Purpose:** Simulation environment for local testing without physical Cisco hardware.
- Contains a Debian-based simulation of the router and client.
- Useful for rapid iteration on Linux backend services and initial Active Directory integration.

## [vagrant](./vagrant/)
**Purpose:** Core Linux infrastructure and production-ready server automation.
- Data-driven setup using `vagrant-hosts.yml`.
- Includes all Linux-based services: Web, Database (HA Cluster), Reverse Proxy, Nextcloud, and TFTP.

## [windows](./windows/)
**Purpose:** Active Directory and Windows Server environment.
- PowerShell scripts for automated VM creation and promotion to Domain Controller.
- Manages two forests: `g02-syndus.internal` and `g02-nexus.internal`.

---

### Getting Started
1. **Choose your environment:** Use `local-setup` for quick logic tests or `vagrant` for full infrastructure deployment.
2. **Follow the sequence:** Refer to the READMEs in each subdirectory for specific provisioning orders.
