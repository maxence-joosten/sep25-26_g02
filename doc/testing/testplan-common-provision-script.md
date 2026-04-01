# Testplan

- Auteur(s) testplan: Tuur Lammens

## Test: Check if `.bashrc` is correctly installed

Test procedure:

1. Run `cat ~/.bashrc`

Expected result:

- the `.bashrc` file should contain the lines:

```bash
# add bash_aliases
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi
```

Result:

## Test: Check if `.bash_aliases` is correctly installed

Test procedure:

1. Run `cat ~/.bash_aliases`

Expected result:

- The `.bash_aliases` file should exist
- The `.bash_aliases` file should look like:

```bash
# vlan1
VLAN1GATEWAY="192.168.102.217"
ROUTER="192.168.102.217"
SWITCH="192.168.102.218"
TFTP="192.168.102.219"

# vlan11
VLAN11GATEWAY="192.168.102.209"
RP="192.168.102.210"

# vlan 33
VLAN33GATEWAY="192.168.102.193"
WEB="192.168.102.194"
DB="192.168.102.195"
AD="192.168.102.196"
NEXTCLOUD="192.168.102.197"

```

Result:

## Test: Cockpit shouls be removed

Test procedure:

1. Run `systemctl status cockpit`
2. Run `dnf list --installed cockpit cockpit-bridge cockpit-ws cockpit-system`

Expected result:

- Systemctl should show:
  - `Unit cockpit.service could not be found`
- dnf should show:
  - `Error: No matching Packages to list`
