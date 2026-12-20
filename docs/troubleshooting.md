# Troubleshooting: app service stopped
1. Break: `sudo systemctl stop webapp`
2. Symptom: `curl -i http://localhost/health` returns 502 Bad Gateway.
3. Diagnose: `systemctl status webapp`, `ss -tlnp | grep 8000` (nothing listening), `sudo tail /var/log/nginx/error.log` (connection refused).
4. Cause: nginx is up, but its upstream on port 8000 is not.
5. Fix: `sudo systemctl start webapp`
6. Verify: `curl -i http://localhost/health` returns 200.
