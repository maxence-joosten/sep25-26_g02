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

log "Starting server specific provisioning tasks on ${HOSTNAME}"

if load_network_config_for_host "${HOSTNAME}"; then
    configure_static_network
else
    log "No global static network configuration found for ${HOSTNAME}, skipping"
fi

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
