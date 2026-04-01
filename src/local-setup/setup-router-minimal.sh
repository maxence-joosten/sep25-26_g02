#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

echo "Configuring Minimal Router..."

sudo apt-get update -qq && sudo apt-get install -y -qq iptables

echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-routing.conf > /dev/null
sudo sysctl -p /etc/sysctl.d/99-routing.conf > /dev/null

sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
sudo iptables -A FORWARD -i eth1 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth2 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth3 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth4 -o eth0 -j ACCEPT

echo "Minimal Router is active. No DHCP or DNS provided."
