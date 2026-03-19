# Testplan

- Test plan author(s): Tuur Lammens

## Test: Reverse proxy VM is created and provisioned correctly

Test procedure:

1. Go to `src/vagrant`.
2. Run `vagrant up reverse-proxy`.
3. Verify that both host-specific provisioning (`provisioning/reverse-proxy.sh`) and global provisioning (`provisioning/vagrant-fix.sh`) complete without errors.
4. Verify with `vagrant ssh reverse-proxy -c "hostnamectl --static"` that the hostname is `reverse-proxy`.

Expected result:

- The `reverse-proxy` VM starts successfully with IP `192.168.102.210/29` as defined in `vagrant-hosts.yml`.
- Provisioning does not fail and completes without `errexit` errors.
- The hostname is `reverse-proxy`.

## Test: Global network fix from vagrant-fix.sh is applied

Test procedure:

1. Run `vagrant ssh reverse-proxy`.
2. Check the NetworkManager value with `nmcli -g ipv4.never-default con show enp0s3`.
3. Check the active route information with `ip route`.

Expected result:

- `ipv4.never-default` is set to `yes` for `enp0s3`.
- The default route is not pushed via `enp0s3` (the fix in `provisioning/vagrant-fix.sh` is effective).

## Test: Nginx and required packages are installed

Test procedure:

1. Check installation of `nginx` & `bash-completions` with `rpm -q nginx bash-completions`.

Expected result:

- `nginx` and `bash-completion` are installed.

## Test: Nginx configuration file is deployed correctly

Test procedure:

1. Check that `/etc/nginx/conf.d/reverse_proxy.conf` exists with `ls -l /etc/nginx/conf.d/reverse_proxy.conf`.
2. Compare its content with the source `/vagrant/provisioning/files/reverse-proxy/nginx-config.conf`.
3. Check syntax with `sudo nginx -t`.

Expected result:

- The configuration file exists at the target path with root ownership and read permissions.
- The config contains redirect `80 -> 443`, TLS settings, and `proxy_pass` to `192.168.102.194` and `192.168.102.197`.
- `nginx -t` reports a valid configuration.

## Test: SSL certificate is created in the expected directory

Test procedure:

1. Check certificate and key presence with `ls -l /etc/nginx/ssl/proxy.crt /etc/nginx/ssl/proxy.key`.
2. Check certificate subject with `openssl x509 -in /etc/nginx/ssl/proxy.crt -noout -subject`.

Expected result:

- `proxy.crt` and `proxy.key` exist under `/etc/nginx/ssl`.
- The certificate contains `CN=*.g02-syndus.internal`.
- Nginx can start with this certificate (no SSL-related errors in `nginx -t`).

## Test: Fingerprinting hardening is active

Test procedure:

1. Check in `/etc/nginx/conf.d/reverse_proxy.conf` that `server_tokens off;` is present. Commando: `cat /etc/nginx/conf.d/reverse_proxy.conf | grep "server_tokens"`
2. Check that `proxy_hide_header X-Powered-By;` and `proxy_hide_header Server;` are present.
3. Send a request from host or client: `curl -k -I https://g02-syndus.internal --resolve g02-syndus.internal:443:192.168.102.210`.

Expected result:

- Nginx does not expose version information in headers.
- `X-Powered-By` and backend `Server` headers are hidden by the proxy.
- If the `headers-more` module is available, the `Server` header is overwritten to `Microsoft-IIS/10.0`.

## Test: SELinux boolean for reverse-proxy upstream connectivity is enabled

Test procedure:

1. Check with `getsebool httpd_can_network_connect`.

Expected result:

- Output contains `httpd_can_network_connect --> on`.
- There are no SELinux blocks for proxy connections to backend web servers.

## Test: Firewall allows only the intended web services

Test procedure:

1. Check active services with `sudo firewall-cmd --list-services`.
2. Check explicitly with:
   `sudo firewall-cmd --query-service=http`
   `sudo firewall-cmd --query-service=https`
   `sudo firewall-cmd --query-service=cockpit`

Expected result:

- `http` and `https` are allowed.
- `cockpit` is not allowed.
- The firewall configuration is persistent and remains correct after reboot.

## Test: Services run in the expected state

Test procedure:

1. Check Nginx with `systemctl is-enabled nginx` and `systemctl is-active nginx`.
2. Check Cockpit with `systemctl is-enabled cockpit.socket` and `systemctl is-active cockpit.socket`.

Expected result:

- Nginx is `enabled` and `active`.
- Cockpit socket/service are disabled or inactive.

## Test: HTTP is enforced to HTTPS

Test procedure:

1. Run from host or test client:
   `curl -I http://g02-syndus.internal --resolve g02-syndus.internal:80:192.168.102.210`.
2. Inspect the response headers.

Expected result:

- Response status is `301`.
- `Location` header points to `https://g02-syndus.internal/...`.

## Test: Reverse proxy routes correctly to web and nextcloud backends

Test procedure:

1. Test main site:
   `curl -k -I https://g02-syndus.internal --resolve g02-syndus.internal:443:192.168.102.210`.
2. Test `www` alias:
   `curl -k -I https://www.g02-syndus.internal --resolve www.g02-syndus.internal:443:192.168.102.210`.
3. Test nextcloud host:
   `curl -k -I https://nextcloud.g02-syndus.internal --resolve nextcloud.g02-syndus.internal:443:192.168.102.210`.

Expected result:

- All requests return a valid HTTP response (no `502`/`503`).
- `g02-syndus.internal` and `www.g02-syndus.internal` are proxied to backend `192.168.102.194`.
- `nextcloud.g02-syndus.internal` is proxied to backend `192.168.102.197`.

## Test: Provisioning is idempotent (repeatable without regression)

Test procedure:

1. Check provisioning output for errors each time.
2. Repeat core checks: `nginx -t`, `systemctl is-active nginx`, `firewall-cmd --list-services`.

Expected result:

- Repeated provisioning causes no errors and does not create a broken configuration.
- Nginx configuration remains valid.
- SSL files, firewall settings, and SELinux settings remain consistent.

