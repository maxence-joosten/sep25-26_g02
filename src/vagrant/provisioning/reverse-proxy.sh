#! /bin/bash
#
# Provisioning script for the Reverse-proxy server
# Author: Tuur Lammens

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

DOMAIN="l01-thematrix.internal"
SUB_DOMAIN="www.$DOMAIN"
WEBSERVER_IP="192.168.102.194"
SSL_DIR="/etc/nginx/ssl"

CONFIG_ORIGIN="/vagrant/provisioning/files/reverse-proxy/nginx-config.conf"
CONFIG_DESTINATION="/etc/nginx/conf.d/reverse_proxy.conf"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server specific provisioning tasks on ${HOSTNAME}"

log "Updating dnf"
sudo dnf install -y epel-release
sudo dnf update -y

log "Installing required packages"
sudo dnf install -y \
bash-completion \
nginx

log "--- Start configuration Reverse Proxy for $DOMAIN ---"

if [ ! -f "$SSL_DIR/proxy.key" ]; then
    log "Generating SSL certificates"
    mkdir -p $SSL_DIR
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout "$SSL_DIR/proxy.key" \
        -out "$SSL_DIR/proxy.crt" \
        -subj "/C=BE/ST=Flanders/L=Gent/O=School/CN=*.$DOMAIN"
else
    log "SSL certificates already exist, skipping generation."
fi

log "Copying config file to '/etc/nginx/conf.d/reverse_proxy.conf'"
cp $CONFIG_ORIGIN $CONFIG_DESTINATION
chown root:root $CONFIG_DESTINATION
restorecon -v $CONFIG_DESTINATION

if [ "$(getsebool httpd_can_network_connect)" != "httpd_can_network_connect --> on" ]; then
    log "Setting SELinux boolean"
    setsebool -P httpd_can_network_connect 1
fi

if ! firewall-cmd --quiet --query-service=https; then
    log "Configuring firewall"
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
fi

#------------------------------------------------------------------------------
# Services
#------------------------------------------------------------------------------

log "Ensuring Nginx is running"
sudo systemctl enable nginx
if systemctl is-active --quiet nginx; then
    sudo systemctl reload nginx
else
    sudo systemctl start nginx
fi
