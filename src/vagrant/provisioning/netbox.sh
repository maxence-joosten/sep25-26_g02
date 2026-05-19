#! /bin/bash
#
# Template provisioning script
# Copy this when configuring a new host
#
# Author: Mauro Maratta

#------------------------------------------------------------------------------
# Bash settings
#------------------------------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't mask errors in piped commands

#------------------------------------------------------------------------------
# Variables
#------------------------------------------------------------------------------

# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/"
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/${HOSTNAME}"

export PROVISIONING_SCRIPTS PROVISIONING_FILES

#------------------------------------------------------------------------------
# "Imports"
#------------------------------------------------------------------------------

# Utility functions
source ${PROVISIONING_SCRIPTS}/util.sh
source ${PROVISIONING_SCRIPTS}/common.sh

#------------------------------------------------------------------------------
# Provision server
#------------------------------------------------------------------------------

# TODO: insert code here, e.g. install Apache, add users (see the provided
# functions in utils.sh), etc.

# Install packages. Add more if you want!
sudo dnf install -y epel-release 

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC}  $*"; }
err()  { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }


log ' ___        _____         _               _____ _____ __    ' ################################################################################################################
log '|_  |      |  _  |___ ___| |_ ___ ___ ___|   __|     |  |   ' ################################################################################################################
log ' _| |_ _   |   __| . |_ -|  _| . |  _| -_|__   |  |  |  |__ ' ################################################################################################################
log '|_____|_|  |__|  |___|___|_| |_  |_| |___|_____|__  _|_____|' ################################################################################################################
log '                             |___|                |__|      ' ################################################################################################################


dnf install -y postgresql-server postgresql-contrib postgresql
postgresql-setup --initdb
systemctl enable --now postgresql
postgres --version
systemctl is-active postgresql

# Create users
DB_NAME="netbox"
DB_USER="netbox"
DB_PASS="NetBox_Str0ng_Pass!"

sudo -u postgres psql <<EOSQL
CREATE DATABASE ${DB_NAME};
CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASS}';
GRANT ALL PRIVILEGES ON DATABASE ${DB_NAME} TO ${DB_USER};
ALTER DATABASE ${DB_NAME} OWNER TO ${DB_USER};
EOSQL




log ' ___      _____       _ _          _    _____     _ _                ' ################################################################################################################
log '|_  |    | __  |___ _| |_|___     / |  |  |  |___| | |_ ___ ___ _ _  ' ################################################################################################################
log '|  _|_   |    -| -_| . | |_ -|   / /   |  |  | . | |  _|  _| . | | | ' ################################################################################################################
log '|___|_|  |__|__|___|___|_|___|  |_/     \___/|__,|_|_,_|_| |__,|_  | ' ################################################################################################################
log '                                                               |___| ' ################################################################################################################

dnf install -y valkey
VALKEY_CONF="/etc/valkey/valkey.conf"
if [[ -f "$VALKEY_CONF" ]]; then
    sed -i 's/^bind .*/bind 127.0.0.1/' "$VALKEY_CONF" # Zorg dat bind enkel naar localhost luistert
    # Optioneel: beschermd modus aan (standaard al aan)
    # sed -i 's/^protected-mode no/protected-mode yes/' "$VALKEY_CONF"
fi

systemctl enable valkey --now
sleep 2

if valkey-cli ping | grep -q PONG; then
    log "Valkey draait correct (PONG ontvangen)."
else
    warn "Valkey PING mislukt — controleer de service."
fi



log '  ___      _____     _   _           ' ################################################################################################################
log ' |_  |    |   | |___| |_| |_ ___ _ _ ' ################################################################################################################
log ' |_  |_   | | | | -_|  _| . | . |_ _|' ################################################################################################################
log ' |___|_|  |_|___|___|_| |___|___|_,_|' ################################################################################################################
                                    


log "Install System Packages"

sudo wget https://github.com/netbox-community/netbox/archive/refs/tags/v4.6.0.tar.gz
sudo tar -xzf v4.6.0.tar.gz -C /opt
sudo ln -s /opt/netbox-4.6.0/ /opt/netbox


