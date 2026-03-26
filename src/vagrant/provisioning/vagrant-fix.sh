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

BASH_COMPLETION_SOURCE="${PROVISIONING_FILES}/def-route.bash-completion"
BASH_COMPLETION_DESTINATION="/etc/bash_completion.d/def-route"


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

log "Installing route switching utility"
sudo install -D -m 755 \
  "${SCRIPT_SOURCE}" \
  "${SCRIPT_DESTINATION}"

log "Installing bash completion for def-route"
if [ -f "${PROVISIONING_FILES}/def-route.bash-completion" ]; then
  sudo install -D -m 644 \
    "${BASH_COMPLETION_SOURCE}" \
    "${BASH_COMPLETION_DESTINATION}"
fi

log "Adding bash completion source to bashrc"
if [ -f /home/vagrant/.bashrc ]; then
  if ! grep -q "bash_completion.d/def-route" /home/vagrant/.bashrc 2>/dev/null; then
    echo "" >> /home/vagrant/.bashrc
    echo "# Load def-route bash completion" >> /home/vagrant/.bashrc
    echo "[ -f ${BASH_COMPLETION_DESTINATION} ] && source ${BASH_COMPLETION_DESTINATION}" >> /home/vagrant/.bashrc
  fi
fi

log "Restoring SELinux context for NetworkManager connection files"
sudo restorecon -Rv /etc/NetworkManager/system-connections/