# SEP — Source Code

Automation and configuration for the entire infrastructure.

---

## Directory overview

| Directory | Purpose |
|---|---|
| [`vagrant/`](./vagrant/) | Core Linux infrastructure (Vagrant-managed VMs) |
| [`local-setup/`](./local-setup/) | Lightweight local simulation (no physical Cisco needed) |
| [`windows/`](./windows/) | Windows Server & client provisioning (Active Directory) |

---

## `vagrant/` — Linux infrastructure

Data-driven Vagrant setup. All VMs are defined in [`vagrant-hosts.yml`](./vagrant/vagrant-hosts.yml) and provisioned by scripts in [`provisioning/`](./vagrant/provisioning/).

### VMs

| VM | VLAN | IP | Role |
|---|---|---|---|
| `db-lb` | 33 | 192.168.102.199 | HAProxy load balancer for the DB cluster |
| `db1` / `db2` / `db3` | 33 | .200 – .202 | MariaDB Galera cluster nodes |
| `web` | 33 | .203 | WordPress web server |
| `nextcloud` | 33 | .204 | Nextcloud file-sharing server |
| `enterprise-storage` | 33 | .206 | Storage server (6 attached disks) |
| `reverse-proxy` | 11 | .236 | NGINX reverse proxy |
| `tftp` | 1 | .229 | TFTP/PXE boot server |

### Provisioning scripts (`provisioning/`)

| Script | Description |
|---|---|
| `<hostname>.sh` | Per-VM provisioning (one per VM listed above) |
| [`common.sh`](./vagrant/provisioning/common.sh) | Shared setup sourced by host scripts (bash aliases, etc.) |
| [`galera.sh`](./vagrant/provisioning/galera.sh) | Galera cluster setup (called by `db1.sh`, `db2.sh`, `db3.sh`) |
| [`vagrant-fix.sh`](./vagrant/provisioning/vagrant-fix.sh) | Fixes applied to **every** VM after its own script |
| [`util.sh`](./vagrant/provisioning/util.sh) | Shared utility functions |
| [`template.sh`](./vagrant/provisioning/template.sh) | Skeleton for new provisioning scripts |

### Config files (`provisioning/files/`)

| Path | Used by |
|---|---|
| `reverse-proxy/nginx.conf` | Reverse proxy |
| `nextcloud/99-nextcloud.ini` / `nextcloud.conf` | Nextcloud PHP & web config |
| `web/wp-config.php` | WordPress |
| `db/demo_db.sh` | Demo database setup |
| `pxeboot/thin-client.sh` | PXE/thin-client boot |
| `vagrant-fix/def-route` / `def-route.bash-completion` | Default-route script & tab-completion |
| `common/bashrc` / `bash_aliases` | Shell customisations for all VMs |
| `es/` | Virtual disk images for enterprise-storage |

### Cisco configs (`cisco/`)

| File | Contents |
|---|---|
| `router_config.txt` | Current router configuration |
| `router_iteratie1.txt` | Router config from iteration 1 |
| `router_r1.txt` / `router_r2.txt` | Per-router configurations |
| `switch_config.txt` | Switch configuration |

### Other files

| File | Description |
|---|---|
| [`Vagrantfile`](./vagrant/Vagrantfile) | Generic data-driven Vagrantfile (reads `vagrant-hosts.yml`) |
| [`start`](./vagrant/start) | Convenience script to boot the environment |

---

## `local-setup/` — Local simulation

A minimal VirtualBox environment for testing without physical Cisco hardware.

| File | Description |
|---|---|
| [`Vagrantfile`](./local-setup/Vagrantfile) | Defines 3 VMs: `router`, `router-minimal`, `client` |
| [`router.sh`](./local-setup/router.sh) | Full Debian router (VLAN routing + services) |
| [`router-minimal.sh`](./local-setup/router-minimal.sh) | Layer-3 routing only (no extra services) |
| [`client.sh`](./local-setup/client.sh) | Debian client with optional XFCE GUI |

---

## `windows/` — Active Directory

PowerShell scripts for automated Windows Server and client setup. Manages two forests: `g02-syndus.internal` and `g02-nexus.internal`.

| Directory | Scripts | Description |
|---|---|---|
| [`server1/`](./windows/server1/) | `server1-0.sh` → `server1-3.ps1` | First DC + OU/user provisioning (CSV data in `users.csv`, `ous.csv`) |
| [`server2/`](./windows/server2/) | `server2-0.ps1`, `server2-1.ps1` | Second DC (different forest) |
| [`server3/`](./windows/server3/) | `server3-0.ps1` → `server3-2.ps1` | Third DC + OU/user provisioning (CSV data in `users.csv`, `ous.csv`) |
| [`client/`](./windows/client/) | `client-0.ps1` → `client-2.ps1` | Windows client domain join |

Scripts are numbered in **execution order** (`-0` first, then `-1`, etc.).
