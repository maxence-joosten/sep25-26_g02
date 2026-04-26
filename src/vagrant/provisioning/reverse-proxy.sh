#! /bin/bash
#
# Provisioning script for the Reverse-proxy server (NGINX version)
# Author: Tuur Lammens

#------------------------------------------------------------------------------ 
# Bash settings 
#------------------------------------------------------------------------------
set -o errexit
set -o nounset
set -o pipefail

#------------------------------------------------------------------------------ 
# Variables 
#------------------------------------------------------------------------------
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/reverse-proxy"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

NGINX_VERSION="1.26.0"

# nginx vars
NGINX_DOWNLOAD_LOCATION="/home/vagrant/nginx"
NGINX_CONFIG_SOURCE=${PROVISIONING_FILES}/nginx.conf
NGINX_CONFIG_DEST=/etc/nginx/nginx.conf
ERROR_LOG_PATH=/var/log/nginx/error.log
ACCESS_LOG_PATH=/var/log/nginx/access.log

#------------------------------------------------------------------------------ 
# "Imports" 
#------------------------------------------------------------------------------
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Functions
#------------------------------------------------------------------------------

install_required_packages() {
    sudo dnf install -y \
        openssl
}

is_nginx_installed() {
    if command -v nginx &>/dev/null; then
        local version
        version=$(nginx -V 2>&1 | head -n1 | awk '{print $3}' | cut -d/ -f2)
        [[ "$version" == "$NGINX_VERSION" ]]
    else
        return 1
    fi
}

compile_nginx() {
    log "Installing build dependencies..."
    sudo dnf groupinstall "Development Tools" -y
    sudo dnf install -y \
        zlib \
        zlib-devel \
        openssl \
        openssl-devel \
        git \
        wget \
        pcre2 \
        pcre2-devel

    # Download sources idempotently
    mkdir -p ${NGINX_DOWNLOAD_LOCATION} && cd ${NGINX_DOWNLOAD_LOCATION}

    [ -f nginx-1.26.0.tar.gz ] || wget https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz
    [ -d nginx-1.26.0 ] || tar -xzf nginx-1.26.0.tar.gz

    [ -d headers-more-nginx-module ] || git clone https://github.com/openresty/headers-more-nginx-module.git

    [ -f pcre2-10.44.tar.gz ] || wget https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.44/pcre2-10.44.tar.gz
    [ -d pcre2-10.44 ] || tar -xzf pcre2-10.44.tar.gz

    cd nginx-${NGINX_VERSION}

    log "Configuring NGINX..."
    ./configure \
        --prefix=/etc/nginx \
        --sbin-path=/usr/sbin/nginx \
        --modules-path=/usr/lib64/nginx/modules \
        --conf-path=${NGINX_CONFIG_DEST} \
        --error-log-path=${ERROR_LOG_PATH} \
        --http-log-path=${ACCESS_LOG_PATH} \
        --pid-path=/run/nginx.pid \
        --lock-path=/run/nginx.lock \
        --with-http_ssl_module \
        --with-http_v2_module \
        --with-http_auth_request_module \
        --with-http_slice_module \
        --with-http_realip_module \
        --with-http_stub_status_module \
        --with-threads \
        --with-file-aio \
        --with-pcre=../pcre2-10.44 \
        --add-dynamic-module=../headers-more-nginx-module

    log "Building NGINX..."
    make -j$(nproc)
    log "Installing NGINX..."
    sudo make install
    cd
    
}

install_nginx_config() {
    if [ ! -f "$NGINX_CONFIG_DEST" ]; then
        log "NGINX config not found, installing..."
        sudo mkdir -p "$(dirname "$NGINX_CONFIG_DEST")"
        sudo install -Dm644 "$NGINX_CONFIG_SOURCE" "$NGINX_CONFIG_DEST"
    elif ! cmp -s "$NGINX_CONFIG_SOURCE" "$NGINX_CONFIG_DEST"; then
        log "NGINX config differs, updating..."
        sudo install -Dm644 "$NGINX_CONFIG_SOURCE" "$NGINX_CONFIG_DEST"
    else
        log "NGINX configuration already up-to-date."
    fi
}

setup_firewall_selinux() {
    # SELinux boolean
    if [ "$(getsebool httpd_can_network_connect)" != "httpd_can_network_connect --> on" ]; then
        log "Enabling SELinux boolean httpd_can_network_connect"
        sudo setsebool -P httpd_can_network_connect 1
    fi

    # Firewall
    for svc in http https; do
        if ! firewall-cmd --quiet --query-service="$svc"; then
            log "Adding $svc service to firewall"
            sudo firewall-cmd --permanent --add-service="$svc"
        fi
    done

    if firewall-cmd --quiet --query-service=cockpit; then
        sudo firewall-cmd --permanent --remove-service=cockpit
    fi

    sudo firewall-cmd --reload
}

generate_ssl_certificates() {
    local cert_dir="/etc/nginx/ssl"
    local cert_file="${cert_dir}/proxy.crt"
    local key_file="${cert_dir}/proxy.key"

    sudo mkdir -p "$cert_dir"

    if [[ ! -f "$cert_file" || ! -f "$key_file" ]]; then
        log "Generating self-signed SSL certificate..."
        sudo openssl req -x509 -nodes -days 3650 \
            -newkey rsa:4096 \
            -keyout "$key_file" \
            -out "$cert_file" \
            -subj "/C=BE/ST=Flanders/L=Ghent/O=G02 Syndus/CN=g02-syndus.internal"
    else
        log "SSL certificate already exists."
    fi
}

add_service() {
    log "Adding service for nginx"
    [ -f '/etc/systemd/system/nginx.service' ] || sudo tee /etc/systemd/system/nginx.service > /dev/null <<'EOF'
[Unit]
Description=NGINX Web Server
After=network.target

[Service]
Type=forking
ExecStartPre=/usr/sbin/nginx -t
ExecStart=/usr/sbin/nginx
ExecReload=/usr/sbin/nginx -s reload
ExecStop=/usr/sbin/nginx -s quit
PIDFile=/run/nginx.pid
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

    sudo pkill nginx || true
    sudo rm -f /run/nginx.pid

    sudo systemctl daemon-reload
    sudo systemctl enable --now nginx
}

setup_custom_error_pages() {
    sudo mkdir -p /etc/nginx/html
    sudo tee /etc/nginx/html/error.html > /dev/null <<'EOF'
<!DOCTYPE html><html><head><title>Error</title></head>
<body><p>An error occurred.</p></body></html>
EOF
}

#------------------------------------------------------------------------------
# Main provisioning
#------------------------------------------------------------------------------

main() {
    log "Starting NGINX provisioning for ${HOSTNAME}"

    if load_network_config_for_host "${HOSTNAME}"; then
        configure_static_network
    else
        log "No global static network configuration found for ${HOSTNAME}, skipping"
    fi

    install_required_packages

    if ! is_nginx_installed; then
        log "NGINX ${NGINX_VERSION} not found. Compiling from source..."
        compile_nginx
    else
        log "NGINX ${NGINX_VERSION} already installed."
    fi

    generate_ssl_certificates
    install_nginx_config
    setup_custom_error_pages
    setup_firewall_selinux
    add_service

    log "Provisioning complete."
}

main "${@}"