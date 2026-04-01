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

BASHRC="/home/vagrant/.bashrc"

BASH_COMPLETION_SOURCE="${PROVISIONING_FILES}/def-route.bash-completion"
BASH_COMPLETION_DESTINATION="/etc/bash_completion.d/def-route"
BASH_COMPLETION_BEGIN_MARKER="# BEGIN BASH-COMPLETION SOURCE"
BASH_COMPLETION_END_MARKER="# END BASH-COMPLETION SOURCE"

ALIASES_SOURCE="${PROVISIONING_FILES}/aliases.txt"
ALIASES_BEGIN_MARKER="# BEGIN IP ALIASES"
ALIASES_END_MARKER="# END IP ALIASES"

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server common provisioning tasks on ${HOSTNAME}"

add_aliases() {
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
}

main() {
  add_aliases
}

main "${@}"
