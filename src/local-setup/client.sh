#!/bin/bash

GUI_INSTALLATION="${GUI_INSTALLATION:-true}"

sudo apt-get update -qq
sudo apt-get install -y -qq nmap

if [ "$GUI_INSTALLATION" != "false" ]; then
    echo "Installing Lightweight GUI (XFCE)..."
    sudo apt-get install -y -qq xfce4 xfce4-goodies xorg lightdm firefox-esr
else
    echo "Skipping desktop environment installation because GUI_INSTALLATION=false."
fi

echo "Configuring Persistent Routing..."

# Create a boot script to fix the routing every time the VM starts
sudo cat <<EOF > /usr/local/bin/fix-routing.sh
#!/bin/bash
# Wait for interfaces to come up
sleep 5
# Delete the Vagrant NAT default route if it exists
/usr/sbin/ip route del default via 10.0.2.2 dev eth0 2>/dev/null
# Add the Cisco Simulation Router as the default
/usr/sbin/ip route add default via 192.168.102.129 dev eth1 2>/dev/null
EOF

sudo chmod +x /usr/local/bin/fix-routing.sh

# Add to crontab to run at every reboot
(crontab -l 2>/dev/null; echo "@reboot /usr/local/bin/fix-routing.sh") | crontab -

sudo /usr/local/bin/fix-routing.sh

echo "Persistence enabled: Default route will point to .129 after reboot."

sudo bash -c 'cat <<EOF >> /etc/dhcpcd.conf
interface eth0
    nohook resolv.conf
    nogateway

interface eth1
    metric 10
EOF'

# sudo systemctl reboot
