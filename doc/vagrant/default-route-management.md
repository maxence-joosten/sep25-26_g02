# Default Route Management

This document describes the scripts that handle default routing behavior across VMs in the Vagrant environment.

## Overview

When using Vagrant with multiple network interfaces, conflicting default routes can cause connectivity issues or unintended routing behavior. These scripts provide automated and manual control over which interface becomes the default route.

## Components

### 1. `vagrant-fix.sh`

**Location:** `src/vagrant/provisioning/vagrant-fix.sh`

Global provisioning script that runs on every VM during `vagrant provision`. It is registered in the `Vagrantfile` and executes after VM-specific provisioning scripts.

**Responsibilities:**

- Installs the NetworkManager dispatcher script.
- Installs the `def-route` utility command.
- Installs bash completion for `def-route`.
- Idempotently adds bash completion sourcing to `/home/vagrant/.bashrc`.
- Cleans up duplicate NAT default routes.

**When it runs:**

- During `vagrant provision <vm-name>`.
- After host-specific scripts (e.g., `reverse-proxy.sh`, `web.sh`).

### 2. `99-fix-routes` (NetworkManager Dispatcher)

**Location:** `src/vagrant/provisioning/files/vagrant-fix/99-fix-routes`

A NetworkManager dispatcher script that automatically adjusts route metrics when NetworkManager emits events.

**What it does:**

- Detects when a `default via 10.0.2.2` (NAT) route appears with metric ≤ 101.
- Automatically raises that route's metric to 250 (lower priority).
- Consolidates duplicate NAT routes into a single entry.
- Runs on NetworkManager events: `up`, `dhcp4-change`, `connectivity-change`, `reapply`, `vpn-up`.

**Why it's needed:**

- Vagrant's NAT adapter (`10.0.2.2`) should not monopolize the default route in multi-network VMs.
- Lab/project networks (e.g., `192.168.102.x`) should take precedence for internal traffic.

**How to trigger it manually:**

```bash
sudo nmcli device reapply enp0s3
```

### 3. `def-route` Utility Command

**Location:** `src/vagrant/provisioning/files/vagrant-fix/def-route`

Interactive utility to switch default route priority between NAT and bridge interfaces.

**Usage:**

```bash
sudo def-route nat      # Prioritize NAT (10.0.2.2/enp0s3) for internet
sudo def-route bridge   # Prioritize bridge (enp0s8) for lab/project traffic
```

**What each mode does:**

- `nat`: Sets NAT route metric **100** (primary), bridge fallback metric **200**.
- `bridge`: Sets bridge route metric **100** (primary), NAT fallback metric **200**.

**How it works:**

1. Discovers the bridge gateway automatically on `enp0s8`.
2. Deletes all conflicting routes safely (idempotent, no duplicates).
3. Re-adds both default routes with appropriate metrics.
4. Displays final route configuration.

**Example output:**

```
$ sudo def-route nat
Setting NAT (enp0s3) as primary default route...
Done. Default via NAT (metric 100), bridge fallback (metric 200)
default via 10.0.2.2 dev enp0s3 metric 100
default via 192.168.102.209 dev enp0s8 metric 200
```

### 4. `def-route.bash-completion`

**Location:** `src/vagrant/provisioning/files/vagrant-fix/def-route.bash-completion`

Bash completion script for the `def-route` command.

**Provides tab-completion suggestions:**

```bash
$ def-route <TAB>
bridge  nat
```

**Installed to:** `/etc/bash_completion.d/def-route`

**Sourced in:** `/home/vagrant/.bashrc` (added idempotently by `vagrant-fix.sh`)

## Typical Usage Scenarios

### Scenario 1: Internet Access Needed

If you need package downloads, updates, or external connectivity during provisioning:

```bash
vagrant ssh reverse-proxy
def-route nat
ping 1.1.1.1  # Should reach Cloudflare's DNS
```

### Scenario 2: Lab/Hardware Testing

If testing hardware simulation or internal project networking:

```bash
vagrant ssh reverse-proxy
def-route bridge
ping 192.168.102.217  # Should reach internal lab infrastructure
```

### Scenario 3: Manual Route Inspection

To see which interface is currently preferred:

```bash
ip -4 route show default
ip route get 1.1.1.1          # Shows chosen route for external IP
ip route get 192.168.102.xxx  # Shows chosen route for internal IP (replace with default gateway)
```

## Testing

A complete test plan is available in `doc/testing/testplan-default-route.md`.

Key tests include:

- Installation verification.
- Idempotent bash completion addition.
- Route metric changes with `def-route nat` and `def-route bridge`.
- Duplicate prevention on repeated runs.
- Dispatcher behavior after `nmcli device reapply`.
- Connectivity in both modes.

## Troubleshooting

**Problem:** Routes not changing after `def-route nat` or `def-route bridge`.

_Solution:_

1. Check that `sudo` permissions work: `sudo ip route show default`.
2. Verify the bridge gateway is reachable: `ping $(ip -4 route show dev enp0s8 | sed -n 's/.*via \([^ ]*\).*/\1/p' | head -1)`.
3. Manually trigger if needed: `sudo nmcli device reapply enp0s3`.

**Problem:** Provisioning fails with "RTNETLINK answers: No such process".

_Solution:_

- This is a transient NetworkManager state issue.
- Re-run `vagrant provision <vm>` — the script was made fault-tolerant in later versions.

**Problem:** Bash completion not working.

_Solution:_

1. Verify it was installed: `ls -la /etc/bash_completion.d/def-route`.
2. Re-source bashrc: `source ~/.bashrc`.
3. Or re-provision: `vagrant provision <vm>`.

## Implementation Notes

- **Metrics used:** NAT defaults to 100 or 250 depending on mode; bridge defaults to 100 or 200.
- **Dynamic gateway discovery:** `def-route` discovers bridge gateway from `enp0s8` automatically, so it works across all VMs regardless of their specific VLAN/gateway.
- **Idempotent design:** All scripts can run repeatedly without accumulating duplicate routes or bashrc entries.
