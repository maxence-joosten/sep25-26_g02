# Network Documentation: IoT server

## 1. Role & Function

- IoT server on Raspberry Pi 4 with a Threads/Matter protocol to connent IoT smart devices.
- This is a extention that we proposed ourselves.

## Expantion explenation

---

We think this is a valid proposal because IoT networks are very present in a lot of modern businesses. These allow for smart features to be implemented across the company. From the typical ease-of-use smart lights or blinds, to the security of 'not so high-level' rf-id access, ... These require a good isolation of the normal network, like we will be implementing.
To simulate the smart network, we will be adding a smart light that will react to the network itself. For example, when one of the database nodes goes down, the light will start blinking or change color. This way we will also be showing the monitoring capabilities that comes with a dedicated IoT network. Users and admins will also have access to a dashboard that could display important information for them. The admins will see much more than the users ofcourse.

We will be hosting this on a dedicated Raspberry Pi 4. Meaning that it still goes along with the given extension of hosting one of your existing VMs on a dedicated IoT device (running on ARM architecture).

## 2. Infrastructure Overview

### Network Mapping

| Service Name | Internal IP       | Port | Role |
| :----------- | :---------------- | :--- | :--- |
| HomeAsistant | `192.168.102.206` |      |      |

### Security Hardening

- explenation about how

---

## 3. Deployment & Setup

### Initial Provisioning

-

---

## 4. Configuration Details

### Vagrant host config

### Some service info

- Path, ip's, ports, ...

---

## 5. Maintenance & Troubleshooting

### Common Commands

| Task | Command |
| ---- | ------- |
|      |         |

### Important "Gotchas"

- If thing go wrong, you fix like this.
