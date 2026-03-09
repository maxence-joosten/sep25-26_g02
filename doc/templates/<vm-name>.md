# Network Documentation: Reverse Proxy & Backend Services

## 1. Role & Function

- rol of server

---

## 2. Infrastructure Overview

### Network Mapping

| Service Name | External FQDN | Internal IP | Port |
| :----------- | :------------ | :---------- | :--- |
|              |               |             |      |

### Security Hardening

- explenation about how

---

## 3. Deployment & Setup

### Initial Provisioning

Navigate to the project root and start the Vagrant environment:

```bash
cd src/vagrant
vagrant up <name>

```

### Network Switch (Physical Hardware Testing)

When moving to physical hardware, Adapter 2 must be changed from `host-only` to `bridged`.

**Option A: VirtualBox GUI**

1. Select VM -> Settings (`Ctrl+S`).
2. Go to **Network** -> **Adapter 2**.
3. Change "Attached to" to **Bridged Adapter**.
4. Select the physical network card under **Name**.

**Option B: Command Line (VBoxManage)**

```bash
# Get VM Name: VBoxManage list vms
# Get Interface: VBoxManage list bridgedifs
VBoxManage modifyvm "VM Name" --nic2 bridged --bridgeadapter2 "Your Physical Interface Name"

```

---

## 4. Configuration Details

### Vagrant host config

- In `src/vagrant/vagrant-hosts.yml`

```yml

```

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
