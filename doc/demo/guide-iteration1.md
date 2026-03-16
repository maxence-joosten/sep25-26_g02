# Guide Iteration 1

This is a step-by-step guide to setup and test the network for the demo.

## Steps

### 1. Setup the physical network

- Use the [setup guide](../setup-guides/setup-network.md) to do this.

### 2. Everyone sets up their vm's

| Name     | VLAN/VM                                     |
| :------- | :------------------------------------------ |
| Maxence  | VLAN 33: `web`, `db`                        |
| Mauro    | VLAN 33: `windows server` & andere servers? |
| Matthias | VLAN 22: `windows client`                   |
| Kobe     | VLAN 1: `switch`, `router` & `tftp`         |
| Tuur     | VLAN 11: `reverse-proxy`                    |

### 3. Deliverables for iteration 1

#### Switch

1. Can use `tftp` to provision `switch` & `router`
1. Ping `router` from `switch`
1. Ping `8.8.8.8` from `switch`
1. Show `VLANs`

#### Win Server

1. Show that `win server` has no GUI

#### Win Client

1. Show `IP address` with correct _DHCP lease_
2. Ping `8.8.8.8` and `www.belnet.be`
3. Log in as _normal user_ and _administator_
4. Show that _domainusers_ and _administators_ have the correct rights on network shares
5. Show that `Group Policy` is configured correctly so you cannot log in as a specific user <!-- TODO: add what user -->
6. Ping to `reverse-proxy` AND `web`
7. Do a `nslookup` to find _IP address_ by using `g02-syndus.internal`
8. Surf to `www.g02-syndus.internal`
9. Log in on the chosen CMS and make a new post <!-- TODO: wordpress? -->

#### web

1. Show that webserver has no GUI
2. Show that _SELinux_ is active with `sestatus` commando
3. Show the logs of requests `/var/log/httpd/access_log`

#### reverse-proxy

1. Show that webserver has no GUI
2. Show that _SELinux_ is active with `sestatus` commando
3. Show the logs of requests `/var/log/nginx/reverse_access.log`

#### Anyone

1. Do a `nmap` scan on `reverse-proxy`

- `nmap -sV --script http-server-header -p 80,443 192.168.102.210`

### Git

1. Show the testcases that are in the git-repo
