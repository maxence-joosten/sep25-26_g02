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
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}files/vagrant-fix"

SCRIPT_SOURCE="${PROVISIONING_FILES}/def-route"
SCRIPT_DESTINATION="/usr/bin"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting vagrant-fix provisioning tasks on ${HOSTNAME}"

sudo nmcli con mod enp0s3 ipv4.never-default yes
sudo nmcli con up enp0s3

if [ -f "${SCRIPT_SOURCE}" ]; then
  if [ ! -f "${SCRIPT_DESTINATION}" ]; then
    log "Installing route switching utility at ${SCRIPT_DESTINATION}"
    sudo install -D -m 755 \
      "${SCRIPT_SOURCE}" \
      "${SCRIPT_DESTINATION}"
  else
    log "${SCRIPT_DESTINATION} already exists. Continuing..."
  fi
else
  log "${SCRIPT_SOURCE} not present. Continuing..."
fi

log "Restoring SELinux context for NetworkManager connection files"
sudo restorecon -Rv /etc/NetworkManager/system-connections/
