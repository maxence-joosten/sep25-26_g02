#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

echo "Configuring Minimal Router..."

sudo apt-get update -qq && sudo apt-get install -y -qq iptables

echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-routing.conf > /dev/null
sudo sysctl -p /etc/sysctl.d/99-routing.conf > /dev/null

# Detect interfaces
WAN_IFACE="enp0s3"
LAN_IFACES=$(ip -br link show | awk -v wan="$WAN_IFACE" '$1 != "lo" && $1 != wan {print $1}')

echo "Detected WAN: $WAN_IFACE"
echo "Detected LAN: $LAN_IFACES"

sudo iptables -t nat -A POSTROUTING -o $WAN_IFACE -j MASQUERADE

sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
for iface in $LAN_IFACES; do
    sudo iptables -A FORWARD -i $iface -o $WAN_IFACE -j ACCEPT
done

echo "Minimal Router is active. No DHCP or DNS provided."
