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

DOMAIN="g02-syndus.internal"
SUB_DOMAIN="www.$DOMAIN"
WEBSERVER_IP="192.168.102.194"
SSL_DIR="/etc/nginx/ssl"
FAKE_SERVER_BANNER="Microsoft-IIS/10.0"

CONFIG_ORIGIN="/vagrant/provisioning/files/reverse-proxy/nginx-config.conf"
CONFIG_DESTINATION="/etc/nginx/conf.d/reverse_proxy.conf"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Functions
#------------------------------------------------------------------------------

remove_cockpit() {
    if rpm -q cockpit > /dev/null 2>&1; then
        log "Cockpit is installed, proceeding with removal"
        if systemctl is-active --quiet cockpit.socket; then
            sudo systemctl stop cockpit.socket
        fi
        if systemctl is-active --quiet cockpit.service; then
            sudo systemctl stop cockpit.service
        fi
        if systemctl is-enabled --quiet cockpit.socket; then
            sudo systemctl disable cockpit.socket
        fi
        if systemctl is-enabled --quiet cockpit.service; then
            sudo systemctl disable cockpit.service
        fi
        sudo dnf remove -y cockpit
    fi
}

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
    nginx # \
    # nginx-mod-http-headers-more

HAS_HEADERS_MORE_MODULE="no"
if sudo dnf install -y -q nginx-mod-http-headers-more >/dev/null 2>&1; then
    HAS_HEADERS_MORE_MODULE="yes"
else
    log "Package nginx-mod-http-headers-more not available, continuing without Server header spoofing"
fi

log "Start configuration Reverse Proxy for $DOMAIN"

if [ ! -f "$SSL_DIR/proxy.key" ]; then
    log "Generating SSL certificates"
    mkdir -p $SSL_DIR
    openssl req -quiet -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout "$SSL_DIR/proxy.key" \
        -out "$SSL_DIR/proxy.crt" \
        -subj "/C=BE/ST=Flanders/L=Gent/O=School/CN=*.$DOMAIN"
else
    log "SSL certificates already exist, skipping generation."
fi

log "Installing config file to '/etc/nginx/conf.d/reverse_proxy.conf'"
sudo install -D -m 644 -o root -g root \
  "$CONFIG_ORIGIN" \
  "$CONFIG_DESTINATION"
sudo restorecon "$CONFIG_DESTINATION"

# Hardening
log "Hardening reverse proxy fingerprinting"
if ! grep -q "proxy_hide_header Server;" "$CONFIG_DESTINATION"; then
    sed -i '/proxy_hide_header X-Powered-By;/a\        proxy_hide_header Server;' "$CONFIG_DESTINATION"
fi
if [ "$HAS_HEADERS_MORE_MODULE" = "yes" ] && ! grep -q "more_set_headers 'Server:" "$CONFIG_DESTINATION"; then
    sed -i "/server_tokens off;/a\\    more_set_headers 'Server: ${FAKE_SERVER_BANNER}';" "$CONFIG_DESTINATION"
fi

# SELinux
if [ "$(getsebool httpd_can_network_connect)" != "httpd_can_network_connect --> on" ]; then
    log "Setting SELinux boolean"
    setsebool -P httpd_can_network_connect 1
fi

# Firewall
if ! firewall-cmd --quiet --query-service=https; then
    log "Configuring firewall"
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --permanent --remove-service=cockpit
    firewall-cmd --reload
fi

log "Validating Nginx configuration"
nginx -t -q

#------------------------------------------------------------------------------
# Services
#------------------------------------------------------------------------------

remove_cockpit

log "Ensuring Nginx is running"
sudo systemctl enable nginx
if systemctl is-active --quiet nginx; then
    sudo systemctl reload nginx
else
    sudo systemctl start nginx
fi
