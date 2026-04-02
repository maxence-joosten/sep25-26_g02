# Testplan Database

- Auteur(s) testplan: Mauro Maratta

## Test: Test of je de webserver kan pingen

Testprocedure:

```bash
ping 192.168.102.194 -c 4
```

Verwacht resultaat:

```bash
64 bytes from 192.168.102.194: icmp_seq=1 ttl=64 time=5.93 ms
64 bytes from 192.168.102.194: icmp_seq=2 ttl=64 time=1.95 ms
64 bytes from 192.168.102.194: icmp_seq=3 ttl=64 time=1.66 ms
64 bytes from 192.168.102.194: icmp_seq=4 ttl=64 time=1.42 ms
^C
--- 192.168.102.194 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3008ms
rtt min/avg/max/mdev = 1.420/2.739/5.933/1.853 ms
```

===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ==
== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== =====

## Test: Kijk of de service draait

Testprocedure:

```bash
sudo systemctl status mariadb
```

Verwacht resultaat:

```bash
● mariadb.service - MariaDB 10.11 database server
     Loaded: loaded (/usr/lib/systemd/system/mariadb.service; enabled; preset: disabled)
     Active: active (running) since Mon 2026-03-30 13:11:51 UTC; 11min ago
 Invocation: c6bd45fabd8440d98b8dfdeae0642211
       Docs: man:mariadbd(8)
             https://mariadb.com/kb/en/library/systemd/
    Process: 1098 ExecStartPre=/usr/libexec/mariadb-check-socket (code=exited, status=0/SUCCESS)
    Process: 1158 ExecStartPre=/usr/libexec/mariadb-prepare-db-dir mariadb.service (code=exited, status=0/SUCCESS)
    Process: 1549 ExecStartPost=/usr/libexec/mariadb-check-upgrade (code=exited, status=0/SUCCESS)
   Main PID: 1234 (mariadbd)
     Status: "Taking your SQL requests now..."
      Tasks: 8 (limit: 16685)
     Memory: 128.3M (peak: 131.4M)
        CPU: 1.006s
     CGroup: /system.slice/mariadb.service
             └─1234 /usr/libexec/mariadbd --basedir=/usr
```

===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ==
== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== =====

## Test: Bekijk de firwall instellingen

Testprocedure:

```bash
sudo firewall-cmd  --list-all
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
  services: cockpit dhcpv6-client ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
        rule family="ipv4" source address="192.168.102.194" port port="3306" protocol="tcp" accept
```