log "Create the NetBox System User"
sudo groupadd --system netbox
sudo adduser --system --gid netbox --shell /sbin/nologin netbox

sudo mkdir -p /opt/netbox/netbox/media/
sudo mkdir -p /opt/netbox/netbox/reports/
sudo mkdir -p /opt/netbox/netbox/scripts/

sudo chown -R netbox:netbox /opt/netbox/netbox/media/
sudo chown -R netbox:netbox /opt/netbox/netbox/reports/
sudo chown -R netbox:netbox /opt/netbox/netbox/scripts/

log 'Configuration'
cd /opt/netbox/netbox/netbox/
sudo cp configuration_example.py configuration.py


log 'Configuration: ALLOWED_HOSTS'
sudo sed -i "s/ALLOWED_HOSTS = \[\]/ALLOWED_HOSTS = \['*'\]/" /opt/netbox/netbox/netbox/configuration.py

log 'Configuration: API_TOKEN_PEPPERS (pepper)'
sudo sed -i "/^API_TOKEN_PEPPERS = {}$/c\
API_TOKEN_PEPPERS = {\
\n    # DO NOT USE THIS EXAMPLE PEPPER IN PRODUCTION\
\n    1: 'kp7ht*76fiQAhUi5dHfASLlYUE_S^gI^(7J^K5M!LfoH@vl&b_',\
\n}" /opt/netbox/netbox/netbox/configuration.py

log 'Configuration: DATABASES'
sudo sed -i "/^DATABASES = {$/,/^}$/c\
DATABASES = {\
\n    'default': {\
\n        'NAME': '${DB_NAME}',               # Database name\
\n        'USER': '${DB_USER}',               # PostgreSQL username\
\n        'PASSWORD': '${DB_PASS}', # PostgreSQL password\
\n        'HOST': 'localhost',            # Database server\
\n        'PORT': '',                     # Database port (leave blank for default)\
\n        'CONN_MAX_AGE': 300,            # Max database connection age (seconds)\
\n    }\
\n}" /opt/netbox/netbox/netbox/configuration.py

log 'Configuration: REDIS'
sudo sed -i "/^REDIS = {$/,/^}$/c\
REDIS = {\
\n    'tasks': {\
\n        'HOST': 'localhost',      # Redis server\
\n        'PORT': 6379,             # Redis port\
\n        'PASSWORD': '',           # Redis password (optional)\
\n        'DATABASE': 0,            # Database ID\
\n        'SSL': False,             # Use SSL (optional)\
\n    },\
\n    'caching': {\
\n        'HOST': 'localhost',\
\n        'PORT': 6379,\
\n        'PASSWORD': '',\
\n        'DATABASE': 1,            # Unique ID for second database\
\n        'SSL': False,\
\n    }\
\n}" /opt/netbox/netbox/netbox/configuration.py


log 'Configuration: SECRET_KEY'
python3 ../generate_secret_key.py

log 'Run the Upgrade Script'
# sudo dnf install -y libpq-devel
sudo dnf install -y libpq-devel --allowerasing
sudo /opt/netbox/upgrade.sh

log 'Create a Super User'
source /opt/netbox/venv/bin/activate
cd /opt/netbox/netbox
python3 manage.py createsuperuser

# log 'upgrade'

# warn 'python'
# sudo dnf install -y gcc python3-devel
# python3 /opt/netbox-4.6.0/netbox/generate_secret_key.py

# warn 'sudo /opt/netbox/upgrade.sh'
# sudo /opt/netbox/upgrade.sh

# warn 'sudo /opt/netbox/venv/bin/pip install -r /opt/netbox/requirements.txt'
# sudo /opt/netbox/venv/bin/pip install -r /opt/netbox/requirements.txt


warn ')))) na de upgrade, voor de install van pip ))))))))))))))))))))))))))))))))))))'

