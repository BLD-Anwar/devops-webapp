#!/usr/bin/env bash
# WSL-aware setup for the DevOps Web App.
set -Eeuo pipefail
trap 'echo "ERROR: setup failed at line $LINENO" >&2' ERR

if [[ $EUID -ne 0 ]]; then
    echo "Run using: sudo ./setup.sh" >&2
    exit 1
fi

ROOT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$ROOT_DIR"

IS_WSL=0
if grep -qiE 'microsoft|wsl' /proc/sys/kernel/osrelease 2>/dev/null; then
    IS_WSL=1
fi

echo "Environment: $([[ $IS_WSL -eq 1 ]] && echo WSL || echo Ubuntu VM/Server)"

echo "[1/6] Installing packages"
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 nginx ufw openssh-server openssl curl dnsutils cron

echo "[2/6] Creating service user and directories"

if ! getent group webapp >/dev/null; then
    groupadd --system webapp
fi

if ! id webapp >/dev/null 2>&1; then
    useradd --system --no-create-home \
        --gid webapp --shell /usr/sbin/nologin webapp
fi

install -d -o root -g webapp -m 750 \
    /opt/webapp /opt/webapp/app /opt/webapp/scripts /etc/webapp

install -d -o webapp -g webapp -m 750 /var/log/webapp

install -o root -g webapp -m 640 \
    app/app.py /opt/webapp/app/app.py

install -o root -g webapp -m 750 \
    scripts/healthcheck.sh /opt/webapp/scripts/healthcheck.sh

install -o root -g webapp -m 640 \
    config/app.env /etc/webapp/app.env

echo "[3/6] Configuring systemd service"

install -o root -g root -m 644 \
    config/webapp.service /etc/systemd/system/webapp.service

systemctl daemon-reload
systemctl enable webapp
systemctl restart webapp

echo "[4/6] Configuring Nginx and HTTPS"

if [[ ! -s /etc/ssl/private/webapp.key || ! -s /etc/ssl/certs/webapp.crt ]]; then
    openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
        -subj "/CN=localhost" \
        -keyout /etc/ssl/private/webapp.key \
        -out /etc/ssl/certs/webapp.crt
fi

chmod 600 /etc/ssl/private/webapp.key
chmod 644 /etc/ssl/certs/webapp.crt

install -o root -g root -m 644 \
    config/nginx-webapp.conf /etc/nginx/sites-available/webapp

ln -sfn /etc/nginx/sites-available/webapp \
    /etc/nginx/sites-enabled/webapp

rm -f /etc/nginx/sites-enabled/default

nginx -t
systemctl enable nginx
systemctl restart nginx

echo "[5/6] Firewall configuration"

if [[ $IS_WSL -eq 1 ]]; then
    echo "WSL detected: skipping UFW activation."
    echo "Windows Hyper-V firewall manages WSL inbound traffic."
    echo "Expected allowed inbound TCP ports: 22, 80, 443."
else
    ufw default deny incoming
    ufw default allow outgoing
    for p in 22 80 443; do
        ufw allow "$p/tcp"
    done
    ufw --force enable
fi

echo "[6/6] SSH and monitoring configuration"

if [[ $IS_WSL -eq 1 ]]; then
    echo "WSL detected: preserving existing SSH configuration."
else
    home="$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)"

    if [[ -n "$home" && -s "$home/.ssh/authorized_keys" ]]; then
        printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin no\n' \
            > /etc/ssh/sshd_config.d/00-hardening.conf

        mkdir -p /run/sshd
        sshd -t
        systemctl restart ssh
    else
        echo "WARNING: No authorized SSH key found."
        echo "Password authentication has not been disabled."
    fi
fi

systemctl enable --now cron

printf '*/5 * * * * webapp /opt/webapp/scripts/healthcheck.sh >/dev/null 2>&1\n' \
    > /etc/cron.d/webapp-health

chmod 644 /etc/cron.d/webapp-health

echo "===== FINAL CHECKS ====="
systemctl is-active webapp
systemctl is-active nginx
systemctl is-active cron
curl -fsS http://127.0.0.1/health

echo
echo "Setup completed successfully."
