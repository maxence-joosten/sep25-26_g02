#!/bin/bash

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit
set -o nounset
set -o pipefail

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"

# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

# TFTP directory
readonly TFTP_DIR="/var/lib/tftpboot"

# Shared folder containing switch and router config files
readonly SHARED_FOLDER="/vagrant/cisco"

# TFTP service and socket files
readonly TFTP_SERVICE_FILE="/etc/systemd/system/tftp.service"
readonly TFTP_SOCKET_FILE="/etc/systemd/system/tftp.socket"

#------------------------------------------------------------------------------
# Imports
#------------------------------------------------------------------------------

source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting TFTP and PXE server setup on ${HOSTNAME}"

log "Installing TFTP, HTTP and Syslinux packages"

dnf install -y epel-release || error "Failed to install epel-release"

dnf install -y \
        tftp-server \
        tftp \
        syslinux \
        httpd \
        wget \
        nfs-utils || error "Failed to install packages"

log "Configuring TFTP server"

# Copy systemd service and socket files
cp /usr/lib/systemd/system/tftp.service "${TFTP_SERVICE_FILE}" || error "Failed to copy tftp.service"

cp /usr/lib/systemd/system/tftp.socket "${TFTP_SOCKET_FILE}" || error "Failed to copy tftp.socket"

log "Configuring TFTP service file"

cat <<EOF >"${TFTP_SERVICE_FILE}"
[Unit]
Description=Tftp Server
Requires=tftp.socket
Documentation=man:in.tftpd

[Service]
ExecStart=/usr/sbin/in.tftpd -c -p -s ${TFTP_DIR}
StandardInput=socket

[Install]
WantedBy=multi-user.target
Also=tftp.socket
EOF

log "Creating TFTP directory and setting permissions"

mkdir -p "${TFTP_DIR}"
mkdir -p "${TFTP_DIR}/pxelinux.cfg"
mkdir -p "${TFTP_DIR}/images"

chmod 777 "${TFTP_DIR}"

log "Copying over necessary files"

cp /boot/vmlinuz-$(uname -r) "${TFTP_DIR}/images/vmlinuz" || error "Failed to copy vmlinuz"

cp /boot/initramfs-nfs.img "${TFTP_DIR}/images/initrd.img" || error "Failed to copy NFS initramfs"

chmod 755 "${TFTP_DIR}/images/"*

# Fix SELinux issues so it is enforcing and allowing TFTP
if command -v getenforce &>/dev/null && [[ "$(getenforce)" != "Disabled" ]]; then

        log "Applying SELinux permissions for TFTP"

        setsebool -P tftp_home_dir 1
        setsebool -P tftp_anon_write 1

        restorecon -Rv "${TFTP_DIR}"

fi

log "Setting up PXE Bootloader files"

cp -r /usr/share/syslinux/* "${TFTP_DIR}/" || error "Failed to copy syslinux files"

cat <<EOF >"${TFTP_DIR}/pxelinux.cfg/default"
default menu.c32

prompt 0
timeout 50

menu title Syndus PXE Boot Menu

label local
    menu label Boot from local hard drive
    localboot 0

label thin_client
    menu label Start Syndus Thin Client
    kernel images/vmlinuz
    append initrd=images/initrd.img ip=dhcp root=/dev/nfs nfsroot=192.168.102.206:/data/thin_root rw selinux=0 rd.debug
EOF

log "Copying switch and router config files from shared folder"

if [[ -d "${SHARED_FOLDER}" ]]; then

        cp "${SHARED_FOLDER}"/*.txt "${TFTP_DIR}/" || error "Failed to copy config files"

        log "Config files copied successfully"

else

        error "Shared folder ${SHARED_FOLDER} does not exist"

fi

log "Reloading systemd and starting TFTP & HTTP service"

systemctl daemon-reload

systemctl enable --now tftp.socket tftp.service httpd || error "Failed to enable and start services"

systemctl enable tftp.service

log "Disable firewall completely for lab usage"

systemctl disable --now firewalld

log "Verifying TFTP service status"

systemctl status tftp.socket || error "TFTP service is not running"

log "Verifying NFS export availability"

showmount -e 192.168.102.206 || true

log "TFTP and PXE server setup completed successfully"
