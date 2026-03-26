# Default Route Switching script

By default, the NAT connection is set to `never-default`. This is to remove any confusion during hardware testing. But that comes with the issue that there is no internet connection when testing locally.  
This script is created to easily fix this. It switches what de default gateway of the server is set to.

## Usage

> **Must be run as `sudo`!**

```
Usage: sudo def-route {nat|bridge}

  nat    - Prioritize NAT (10.0.2.2/enp0s3) as default route
  bridge - Prioritize bridge (192.168.102.193/enp0s8) as default route
```

## How it works

When you run def-route with either nat or bridge:

- The script updates NetworkManager settings so only the selected interface is allowed to be the default route.
- It removes any existing default routes for both interfaces.
- It then adds new default routes, giving the chosen interface a lower metric (higher priority) and the other a higher metric (lower priority).
- This ensures outgoing network traffic uses your selected interface by default, with the other as a fallback if needed.

The script uses nmcli to update connection profiles and ip route to manage the routing table.

