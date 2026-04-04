#! /bin/bash
#
# Provisioning script for the Reverse-proxy server (Caddy version)
# Author: Tuur Lammens (Updated for Caddy)

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------
set -o errexit
set -o nounset
set -o pipefail

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

DOMAIN="g02-syndus.internal"
WEBSERVER_IP="192.168.102.194"
NEXTCLOUD_IP="192.168.102.197"

CADDY_CONFIG_ORIGIN="/vagrant/provisioning/files/reverse-proxy/Caddyfile"
CADDY_CONFIG_DESTINATION="/etc/caddy/Caddyfile"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------
log "Starting Caddy provisioning tasks on ${HOSTNAME}"

log "Updating dnf and installing COPR support"
sudo dnf install -y epel-release dnf-plugins-core

log "Installing Caddy from COPR repository"
# NOTE: caddy is maintained in a COPR repo for AlmaLinux
sudo dnf copr enable @caddy/caddy -y
sudo dnf install -y caddy

log "Start configuration Reverse Proxy for $DOMAIN"

log "Installing Caddyfile to '$CADDY_CONFIG_DESTINATION'"
sudo mkdir -p /etc/caddy
sudo install -D -m 644 -o root -g root \
  "$CADDY_CONFIG_ORIGIN" \
  "$CADDY_CONFIG_DESTINATION"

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

log "Validating Caddy configuration"
caddy fmt --overwrite /etc/caddy/Caddyfile
caddy validate --adapter caddyfile --config "$CADDY_CONFIG_DESTINATION"

#------------------------------------------------------------------------------
# Services
#------------------------------------------------------------------------------
log "Ensuring Caddy is running"
sudo systemctl enable --now caddy
sudo systemctl reload caddy