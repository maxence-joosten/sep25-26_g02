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

# The user to create. Password will be the same as the username, so it's best
# to change it
user="admin"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server specific provisioning tasks on ${HOSTNAME}"

# Add a user and add them to the 'wheel' group
if ! getent passwd "${user}" &> /dev/null; then
  log "Adding user '${user}'"
  useradd "${user}"
  echo "${user}:${user}" | chpasswd
  usermod -aG wheel "${user}"
fi

log "Updating dnf"
sudo dnf install -y epel-release
sudo dnf update -y

log "Installing required packages"
sudo dnf install -y \
  bash-completion \
  nginx

#------------------------------------------------------------------------------
# Services
#------------------------------------------------------------------------------

log "Enabling services"
sudo systemctl enable --now nginx
