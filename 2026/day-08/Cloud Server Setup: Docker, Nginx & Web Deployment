# Day 08 - Cloud Server Setup: Docker, Nginx & Web Deployment

## Objective

Deploy a web server on AWS EC2, establish SSH connectivity, install Docker and Nginx, configure network security, verify public web access, and perform log extraction and analysis.

## Environment

| Component | Details |
|---|---|
| Cloud Provider | AWS |
| Service | Amazon EC2 |
| Instance Name | day08-devops-server |
| Region | us-east-1 (N. Virginia) |
| Operating System | Amazon Linux 2023 |
| Package Manager | DNF |
| SSH User | ec2-user |
| Connection Method | EC2 Instance Connect |
| Local Environment | Ubuntu 24.04 LTS (WSL2) |
| Date | 08 December 2026 |

## Architecture

Browser → AWS Security Group (TCP Port 80) → EC2 Instance → Nginx Web Server

Docker and Nginx were installed as separate services on the EC2 instance. Nginx was deployed directly on the operating system, not inside a Docker container.

## Part 1: Cloud Instance Setup

Launched an Amazon EC2 instance using Amazon Linux 2023 and established remote SSH access using EC2 Instance Connect.

**Result:** Successfully connected to the cloud server.

## Part 2: System Update

```bash
sudo dnf update -y
```

Updated the system packages before installing the required software.

## Part 3: Docker Installation

```bash
sudo dnf install docker -y
sudo systemctl enable --now docker
docker --version
systemctl status docker --no-pager
```

Docker was installed and its service was successfully started.

## Part 4: Nginx Installation

```bash
sudo dnf install nginx -y
sudo systemctl enable --now nginx
nginx -v
systemctl status nginx --no-pager
```

### Observed Results

- Nginx version: 1.30.8
- Service status: Active (running)
- Startup configuration: Enabled
- Main process ID: 29353
- Memory usage: 2.7 MB
- Configuration syntax test: Successful

## Part 5: Local Web Server Verification

```bash
curl -I http://localhost
```

### Output

```text
HTTP/1.1 200 OK
Server: nginx/1.30.8
Content-Type: text/html
Content-Length: 896
```

The HTTP 200 response confirmed that Nginx was successfully serving web requests locally.

## Part 6: Security Group Configuration

Configured public HTTP access for the web server.

| Parameter | Value |
|---|---|
| Rule Type | HTTP |
| Protocol | TCP |
| Port | 80 |
| Source | 0.0.0.0/0 |

Port 80 allows incoming HTTP traffic to the web server.

## Part 7: Public Web Deployment

Accessed the EC2 instance using its public IPv4 address.

```text
http://<EC2-PUBLIC-IP>
```

The Nginx welcome page was successfully displayed in the browser.

**Result:** Public web deployment successful.

## Part 8: Nginx Log Management

### List Log Files

```bash
sudo ls -lh /var/log/nginx/
```

### View Access Logs

```bash
sudo tail -n 20 /var/log/nginx/access.log
```

### View Error Logs

```bash
sudo tail -n 20 /var/log/nginx/error.log
```

### Extract Access Logs

```bash
sudo cat /var/log/nginx/access.log > ~/nginx-logs.txt
```

### Verify Extracted Logs

```bash
ls -lh ~/nginx-logs.txt
cat ~/nginx-logs.txt
wc -l ~/nginx-logs.txt
```

### Observed Results

| Parameter | Result |
|---|---|
| Original File Size | 997 bytes |
| Total Requests | 5 |
| HTTP 200 Responses | 3 |
| HTTP 404 Responses | 2 |

## Part 9: Log Analysis

| Request | HTTP Status | Observation |
|---|---|---|
| HEAD / | 200 | Successful local curl test |
| GET / | 200 | Successful browser access |
| GET /favicon.ico | 404 | Website icon not found |
| GET /robots.txt | 404 | Robots configuration file not found |
| GET / | 200 | Successful external request |

The access logs also contained requests with a Bingbot user-agent, demonstrating that publicly accessible web servers can receive automated traffic.

The missing favicon.ico and robots.txt files did not affect the availability of the main webpage.

## Part 10: Log Sanitization

Removed public IPv4 addresses before publishing the logs to GitHub.

```bash
sed -E 's/([0-9]{1,3}\.){3}[0-9]{1,3}/REDACTED_IP/g' ~/nginx-logs.txt > ~/nginx-logs-public.txt
```

```bash
cat ~/nginx-logs-public.txt
wc -l ~/nginx-logs-public.txt
```

The original log file was preserved.

The sanitization pattern also redacted some browser version numbers. However, HTTP requests, timestamps, and response status codes were preserved.

## Part 11: Transfer Logs to Local Machine

Used the browser-based SSH terminal to copy the sanitized logs to the local Ubuntu WSL2 environment.

```powershell
wsl -l -v
wsl -d Ubuntu-24.04
```

```bash
mkdir -p ~/day08-practice
cd ~/day08-practice
nano nginx-logs.txt
```

Removed the accidentally copied terminal prompt from the last line.

```bash
sed -i '$d' nginx-logs.txt
```

Verified the local file:

```bash
cat nginx-logs.txt
wc -l nginx-logs.txt
ls -lh nginx-logs.txt
```

## Challenges Faced

### Challenge 1: Public Website Connection Timeout

The Nginx service was running and returned HTTP 200 locally, but the public webpage initially returned ERR_CONNECTION_TIMED_OUT.

**Troubleshooting:**

- Verified the Nginx service status.
- Confirmed local HTTP connectivity using curl.
- Investigated AWS security group configuration.
- Configured inbound HTTP access on TCP port 80.
- Retested the webpage using the public IPv4 address.

**Result:** The Nginx welcome page became accessible from the internet.

### Challenge 2: Incorrect Ubuntu Distribution Name

Attempted to launch Ubuntu-20.04, which was not installed.

The system returned WSL_E_DISTRO_NOT_FOUND.

**Solution:**

```powershell
wsl -l -v
wsl -d Ubuntu-24.04
```

Successfully identified and launched the correct Linux distribution.

### Challenge 3: Extra Line in the Log File

The copied log file initially contained six lines instead of five because the EC2 terminal prompt was accidentally included.

**Solution:**

```bash
sed -i '$d' nginx-logs.txt
```

Removed the unnecessary terminal prompt.

## Commands Used

| Command | Purpose |
|---|---|
| dnf update | Update system packages |
| dnf install | Install software packages |
| systemctl enable --now | Start and enable services |
| systemctl status | Check service health |
| docker --version | Check Docker version |
| nginx -v | Check Nginx version |
| curl -I | Verify HTTP response headers |
| ls -lh | Check files and sizes |
| tail -n | Read recent log entries |
| cat | Display and extract logs |
| sed | Sanitize and modify text |
| wc -l | Count log entries |
| nano | Create and edit files |
| wsl -l -v | List installed WSL distributions |

## What I Learned

- How to provision and remotely manage an AWS EC2 instance.
- How to install and manage Docker and Nginx services using systemd.
- How AWS security groups control incoming network traffic.
- How to troubleshoot public web connectivity using service status and HTTP response codes.
- How to extract, analyze, sanitize, and transfer web server logs.

## Conclusion

Successfully deployed a publicly accessible Nginx web server on AWS EC2, installed Docker, practiced network troubleshooting, and performed web server log management.

This exercise provided hands-on experience in cloud infrastructure provisioning, Linux administration, service deployment, network security, and operational troubleshooting.

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
