# Deployment and Security Evidence

## 1. Environment
- Ubuntu 24.04.5 LTS
- WSL2
- systemd running
- Project deployed inside WSL

## 2. Application Deployment
- Dedicated system user: webapp
- Application directory: /opt/webapp
- Environment file: /etc/webapp/app.env
- systemd service: webapp.service
- Service status: active (running)

## 3. Nginx Reverse Proxy
- Nginx version: 1.24.0
- HTTP port: 80
- HTTPS port: 443
- Python backend: 127.0.0.1:8000
- Nginx configuration test: successful
- HTTP homepage: 200 OK
- HTTPS homepage: 200 OK
- HTTPS certificate: self-signed

## 4. Monitoring Automation
- Health-check script: /opt/webapp/scripts/healthcheck.sh
- Log file: /var/log/webapp/health.log
- Cron schedule: every five minutes
- Cron service: active
- Checks: disk, memory, CPU and application health
- Manual monitoring test: successful

## 5. SSH Security
- Windows-to-WSL SSH key login: successful
- Public-key authentication: enabled
- Password authentication: disabled
- Keyboard-interactive authentication: disabled
- Root login: disabled
- SSH configuration validation: successful

## 6. Firewall
The WSL Hyper-V firewall was used instead of enabling UFW.

Verified effective policy:
- Firewall enabled
- Default inbound action: Block
- Default outbound action: Allow
- Custom inbound TCP allow rules: 22, 80 and 443
- UFW status: inactive

This is WSL host-firewall evidence, not independent VM firewall testing.

## 7. Network Verification
- DNS lookup using dig: successful
- Ping to 1.1.1.1: 4 packets received, 0% loss
- Listening ports: 22, 80, 443 and 8000
- Application listens on 127.0.0.1:8000

## 8. Troubleshooting
- Stopped the webapp systemd service.
- Nginx returned HTTP 502.
- Nginx log showed connection refused.
- Restarted the webapp service.
- Health endpoint recovered to HTTP 200.
- Detailed evidence: docs/troubleshooting.md

## 9. Automation Script
- WSL-compatible setup.sh syntax validation: passed.
- Executed successfully using: sudo ./setup.sh
- Package installation and application configuration completed.
- webapp, nginx and cron services reported active.
- Final /health test returned {"status": "ok"}.
- WSL detection correctly skipped UFW activation and SSH changes.
- Fresh independent VM installation was not tested.


## 10. Limitations
This project was deployed and tested in WSL2 Ubuntu.
An independent Ubuntu VM deployment was not performed.
The Windows Hyper-V firewall was used instead of UFW.
The HTTPS certificate is self-signed and is not publicly trusted.
