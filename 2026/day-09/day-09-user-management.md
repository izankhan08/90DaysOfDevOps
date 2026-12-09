# Day 09 Challenge – Linux User & Group Management

**Date:** December 9, 2026  
**Environment:** Ubuntu 24.04 (WSL2)  
**Challenge:** 90 Days of DevOps – TrainWithShubham  
**Practical status:** Completed and verified

## Objective

Practice Linux user administration, supplementary group membership, directory ownership, permissions, and access testing.

## Users & Groups Created

| User | UID | Primary GID | Home directory | Password status |
|---|---:|---:|---|---|
| tokyo | 1001 | 1001 | `/home/tokyo` | P |
| berlin | 1002 | 1002 | `/home/berlin` | P |
| professor | 1003 | 1003 | `/home/professor` | P |
| nairobi | 1004 | 1006 | `/home/nairobi` | P |

All four accounts use `/bin/bash`. Home directories have permissions `750`. Password status `P` confirms a usable password is configured; passwords are not included in this documentation.

## Group Assignments

| Group | GID | Members |
|---|---:|---|
| developers | 1004 | tokyo, berlin |
| admins | 1005 | berlin, professor |
| project-team | 1007 | nairobi, tokyo |

## Commands Used

### Task 1 – Create users and passwords

```bash
sudo useradd -m -s /bin/bash tokyo
sudo useradd -m -s /bin/bash berlin
sudo useradd -m -s /bin/bash professor
sudo passwd tokyo
sudo passwd berlin
sudo passwd professor
grep -E '^(tokyo|berlin|professor):' /etc/passwd
ls -ld /home/tokyo /home/berlin /home/professor
```

### Task 2 – Create groups

```bash
sudo groupadd developers
sudo groupadd admins
grep -E '^(developers|admins):' /etc/group
```

### Task 3 – Assign users to groups

```bash
sudo usermod -aG developers tokyo
sudo usermod -aG developers,admins berlin
sudo usermod -aG admins professor
groups tokyo
groups berlin
groups professor
grep -E '^(developers|admins):' /etc/group
```

### Task 4 – Shared directory

```bash
sudo mkdir -p /opt/dev-project
sudo chgrp developers /opt/dev-project
sudo chmod 775 /opt/dev-project
sudo -u tokyo touch /opt/dev-project/tokyo-file.txt
sudo -u berlin touch /opt/dev-project/berlin-file.txt
ls -ld /opt/dev-project
ls -l /opt/dev-project
```

### Task 5 – Team workspace

```bash
sudo useradd -m -s /bin/bash nairobi
sudo passwd nairobi
sudo groupadd project-team
sudo usermod -aG project-team nairobi
sudo usermod -aG project-team tokyo
sudo mkdir -p /opt/team-workspace
sudo chgrp project-team /opt/team-workspace
sudo chmod 775 /opt/team-workspace
sudo -u nairobi touch /opt/team-workspace/nairobi-file.txt
sudo -u tokyo touch /opt/team-workspace/tokyo-file.txt
ls -ld /opt/team-workspace
ls -l /opt/team-workspace
```

## Directories Created

| Directory | Owner | Group | Permissions |
|---|---|---|---|
| `/opt/dev-project` | root | developers | 775 (`drwxrwxr-x`) |
| `/opt/team-workspace` | root | project-team | 775 (`drwxrwxr-x`) |

Permission `775` allows the owner and group to read, write and traverse the directory; others can read and traverse but cannot create files in it.

## Final Verification

```bash
grep -E '^(tokyo|berlin|professor|nairobi):' /etc/passwd
ls -ld /home/{tokyo,berlin,professor,nairobi}
sudo passwd -S tokyo
sudo passwd -S berlin
sudo passwd -S professor
sudo passwd -S nairobi
grep -E '^(developers|admins|project-team):' /etc/group
ls -ld /opt/dev-project /opt/team-workspace
ls -l /opt/dev-project
ls -l /opt/team-workspace
```

Verified group output:

```text
developers:x:1004:tokyo,berlin
admins:x:1005:berlin,professor
project-team:x:1007:nairobi,tokyo
```

Verified test files:

| Directory | File | Owner | Group | Mode |
|---|---|---|---|---|
| `/opt/dev-project` | `berlin-file.txt` | berlin | berlin | 664 |
| `/opt/dev-project` | `tokyo-file.txt` | tokyo | tokyo | 664 |
| `/opt/team-workspace` | `nairobi-file.txt` | nairobi | nairobi | 664 |
| `/opt/team-workspace` | `tokyo-file.txt` | tokyo | tokyo | 664 |

All required file-creation tests were successfully completed and verified.

## Troubleshooting

- Verified user account information using `/etc/passwd`.
- Verified group information and memberships using `/etc/group`.
- Validated directory ownership and permissions using `ls -ld`.
- Tested file creation using `sudo -u` to verify user access.

## What I Learned

1. `useradd -m` creates a home directory, while `passwd` configures the account password.
2. `usermod -aG` adds supplementary groups without removing existing supplementary memberships.
3. `chgrp`, `chmod` and `sudo -u` allow administrators to configure and test group-based access. With mode `775`, new files do not necessarily inherit the directory group; SetGID mode `2775` can provide group inheritance when needed. The challenge directories retain the required mode `775`.

## Real-World DevOps Use Cases

- Provisioning Linux accounts and managing team access to application directories.
- Applying group-based permissions to shared deployment workspaces.
- Verifying access using the intended user rather than testing only as root.

A custom group named `admins` does not automatically grant sudo privileges.

## Screenshots

- [Groups Created](groups-created.png)
- [Group Assignments](group-assignments.png)
- [Shared Directory](shared-directory.png)
- [Team Workspace](team-workspace.png)
- [Final Verification](final-verification.png)

## Conclusion

Successfully completed all five required Linux user and group management tasks, including four user accounts, three custom groups, two shared directories, and four verified test files.
