#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

echo "Installing Network Tools..."
# Install iptables (the legacy wrapper) so your commands work
sudo apt-get update && sudo apt-get install -y dnsmasq iptables

# STOP THE PORT 53 CONFLICT (only if service exists)
if systemctl list-unit-files | grep -q systemd-resolved; then
    sudo systemctl stop systemd-resolved
    sudo systemctl disable systemd-resolved
fi

# enable IP forwarding
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-routing.conf
sudo sysctl -p /etc/sysctl.d/99-routing.conf

# Detect interfaces
# WAN is usually the one with the default gateway (Vagrant NAT)
WAN_IFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
# LAN interfaces are everything else except loopback and WAN
LAN_IFACES=$(ip -br link show | awk -v wan="$WAN_IFACE" '$1 != "lo" && $1 != wan {print $1}')

echo "Detected WAN: $WAN_IFACE"
echo "Detected LAN: $LAN_IFACES"

# NAT and forwarding rules
sudo iptables -t nat -A POSTROUTING -o $WAN_IFACE -j MASQUERADE
sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT

# Allow all traffic from LAN interfaces (enables Inter-VLAN routing and WAN access)
for iface in $LAN_IFACES; do
    sudo iptables -A FORWARD -i $iface -j ACCEPT
done

# TODO: fix inbound NAT

# configure dnsmasq
sudo tee /etc/dnsmasq.conf > /dev/null <<EOF
# Basic settings
bind-dynamic
interface=lo
EOF

for iface in $LAN_IFACES; do
    echo "interface=$iface" | sudo tee -a /etc/dnsmasq.conf > /dev/null
done

sudo tee -a /etc/dnsmasq.conf > /dev/null <<EOF
# DNS mappings
address=/g02-syndus.internal/192.168.102.210

# Upstream DNS
server=8.8.8.8
server=8.8.4.4

# DHCP for VLAN 22 (Employees/Clients)
# Range: .132 to .190
# Subnet mask for /26 is 255.255.255.192
dhcp-range=set:vlan22,192.168.102.132,192.168.102.190,255.255.255.192,12h

# DHCP options for VLAN 22
dhcp-option=tag:vlan22,option:router,192.168.102.129
dhcp-option=tag:vlan22,option:dns-server,192.168.102.129
EOF

sudo systemctl restart dnsmasq

echo "Router/DNS/DHCP setup complete."
echo "VLAN 22 configured with Gateway 192.168.102.129 (/26)"

echo "Dnsmasq status:"
sudo systemctl is-active dnsmasq

echo "--- Final Routing Check ---"
ip -br a
