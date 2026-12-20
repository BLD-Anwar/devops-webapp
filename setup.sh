#!/usr/bin/env bash
# Rebuilds the server on a fresh Ubuntu 22.04/24.04 VM. Run: sudo ./setup.sh
set -euo pipefail
trap 'echo "ERROR: setup failed at line $LINENO" >&2' ERR
[[ $EUID -eq 0 ]] || { echo "Run with sudo" >&2; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"

echo "[1/6] Packages"
apt-get update
apt-get install -y python3 nginx ufw openssh-server openssl curl dnsutils cron

echo "[2/6] User, directories, permissions"
id webapp &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin webapp
install -d -o root -g webapp -m 750 /opt/webapp /opt/webapp/app /opt/webapp/scripts /etc/webapp
install -d -o webapp -g webapp -m 750 /var/log/webapp
install -o root -g webapp -m 640 app/app.py /opt/webapp/app/
install -o root -g webapp -m 750 scripts/healthcheck.sh /opt/webapp/scripts/
install -o root -g webapp -m 640 config/app.env /etc/webapp/

echo "[3/6] Service"
install -m 644 config/webapp.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable webapp
systemctl restart webapp

echo "[4/6] nginx"
[[ -f /etc/ssl/private/webapp.key ]] || openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -subj "/CN=webapp.local" -keyout /etc/ssl/private/webapp.key -out /etc/ssl/certs/webapp.crt
install -m 644 config/nginx-webapp.conf /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl restart nginx

echo "[5/6] Firewall"
ufw default deny incoming
ufw default allow outgoing
for p in 22 80 443; do ufw allow "$p/tcp"; done
ufw --force enable

echo "[6/6] SSH hardening and health check schedule"
home=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)
if [[ -s "$home/.ssh/authorized_keys" ]]; then
  printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' \
    > /etc/ssh/sshd_config.d/00-hardening.conf
  mkdir -p /run/sshd
  sshd -t
  systemctl restart ssh
else
  echo "WARNING: no SSH key in $home/.ssh/authorized_keys; password login left ON." >&2
  echo "         Add your key and run this script again." >&2
fi
echo '*/5 * * * * webapp /opt/webapp/scripts/healthcheck.sh >/dev/null' > /etc/cron.d/webapp-health
echo "Done. Test with: curl http://localhost/health"
