# Troubleshooting: Application Backend Failure

## Environment
Ubuntu 24.04.5 running in WSL2.

## 1. Problem introduced
Stopped the Python application service:

sudo systemctl stop webapp

## 2. Observed symptom
Tested the health endpoint through Nginx:

curl -i http://127.0.0.1/health

Result: HTTP 502 Bad Gateway.

## 3. Diagnosis
Checked the service:

sudo systemctl is-active webapp

Result: inactive.

Checked the Nginx error log:

sudo tail -n 8 /var/log/nginx/error.log

The log showed:
connect() failed (111: Connection refused)
upstream: http://127.0.0.1:8000/health

## 4. Root cause
Nginx was running, but the Python application was stopped.
Therefore, Nginx could not connect to its upstream on port 8000.

## 5. Fix
Restarted the application:

sudo systemctl start webapp

## 6. Verification
The service returned active.

The health endpoint returned:
HTTP 200 OK
{"status": "ok"}

## 7. Conclusion
The application recovered successfully after restarting its
systemd service. This demonstrates troubleshooting using
service status, Nginx error logs and curl.
