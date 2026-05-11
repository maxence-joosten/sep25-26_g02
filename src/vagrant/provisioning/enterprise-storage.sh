#! /bin/bash
#
# Template provisioning script
# Copy this when configuring a new host
#
# Author: Mauro Maratta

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

# ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== =====
# == ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ==

echo '>>> Step 0: Installs'
sudo dnf install -y epel-release
sudo dnf update -y

echo '>>> Step 1.0: Install mdadm'
sudo dnf install -y mdadm

echo '>>> Step 1.1: All available discs'
fdisk -l

echo '>>> Step 2.0: Create RAID-partitions'

for DISK in /dev/sdb /dev/sdc /dev/sdd /dev/sde /dev/sdf /dev/sdg; do
        echo "Partitioneren van $DISK..."

        parted "$DISK" --script mklabel gpt
        parted "$DISK" --script --align optimal mkpart primary 0% 100%
        parted "$DISK" set 1 raid on
done

sleep 2
partprobe

echo 'Result:'
lsblk

echo '>>> Step 2.1: RAID 1'

mdadm --zero-superblock --force /dev/sdb1 /dev/sdc1 2>/dev/null || true

mdadm --create /dev/md0 \
        --level=1 \
        --raid-devices=2 \
        /dev/sdb1 /dev/sdc1 \
        --run \
        --assume-clean

echo '>>> Step 2.2: RAID 5'

mdadm --zero-superblock --force /dev/sdd1 /dev/sde1 /dev/sdf1 /dev/sdg1 2>/dev/null || true

mdadm --create /dev/md1 \
        --level=5 \
        --raid-devices=3 \
        /dev/sdd1 /dev/sde1 /dev/sdf1 \
        --spare-devices=1 \
        /dev/sdg1 \
        --run \
        --assume-clean

echo '>>> Step 2.3: Result'
lsblk

echo '>>>  Step 3.0: Create filesystem'

mkfs.ext4 -F -L "raid1-os" /dev/md0
mkfs.ext4 -F -L "raid5-data" /dev/md1

echo '>>>  Step 4.0: /dev/md1 mounten op /data'

mkdir -p /data
mount /dev/md1 /data

UUID_MD1=$(blkid -s UUID -o value /dev/md1)

grep -q '/data' /etc/fstab ||
        echo "UUID=${UUID_MD1}  /data  ext4  defaults  0  2" >>/etc/fstab

echo '>>>  Step 5.0: Save RAID configuration'

mkdir -p /etc/mdadm
mdadm --detail --scan >/etc/mdadm.conf

dracut --force

echo '>>> Step 6.0: Configure NFS for Thin Client Root'

sudo dnf install -y nfs-utils

# Create the network folder that acts as the thin client hard drive
sudo mkdir -p /data/thin_root

sudo chmod 755 /data/thin_root

# Export this folder exclusively to VLAN 22 (Employees) with READ-WRITE permissions
cat <<EOF >/etc/exports
/data/thin_root 192.168.102.128/26(rw,sync,no_root_squash,no_subtree_check,insecure)
EOF

# Enable and start NFS services
sudo systemctl enable --now nfs-server rpcbind

# Disable firewall completely for lab environments
sudo systemctl disable --now firewalld

# Reload exports
exportfs -rav

echo '>>> Step 7.0: Generate Minimal Thin Client OS (Wayland/Weston)'

if [ ! -f "/data/thin_root/etc/os-release" ]; then

        log "Building AlmaLinux 9 OS in /data/thin_root... (This will take a few minutes!)"

        sudo dnf --installroot=/data/thin_root \
                --releasever=9 \
                --nogpgcheck \
                install -y \
                almalinux-release \
                epel-release \
                systemd \
                dnf \
                NetworkManager \
                iproute \
                iputils \
                dracut \
                kernel \
                nfs-utils \
                passwd \
                openssh-server \
                vim \
                less \
                bash \
                coreutils \
                procps-ng \
                weston \
                wayland-utils \
                firefox

        echo '>>> Configure root account'

        sudo chroot /data/thin_root passwd -d root

        echo '>>> Configure networking'

        sudo systemctl enable NetworkManager --root=/data/thin_root

        echo '>>> Configure fstab'

        cat <<EOF >/data/thin_root/etc/fstab
proc        /proc       proc        defaults        0 0
sysfs       /sys        sysfs       defaults        0 0
devtmpfs    /dev        devtmpfs    defaults        0 0
tmpfs       /run        tmpfs       defaults        0 0
tmpfs       /tmp        tmpfs       defaults,mode=1777 0 0
tmpfs       /var/log    tmpfs       defaults        0 0
tmpfs       /var/tmp    tmpfs       defaults        0 0
EOF

        echo '>>> Configure Weston auto start'

        mkdir -p /data/thin_root/root

        cat <<EOF >/data/thin_root/root/.bash_profile
export XDG_RUNTIME_DIR=/tmp/runtime-root
mkdir -p \$XDG_RUNTIME_DIR
chmod 700 \$XDG_RUNTIME_DIR

weston
EOF

        chmod 644 /data/thin_root/root/.bash_profile

        echo '>>> Disable SELinux inside thin client'

        sed -i 's/^SELINUX=.*/SELINUX=disabled/' /data/thin_root/etc/selinux/config

        echo '>>> Create dedicated NFS boot initramfs'

        dracut --force \
                --add "nfs network base" \
                /boot/initramfs-nfs.img \
                $(uname -r)

        log "Thin Client OS built successfully."

else

        log "Thin Client OS already exists in /data/thin_root. Skipping build."

fi

echo '===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ====='
echo '===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ====='
echo 'Done'
echo '== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== =='
echo '== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== =='

echo 'Good to know:'
echo '- Raid status: cat /proc/mdstat'
echo '- Details RAID 1: sudo mdadm --detail /dev/md0'
echo '- Details RAID 5: sudo mdadm --detail /dev/md1'
echo '- Disk free: df -h /data'
echo '- NFS exports: exportfs -v'
