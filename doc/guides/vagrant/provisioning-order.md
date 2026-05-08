# Vagrant Provisioning Order

1. [`Vagrantfile`](../../src/vagrant/Vagrantfile) starts specific provisioning (e.g. `provisioning/web.sh`)
2. Immediately starts [`common.sh`](../../src/vagrant/provisioning/common.sh) with `source ${PROVISIONING_SCRIPTS}/common.sh`
3. When `common.sh` finishes, it continues with the specific provisioning tasks
4. When specific provisioning script finishes, the `Vagrantfile` starts the [`vagrant-fix.sh`](../../src/vagrant/provisioning/vagrant-fix.sh) script
