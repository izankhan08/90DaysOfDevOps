# Day 12 – Breather & Revision (Days 01–11)

**Date:** December 12, 2026  
**Environment:** Ubuntu 24.04 (WSL2)  
**Challenge:** 90 Days of DevOps – TrainWithShubham  
**Practical Status:** Completed and Verified

## Objective

- Reinforce Linux fundamentals learned during Days 01–11.
- Revisit processes, services, troubleshooting, file operations, permissions and ownership.
- Build confidence in using Linux commands independently.

## 1. Mindset & Learning Plan

My goal is to become a job-ready DevOps and Cloud Engineer. My proposed learning approach remains focused on hands-on practice, consistent learning, troubleshooting and GitHub documentation.

- Continue daily practical exercises instead of memorizing commands alone.
- Understand command options and investigate errors before applying fixes.
- Strengthen Linux fundamentals before moving to more advanced automation and infrastructure tasks.

## 2. Days 01–11 Revision Checkpoints

| Day | Topic | Key takeaway |
|---|---|---|
| 01 | Introduction to DevOps and Cloud | Collaboration, automation and continuous improvement |
| 02 | Linux Architecture, Processes and systemd | Processes and service lifecycle management |
| 03 | Linux Commands Practice | Command-line navigation and inspection |
| 04 | Processes and Services | Process and service status checks |
| 05 | CPU, Memory and Logs | Resource monitoring and log-based troubleshooting |
| 06 | Read and Write Text Files | File reading, writing and redirection |
| 07 | Linux File System Hierarchy | Directory structure and file operations |
| 08 | Docker, Nginx and Web Deployment | Cloud server setup and web service verification |
| 09 | User and Group Management | User identities and group membership |
| 10 | File Permissions and Operations | Numeric and symbolic permissions |
| 11 | File Ownership | Owner, group and recursive ownership changes |

## 3. Processes & Services Revision

Commands executed:

```bash
ps -ef | head -n 10
systemctl status cron --no-pager
systemctl is-active cron
sudo journalctl -u cron -n 10 --no-pager
systemctl status cron --no-pager -l
free -h
df -h /
uptime
```

### Actual observations

| Check | Result |
|---|---|
| Cron service | Active (running) |
| Startup configuration | Enabled |
| Cron PID | 157 |
| Total memory | 3.5 GiB |
| Used memory (final check) | 452 MiB |
| Available memory | 3.1 GiB |
| Swap | 1.0 GiB total, 0 B used |
| Root filesystem usage | 1% |
| Load average (final check) | 0.01, 0.03, 0.00 |
| Uptime (final check) | 21 minutes |

The process list showed systemd-related processes and the cron daemon. Journal logs showed an earlier hourly cron invocation, a successful service stop and a new startup. The unset `EXTRA_OPTS` warning did not prevent cron from running. No restart was necessary for this revision. The running status alone does not prove that every scheduled job works correctly.

### Troubleshooting checkpoint

Initially I entered:

```bash
sudo journalctl -u cron 10 --no-pager
```

The command returned `Failed to add match '10': Invalid argument`.

Corrected command:

```bash
sudo journalctl -u cron -n 10 --no-pager
```

The `-n 10` option displays the latest ten journal entries. The `-l` option in `systemctl status` displays full log lines.

## 4. File Operations & Permissions Revision

Practiced reading text, creating a backup directory, copying a file and modifying permissions.

```bash
cd ~/day12-practice
cat revision.txt
mkdir -p backup
cp revision.txt backup/revision-backup.txt
chmod 640 revision.txt
ls -l revision.txt
ls -l backup/
cat backup/revision-backup.txt
stat -c '%a %A %n' revision.txt backup/revision-backup.txt
```

Actual file content:

```text
Day 12 – Linux Revision
Practicing Linux file operations and permissions
```

Final verification:

```text
640 -rw-r----- revision.txt
644 -rw-r--r-- backup/revision-backup.txt
```

Both files were 73 bytes and displayed the same text. The backup was created before changing the original file's permissions, so it retained mode 644. Mode 640 gives the owner read/write access, the group read access and others no access. Sensitive backups should also have appropriately restricted permissions.

## 5. User & Group Ownership Revision

Reused the existing `tokyo` user and `heist-team` group from previous exercises.

```bash
id tokyo
getent group heist-team
touch ownership-test.txt
ls -l ownership-test.txt
sudo chown tokyo:heist-team ownership-test.txt
sudo chmod 640 ownership-test.txt
stat -c '%U:%G %a %A %n' ownership-test.txt
```

Actual final output:

```text
tokyo:heist-team 640 -rw-r----- ownership-test.txt
```

- Tokyo UID: 1001.
- Heist-team GID: 1008.
- Ownership changed from the current local user and group to `tokyo:heist-team`.
- Permissions changed from 644 to 640.
- File ownership and group membership are separate concepts. Tokyo was not listed as a member of heist-team, but owns the test file.

## 6. Linux Cheat Sheet – Five Incident Commands

| Command | Purpose |
|---|---|
| `ps -ef` | Inspect running processes |
| `systemctl status cron` | Check service state and recent messages |
| `sudo journalctl -u cron -n 10` | Inspect recent service logs |
| `free -h` | Check memory and swap availability |
| `df -h` | Identify filesystem capacity issues |

## 7. Mini Self-Check

### Q1. Which three commands save me the most time and why?

- `ls -l`: Quickly checks file permissions, owner and group.
- `systemctl status`: Shows whether a service is running and provides diagnostic information.
- `journalctl`: Helps investigate service errors and startup messages.

### Q2. How do I check if a service is healthy?

```bash
systemctl status cron --no-pager
systemctl is-active cron
sudo journalctl -u cron -n 10 --no-pager
```

These are my initial checks for service state and recent errors. For full functional verification, I would also check whether the service performs its expected work.

### Q3. How do I safely change ownership and permissions without breaking access?

Inspect current ownership and permissions, verify that the intended user and group exist, apply only the required changes to the specific file, and verify the result. Avoid unnecessary recursive changes and overly permissive modes such as 777. Check required application or user access before making production changes.

```bash
ls -l ownership-test.txt
id tokyo
getent group heist-team
sudo chown tokyo:heist-team ownership-test.txt
sudo chmod 640 ownership-test.txt
stat -c '%U:%G %a %A %n' ownership-test.txt
```

### Q4. What will I focus on improving in the next three days?

- Improve confidence with numeric permissions and ownership commands.
- Practice service troubleshooting and journalctl options independently.
- Strengthen command-line efficiency and basic shell scripting through hands-on exercises.

## 8. Screenshots

- Process and service revision: `process-service-revision.png`
- File operations revision: `file-operations-revision.png`
- Ownership revision: `ownership-revision.png`
- Final verification: `final-verification.png`

## 9. Key Takeaways

- Check service status and logs before restarting services.
- Monitor available memory, disk usage and system load during troubleshooting.
- Verify file permissions and ownership after making changes.
- Use the least privileges required for a task.
- Practice commands regularly and learn from syntax errors.

## Conclusion

Completed the hands-on revision of processes, services, system resources, file operations, permissions and ownership. Verified the practical results and consolidated the key Linux concepts from Days 01–11 into revision notes and self-check answers.
