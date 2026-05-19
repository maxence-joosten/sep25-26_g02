# Testplan Storage & Thin Client Server

- Auteur(s) testplan: Mauro Maratta

## Test: Controleer status van de RAID-arrays

Testprocedure:

```bash
cat /proc/mdstat
```

Verwacht resultaat:

```bash
Personalities : [raid1] [raid5]
md1 : active raid5 sdf1[2] sde1[1] sdd1[0] sdg1[3](S)
      41910272 blocks super 1.2 level 5, 512k chunk, algorithm 2 [3/3] [UUU]

md0 : active raid1 sdc1[1] sdb1[0]
      20958208 blocks super 1.2 [2/2] [UU]

unused devices: <none>
```

## Test: Bekijk gedetailleerde status van RAID 5 (inclusief Spare)

Testprocedure:

```bash
sudo mdadm --detail /dev/md1
```

Verwacht resultaat:

```bash
/dev/md1:
           Version : 1.2
     Creation Time : Mon Mar 30 14:00:00 2026
        Raid Level : raid5
        Array Size : 41910272 (39.97 GiB 42.92 GB)
     Used Dev Size : 20955136 (19.98 GiB 21.46 GB)
      Raid Devices : 3
     Total Devices : 4
       Persistence : Superblock is persistent

       Update Time : Mon Mar 30 14:05:00 2026
             State : clean
    Active Devices : 3
   Working Devices : 4
    Failed Devices : 0
     Spare Devices : 1

            Layout : left-symmetric
        Chunk Size : 512K

Consistency Policy : resync

              Name : server:1  (local to host server)
              UUID : a1b2c3d4:e5f67890:a1b2c3d4:e5f67890
            Events : 12

    Number   Major   Minor   RaidDevice State
       0       8       49        0      active sync   /dev/sdd1
       1       8       65        1      active sync   /dev/sde1
       2       8       81        2      active sync   /dev/sdf1

       3       8       97        -      spare   /dev/sdg1
```

## Test: Controleer filesystem mount en schijfruimte op /data

Testprocedure:

```bash
df -hT /data
```

Verwacht resultaat:

```bash
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md1       ext4   39G   48M   37G   1% /data
```

## Test: Controleer persistente koppeling in fstab

Testprocedure:

```bash
grep '/data' /etc/fstab
```

Verwacht resultaat:

```bash
UUID=a1b2c3d4-e5f6-7890-a1b2-c3d4e5f67890  /data  ext4  defaults  0  2
```

## Test: Kijk of de NFS service draait

Testprocedure:

```bash
sudo systemctl status nfs-server
```

Verwacht resultaat:

```bash
● nfs-server.service - NFS server and services
     Loaded: loaded (/usr/lib/systemd/system/nfs-server.service; enabled; preset: disabled)
     Active: active (exited) since Mon 2026-03-30 14:10:22 UTC; 5min ago
   Main PID: 2345 (code=exited, status=0/SUCCESS)
      Tasks: 0 (limit: 16685)
     Memory: 0B
        CPU: 0s
     CGroup: /system.slice/nfs-server.service
```

## Test: Bekijk de actieve NFS exports

Testprocedure:

```bash
sudo exportfs -v
```

Verwacht resultaat:

```bash
/data/thin_root
		192.168.102.128/26(sync,wdelay,hide,no_subtree_check,ro,secure,no_root_squash,no_all_squash)
```

## Test: Bekijk de firewall instellingen voor NFS

Testprocedure:

```bash
sudo firewall-cmd --list-all
```

Verwacht resultaat:

```bash
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: enp0s3 enp0s8
  sources:
  services: cockpit dhcpv6-client mountd nfs rpc-bind ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
```

## Test: Valideer de aanwezigheid van het Thin Client OS

Testprocedure:

```bash
cat /data/thin_root/etc/os-release
```

Verwacht resultaat:

```bash
NAME="AlmaLinux"
VERSION="9.0 (Emerald Puma)"
ID="almalinux"
ID_LIKE="rhel centos fedora"
VERSION_ID="9.0"
PLATFORM_ID="platform:el9"
PRETTY_NAME="AlmaLinux 9.0 (Emerald Puma)"
ANSI_COLOR="0;34"
LOGO="fedora-logo-icon"
CPE_NAME="cpe:/o:almalinux:almalinux:9::baseos"
HOME_URL="[https://almalinux.org/](https://almalinux.org/)"
DOCUMENTATION_URL="[https://wiki.almalinux.org/](https://wiki.almalinux.org/)"
BUG_REPORT_URL="[https://bugs.almalinux.org/](https://bugs.almalinux.org/)"

ALMALINUX_MANTISBT_PROJECT="AlmaLinux-9"
ALMALINUX_MANTISBT_PROJECT_VERSION="9.0"
REDHAT_SUPPORT_PRODUCT="AlmaLinux"
REDHAT_SUPPORT_PRODUCT_VERSION="9.0"
```
