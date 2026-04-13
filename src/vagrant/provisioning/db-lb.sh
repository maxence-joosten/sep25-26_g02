#! /bin/bash
#
# Provisioning script for HAProxy Load Balancer
#
# Author: Maxence Joosten

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit  # abort on nonzero exitstatus
set -o nounset  # abort on unbound variable
set -o pipefail # don't mask errors in piped commands

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

DB_ROOT_PASSWORD="root_secure_password"
DB_WP_PASSWORD="password"

WEBSERVER_IP="192.168.102.201"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server specific provisioning tasks on ${HOSTNAME}"

# Installing needed packages
log "Installing HAProxy..."
sudo dnf install -y epel-release
sudo dnf update -y
sudo dnf install -y haproxy

log "Configuring SELinux for HAProxy..."
sudo setsebool -P haproxy_connect_any 1

log "Configuring firewall..."
sudo firewall-cmd --add-rich-rule="rule family='ipv4' source address='${WEBSERVER_IP}' port protocol='tcp' port='3306' accept" --permanent
sudo firewall-cmd --reload

log "Configuring HAProxy..."
cat <<EOF | sudo tee /etc/haproxy/haproxy.cfg
global
    log /dev/log local0
    user haproxy
    group haproxy
    daemon

defaults
    log     global
    mode    tcp
    option  tcplog
    timeout connect 5000ms
    timeout client  50000ms
    timeout server  50000ms

frontend mysql_frontend
    bind *:3306
    default_backend galera_cluster

backend galera_cluster
    mode tcp
    balance leastconn
    server db1 192.168.102.198:3306 check
    server db2 192.168.102.199:3306 check
    server db3 192.168.102.200:3306 check
EOF

log "Starting HAProxy..."
sudo systemctl enable --now haproxy

log "HAProxy is successfully installed and secured."
