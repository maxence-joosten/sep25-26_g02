#! /bin/bash

set -o errexit
set -o nounset
set -o pipefail

GALERA_ADAPTER=2

ACTION="${1:-status}"
TARGET="${2:-}"

# Automatically find the exact VirtualBox VM name
get_vm_name() {
        local node_name="$1"
        # Search for _db1_, _db2_ etc. in the global VirtualBox VM list
        local vm_name=$(VBoxManage list vms | grep -i "_${node_name}_" | awk '{print $1}' | tr -d '"' | head -n 1)

        if [ -z "${vm_name}" ]; then
                echo "Error: Could not automatically find a VM for '${node_name}'." >&2
                exit 1
        fi

        echo "${vm_name}"
}

# If action is status without target, check all nodes
if [ "${ACTION}" = "status" ] && [ -z "${TARGET}" ]; then
        echo "Checking adapter state for all Galera nodes..."
        for NODE in db1 db2 db3; do
                VM=$(get_vm_name "${NODE}")
                STATE=$(VBoxManage showvminfo "${VM}" --machinereadable |
                        grep "cableconnected${GALERA_ADAPTER}" | cut -d= -f2 | tr -d '"')
                echo "${NODE} - adapter ${GALERA_ADAPTER}: ${STATE}"
        done
        exit 0
fi

# Ensure a target is provided for connect/disconnect
if [ -z "${TARGET}" ]; then
        echo "Usage: $0 [connect|disconnect|status] [db1|db2|db3]"
        exit 1
fi

# Execute the chosen action
case "${ACTION}" in
disconnect)
        VM=$(get_vm_name "${TARGET}")
        echo "Disconnecting ${TARGET} from the Galera network..."
        VBoxManage controlvm "${VM}" setlinkstate${GALERA_ADAPTER} off
        echo "${TARGET} is now offline."
        ;;
connect)
        VM=$(get_vm_name "${TARGET}")
        echo "Reconnecting ${TARGET} to the Galera network..."
        VBoxManage controlvm "${VM}" setlinkstate${GALERA_ADAPTER} on
        echo "${TARGET} is back online."
        ;;
status)
        VM=$(get_vm_name "${TARGET}")
        STATE=$(VBoxManage showvminfo "${VM}" --machinereadable |
                grep "cableconnected${GALERA_ADAPTER}" | cut -d= -f2 | tr -d '"')
        echo "${TARGET} - adapter ${GALERA_ADAPTER}: ${STATE}"
        ;;
*)
        echo "Usage: $0 [connect|disconnect|status] [db1|db2|db3]"
        exit 1
        ;;
esac
