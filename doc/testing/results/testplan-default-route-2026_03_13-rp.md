# Testplan - Default Route Scripts

- Test plan author(s): Tuur Lammens
- Test plan executer: Tuur Lammens
- VM: reverse-proxy
- Date test: yyy-mm-dd

## Scope

This test plan validates these scripts:

1. `src/vagrant/provisioning/files/vagrant-fix/99-fix-routes`
2. `src/vagrant/provisioning/files/vagrant-fix/def-route`
3. Installation via `src/vagrant/provisioning/vagrant-fix.sh`

> [!info] repeat dit script voor al de vms

## Preconditions

1. The VM is running, for example `reverse-proxy`.
2. Provisioning has been executed: `vagrant provision reverse-proxy`.
3. Tests are executed inside the VM via `vagrant ssh reverse-proxy`.

## Test: Scripts are installed correctly

Test procedure:

1. Run: `ls -l /etc/NetworkManager/dispatcher.d/99-fix-routes`
2. Run: `ls -l /usr/local/bin/def-route`
3. Run: `ls -l /etc/bash_completion.d/def-route`

Expected result:

1. All files exist.
2. `99-fix-routes` and `def-route` are executable (`-rwxr-xr-x`).
3. The completion file exists with read permissions (`-rw-r--r--`).

Result:

- success

## Test: Bash completion is added idempotently

Test procedure:

1. Run: `grep -n "bash_completion.d/def-route" /home/vagrant/.bashrc`
2. Run `vagrant provision reverse-proxy` again.
3. Run step 1 again.

Expected result:

1. The completion line exists in `.bashrc`.
2. After provisioning again, that line still appears exactly once.

Result:

- success

## Test: `def-route nat` sets NAT as primary default route

Test procedure:

1. Run: `def-route nat`
2. Run: `ip -4 route show default`
3. Run: `ip route get 1.1.1.1`

Expected result:

1. There are exactly 2 default routes: one via `10.0.2.2` on `enp0s3` and one via the bridge gateway on `enp0s8`.
2. The NAT route (`10.0.2.2`) has a lower metric than the bridge route.
3. `ip route get 1.1.1.1` selects `via 10.0.2.2 dev enp0s3`.

Result:

- success

## Test: `def-route bridge` sets bridge as primary default route

Test procedure:

1. Run: `def-route bridge`
2. Run: `ip -4 route show default`
3. Run: `ip route get 1.1.1.1`

Expected result:

1. There are exactly 2 default routes: bridge + NAT fallback.
2. The bridge route on `enp0s8` has a lower metric than the NAT route.
3. `ip route get 1.1.1.1` selects the bridge gateway on `enp0s8`.

Result:

- success

## Test: `def-route` does not create duplicates

Test procedure:

1. Run: `def-route nat`
2. Run again: `def-route nat`
3. Run: `ip -4 route show default | wc -l`
4. Repeat the same steps for `bridge`.

Expected result:

1. The number of default routes remains `2`.
2. No extra default routes are added on repeated runs.

Result:

- success

## Test: Dispatcher corrects NAT metric after NM event

Test procedure:

1. Manually set an incorrect NAT metric: `sudo ip -4 route replace default via 10.0.2.2 dev enp0s3 metric 50`
2. Check temporarily: `ip -4 route show default`
3. Trigger an event: `sudo nmcli device reapply enp0s3`
4. Check again: `ip -4 route show default`

Expected result:

1. After step 1, NAT may temporarily have too low a metric.
2. After step 3, the dispatcher corrects the NAT route to metric `250` (or higher than `101` according to policy).
3. At most 1 NAT default route remains.

Result:

- success

## Test: Expected connectivity in both modes

Test procedure:

1. Run: `def-route nat`
2. Test internet: `ping -c 3 1.1.1.1`
3. Run: `def-route bridge`
4. Test internal gateway: `ping -c 3 $(ip -4 route show default dev enp0s8 | sed -n 's/default via \([^ ]*\).*/\1/p' | head -1)`

Expected result:

1. In `nat` mode, internet ping normally succeeds.
2. In `bridge` mode, the internal gateway remains reachable.
3. A failing internet ping in `bridge` mode is acceptable if the bridge gateway has no upstream internet.

Result:

- success

## Test: Test switching between 'host-only' and 'bridge' adapter in VirtualBox GUI

This test must be performed manually using the VirtualBox GUI to change network adapter settings while monitoring route changes in real-time.

**Prerequisites:**

1. The VM is running in VirtualBox (not through Vagrant SSH).
2. Open a terminal in the VM (or via SSH) and run the route monitor.
3. Have VirtualBox Settings accessible (or pause to modify adapter settings).

Test procedure:

1. Inside the VM, run: `watch -n 1 ip r`
   - This displays the routing table, refreshing every 1 second.
2. While the watch command is running, open VirtualBox Settings for the VM.
3. Navigate to **Network** settings.
4. Change **Adapter 2** from `Host-only` to `Bridged Adapter` (or vice versa).
5. Click **OK** to apply changes.
6. Observe the output of `watch -n 1 ip r` for route changes.
7. Once settled, press `ctrl+c` to exit the watch command.
8. Run: `def-route nat` to reset to NAT-primary mode.
9. Repeat steps 2–6, but change back to the original adapter type.

Expected result:

1. At first, it should display `linkdown` when it is establishing connection with new adapter.
1. The output of the `watch` command should not change, it it does, it should have made a made a default for the NAT with a metric of 250.
1. After running `def-route` command, it should be back to defaults.

Result:

- success
