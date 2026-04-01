#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

echo "Installing Network Tools..."
# Install iptables (the legacy wrapper) so your commands work
sudo apt-get update && sudo apt-get install -y dnsmasq iptables

# STOP THE PORT 53 CONFLICT
sudo systemctl stop systemd-resolved
sudo systemctl disable systemd-resolved

# enable IP forwarding
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-routing.conf
sudo sysctl -p /etc/sysctl.d/99-routing.conf

# NAT and forwarding rules
sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
sudo iptables -A FORWARD -i eth1 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth2 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth3 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth4 -o eth0 -j ACCEPT

# configure dnsmasq
sudo cat <<EOF | sudo tee /etc/dnsmasq.conf > /dev/null
# listen on loopback and the VLAN interfaces
interface=eth1
interface=eth2
interface=eth3
interface=eth4
interface=lo
bind-interfaces

# DNS mappings
address=/g02-syndus.internal/192.168.102.210

# upstream DNS
server=8.8.8.8
server=8.8.4.4

# DHCP pool for VLAN 22 (Employees)
dhcp-range=set:vlan22,192.168.102.141,192.168.102.190,255.255.255.192,12h

# DHCP options (router and DNS)
dhcp-option=option:router,192.168.102.129
dhcp-option=option:dns-server,192.168.102.129
EOF

sudo systemctl restart dnsmasq

echo "Router/DNS/DHCP setup complete."
echo "g02-syndus.internal now points to 192.168.102.210"

echo "Dnsmasq status:"
sudo systemctl is-active dnsmasq

echo "--- Final Routing Check ---"
ip -br a
