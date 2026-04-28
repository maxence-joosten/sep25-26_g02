#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

echo "Configuring Minimal Router..."

# Install necessary packages
sudo apt-get update -qq && sudo apt-get install -y -qq iptables dnsmasq

# STOP THE PORT 53 CONFLICT (only if service exists)
if systemctl list-unit-files | grep -q systemd-resolved; then
    sudo systemctl stop systemd-resolved
    sudo systemctl disable systemd-resolved
fi

# Enable IP forwarding
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-routing.conf > /dev/null
sudo sysctl -p /etc/sysctl.d/99-routing.conf > /dev/null

# Detect interfaces
WAN_IFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
LAN_IFACES=$(ip -br link show | awk -v wan="$WAN_IFACE" '$1 != "lo" && $1 != wan {print $1}')

echo "Detected WAN: $WAN_IFACE"
echo "Detected LAN: $LAN_IFACES"

# NAT and Forwarding rules
sudo iptables -t nat -A POSTROUTING -o $WAN_IFACE -j MASQUERADE
sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT

for iface in $LAN_IFACES; do
    # Allow traffic from LAN interfaces (enables Inter-VLAN routing and WAN access)
    sudo iptables -A FORWARD -i $iface -j ACCEPT
done

# Configure dnsmasq
sudo tee /etc/dnsmasq.conf > /dev/null <<EOF
# Basic settings
bind-dynamic
interface=lo
EOF

for iface in $LAN_IFACES; do
    echo "interface=$iface" | sudo tee -a /etc/dnsmasq.conf > /dev/null
done

sudo tee -a /etc/dnsmasq.conf > /dev/null <<EOF
# DNS: Forward all requests to Windows Server 1
server=192.168.102.196

# Upstream DNS for external resolution
server=8.8.8.8
server=8.8.4.4

# DHCP for VLAN 22 (Employees/Clients)
# Range: .132 to .190
# Subnet mask for /26 is 255.255.255.192
dhcp-range=set:vlan22,192.168.102.132,192.168.102.190,255.255.255.192,12h

# DHCP options for VLAN 22
dhcp-option=tag:vlan22,option:router,192.168.102.129
dhcp-option=tag:vlan22,option:dns-server,192.168.102.196
EOF

sudo systemctl restart dnsmasq

echo "Minimal Router is active. DHCP provided for VLAN 22, DNS pointing to 192.168.102.196."
