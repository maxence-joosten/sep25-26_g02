#!/bin/bash
export NODE_ID=3
export NODE_IP="192.168.102.202"
source /vagrant/provisioning/galera.sh

sleep 15

WSREP_CLUSTER_SIZE=$(sudo mariadb -u root -proot_secure_password --silent --skip-column-names -e "SHOW STATUS LIKE 'wsrep_cluster_size';" | awk '{print $2}')

if [ "${WSREP_CLUSTER_SIZE}" -eq 3 ]; then
        echo "SUCCESS: Galera cluster is fully synced with 3 nodes."
else
        echo "ERROR: Cluster size is ${WSREP_CLUSTER_SIZE}, expected 3."
        exit 1
fi
