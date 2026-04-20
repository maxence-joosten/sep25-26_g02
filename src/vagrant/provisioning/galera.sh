#! /bin/bash
#
# Provisioning script for MariaDB Galera Nodes
# (Called by db1.sh, db2.sh, db3.sh)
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

DB_ROOT_PASSWORD="root_secure_password"
DB_WP_PASSWORD="password"

LB_IP="192.168.102.199"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting Galera cluster provisioning tasks on ${HOSTNAME} (Node ID: ${NODE_ID})"

log "Installing MariaDB and Galera dependencies..."
sudo dnf install -y epel-release
sudo dnf update -y
sudo dnf install -y mariadb-server mariadb-server-galera galera rsync policycoreutils-python-utils

log "Configuring firewall..."
# Allow Load Balancer to connect to MySQL
sudo firewall-cmd --add-rich-rule="rule family='ipv4' source address='${LB_IP}' port protocol='tcp' port='3306' accept" --permanent
# Allow Galera cluster communication ports
sudo firewall-cmd --add-port=4567/tcp --permanent
sudo firewall-cmd --add-port=4567/udp --permanent
sudo firewall-cmd --add-port=4568/tcp --permanent
sudo firewall-cmd --add-port=4444/tcp --permanent
sudo firewall-cmd --reload

log "Writing Galera Configuration..."
cat <<EOF | sudo tee /etc/my.cnf.d/galera.cnf
[galera]
wsrep_on=ON
wsrep_provider=/usr/lib64/galera/libgalera_smm.so
wsrep_cluster_name="wordpress_cluster"
wsrep_cluster_address="gcomm://192.168.102.200,192.168.102.201,192.168.102.202"
wsrep_node_address="${NODE_IP}"
wsrep_node_name="db${NODE_ID}"
wsrep_sst_method=rsync
binlog_format=row
default_storage_engine=InnoDB
innodb_autoinc_lock_mode=2
bind-address=0.0.0.0
EOF

# Bootstrap the cluster on Node 1, join the cluster on Nodes 2 & 3
if [ "${NODE_ID}" -eq 1 ]; then
        log "Bootstrapping the Galera cluster (Primary Node)..."
        sudo galera_new_cluster

        log "Securing MariaDB and creating WordPress DB..."
        sudo mariadb -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

CREATE DATABASE IF NOT EXISTS wordpress_db;
CREATE USER IF NOT EXISTS 'wp_user'@'${LB_IP}' IDENTIFIED BY '${DB_WP_PASSWORD}';
GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wp_user'@'${LB_IP}';

FLUSH PRIVILEGES;
EOF
else
        log "Joining existing Galera cluster..."
        sudo systemctl enable --now mariadb
fi

log "Galera Node ${NODE_ID} successfully provisioned and secured."
