# Day 03 – Linux Commands Practice

**Date:** 3 December 2026
**Environment:** Ubuntu 24.04 LTS (WSL2)

## 1. System Information

| Command | Usage |
|---|---|
| `pwd` | Display current working directory |
| `whoami` | Display current logged-in user |
| `uname -r` | Check Linux kernel version |
| `uptime` | Check system uptime and load average |

## 2. File System Management

| Command | Usage |
|---|---|
| `ls -lh` | List files with human-readable sizes |
| `ls -la` | List all files including hidden files |
| `cd` | Change current directory |
| `mkdir -p` | Create directories |
| `touch` | Create an empty file |
| `cp` | Copy files |
| `mv` | Move or rename files |
| `find . -name "*.log"` | Search for log files |

## 3. File Inspection and Log Analysis

| Command | Usage |
|---|---|
| `cat app.log` | Display file contents |
| `head -n 3 app.log` | Display first three lines |
| `tail -n 3 app.log` | Display last three lines |
| `tail -f app.log` | Monitor logs in real time |
| `grep "ERROR" app.log` | Search for error messages |
| `grep -c "ERROR" app.log` | Count matching error lines |
| `wc -l app.log` | Count lines in a file |

## 4. Process Management

| Command | Usage |
|---|---|
| `ps aux` | Display running processes |
| `ps aux --sort=-%cpu` | Sort processes by CPU usage |
| `ps aux --sort=-%mem` | Sort processes by memory usage |
| `top` | Monitor processes in real time |
| `pgrep -a sleep` | Find processes by name |
| `jobs -l` | Display background jobs with PIDs |
| `kill PID` | Send a termination signal to a process |

## 5. Disk and Memory Monitoring

| Command | Usage |
|---|---|
| `df -h` | Check filesystem disk usage |
| `du -sh .` | Check current directory disk usage |
| `free -h` | Check RAM and swap memory |
| `nproc` | Check available logical CPUs |

## 6. Networking Troubleshooting

| Command | Usage |
|---|---|
| `ip addr` | Check network interfaces and IP addresses |
| `ip route` | Display network routing table |
| `ping -c 4 google.com` | Test network reachability |
| `dig +short google.com` | Check DNS resolution |
| `curl -I https://google.com` | Check HTTP response headers |
| `ss -tuln` | Check listening TCP and UDP sockets |

## 7. Service Management and System Logs

- `systemctl status cron` – Check service status.
- `systemctl --failed` – Identify failed units.
- `sudo journalctl -u cron -n 10` – View recent service logs.
- `sudo journalctl -p err -b` – Check current boot error logs.

## My Practical Learning

- Created, copied and renamed files.
- Identified and extracted errors from application logs.
- Learned that Linux filenames are case-sensitive.
- Created, identified and terminated a background process.
- Practiced CPU, memory and disk monitoring.
- Practiced network, DNS and HTTP troubleshooting.
- Inspected system services and journal logs.

## Key Takeaway

Linux commands help DevOps engineers monitor systems,
identify issues and troubleshoot applications efficiently.

**Day 03 – Completed**
