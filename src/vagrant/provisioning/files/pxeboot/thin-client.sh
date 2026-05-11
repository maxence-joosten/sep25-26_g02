#! /bin/bash

set -o errexit
set -o nounset
set -o pipefail

VM_NAME="Syndus-ThinClient"
RAM_MB=2048
VLAN="vlan22"

echo "Checking if ${VM_NAME} already exists..."
if VBoxManage list vms | grep -q "\"${VM_NAME}\""; then
        echo "VM already exists. Deleting the old one..."
        VBoxManage unregistervm "${VM_NAME}" --delete
fi

echo "Creating empty Thin Client VM..."

# Create the machine
VBoxManage createvm --name "${VM_NAME}" --ostype "Linux26_64" --register

# Configure RAM, disable audio, set graphics
VBoxManage modifyvm "${VM_NAME}" --memory ${RAM_MB} --vram 16 --audio none

# Force boot sequence to ONLY use the network (PXE)
VBoxManage modifyvm "${VM_NAME}" --boot1 net --boot2 none --boot3 none --boot4 none

# Attach the network card to the employee VLAN
VBoxManage modifyvm "${VM_NAME}" --nic1 intnet --intnet1 "${VLAN}" --nictype1 82540EM --nicpromisc1 allow-all

echo "Done! The machine '${VM_NAME}' is ready to boot via PXE on ${VLAN}."
