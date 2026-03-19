# Test Plan

- Test plan author(s): Maxence Joosten

## Test: Webserver (Apache) status and firewall configuration

Test procedure:

1. Log in to the webserver via SSH.
2. Run the command `systemctl status httpd`.
3. Run the command `firewall-cmd --list-services`.

Expected result:

- The status of the Apache service is `active (running)`.
- The firewall output shows at least the `http` and `https` services.

## Test: PHP and required dependencies (packages)

Test procedure:

1. Log in to the webserver via SSH.
2. Run the command `php -v` to check the PHP version.
3. Run the command `dnf list installed | grep php` to verify if the required extensions (mysqlnd, gd, xml, mbstring, json) are installed.

Expected result:

- The terminal shows the installed PHP version without any error messages.
- All required PHP modules are in the list of installed packages.

## Test: SELinux status, policy, and file contexts

Test procedure:

1. Log in to the webserver via SSH.
2. Run the command `sestatus` to check the overall SELinux status and mode.
3. Run the command `getsebool httpd_can_network_connect_db`.
4. Run the command `ls -laZ /var/www/html/` to check the SELinux contexts of the web directory.

Expected result:

- The SELinux status is `enabled` and the Current mode is `enforcing`.
- The boolean status is: `httpd_can_network_connect_db --> on` (or `1`).
- The standard web files have the context `httpd_sys_content_t`.
- The `wp-content` directory shows the read/write context `httpd_sys_rw_content_t`.

## Test: WordPress installation, configuration, and permissions

Test procedure:

1. Log in to the webserver via SSH.
2. Check for the presence of WordPress files with `ls -the oddysey castla /var/www/html/`.
3. Specifically check if `wp-config.php` is present and has the correct owner with `ls -l /var/www/html/wp-config.php`.
4. Navigate with a web browser to the IP address or domain name of the webserver.

Expected result:

- The directory `/var/www/html/` is populated with WordPress core files (such as the `wp-includes` directory).
- The owner and group of all files and directories in `/var/www/html/` is `apache:apache`.
- The file `wp-config.php` is successfully copied from `/vagrant/provisioning/...` to the destination.
- The website loads successfully in the browser (without permission errors or database connection errors related to the server configuration).
