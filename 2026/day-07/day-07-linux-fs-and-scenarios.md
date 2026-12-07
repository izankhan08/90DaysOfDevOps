# Day 07 ΓÇô Linux File System Hierarchy & Scenario-Based Practice

## Objective

Understand the Linux file system hierarchy and develop practical troubleshooting skills through real-world DevOps scenarios.

## Environment

- Operating System: Ubuntu 24.04 LTS
- Platform: WSL2
- Date: 07 December 2026

## Part 1: File System Hierarchy

### 1. / (Root Directory)

The starting point of the Linux file system. All files and directories exist under it.

Command:
```bash
ls -l /
```

Observed: etc, home, var, usr.

I would use this when exploring the Linux file system structure.

### 2. /home

Contains personal files and directories of regular users.

Command:
```bash
ls -l /home
```

Observed: My user home directory.

I would use this when accessing user files and projects.

### 3. /root

The home directory of the root user.

Command:
```bash
sudo ls -la /root
```

Observed: .bashrc, .profile, .ssh.

I would use this when accessing administrator-specific files.

### 4. /etc

Contains system and application configuration files.

Command:
```bash
ls -l /etc | head -n 15
```

Observed: adduser.conf, bash.bashrc, apt.

I would use this when investigating configuration issues.

### 5. /var/log

Contains system and application logs.

Command:
```bash
ls -l /var/log
```

Observed: syslog, auth.log, kern.log, dpkg.log, journal.

I would use this when investigating system errors and service failures.

### 6. /tmp

Contains temporary files and directories created by applications and services.

Command:
```bash
ls -l /tmp
```

Observed: snap-private-tmp and systemd-private service directories.

I would use this when working with temporary files.

### 7. /bin

Traditionally contains essential command binaries.

Command:
```bash
ls -l /bin
```

Observed: /bin is a symbolic link to usr/bin.

I would use this when locating essential Linux commands.

### 8. /usr/bin

Contains installed executable commands and utilities.

Command:
```bash
ls -l /usr/bin | head -n 15
```

I would use this when locating installed command binaries.

### 9. /opt

Contains optional and third-party applications.

Command:
```bash
ls -l /opt
```

Observed: Empty directory (total 0).

I would use this when locating third-party software installations.

## Hands-on File System Tasks

### Find the Largest Log Entries

```bash
sudo du -sh /var/log/* 2>/dev/null | sort -h | tail -5
```

Actual output:

```text
140K    /var/log/apt
296K    /var/log/kern.log
472K    /var/log/dpkg.log
600K    /var/log/syslog
97M     /var/log/journal
```

Observation: The journal directory consumed the most disk space. Among the listed individual files, syslog was the largest.

### Check Hostname Configuration

```bash
cat /etc/hostname
```

The configured system hostname was displayed successfully.

### Check Home Directory

```bash
ls -la ~
```

Observed: .bashrc, .profile, .config and previous daily practice directories.

## Part 2: Scenario Practice

### Scenario 1: Service Not Starting

Problem: A service called myapp failed to start after a server reboot.

Diagnostic approach:

Step 1:
```bash
systemctl status myapp
```
Why: Check the current service status.

Step 2:
```bash
sudo journalctl -u myapp -n 50 --no-pager
```
Why: Investigate recent errors and service events.

Step 3:
```bash
sudo journalctl -u myapp -b --no-pager
```
Why: Investigate logs from the current boot.

Step 4:
```bash
systemctl is-enabled myapp
```
Why: Check whether the service is configured to start at boot.

Step 5:
```bash
systemctl is-active myapp
```
Why: Verify the current operational state.

#### Practical Demonstration Using cron

```bash
systemctl status cron --no-pager
sudo journalctl -u cron -n 50 --no-pager
sudo journalctl -u cron -b --no-pager
systemctl is-enabled cron
systemctl is-active cron
```

Verified observations:

- Service status: Active (running)
- Boot configuration: Enabled
- Main PID: 158
- Memory usage: 408.0K
- CPU time: 12ms

The service was already running. No restart was required.

Learning: Check service status, investigate logs and verify boot configuration before taking corrective action.

### Scenario 2: High CPU Usage

Problem: An application server is responding slowly.

Step 1:
```bash
top
```
Why: Monitor live CPU usage and running processes.

Step 2:
```bash
ps aux --sort=-%cpu | head -10
```
Why: Identify processes consuming the most CPU.

Step 3:
```bash
ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6
```
Why: Identify process names, PIDs and resource consumption.

Step 4:
```bash
uptime
```
Why: Check the system load averages.

Step 5:
```bash
nproc
```
Why: Identify available logical CPUs.

Learning: Investigate resource consumption before terminating any process.

### Scenario 3: Finding Service Logs

Problem: A developer needs logs for the Docker service.

```bash
systemctl status docker --no-pager
sudo journalctl -u docker -n 50 --no-pager
sudo journalctl -u docker -f
```

These commands check service status, display recent logs and follow logs in real time.

#### Practical Demonstration Using cron

```bash
systemctl status cron --no-pager
sudo journalctl -u cron -n 50 --no-pager
sudo journalctl -u cron -f
sudo journalctl -u cron --since today --no-pager
sudo journalctl -u cron -p err --no-pager
```

Learning: journalctl provides service-specific logs and supports filtering by time, severity and boot session.

### Scenario 4: File Permissions Issue

Problem: A backup script fails to execute because of missing execute permission.

Step 1: Create a demonstration script.

```bash
echo '#!/bin/bash' > backup.sh
echo 'echo "Backup completed successfully"' >> backup.sh
cat backup.sh
```

Step 2: Remove execute permission and inspect permissions.

```bash
chmod a-x backup.sh
ls -l backup.sh
```

Step 3: Attempt to execute the script.

```bash
./backup.sh
```

Expected error: Permission denied.

Step 4: Add execute permission.

```bash
chmod +x backup.sh
```

Step 5: Verify permissions and execute again.

```bash
ls -l backup.sh
./backup.sh
```

Expected output:

```text
Backup completed successfully
```

Note: This is a demonstration script, not an actual backup utility.

Learning: Grant only the required permissions instead of using chmod 777 unnecessarily.

## Mistakes and Corrections

- Used /temp instead of /tmp.
- Used /user/bin instead of /usr/bin.
- Initially misunderstood symbolic link output as a command.
- Missed the -n option in journalctl -u cron -n 50.
- Ran wsl inside Ubuntu instead of Windows PowerShell.

These mistakes helped me understand Linux paths, command syntax and symbolic links.

## Key Takeaways

- Understand where Linux stores configurations, logs and executable files.
- Diagnose service failures using systemctl and journalctl.
- Identify CPU-intensive processes using top and ps.
- Monitor and filter service logs.
- Troubleshoot file execution permissions.
- Investigate before making changes to a production system.

## Conclusion

Completed Linux file system exploration and practiced four scenario-based troubleshooting workflows.

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
