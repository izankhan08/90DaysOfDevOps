# Day 04 - Linux Practice: Processes and Services

Date: 2026-12-04

Environment: Ubuntu 24.04 LTS (WSL2)

## 1. Process Checks
### Command: ps aux
```text
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.3  21892 13168 ?        Ss   14:54   0:01 /sbin/init
root           2  0.0  0.0   3820  2520 hvc0     Sl+  14:54   0:00 /init
root           3  0.0  0.0   3680  2224 hvc0     S+   14:54   0:00 init-watcher
root           9  0.0  0.0   3820  2296 hvc0     Sl+  14:54   0:00 plan9 --control-socket 7 --log-level 4 --server-fd 8 --pipe-fd 10 --log-truncate
root          42  0.0  0.4  50452 16288 ?        S<s  14:54   0:00 /usr/lib/systemd/systemd-journald
root          92  0.0  0.1  24944  6656 ?        Ss   14:54   0:00 /usr/lib/systemd/systemd-udevd
systemd+     115  0.0  0.3  21348 13200 ?        Ss   14:54   0:00 /usr/lib/systemd/systemd-resolved
systemd+     117  0.0  0.2  91040  7936 ?        Ssl  14:54   0:00 /usr/lib/systemd/systemd-timesyncd
message+     158  0.0  0.1   9596  5408 ?        Ss   14:54   0:00 @dbus-daemon --system --address=systemd: --nofork --nopidfile --systemd-activation --syslog-only
```
### Command: pgrep -a -x cron
```text
638 /usr/sbin/cron -f -P
```
## 2. Service Checks
### Command: systemctl status cron
```text
. cron.service - Regular background program processing daemon
     Loaded: loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)
     Active: active (running) since Fri 2026-12-04 15:07:02 UTC; 7min ago
       Docs: man:cron(8)
   Main PID: 638 (cron)
      Tasks: 1 (limit: 4290)
     Memory: 592.0K (peak: 752.0K)
        CPU: 5ms
     CGroup: /system.slice/cron.service
              /usr/sbin/cron -f -P

Dec 04 15:07:02 LAPTOP-VVUORVLR systemd[1]: Started cron.service - Regular background program processing daemon.
Dec 04 15:07:02 LAPTOP-VVUORVLR (cron)[638]: cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (pidfile fd = 3)
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (Skipping @reboot jobs -- not system startup)
```
### Command: systemctl is-active cron
```text
active
```
## 3. Log Checks
### Command: journalctl -u cron -n 10
```text
Dec 04 14:53:30 LAPTOP-VVUORVLR (cron)[157]: cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
Dec 04 14:53:30 LAPTOP-VVUORVLR cron[157]: (CRON) INFO (pidfile fd = 3)
Dec 04 14:53:30 LAPTOP-VVUORVLR cron[157]: (CRON) INFO (Running @reboot jobs)
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: Stopping cron.service - Regular background program processing daemon...
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: cron.service: Deactivated successfully.
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: Stopped cron.service - Regular background program processing daemon.
Dec 04 15:07:02 LAPTOP-VVUORVLR systemd[1]: Started cron.service - Regular background program processing daemon.
Dec 04 15:07:02 LAPTOP-VVUORVLR (cron)[638]: cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (pidfile fd = 3)
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (Skipping @reboot jobs -- not system startup)
```
### Command: journalctl -u cron --since today
```text
Dec 04 14:53:30 LAPTOP-VVUORVLR systemd[1]: Started cron.service - Regular background program processing daemon.
Dec 04 14:53:30 LAPTOP-VVUORVLR (cron)[157]: cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
Dec 04 14:53:30 LAPTOP-VVUORVLR cron[157]: (CRON) INFO (pidfile fd = 3)
Dec 04 14:53:30 LAPTOP-VVUORVLR cron[157]: (CRON) INFO (Running @reboot jobs)
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: Stopping cron.service - Regular background program processing daemon...
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: cron.service: Deactivated successfully.
Dec 04 15:05:10 LAPTOP-VVUORVLR systemd[1]: Stopped cron.service - Regular background program processing daemon.
Dec 04 15:07:02 LAPTOP-VVUORVLR systemd[1]: Started cron.service - Regular background program processing daemon.
Dec 04 15:07:02 LAPTOP-VVUORVLR (cron)[638]: cron.service: Referenced but unset environment variable evaluates to an empty string: EXTRA_OPTS
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (pidfile fd = 3)
Dec 04 15:07:02 LAPTOP-VVUORVLR cron[638]: (CRON) INFO (Skipping @reboot jobs -- not system startup)
```
## 4. Mini Troubleshooting

- Simulated a service interruption using sudo systemctl stop cron.
- Checked service status using systemctl status cron.
- Checked the cron process using pgrep.
- Investigated service logs using journalctl.
- Restored the service using sudo systemctl start cron.
- Verified the current service state.
```text
active
638 /usr/sbin/cron -f -P
```
## 5. Key Learnings

- Identified running Linux processes.
- Inspected systemd services.
- Analyzed service logs.
- Practiced service troubleshooting and recovery.
- Understood the importance of verifying service status after recovery.
