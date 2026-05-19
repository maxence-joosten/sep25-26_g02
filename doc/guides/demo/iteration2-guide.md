# Sketch Demo

## Setup

### Tuur

> **VLAN 33/1**

Start VMs:
- `cd src/vagrant && vagrant up  web-tftp` (**do first!**)

- Plug in port `t/12`
- Plug console in port `t/8`
- Macbook in port `t/1-5` (for _NAT port forward_)

- Follow [Setup guide](../../architecture/network/setup-network.md)
    - switch configs

### Kobe

> **VLAN 1/11**

Start VMs:
- `cd src/vagrant && vagrant up reverse-proxy`

- Plug in port `t/10`
- Plug console R1 in port `t/6`
- Plug console in port `t/7`

Setup network:
- Wait for tftp to be up
- Follow [Setup guide](../../architecture/network/setup-network.md)
    - router configs

### Maxence

> **VLAN 33**

Start VMs:
- `db-lb`, `db1`, `db2`, `db3`
- `nextcloud`

- Plug in port `t/13`

- do `cd src/vagrant && vagrant up db-lb db1 db2 db3 nextcloud`

### Mauro

> **VLAN 33**

Start VMs:
- `WinServ1`, `WinServ2`, `WinServ3`
- `enterprise-storage`?

- Plug in port `t/14`

- Follow [win-server1 setup](../../architecture/vms/win-server1.md#3-deployment--setup)
- Follow [win-server2 setup](../../architecture/vms/win-server2.md#3-deployment--setup)
- Follow [win-server3 setup](../../architecture/vms/win-server3.md#3-deployment--setup)

- do `cd src/vagrant && vagrant up enterprise-storage`

- setup `iot` (TODO: setup guide?)

### Matthias

> **VLAN 22**

Start VMs:
- `winClient`
- `thin-client`

- Plug in port `t/10`

- Follow [win-client setup](../../architecture/vms/win-client.md#3-deployment--setup)

## Testing

### Network

- [ ] show ACLs
- [ ] show vlan setup
- [ ] ping a server from a different vlan server (rp => web)
    - unplug R1 to show redundancy

### Trunk to bridged tftp

- [ ] show interfaces on `web-tftp` to show isolation

### Reverse Proxy

- [ ] Show hardening via nmap scan (TODO: who)
    - `nmap -sV -p 80,443 192.168.102.236`
    - `nmap -p 80,443 --script http-banner 192.168.102.236`

### Windows server

**From `WinClient`**

- [ ] Show the winserver setting
    - DNS
    - AD-structure
- [ ] display redundacy
    - disconnect winServ1
    - new record on winServ1 -> should also be on 1
- [ ] display trust (?)
    - **On winServ3:** show trust

### Wordpress

- [ ] show that wordpress is working
- [ ] make a post
- [ ] make a comment

#### Redundant db test

- [ ] run db testing script
- show that posts are still available

### Enterprise storage

- [ ] show redundancy
    - disconnect disk
    - not `raid1`
    - `mdstat` to show raid

### Nextcloud

- [ ] Log in with admin account
    - username: `admin`
    - password: `admin`
- [ ] Log in with user from domain via LDAP
    - username: `Kobe`
    - password: `Pass@123`

### NAT port forward

- Plug in device in port 1-5
- Give static ip
    - IP: `192.168.102.2/16`
    - Gateway: `172.22.255.254`
    - DNS: `172.22.128.1`
- Go to `https://sepgroup02.hogent.be`

## Others

### Common 
- Show [main script](../../..//src/vagrant/provisioning/common.sh)
- Show [bashrc](../../../src/vagrant/provisioning/files/common/bashrc)
- Show [bash_aliases](../../../src/vagrant/provisioning/files/common/bash_aliases)

### PXE Boot

- Show thin-client and [script](../../../src/vagrant/provisioning/files/pxeboot/thin-client.sh)
- Show selection screen

### IPv6

- Show extended table
- Show test-branch `ipv6-test`
    - [enviornement file](https://github.com/HoGentTIN/system-engineering-project-25-26-sep2526-g02/blob/ipv6-test/src/vagrant/provisioning/files/common/network.env)
    - [common script](https://github.com/HoGentTIN/system-engineering-project-25-26-sep2526-g02/blob/ipv6-test/src/vagrant/provisioning/common.sh)


### Netbox

- Show [provisioning script](../../../src/vagrant/provisioning/netbox.sh)

