Here is a test plan for the def-route script, following the style of your existing test plans and including checks for the install location as set in vagrant-fix.sh:

---

# Testplan

- Test plan author(s): Tuur Lammens
- Test plan target machine: `web`

## Test: def-route script is installed in the correct location

Test procedure:

1. SSH into the target VM.
2. Run `ls -l /usr/bin/def-route`.

Expected result:

- The file `/usr/bin/def-route` exists, is executable, and owned by root.

Result: **Correct**

---

## Test: Bash completion for def-route is installed

Test procedure:

1. Run `ls -l /etc/bash_completion.d/def-route`.

Expected result:

- The file `/etc/bash_completion.d/def-route` exists and is readable.

Result: **Correct**

---

## Test: def-route usage message

Test procedure:

1. Run `/usr/bin/def-route` with no arguments.
2. Run `/usr/bin/def-route invalidmode`.

Expected result:

- The script prints a usage message and exits with a non-zero status.

Result: **Correct**

---

## Test: NAT is prioritized as default route

Test procedure:

1. Run `sudo /usr/bin/def-route nat`.
2. Run `ip route` and `nmcli -g ipv4.never-default con show enp0s3`.
3. Run `nmcli -g ipv4.never-default con show enp0s8`.

Expected result:

- The default route via `enp0s3` (NAT) exists with a lower metric than `enp0s8`.
- `ipv4.never-default` is `no` for `enp0s3` and `yes` for `enp0s8`.

Result: **Correct**

---

## Test: Bridge is prioritized as default route

Test procedure:

1. Run `sudo /usr/bin/def-route bridge`.
2. Run `ip route` and `nmcli -g ipv4.never-default con show enp0s8`.
3. Run `nmcli -g ipv4.never-default con show enp0s3`.

Expected result:

- The default route via `enp0s8` (bridge) exists with a lower metric than `enp0s3`.
- `ipv4.never-default` is `no` for `enp0s8` and `yes` for `enp0s3`.

Result: **Correct**

---

## Test: Script is idempotent

Test procedure:

1. Run `sudo /usr/bin/def-route nat` twice in a row.
2. Run `sudo /usr/bin/def-route bridge` twice in a row.
3. After each run, check `ip route` and `nmcli` outputs as above.

Expected result:

- No errors are reported.
- The routing and NetworkManager settings remain correct and consistent after repeated runs.

Result: **Correct**

---

## Test: SELinux context is correct after provisioning and after script execution

Test procedure:

1. Run `ls -Z /etc/NetworkManager/system-connections/` and check the context of all files.
2. Run `sudo restorecon -Rv /etc/NetworkManager/system-connections/` if needed.
3. Run the script `sudo def-route nat`
4. Run `ls -Z /etc/NetworkManager/system-connection/` and check the context of all files.
5. Run `sudo restorecon -Rv /etc/NetworkManager/system-connections/` if needed.

Expected result:

- All connection files have the correct SELinux context (e.g., `system_u:object_r:NetworkManager_etc_t:s0`).

Result: **Correct**

---

## Test: Script is executable from any location

Test procedure:

1. From a random directory, run `sudo def-route nat` and `sudo def-route bridge`.

Expected result:

- The script runs successfully and updates the routes as expected.

Result: **Correct**
