# Setup network

## setup TFTP
`vagrant up TFTP`

## setup router
`enable`
`conf t`
`interface g0/0/1`
`ip address 192.168.102.217 255.255.255.248`
`exit` 
`exit` 
`Router(config)# ip tftp source-interface GigabitEthernet0/0/0`

`copy tftp running-config`
`Address or name of remote host []? 192.168.102.219`
`Source filename []? router_config.txt`
`Destination filename []? running-config`


## setup switch
`enable`
`conf t`
`interface vlan1`
`ip address 192.168.102.218 255.255.255.248`

`copy tftp running-config`
`Address or name of remote host []? 192.168.102.219`
`Source filename []? switch_config.txt`
`Destination filename []? running-config`