# Ik heb dit met God en Claude geschreven, niet aanpassen tenzij je ook 6 uur kwijt wilt raken.
SECRET_KEY=$(/opt/netbox/venv/bin/python /opt/netbox-4.6.0/netbox/generate_secret_key.py)
sudo /opt/netbox/venv/bin/python -c "
import re
with open('/opt/netbox-4.6.0/netbox/netbox/configuration.py', 'r') as f:
    content = f.read()
content = re.sub(r\"^SECRET_KEY = .*\", \"SECRET_KEY = '$SECRET_KEY'\", content, flags=re.MULTILINE)
with open('/opt/netbox-4.6.0/netbox/netbox/configuration.py', 'w') as f:
    f.write(content)
"

# TIJDEKIJK - TestZaken
sudo -u postgres psql -c "ALTER USER netbox WITH PASSWORD '${DB_PASS}';"
sudo sed -i "s/'PASSWORD': '.*'/'PASSWORD': '${DB_PASS}'/" /opt/netbox-4.6.0/netbox/netbox/configuration.py
grep "PASSWORD" /opt/netbox-4.6.0/netbox/netbox/configuration.py

# Zoek pg_hba.conf - TestZaken
sudo find /etc /var/lib -name pg_hba.conf 2>/dev/null
sudo sed -i 's/^host\s*all\s*all\s*127.0.0.1.*ident/host    all             all             127.0.0.1\/32            scram-sha-256/' /var/lib/pgsql/data/pg_hba.conf
sudo sed -i 's/^host\s*all\s*all\s*::1\/128\s*ident/host    all             all             ::1\/128                 scram-sha-256/' /var/lib/pgsql/data/pg_hba.conf
sudo systemctl restart postgresql

/opt/netbox/venv/bin/python manage.py migrate

log 'superuser'
DJANGO_SUPERUSER_USERNAME=admin \
DJANGO_SUPERUSER_EMAIL=admin@example.com \
DJANGO_SUPERUSER_PASSWORD=geheimwachtwoord \
/opt/netbox/venv/bin/python manage.py createsuperuser --no-input

# source /opt/netbox/venv/bin/activate

# log 'superuser'
# cd /opt/netbox/netbox
# python3 manage.py createsuperuser

# log "Test the application"
# python3 manage.py runserver 0.0.0.0:8000 --insecure
log 'Deactivate...'
deactivate


log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'

log 'Gunicorn'
sudo cp /opt/netbox/contrib/gunicorn.py /opt/netbox/gunicorn.py

warn 'Gunicorn'
sudo cp -v /opt/netbox/contrib/*.service /etc/systemd/system/
sudo systemctl daemon-reload

sudo systemctl enable --now netbox netbox-rq
systemctl status netbox.service


log '((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((('
log '((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((('

warn 'uWSGI'
source /opt/netbox/venv/bin/activate
sudo pip3 install pyuwsgi
sudo sh -c "echo 'pyuwsgi' >> /opt/netbox/local_requirements.txt"

log 'Configuration'
sudo cp /opt/netbox/contrib/uwsgi.ini /opt/netbox/uwsgi.ini

log 'systemd Setup'
sudo cp -v /opt/netbox/contrib/*.service /etc/systemd/system/
sudo systemctl daemon-reload


log 'conf update'
sudo sed -i '/ExecStart=.*gunicorn/d' /etc/systemd/system/netbox.service # Verwijder de gunicorn ExecStart regel
sudo sed -i 's/^#\(ExecStart=.*uwsgi\)/\1/' /etc/systemd/system/netbox.service # Uncommit de uwsgi regel
grep "ExecStart" /etc/systemd/system/netbox.service # Controleer het resultaat
sudo systemctl daemon-reload

sudo systemctl enable --now netbox netbox-rq

# HTTP Server Installation https://netboxlabs.com/docs/netbox/installation/4b-uwsgi/ volgt hierna


log 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'
log 'xx HTTP Server xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout /etc/ssl/private/netbox.key \
-out /etc/ssl/certs/netbox.crt

sudo apt install -y nginx

sudo rm /etc/nginx/sites-enabled/default
sudo ln -s /etc/nginx/sites-available/netbox /etc/nginx/sites-enabled/netbox

sudo systemctl restart nginx

log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'
log ')))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))'