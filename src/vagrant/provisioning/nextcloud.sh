#! /bin/bash
#
# Template provisioning script
# Copy this when configuring a new host
#
# Author: Tuur Lammens

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit  # abort on nonzero exitstatus
set -o nounset  # abort on unbound variable
set -o pipefail # don't mask errors in piped commands

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------
# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

NEXTCLOUD_DOMAIN="nextcloud.g02-syndus.internal"
NEXTCLOUD_IP="192.168.102.197"
REVERSE_PROXY_IP="192.168.102.210"
INSTALL_DIR="/var/www/nextcloud"
NEXTCLOUD_ARCHIVE_URL="https://download.nextcloud.com/server/releases/latest.tar.bz2"

NEXTCLOUD_ADMIN_USER="ncadmin"
NEXTCLOUD_ADMIN_PASSWORD="admin"
NEXTCLOUD_LOCAL_USER="student1"
NEXTCLOUD_LOCAL_USER_PASSWORD="25Student26"

NEXTCLOUD_APACHE_CONFIG_ORIGIN="/vagrant/provisioning/files/nextcloud/nextcloud.conf"
NEXTCLOUD_APACHE_CONFIG_DESTINATION="/etc/httpd/conf.d/nextcloud.conf"
NEXTCLOUD_PHP_CONFIG_ORIGIN="/vagrant/provisioning/files/nextcloud/99-nextcloud.ini"
NEXTCLOUD_PHP_CONFIG_DESTINATION="/etc/php.d/99-nextcloud.ini"

CONFIGURE_LDAP=false
LDAP_HOST="192.168.102.196"
LDAP_PORT="389"
LDAP_BASE_DN="DC=g02-syndus,DC=internal"
LDAP_BIND_DN="CN=Administrator,CN=Users,DC=g02-syndus,DC=internal"
LDAP_BIND_PASSWORD="Passw0rd"
LDAP_LOGIN_FILTER="(&(objectClass=user)(sAMAccountName=%uid))"
LDAP_USER_FILTER="(&(objectClass=user))"

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Functions
#------------------------------------------------------------------------------

occ() {
        sudo -u apache php "$INSTALL_DIR/occ" "$@"
}

configure_ldap() {
        if [ "$(occ config:app:get user_ldap provisioning_ldap_done 2>/dev/null || true)" = "1" ]; then
                log "LDAP already configured, skipping"
                return 0
        fi

        log "Configuring Active Directory login (LDAP)"

        occ app:enable user_ldap

        local config_id
        config_id="$(occ ldap:create-empty-config | grep -Eo 's[0-9]+' | head -n 1 || true)"
        if [ -z "$config_id" ]; then
                log "No LDAP config ID returned by occ, skipping LDAP configuration"
                return 0
        fi

        occ ldap:set-config "$config_id" ldapHost "$LDAP_HOST"
        occ ldap:set-config "$config_id" ldapPort "$LDAP_PORT"
        occ ldap:set-config "$config_id" ldapBase "$LDAP_BASE_DN"
        occ ldap:set-config "$config_id" ldapBaseUsers "$LDAP_BASE_DN"
        occ ldap:set-config "$config_id" ldapAgentName "$LDAP_BIND_DN"
        occ ldap:set-config "$config_id" ldapAgentPassword "$LDAP_BIND_PASSWORD"
        occ ldap:set-config "$config_id" ldapLoginFilter "$LDAP_LOGIN_FILTER"
        occ ldap:set-config "$config_id" ldapUserFilter "$LDAP_USER_FILTER"
        occ ldap:set-config "$config_id" ldapUserFilterMode 0
        occ ldap:set-config "$config_id" ldapConfigurationActive 1
        occ ldap:set-config "$config_id" ldapExpertUsernameAttr sAMAccountName
        occ ldap:set-config "$config_id" ldapExpertUUIDUserAttr objectGUID
        occ ldap:set-config "$config_id" ldapExpertUUIDGroupAttr objectGUID
        occ ldap:set-config "$config_id" turnOffCertCheck 1
        occ config:app:set user_ldap provisioning_ldap_done --value="1"
}

remove_cockpit() {
    if rpm -q cockpit > /dev/null 2>&1; then
        log "Cockpit is installed, proceeding with removal"
        if systemctl is-active --quiet cockpit.socket; then
            sudo systemctl stop cockpit.socket
        fi
        if systemctl is-active --quiet cockpit.service; then
            sudo systemctl stop cockpit.service
        fi
        if systemctl is-enabled --quiet cockpit.socket; then
            sudo systemctl disable cockpit.socket
        fi
        if systemctl is-enabled --quiet cockpit.service; then
            sudo systemctl disable cockpit.service
        fi
        sudo dnf remove -y cockpit
    fi
}

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

