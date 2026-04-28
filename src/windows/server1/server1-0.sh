#!/bin/bash
# .../src/Windows/server1/server1-0.sh
# Script to make server1 VM (Bash translation for Fedora)

# Global Variables
NAME="server1"
OS="Windows2022_64"
MEMORY=2048
CPUS=2
DOMAIN="g02-syndus.internal"
KEY="VDYBN-27WPP-V4HQT-9VMD4-VMK7H"
VM_DIR="$HOME/VirtualBox VMs/$NAME"
VDI_PATH="$VM_DIR/$NAME.vdi"

prompt_user() {
    read -p "Enter path to shared folder (e.g. /home/user/Documents/SEP/shared_folder): " SF_PATH
    read -p "Enter path to Windows Server 2022 ISO (e.g. /home/user/Downloads/Win2022.iso): " ISO
    read -p "Enter path to VirtualBox Guest Additions ISO (e.g. /home/trgr/.config/VirtualBox/VBoxGuestAdditions_7.2.6.iso): " VBGE_ISO
    export SF_PATH
    export ISO
    export VBGE_ISO
}

cleanup_existing_vm() {
    if VBoxManage list vms | grep -q "\"$NAME\""; then
        echo "VM '$NAME' already exists. Removing it for a clean start..."
        VBoxManage unregistervm "$NAME" --delete
    fi
    mkdir -p "$VM_DIR"
}

create_vm() {
    echo "Creating VM"
    VBoxManage createvm --name "$NAME" --ostype "$OS" --register
}

configure_storage() {
    echo "Adding storage controller and hard disk"
    VBoxManage createhd --filename "$VDI_PATH" --size 32768
    VBoxManage storagectl "$NAME" --name "SATA Controller" --add sata --controller IntelAHCI
    VBoxManage storageattach "$NAME" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "$VDI_PATH"
}

configure_settings() {
    echo "Configuring VM settings"
    VBoxManage modifyvm "$NAME" --memory "$MEMORY" --cpus "$CPUS" --ioapic on --clipboard-mode bidirectional
}

configure_network() {
    echo "Configuring network interfaces"
    # NAT for local testing
    VBoxManage modifyvm "$NAME" --nic1 nat
}

add_shared_folder() {
    echo "Adding shared folder"
    VBoxManage sharedfolder add "$NAME" --name "shared_folder" --hostpath "$SF_PATH" --automount
}

unattended_install() {
    # Use provided path or search for Geust Additions ISO
    ADDITIONS_ISO="$VBGE_ISO"
    if [ -z "$ADDITIONS_ISO" ]; then
        ADDITIONS_ISO=$(find /usr/share/virtualbox /usr/lib/virtualbox /usr/lib64/virtualbox -name "VBoxGuestAdditions.iso" 2>/dev/null | head -n 1)
    fi

    ADDITIONS_FLAG=""
    if [ -n "$ADDITIONS_ISO" ] && [ -f "$ADDITIONS_ISO" ]; then
        echo "Using Guest Additions at: $ADDITIONS_ISO"
        ADDITIONS_FLAG="--additions-iso=$ADDITIONS_ISO --install-additions"
    else
        echo "Warning: VBoxGuestAdditions.iso not found or invalid. Skipping guest additions installation."
    fi

    echo "Starting unattended installation"
    VBoxManage unattended install "$NAME" \
        --iso="$ISO" \
        --user="Administrator" \
        --password="Password@123" \
        --full-user-name="Administrator" \
        $ADDITIONS_FLAG \
        --time-zone="W. Europe Standard Time" \
        --locale=en_US \
        --country=BE \
        --hostname="$NAME.$DOMAIN" \
        --image-index=1 \
        --key="$KEY" \
        --start-vm=headless
}

main() {
    prompt_user
    cleanup_existing_vm
    create_vm
    configure_storage
    configure_settings
    configure_network
    add_shared_folder
    unattended_install

    echo "Server1 VM created"
    echo "Restart the VM after it has booted"
}

main
