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
readonly GLOBAL_NETWORK_CONFIG_FILE="${COMMON_PROVISIONING_FILES}/network.env"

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

load_network_config_for_host() {
  local host_key="${1:-${HOSTNAME}}"
  local field_key="${host_key//-/_}"
  local ipv4_cidr_var="IPV4_CIDR_${field_key}"
  local ipv4_gw_var="IPV4_GATEWAY_${field_key}"
  local ipv4_dns_var="IPV4_DNS_${field_key}"
  local ipv6_cidr_var="IPV6_CIDR_${field_key}"
  local ipv6_gw_var="IPV6_GATEWAY_${field_key}"
  local ipv6_dns_var="IPV6_DNS_${field_key}"

  if [ ! -f "${GLOBAL_NETWORK_CONFIG_FILE}" ]; then
    log "Global network config not found at ${GLOBAL_NETWORK_CONFIG_FILE}, skipping static network configuration"
    return 1
  fi

  # shellcheck disable=SC1090
  source "${GLOBAL_NETWORK_CONFIG_FILE}"

  NETWORK_IFACE="${NETWORK_IFACE_DEFAULT:-enp0s8}"

  IPV4_CIDR="${!ipv4_cidr_var:-}"
  IPV4_GATEWAY="${!ipv4_gw_var:-}"
  IPV4_DNS="${!ipv4_dns_var:-}"

  IPV6_CIDR="${!ipv6_cidr_var:-}"
  IPV6_GATEWAY="${!ipv6_gw_var:-}"
  IPV6_DNS="${!ipv6_dns_var:-}"

  if [ -z "${IPV4_CIDR:-}" ] && [ -z "${IPV6_CIDR:-}" ]; then
    log "No global static network settings found for host ${host_key}, skipping"
    return 1
  fi

  export NETWORK_IFACE IPV4_CIDR IPV4_GATEWAY IPV4_DNS IPV6_CIDR IPV6_GATEWAY IPV6_DNS
  return 0
}

configure_static_network() {
  local iface="${NETWORK_IFACE:-}"
  local ipv4_cidr="${IPV4_CIDR:-}"
  local ipv4_gw="${IPV4_GATEWAY:-}"
  local ipv4_dns="${IPV4_DNS:-}"
  local ipv6_cidr="${IPV6_CIDR:-}"
  local ipv6_gw="${IPV6_GATEWAY:-}"
  local ipv6_dns="${IPV6_DNS:-}"
  local conn

  if ! command -v nmcli >/dev/null 2>&1; then
    error "nmcli not found, skipping static network configuration"
    return 1
  fi

  if [ -z "${iface}" ]; then
    iface=$(nmcli -t -f DEVICE,TYPE device status | awk -F: '$2=="ethernet" {print $1; exit}')
  fi

  if [ -z "${iface}" ]; then
    error "No ethernet interface found for static network configuration"
    return 1
  fi

  conn=$(nmcli -t -f NAME,DEVICE connection show | awk -F: -v dev="${iface}" '$2==dev {print $1; exit}')
  if [ -z "${conn}" ]; then
    conn="static-${iface}"
    log "Creating NetworkManager profile ${conn} on ${iface}"
    sudo nmcli connection add type ethernet ifname "${iface}" con-name "${conn}" >/dev/null
  fi

  log "Applying static dual-stack network settings on ${iface}"
  sudo nmcli connection modify "${conn}" connection.autoconnect yes

  if [ -n "${ipv4_cidr}" ] && [ -n "${ipv4_gw}" ]; then
    sudo nmcli connection modify "${conn}" \
      ipv4.method manual \
      ipv4.addresses "${ipv4_cidr}" \
      ipv4.gateway "${ipv4_gw}"
    if [ -n "${ipv4_dns}" ]; then
      sudo nmcli connection modify "${conn}" ipv4.dns "${ipv4_dns}" ipv4.ignore-auto-dns yes
    fi
  fi

  if [ -n "${ipv6_cidr}" ] && [ -n "${ipv6_gw}" ]; then
    sudo nmcli connection modify "${conn}" \
      ipv6.method manual \
      ipv6.addresses "${ipv6_cidr}" \
      ipv6.gateway "${ipv6_gw}"
    if [ -n "${ipv6_dns}" ]; then
      sudo nmcli connection modify "${conn}" ipv6.dns "${ipv6_dns}" ipv6.ignore-auto-dns yes
    fi
  fi

  sudo nmcli connection up "${conn}" >/dev/null || sudo nmcli device reapply "${iface}" >/dev/null
}


main() {
  install_bashrc
  add_aliases
  intall_core_packages
  remove_cockpit
}

main "${@}"
