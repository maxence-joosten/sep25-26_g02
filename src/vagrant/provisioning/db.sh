#! /bin/bash
#
# Template provisioning script
# Copy this when configuring a new host
#
# Author: <name>

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't mask errors in piped commands

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

readonly WEB_SERVER_IP="192.168.102.194"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server specific provisioning tasks on ${HOSTNAME}"

# TODO: insert code here, e.g. install Apache, add users (see the provided
# functions in utils.sh), etc.



# Update en installeer MariaDB
log "Installing MariaDB..."
sudo dnf update -y
sudo dnf install mariadb mariadb-server -y

# Start de service en zorg dat deze opstart bij een reboot
log "Starting MariaDB, mariadb-server service..."
sudo systemctl enable --now mariadb

# Install MariaDB Server:
log "Securing MariaDB installation..."

sudo mariadb -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD';
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
FLUSH PRIVILEGES;
EOF

log "MariaDB is successfully installed and secured."


# Start and Verify the Service:
sudo systemctl status mariadb --no-pager


#------------------------------------------------------------------------------
# Configure Firewall
#------------------------------------------------------------------------------
log "Configuring firewall..."

# Install and enable firewalld if not already present
if ! rpm -q firewalld &>/dev/null; then
    dnf install -y firewalld
    systemctl enable --now firewalld
else
    log "firewalld is already installed"
fi

log "Setting firewall rules..."
sudo systemctl start firewalld
# Keep SSH access open
firewall-cmd --permanent --add-service=ssh

# Add specific rich rule for MySQL port from web server only
firewall-cmd --permanent --add-rich-rule="\
    rule family='ipv4' \
    source address='${WEB_SERVER_IP}' \
    port port='3306' protocol='tcp' \
    accept"
# Reload firewall to apply changes
if firewall-cmd --reload; then
    log "Firewall rules successfully applied"
else
    log "ERROR: Failed to reload firewall" >&2
    exit 1
fi

# Verify the rules were applied
log "Current firewall rules:"
firewall-cmd --list-all