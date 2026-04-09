# Netwerk overview

## Router

| Poort   | Omsschrijving        | ip-adres           |
| ------- | -------------------- | ------------------ |
| g0/0    | uplink (naar buiten) | 192.168.102.128/25 |
| g0/1.1  | uplink (naar buiten) | 192.168.102.217    |
| g0/1.11 | uplink (naar buiten) | 192.168.102.209    |
| g0/1.22 | uplink (naar buiten) | 192.168.102.129    |
| g0/1.33 | uplink (naar buiten) | 192.168.102.193    |

### Subnets

- **VLAN 22:** Workstation employees
  - static ip's
- **VLAN 33:** Internal servers
  - DHCP
- **VLAN 11:** DMZ
  - statis ip's
- **VLAN 1:** Network management
  - statis ip's
  - for switch, router, tftp

| VLAN | Poort | hosts | Network Adress  | Prefix | subnet mask     | Range                             | Broadcast       |
| ---- | ----- | ----- | --------------- | ------ | --------------- | --------------------------------- | --------------- |
| 22   | 1-6   | 62    | 192.168.102.128 | /26    | 255.255.255.192 | 192.168.102.129 - 192.168.102.190 | 192.168.102.191 |
| 33   | 7-12  | 14    | 192.168.102.192 | /28    | 255.255.255.240 | 192.168.102.193 - 192.168.102.206 | 192.168.102.207 |
| 11   | 13-18 | 6     | 192.168.102.208 | /29    | 255.255.255.248 | 192.168.102.209 - 192.168.102.214 | 192.168.102.215 |
| 1    | 19-24 | 6     | 192.168.102.216 | /29    | 255.255.255.248 | 192.168.102.217 - 192.168.102.222 | 192.168.102.223 |

## Adressentable - iteration 1

| Apparaat     | VLAN | IP-adres | Gateway | prefix |
| ------------ | ---- | -------- | ------- | ------ |
| Router       | 1    | .217     |         | /29    |
| Switch       | 1    | .218     | .217    | /29    |
| TFTP         | 1    | .219     | .219    | /29    |
| Reverse      | 11   | .210     | .209    | /29    |
| Webserver    | 33   | .194     | .193    | /28    |
| Databank     | 33   | .195     | .193    | /28    |
| Win server 1 | 33   | .196     | .193    | /28    |
| nextcloud    | 33   | .197     | .193    | /28    |
| Win server 2 | 33   | .198     | .193    | /28    |
| Win server 3 | 33   | .199     | .193    | /28    |

## Extended table - iteration 2 + extentions

| Apparaat            | VLAN | IP-adres | Gateway | prefix |
| ------------------- | ---- | -------- | ------- | ------ |
| Router1             | 1    | .217     |         | /29    |
| Router2             | 1    | .218     |         | /29    |
| Switch              | 1    | .219     | .217    | /29    |
| TFTP                | 1    | .220     | .219    | /29    |
| pxeboot             | 1    | .221     | .219    | /29    |
| Reverse             | 11   | .210     | .209    | /29    |
| db-loadbalancer     | 33   | .195     | .193    | /28    |
| db-node1            | 33   | .194     | .193    | /28    |
| db-node2            | 33   | .195     | .193    | /28    |
| db-node3            | 33   | .196     | .193    | /28    |
| Win server 1        | 33   | .197     | .193    | /28    |
| Win server 2        | 33   | .198     | .193    | /28    |
| Win server 3        | 33   | .199     | .193    | /28    |
| Webserver           | 33   | .200     | .193    | /28    |
| nextcloud           | 33   | .201     | .193    | /28    |
| netbox              | 33   | .202     | .193    | /28    |
| iot                 | 33   | .203     | .193    | /28    |
