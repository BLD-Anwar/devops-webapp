# DevOps Web App

## Purpose
Deploy a small Python web app on Ubuntu with nginx, SSH hardening, a firewall, health monitoring and an automated setup script.

## Architecture
Client -> UFW (22/80/443) -> nginx (80/443) -> app on 127.0.0.1:8000 (systemd, user `webapp`)

## Setup
1. Create an Ubuntu 22.04/24.04 VM and copy your SSH public key to it (`ssh-copy-id user@VM_IP`).
2. `git clone <repository-url> && cd devops-webapp`
3. `sudo ./setup.sh`
4. `curl http://localhost/health` returns `{"status": "ok"}`.

HTTPS uses a self-signed certificate, so test it with `curl -k`.

## Layout
| Path | Contents |
|---|---|
| app/ | Application |
| config/ | Environment file, systemd unit, nginx site |
| scripts/ | Health check |
| docs/ | Troubleshooting and merge conflict notes |
| setup.sh | Rebuilds the server |

On the server: code in /opt/webapp, settings in /etc/webapp, logs in /var/log/webapp.
