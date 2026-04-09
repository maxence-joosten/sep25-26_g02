#! /bin/bash
#
# Provisioning script for MariaDB
#
# Author: Mauro Maratta and Maxence Joosten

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

DB_ROOT_PASSWORD="root_secure_password"
DB_WP_PASSWORD="password"

WEBSERVER_IP="192.168.102.201"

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

# Installing needed packages
log "Installing MariaDB..."
sudo dnf install -y epel-release
sudo dnf update -y
sudo dnf install -y mariadb-server

log "Starting MariaDB..."
sudo systemctl enable --now mariadb

# Configuring firewall
log "Configuring firewall..."
sudo firewall-cmd --add-rich-rule="rule family='ipv4' source address='${WEBSERVER_IP}' port protocol='tcp' port='3306' accept" --permanent
sudo firewall-cmd --reload

# Configuring MariaDB and creating WordPress DB
log "Configuring MariaDB..."
sudo mariadb -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

CREATE DATABASE IF NOT EXISTS wordpress_db;
CREATE USER IF NOT EXISTS 'wp_user'@'${WEBSERVER_IP}' IDENTIFIED BY '${DB_WP_PASSWORD}';
GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wp_user'@'${WEBSERVER_IP}';

FLUSH PRIVILEGES;
EOF

log "MariaDB is successfully installed and secured."
