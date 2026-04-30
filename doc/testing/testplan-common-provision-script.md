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
VLAN1GW="192.168.102.217"
ROUTER1="192.168.102.217"
ROUTER2="192.168.102.218"
SWITCH="192.168.102.219"
TFTP="192.168.102.220"
PXE="192.168.102.221"

# vlan11
VLAN11GW="192.168.102.209"
RP="192.168.102.236"

# vlan 33
VLAN33GW="192.168.102.193"
WINSERV1="192.168.102.194"
WINSERV2="192.168.102.195"
WINSERV3="192.168.102.196"
DB_LB="192.168.102.197"
DB_N1="192.168.102.198"
DB_N2="192.168.102.199"
DB_N3="192.168.102.200"
WEB="192.168.102.201"
NEXTCLOUD="192.168.102.202"
NETBOX="192.168.102.203"
IOT="192.168.102.204"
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
