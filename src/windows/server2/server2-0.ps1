# .../src/Windows/server2/server2-0.ps1
# Script to make server2 VM

# Variables ( in order of use )
$NAME = "server2"
$OS = "Windows2022_64"
$MEMORY = 16048
$CPUS = 4
$SF_PATH = Read-Host "Enter path to shared folder (e.g. C:\Users\<User>\Documents\SEP\shared_folder)"
$ISO = Read-Host "Enter path to Windows Server 2022 ISO (e.g. C:\Users\<User>\Downloads\Win2022.iso)"
$BRIDGE_ADAPTER = Read-Host "Enter name of bridge adapter (e.g. Realtek USB GbE Family Controller)"
$DOMAIN = "g02-syndus.internal"
$KEY = "VDYBN-27WPP-V4HQT-9VMD4-VMK7H"

# Create VM
Write-Output "Creating VM"
VBoxManage createvm --name $NAME --ostype $OS --register

# Hard disk and Storage controller
Write-Output "Adding storage controller and hard disk"
VBoxManage createhd --filename /VirtualBox/$NAME/$NAME.vdi --size 32768
VBoxManage storagectl $NAME --name "SATA Controller" --add sata --controller IntelAHCI
VBoxManage storageattach $NAME --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium /VirtualBox/$NAME/$NAME.vdi

# RAM / CPU / IOAPIC / Clipboard
Write-Output "Configuring VM settings"
VBoxManage modifyvm $NAME --memory $MEMORY --cpus $CPUS --ioapic on --clipboard-mode bidirectional

# Network Interfaces
# NAT for local testing
# VBoxManage modifyvm $NAME --nic1 nat
# Bridged for testing on servers
VBoxManage modifyvm $NAME --nic1 bridged --bridgeadapter1 $BRIDGE_ADAPTER

# Shared folder ( with scripts )
Write-Output "Adding shared folder"
VBoxManage sharedfolder add $NAME --name "shared_folder" --hostpath $SF_PATH --automount

# Unattended installation
Write-Output "Starting unattended installation"
VBoxManage unattended install $NAME `
    --iso=$ISO `
    --user="Administrator" `
    --password="Password@123" `
    --full-user-name="Administrator" `
    --install-additions `
    --time-zone="W. Europe Standard Time" `
    --locale=en_US `
    --country=BE `
    --hostname=$NAME.$DOMAIN `
    --image-index=1 `
    --key=$KEY `
    --start-vm=headless

Write-Output "Server2 VM created"
Write-Output "Restart the VM after it has booted"