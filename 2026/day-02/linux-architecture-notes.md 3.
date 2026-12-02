# Day 02 – Linux Architecture, Processes and systemd

**Date:** 2 December 2026

## Linux Architecture

- Kernel: The core of Linux that manages CPU, memory,
  hardware and processes.
- User Space: Where applications, shells and commands run.
- systemd: The init and service manager that runs as
  PID 1 on my Ubuntu system.

## Process Management

A process is a program in execution. Linux commonly
creates child processes using fork() and loads new
programs using exec().

- PID: Unique process ID.
- PPID: Parent process ID.

## Process States

- R: Running or ready to run.
- S: Sleeping, waiting for an event.
- D: Uninterruptible sleep, often waiting for I/O.
- T: Stopped or paused.
- Z: Zombie, completed but not yet collected by its parent.

## Five Important Commands

| Command | Purpose |
|---------|---------|
| ps -ef | Display processes |
| top | Monitor CPU, memory and processes |
| kill | Send signals to processes |
| systemctl | Manage system services |
| journalctl | View system and service logs |

## Hands-on Practical

- Installed Ubuntu 24.04 LTS using WSL2.
- Verified systemd as PID 1.
- Created a background process using `sleep 600 &`.
- Identified PID and PPID using ps.
- Paused a process using `kill -STOP`.
- Resumed it using `kill -CONT`.
- Terminated it using kill.
- Monitored CPU and memory using top.
- Checked, stopped, started and restarted cron.
- Analysed cron service logs using journalctl.

## Key Takeaway

Understanding Linux processes, systemd and service
logs helps DevOps engineers troubleshoot applications,
monitor resources and resolve service failures.