log "Starting server specific provisioning tasks on ${HOSTNAME}"

log "Updating dnf"
sudo dnf install -y epel-release
sudo dnf update -y 
log "Installing required packages"
sudo dnf install -y \
        bash-completion \
        httpd \
        php \
        php-cli \
        php-common \
        php-process \
        php-gd \
        php-mbstring \
        php-intl \
        php-xml \
        php-zip \
        php-curl \
        php-ldap \
        php-gmp \
        php-bcmath \
        php-pecl-apcu \
        php-pecl-imagick \
        policycoreutils-python-utils \
        bzip2 \
        tar \
        wget \
        unzip

sudo install -D -m 644 -o root -g root \
  "$NEXTCLOUD_APACHE_CONFIG_ORIGIN" \
  "$NEXTCLOUD_APACHE_CONFIG_DESTINATION"
sudo restorecon "$NEXTCLOUD_APACHE_CONFIG_DESTINATION"

sudo install -D -m 644 -o root -g root \
  "$NEXTCLOUD_PHP_CONFIG_ORIGIN" \
  "$NEXTCLOUD_PHP_CONFIG_DESTINATION"
sudo restorecon "$NEXTCLOUD_PHP_CONFIG_DESTINATION"

log "Downloading and installing Nextcloud"
if [ ! -f "${INSTALL_DIR}/version.php" ]; then
        cd /tmp
        wget -q -O nextcloud-latest.tar.bz2 "$NEXTCLOUD_ARCHIVE_URL"
        tar -xjf nextcloud-latest.tar.bz2
        rm -rf "$INSTALL_DIR"
        mv /tmp/nextcloud "$INSTALL_DIR"
fi

mkdir -p "$INSTALL_DIR/data"
chown -R apache:apache "$INSTALL_DIR"

if semanage fcontext -l | grep -q "${INSTALL_DIR}(/.*)?"; then
        semanage fcontext -m -t httpd_sys_rw_content_t "${INSTALL_DIR}(/.*)?"
else
        semanage fcontext -a -t httpd_sys_rw_content_t "${INSTALL_DIR}(/.*)?"
fi
restorecon -R "$INSTALL_DIR"

setsebool -P httpd_can_network_connect 1
setsebool -P httpd_unified 1

if ! firewall-cmd --quiet --query-service=http; then
        firewall-cmd --permanent --add-service=http
        firewall-cmd --reload
fi

log "Ensuring Apache is enabled"
systemctl enable httpd
systemctl restart httpd

if [ ! -f "${INSTALL_DIR}/config/config.php" ]; then
        log "Running initial Nextcloud setup"
        occ maintenance:install \
                --database sqlite \
                --database-name nextcloud \
                --admin-user "$NEXTCLOUD_ADMIN_USER" \
                --admin-pass "$NEXTCLOUD_ADMIN_PASSWORD"
fi

log "Configuring trusted domains and reverse proxy settings"
occ config:system:set trusted_domains 0 --value="${NEXTCLOUD_DOMAIN}"
occ config:system:set trusted_domains 1 --value="${NEXTCLOUD_IP}"
occ config:system:set trusted_proxies 0 --value="${REVERSE_PROXY_IP}"
occ config:system:set overwritehost --value="${NEXTCLOUD_DOMAIN}"
occ config:system:set overwriteprotocol --value="https"
occ config:system:set overwrite.cli.url --value="https://${NEXTCLOUD_DOMAIN}"
occ config:system:set default_phone_region --value="BE"

log "Creating local Nextcloud user"
if ! occ user:info "$NEXTCLOUD_LOCAL_USER" >/dev/null 2>&1; then
        sudo -u apache env OC_PASS="$NEXTCLOUD_LOCAL_USER_PASSWORD" \
                php "$INSTALL_DIR/occ" user:add --password-from-env --display-name="Student 1" "$NEXTCLOUD_LOCAL_USER"
fi

if [ "$CONFIGURE_LDAP" = true ]; then
        configure_ldap
fi

log "Installing and enabling required Nextcloud apps"
occ app:install calendar || occ app:enable calendar || true
occ app:install forms || occ app:enable forms || true

#------------------------------------------------------------------------------
# Services
#------------------------------------------------------------------------------

remove_cockpit

log "Nextcloud provisioning completed"
