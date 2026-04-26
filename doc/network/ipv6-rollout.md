# IPv6 Rollout Status

This page summarizes the current IPv6 implementation status across routing, switching, Linux servers, and Windows AD DNS.

## Scope Implemented

- Dual-stack routers (R1/R2) with IPv6 enabled on WAN and all VLAN subinterfaces.
- IPv6 first-hop redundancy via HSRP virtual gateways (`::1`) on VLAN 1, 11, 22 and 33.
- IPv4 DHCP split scope on VLAN 22 for router redundancy.
- Stateless DHCPv6 on VLAN 22 (`SLAAC + DHCPv6 options`) for DNS/domain distribution.
- Layer-2 IPv6 management/security extras on the switch:
  - IPv6 management SVI on VLAN 1
  - RA Guard and DHCPv6 Guard policies on access/trunk ports
- Windows DNS scripts updated with valid IPv6 (`AAAA`) records for key hosts.

## Router Notes

Reference configs:

- `src/vagrant/cisco/router_r1.txt`
- `src/vagrant/cisco/router_r2.txt`

Current behavior:

- `ipv6 unicast-routing` is enabled.
- Default IPv6 route points to ISP: `::/0 -> 2001:470:5269:02ff::1`.
- HSRP IPv6 virtual gateways are active per VLAN (`...::1`).
- VLAN 22 uses `ipv6 nd other-config-flag` with `ipv6 dhcp server EMPLOYEES_STATELESS`.

## Switch Notes

Reference config:

- `src/vagrant/cisco/switch_config.txt`

Current behavior:

- IPv6 management configured on `interface vlan 1`.
- `ipv6 default-gateway` configured.
- RA Guard and DHCPv6 Guard policies attached to host-facing and trusted trunk ports.

## Windows DNS Notes

Reference scripts:

- `src/windows/server1/server1-2.ps1`
- `src/windows/server3/server3-2.ps1`

Current behavior:

- Dual-stack conditional forwarders are configured.
- DNS host records include valid `AAAA` values:
  - `server1 -> 2001:470:5269:0221::196`
  - `db -> 2001:470:5269:0221::199`
  - `web -> 2001:470:5269:0221::203`
  - `server3 -> 2001:470:5269:0221::198`

## Validation Checklist

Use this quick check after deployment:

1. Routers
   - `show ipv6 interface brief`
   - `show standby brief`
   - `show ipv6 route`
2. Clients/servers
   - verify default gateway uses VLAN VIP (`...::1`)
   - `nslookup` returns both A and AAAA where expected
3. End-to-end
   - IPv4 and IPv6 name resolution
   - inter-VLAN ping over IPv6
   - internet IPv6 reachability (if upstream route is available)

## Open Items

- IPv6 ACL policy parity with existing IPv4 ACLs should still be added on routers.
- Optional: add IPv6 reverse (`ip6.arpa`) zones if reverse lookup is required for auditing.