# Sketch Demo

## Setup

### Maxence

> **VLAN 33**

Start VMs:
- `db=lb`, `db1`, `db2`, `db3`
- `nextcloud`

### Mauro

> **VLAN 33**

Start VMs:
- `WinServ1`, `WinServ2`
- `enterprise-storage`?

### Kobe

> **VLAN 1**

Start VMs:
- `reverse-proxy`

Setup network:
- Wait for tftp to be up
- Follow [Setup guide](../network/setup-network.md)
    - router configs

### Matthias

> **VLAN 22**

Start VMs:
- `winClient`

### Tuur

> **VLAN 11**

Start VMs:
- `web-tftp` (**do first!**)

- Follow [Setup guide](../network/setup-network.md)
    - switch configs

## Testing

### Windows server

**From `WinClient`**

- [ ] Show the winserver setting
    - DNS
    - ...

### Wordpress

- [ ] show that wordpress is working
- [ ] make a post
- [ ] make a comment

#### Redundant db test

- [ ] run db testing script
- show that posts are still available

### Nextcloud

- [ ] Log in with admin account
    - username: `admin`
    - password: `admin`
- [ ] Log in with user from domain via LDAP
    - username: `Kobe`
    - password: `Pass@123`

