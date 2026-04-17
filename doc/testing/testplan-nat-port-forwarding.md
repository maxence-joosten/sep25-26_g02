# Testplan

- Test plan author: Tuur Lammens
- Test plan target machine: R1 and R2

## Test: WAN interface uses the required static public IP

Test procedure:

1. Open the router console.
2. Run `show ip interface brief`.
3. Check the WAN interface on both routers.

Expected result:

- R1 uses `172.22.200.2/16` on `g0/0/0`.
- R2 uses `172.22.200.102/16` on `g0/0/0`.
- The WAN interface is `up/up` and configured as `ip nat outside`.

Result:

## Test: NAT overload is enabled for internal traffic

Test procedure:

1. From a client in VLAN 22, open a website or run a curl request to an external host.
2. On the active router, run `show ip nat translations`.

Expected result:

- NAT translations are created for internal client traffic.
- The internal VLAN 22 address is translated to the router WAN address.

Result:

## Test: Reverse proxy is reachable through the public address

Test procedure:

1. From a client in the campus network, open the public router address in a browser.
2. Use the public IP directly if DNS is not yet available.

Expected result:

- `172.22.200.2` reaches R1.
- `172.22.200.102` reaches R2 when that router is active.
- The request ends up on the reverse proxy and not on the router itself.

Result:

## Test: DNS entry resolves to the public IP

Test procedure:

1. From a client in the campus network, run `nslookup sepgroup0X.hogent.be`.
2. Compare the returned address with the configured WAN address.

Expected result:

- `sepgroup0X.hogent.be` resolves to the public WAN IP used for port forwarding.
- The returned address matches the router that is currently active.

Result:

## Test: Forwarding survives failover on the backup router

Test procedure:

1. Disable or disconnect the primary router WAN link.
2. Repeat the browser test for `https://sepgroup0X.hogent.be`.
3. Check `show ip nat translations` on the backup router.

Expected result:

- Traffic is forwarded by the backup router after failover.
- The reverse proxy remains reachable from the campus network.
- The service keeps working after the active router changes.

Result:
