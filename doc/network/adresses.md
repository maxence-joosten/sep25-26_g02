# Netwerk overzicht

## Router

| Poort | Omsschrijving        | ip-adres         |
| ----- | -------------------- | ---------------- |
| g0/0  | uplink (naar buiten) | 192.168.102.2/30 |

## Switch

### Vlans

| Poort | Omsschrijving |   Range    | Prefix |
| ----- | ------------- |------------|--------|
| 1-6   | VLAN 1        | .145 - 150 | /29    |
| 7-12  | VLAN 11       | .153 - .158| /29    |
| 13-18 | Vlan 33       | .129 - .142| /28    |
| 19-24 | Vlan 22       | .161 - .254| ? (/26 /27)|

### Poorten

| Poort  | Omsschrijving      |
| ------ | ------------------ |


## Adressentabel

| Apparaat      | VLAN | IP-adres       | Gateway       | prefix |
| ------------- | ---- | -------------- | ------------- | ------ |
| Router        | 1    | .145           |               | /29    |
| Switch        | 1    | .146           |   .145        | /29    |
| TFTP          | 1    | .147           |   .145        | /29    |
| Reverse       | 11   | .153           |   .153        | /29    |
| AD Windows    | 33   | .129           |   .129        | /28    |
| Webserver     | 33   | .130           |   .129        | /28    |
| Databank      | 33   | .131           |   .129        | /28    |
