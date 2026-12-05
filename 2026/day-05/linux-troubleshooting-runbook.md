# Day 05 - Linux Troubleshooting Runbook

Date: 2026-12-05

Environment: Ubuntu 24.04.5 LTS (WSL2)

Target Service: cron.service

Objective: Assess system health and investigate service logs before taking corrective action.

## 1. Environment Basics

### Command: uname -a
```text
Linux 6.18.58.1-microsoft-standard-WSL2 x86_64 GNU/Linux
```
Observation: The system is running a 64-bit Linux kernel under WSL2. Output abbreviated.

### Command: cat /etc/os-release
```text
PRETTY_NAME="Ubuntu 24.04.5 LTS"
VERSION_CODENAME=noble
```
Observation: Ubuntu 24.04 LTS is the installed operating system.

## 2. Filesystem Sanity Checks

### Command: mkdir -p /tmp/runbook-demo
```text
Directory created or already exists
```
Observation: Temporary directory is available.

### Command: cp /etc/hosts /tmp/runbook-demo/hosts-copy
```text
File copied successfully
```
Observation: Basic filesystem write operation succeeded.

### Command: ls -lh /tmp/runbook-demo
```text
total 4.0K
hosts-copy: 427 bytes
```
Observation: The copied file exists. Output abbreviated.

### Command: cmp /etc/hosts /tmp/runbook-demo/hosts-copy
```text
File copy verified successfully
```
Observation: The copied file matches the original.

## 3. CPU and Memory Snapshot

### Command: top -b -n 1 | head -n 15
```text
Tasks: 26 total, 1 running, 25 sleeping
0 stopped, 0 zombie
CPU idle: 100.0%
Load average: 0.00, 0.00, 0.00
```
Observation: No significant CPU pressure or zombie processes observed.

### Command: free -h
```text
Total memory: 3.5 GiB
Used memory: 463 MiB
Free memory: 3.0 GiB
Swap used: 0 B
```
Observation: Sufficient memory is available with no swap usage.

### Command: ps -o pid,pcpu,pmem,rss,comm -p "$(pgrep -o -x cron)"
```text
PID  %CPU  %MEM  RSS   COMMAND
160   0.0   0.0  2680  cron
```
Observation: The cron process shows minimal resource consumption.

### Command: uptime
```text
up 7 min, 1 user, load average: 0.00, 0.00, 0.00
```
Observation: System load is low.

## 4. Disk and I/O Snapshot

### Command: df -h
```text
Filesystem  Size   Used  Avail  Use%  Mounted on
/dev/sdd    1007G  1.7G  955G   1%    /
```
Observation: Linux root filesystem has sufficient space.
Windows C drive is 84% utilized and should be monitored.
WSL virtual disk capacity differs from physical host capacity.

### Command: sudo du -sh /var/log
```text
66M /var/log
```
Observation: Log directory consumes 66 MB.

### Command: df -i /
```text
Inodes: 67108864
IUsed: 49551
IFree: 67059313
IUse%: 1%
```
Observation: No inode exhaustion observed.

### Command: vmstat 1 5
```text
Swap-in: 0
Swap-out: 0
CPU idle: 100%
I/O wait: 0%
```
Observation: No significant I/O wait or swapping during sampling.

## 5. Network Snapshot

### Command: ping -c 4 google.com
```text
4 packets transmitted, 4 received, 0% packet loss
rtt min/avg/max/mdev = 18.610/18.846/19.330/0.283 ms
```
Observation: DNS resolution and external network reachability succeeded.

### Command: curl -I --max-time 15 https://www.google.com
```text
HTTP/2 200
server: gws
```
Observation: External HTTPS connectivity succeeded.
Cookie headers omitted for privacy.

Note: Cron is a scheduler, not a web server.
These network checks assess overall system connectivity.

## 6. Service and Log Analysis

### Command: systemctl status cron --no-pager
```text
Active: active (running)
Main PID: 160 (cron)
Tasks: 1
Memory: 1.0M (peak: 2.6M)
CPU: 58ms
```
Observation: Cron is running with low resource consumption.

### Command: systemctl is-active cron
```text
active
```
Observation: Service is currently active.

### Command: systemctl is-enabled cron
```text
enabled
```
Observation: Service is configured to start automatically.

### Command: sudo journalctl -u cron -n 50 --no-pager
```text
Started cron.service - Regular background program processing daemon.
(CRON) INFO (Running @reboot jobs)
```
Observation: Logs show service startup and scheduled job activity.

### Command: sudo journalctl -u cron --since today --no-pager
```text
Dec 05 16:17:06 CRON[529]: (root) CMD (cd / && run-parts --report /etc/cron.hourly)
Dec 05 16:17:06 CRON[528]: pam_unix(cron:session): session closed for user root
```
Observation: The scheduled hourly command was triggered and its session closed.

### Command: sudo journalctl -u cron -p warning --since today --no-pager
```text
cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
```
Observation: An unset environment variable warning was identified.
No associated service failure was observed.

## 7. Quick Findings

- CPU and memory utilization were low.
- Linux root filesystem and inode availability were sufficient.
- No significant I/O wait or swapping was observed.
- Network connectivity succeeded with zero packet loss.
- Cron was active and enabled.
- One configuration-related warning was identified.
- No immediate restart was necessary.
- Windows C drive utilization requires monitoring.

## 8. If This Worsens

### Action 1: Investigate configuration and errors

```bash
systemctl cat cron
sudo journalctl -u cron -p err -n 50 --no-pager
```

Review service configuration and identify relevant errors.

### Action 2: Investigate resource pressure

```bash
top
free -h
df -h
vmstat 1 5
```

Identify CPU, memory, disk or I/O bottlenecks.

### Action 3: Controlled recovery and verification

If the service becomes unhealthy and a restart is justified:

```bash
sudo systemctl restart cron
systemctl is-active cron
sudo journalctl -u cron -n 20 --no-pager
```

Verify service recovery and scheduled job execution.
Escalate if the issue persists.

These are proposed recovery actions, not actions performed during this drill.

## 9. Key Learnings

- Collect evidence before taking corrective action.
- Differentiate warnings from service failures.
- Investigate system resources and service logs.
- Avoid unnecessary service restarts.
- Follow a repeatable troubleshooting runbook.

## Conclusion

The troubleshooting drill was completed successfully.
Cron remained operational during the health assessment.

