# New vagrant host

1. add host info to `vagrant-host.yml`

```yml
- name: <hostname>
  box: bento/almalinux-10
  ip: 192.168.102.<ip>
  netmask: 255.255.255.248
```

2. copy `/src/vagrant/provision/template.sh` to `/src/vagrant/provision/<hostname>.sh`
3. add script to under under:

```bash
log "Starting server specific provisioning tasks on ${HOSTNAME}"

# TODO: insert code here, e.g. install Apache, add users (see the provided
# functions in utils.sh), etc.

```
