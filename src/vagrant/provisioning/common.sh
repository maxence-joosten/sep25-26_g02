#! /bin/bash
#
# Common Provisioning Script
# This script is sourced within the <host>.sh file.
# Adds bash aliases to every Linux server.
#
# Author: Tuur Lammens

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

readonly COMMON_PROVISIONING_FILES="/vagrant/provisioning/files/common"
readonly VAGRANT_HOME="/home/vagrant"

BASHRC_SOURCE="${COMMON_PROVISIONING_FILES}/bashrc"
BASHRC_DESTINATION="${VAGRANT_HOME}/.bashrc"

ALIASES_SOURCE="${COMMON_PROVISIONING_FILES}/bash_aliases"
ALIASES_DESTINATION="${VAGRANT_HOME}/.bash_aliases"

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server common provisioning tasks on ${HOSTNAME}"

add_aliases() {
  if [ -f "$ALIASES_DESTINATION" ]; then
    echo ".bash_aliases already exists. Removing..."
    rm "$ALIASES_DESTINATION"
  fi

  log "Installing bash_aliases"
  sudo install -D -m 644 -o vagrant -g vagrant \
    "$ALIASES_SOURCE" \
    "$ALIASES_DESTINATION"
  sudo restorecon "$BASHRC_DESTINATION"
}

install_bashrc() {
  if [ -f "$BASHRC_DESTINATION" ]; then
    echo ".bashrc already extists. Removing..."
    rm "$BASHRC_DESTINATION"
  fi

  log "Installing bashrc"
  sudo install -D -m 644 -o vagrant -g vagrant \
    "$BASHRC_SOURCE" \
    "$BASHRC_DESTINATION"
  sudo restorecon "$BASHRC_DESTINATION"
}

remove_cockpit() {
    if rpm -q cockpit > /dev/null 2>&1; then
        log "Cockpit is installed. Removing..."
        sudo systemctl disable --now cockpit.socket cockpit.service > /dev/null 2>&1 || true
        sudo dnf remove -y cockpit cockpit-bridge cockpit-ws cockpit-system
        sudo systemctl daemon-reload
    fi
}

intall_core_packages() {
  log "Updating dnf"
  sudo dnf install -y \
    epel-release \
    vim \
  
  sudo dnf update -y 
}


main() {
  install_bashrc
  add_aliases
  intall_core_packages
  remove_cockpit
}

main "${@}"
