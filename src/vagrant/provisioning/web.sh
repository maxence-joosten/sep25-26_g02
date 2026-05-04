#! /bin/bash
#
#  Provisioning script for Webserver
#
# Author: Maxence Joosten

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit  # abort on nonzero exitstatus
set -o nounset  # abort on unbound variable
set -o pipefail # don't mask errors in piped commands

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

WORDPRESS_CONFIG_ORIGIN="/vagrant/provisioning/files/web/wp-config.php"
WORDPRESS_CONFIG_DESTINATION="/var/www/html/wp-config.php"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------
install_web() {
    log "Starting server specific provisioning tasks on ${HOSTNAME}"

    # Installing packages

    log "Installing required packages..."
    sudo dnf install -y epel-release
    sudo dnf update -y
    sudo dnf install -y \
        bash-completion \
        httpd \
        php \
        php-mysqlnd \
        php-gd \
        php-xml \
        php-mbstring \
        php-json \
        tar \
        wget \
        policycoreutils-python-utils

    log "Enabling Apache (httpd) service..."
    sudo systemctl enable --now httpd

    # Firewall configuration

    log "Configuring firewall..."
    sudo firewall-cmd --add-service=http --permanent
    sudo firewall-cmd --add-service=https --permanent
    sudo firewall-cmd --reload

    # SELinux configuration

    log "Configuring SELinux boolean for remote database..."
    sudo setsebool -P httpd_can_network_connect_db 1

    # WordPress Installation

    if [ ! -f /var/www/html/wp-includes/version.php ]; then
        log "Downloading and installing WordPress..."
        wget -q https://wordpress.org/latest.tar.gz -O /tmp/wordpress.tar.gz
        sudo tar -xzf /tmp/wordpress.tar.gz -C /var/www/html/
        sudo cp -r /var/www/html/wordpress/* /var/www/html/
        sudo rm -rf /var/www/html/wordpress
        sudo rm -f /tmp/wordpress.tar.gz
    else
        log "WordPress already installed, skipping download"
    fi

    # SELinux configuration

    log "Setting file permissions and SELinux contexts..."
    sudo chown -R apache:apache /var/www/html/
    sudo chmod -R 755 /var/www/html/
    sudo semanage fcontext -a -t httpd_sys_content_t "/var/www/html(/.*)?"
    sudo semanage fcontext -a -t httpd_sys_rw_content_t "/var/www/html/wp-content(/.*)?"
    sudo restorecon -Rv /var/www/html/

    # WordPress configuration

    log "Installing WordPress config file..."

    if [[ -f $WORDPRESS_CONFIG_DESTINATION ]]; then
        sudo rm $WORDPRESS_CONFIG_DESTINATION
    fi
    sudo install -o apache -g apache -m 755 "$WORDPRESS_CONFIG_ORIGIN" "$WORDPRESS_CONFIG_DESTINATION"

    if command -v restorecon >/dev/null 2>&1; then
        sudo restorecon -v "$WORDPRESS_CONFIG_DESTINATION"
    fi

    # Restart service

    log "Restarting Apache to apply changes..."
    sudo systemctl restart httpd
    log "Webserver provisioning complete!"
}

install_tftp() {
    sudo setenforce 1

    log "Starting TFTP server setup on ${HOSTNAME}"

    log "Installing TFTP server and client packages"
    dnf install -y tftp-server tftp || error "Failed to install TFTP packages"

    log "Configuring TFTP server"

    # Copy systemd service and socket files
    cp /usr/lib/systemd/system/tftp.service "${TFTP_SERVICE_FILE}" || error "Failed to copy tftp.service"
    cp /usr/lib/systemd/system/tftp.socket "${TFTP_SOCKET_FILE}" || error "Failed to copy tftp.socket"

    log "Configuring TFTP service file"
    cat <<EOF > "${TFTP_SERVICE_FILE}"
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
    mkdir -p "${TFTP_DIR}" || error "Failed to create TFTP directory"
    chmod 777 "${TFTP_DIR}" || error "Failed to set permissions for TFTP directory"

    # Fix SELinux issues so it is enforcing and allowing TFTP
    if command -v getenforce &>/dev/null && [[ "$(getenforce)" != "Disabled" ]]; then
        log "Applying SELinux permissions for TFTP"
        setsebool -P tftp_home_dir 1
        setsebool -P tftp_anon_write 1
        restorecon -Rv "${TFTP_DIR}"
    fi

    log "Copying switch and router config files from shared folder"
    if [[ -d "${SHARED_FOLDER}" ]]; then
        cp "${SHARED_FOLDER}"/*.txt "${TFTP_DIR}/" || error "Failed to copy config files"
        log "Config files copied successfully"
    else
        error "Shared folder ${SHARED_FOLDER} does not exist"
    fi

    log "Reloading systemd and starting TFTP service"
    systemctl daemon-reload
    systemctl enable --now tftp.socket tftp.service || error "Failed to enable and start TFTP service"
    systemctl enable tftp.service

    sudo systemctl stop firewalld

    log "Verifying TFTP service status"
    sudo systemctl start tftp
    systemctl status tftp.socket || error "TFTP service is not running"

    log "TFTP server setup completed successfully"
}

