# Tesplan High Availability Database

- Test plan author(s): Maxence Joosten

## Test: Check if 3 nodes are synced

This test is automated due to the last few lines in the `db3.sh` script:

```sh

WSREP_CLUSTER_SIZE=$(sudo mariadb -u root -proot_secure_password --silent --
skip-column-names -e "SHOW STATUS LIKE 'wsrep_cluster_size';" | awk '{print 
$2}')

if [ "${WSREP_CLUSTER_SIZE}" -eq 3 ]; then
        echo "SUCCESS: Galera cluster is fully synced with 3 nodes."
else
        echo "ERROR: Cluster size is ${WSREP_CLUSTER_SIZE}, expected 3."
        exit 1
fi
```

This checks if the cluster size is 3, meaning the setup went well. 

## Test: Disconnecting one of the Databases

For this test, a script has been made (`demo_db.sh`). When running this script you can feed it a few flags:

- `status`: This gives you a view of all the databases and if they are connected or not.
- `connect <db>`: This will connect the second adapter of the given db (i.e. it gets connected to the network).
- `disconnect <db>`: This will disconnect the second adapter of the given db (i.e. it gets disconnected from the network).

Expected result:

- The webserver is still able to be loaded, even when one of the databases gets kicked offline. 
