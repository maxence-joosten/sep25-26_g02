# NAT Port Forwarding

## Goal

Expose the reverse proxy in the DMZ to the campus network through the uplink router.

## Router setup

- WAN interface uses a static public address instead of DHCP:
  - R1: 172.22.200.2/16
  - R2: 172.22.200.102/16
- Incoming traffic on ports 80 and 443 is forwarded to the reverse proxy in VLAN 11:
  - DMZ reverse proxy: 192.168.102.210

## NAT rules

- Source NAT is enabled for internal client traffic.
- Static port forwarding is configured for:
  - TCP 80 to 192.168.102.210:80
  - TCP 443 to 192.168.102.210:443

## DNS

The public IP is published as:

- sepgroup02.hogent.be -> 172.22.200.[2,102]

## Verification

Test from the campus network:

- http://sepgroup02.hogent.be
- https://sepgroup02.hogent.be

Expected result: the reverse proxy responds and forwards traffic to the internal web service.
