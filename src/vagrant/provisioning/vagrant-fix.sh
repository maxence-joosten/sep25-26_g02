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

BASHRC="/home/vagrant/.bashrc"

BASH_COMPLETION_SOURCE="${PROVISIONING_FILES}/def-route.bash-completion"
BASH_COMPLETION_DESTINATION="/etc/bash_completion.d/def-route"
BASH_COMPLETION_BEGIN_MARKER="# BEGIN BASH-COMPLETION SOURCE"
BASH_COMPLETION_END_MARKER="# END BASH-COMPLETION SOURCE"

ALIASES_SOURCE="${PROVISIONING_FILES}/aliases.txt"
ALIASES_BEGIN_MARKER="# BEGIN IP ALIASES"
ALIASES_END_MARKER="# END IP ALIASES"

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

if [ -f "${BASH_COMPLETION_SOURCE}" ]; then
  if [ ! -f "${BASH_COMPLETION_DESTINATION}" ]; then
    log "Installing bash completion for def-route at ${BASH_COMPLETION_DESTINATION}"
    sudo install -D -m 644 \
      "${BASH_COMPLETION_SOURCE}" \
      "${BASH_COMPLETION_DESTINATION}"
  else
    log "${BASH_COMPLETION_DESTINATION} already exists. Continuing..."
  fi
else
  log "${BASH_COMPLETION_SOURCE} not present. Continuing"
fi

log "Checking if bashrc exists"
if [ ! -f $BASHRC ]; then
  log "${BASHRC} does not exist. Creating..."
  touch $BASHRC
else
  log "${BASHRC} already exists. Continuing..."
fi

if ! grep -q "$BASH_COMPLETION_BEGIN_MARKER" $BASHRC 2>/dev/null; then
  log "Adding bash completion source to bashrc"
  {
    echo ""
    echo "$BASH_COMPLETION_BEGIN_MARKER"
    echo "[ -f ${BASH_COMPLETION_DESTINATION} ] && source ${BASH_COMPLETION_DESTINATION}"
    echo "$BASH_COMPLETION_END_MARKER"
    echo ""
  } >> $BASHRC
else
  log "Bash completion source already in ${BASHRC}"
fi

if ! grep -q "$ALIASES_BEGIN_MARKER" $BASHRC 2>/dev/null; then
  log "Adding aliases to bashrc"
  {
    echo ""
    echo "$ALIASES_BEGIN_MARKER"
    cat $ALIASES_SOURCE
    echo "$ALIASES_END_MARKER"
    echo ""
  } >> $BASHRC
else
  log "Aliases already in ${BASHRC}"
fi

log "Restoring SELinux context for NetworkManager connection files"
sudo restorecon -Rv /etc/NetworkManager/system-connections/
