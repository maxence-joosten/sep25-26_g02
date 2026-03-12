#! /bin/bash
#
# Provisioning script for Vagrant-level fixes applied to every VM.
#
# Keep VM-role specific setup in <hostname>.sh files.

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

set -o errexit
set -o nounset
set -o pipefail

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

readonly PROVISIONING_SCRIPTS="/vagrant/provisioning"
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/vagrant-fix"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

log() {
  printf '\e[0;33m[LOG]  %s\e[0m\n' "${*}" 1>&2
}

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Running Vagrant-level provisioning fixes on ${HOSTNAME}"

log "Installing NetworkManager dispatcher route fix"
sudo install -D -m 755 \
  "${PROVISIONING_FILES}/99-fix-routes" \
  /etc/NetworkManager/dispatcher.d/99-fix-routes

log "Installing route switching utility"
sudo install -D -m 755 \
  "${PROVISIONING_FILES}/def-route" \
  /usr/local/bin/def-route

log "Installing bash completion for def-route"
if [ -f "${PROVISIONING_FILES}/def-route.bash-completion" ]; then
  sudo install -D -m 644 \
    "${PROVISIONING_FILES}/def-route.bash-completion" \
    /etc/bash_completion.d/def-route
fi

log "Adding bash completion source to bashrc"
if [ -f /home/vagrant/.bashrc ]; then
  if ! grep -q "bash_completion.d/def-route" /home/vagrant/.bashrc 2>/dev/null; then
    echo "" >> /home/vagrant/.bashrc
    echo "# Load def-route bash completion" >> /home/vagrant/.bashrc
    echo "[ -f /etc/bash_completion.d/def-route ] && source /etc/bash_completion.d/def-route" >> /home/vagrant/.bashrc
  fi
fi

log "Applying route preferences"

while sudo ip -4 route del default via 10.0.2.2 dev enp0s3 >/dev/null 2>&1; do
  :
done

if ! sudo nmcli device reapply enp0s3 >/dev/null 2>&1; then
  log "Warning: nmcli reapply failed on enp0s3, continuing"
fi