
# Day 11 Challenge – File Ownership (chown & chgrp)

**Date:** December 11, 2026  
**Environment:** Ubuntu 24.04 (WSL2)  
**Challenge:** 90 Days of DevOps – TrainWithShubham  
**Practical Status:** Completed and Verified

## Objective

Understand Linux file and directory ownership, modify user and group ownership using chown and chgrp, and apply recursive ownership changes.

## Task 1 – Understanding Ownership

Commands used:

```bash
cd ~
pwd
whoami
ls -l

id tokyo
id berlin
id professor
id nairobi
```

The four users created during Day 09 were already available, so there was no need to recreate them.

### Difference Between Owner and Group

- Owner: The individual user who owns a file or directory.
- Group: The group associated with a file or directory, whose members receive the applicable group permissions.
- Others: Users who are neither the owner nor members of the associated group.

The owner and group are displayed in the third and fourth columns of the ls -l output.

## Task 2 – Basic chown Operations

```bash
mkdir -p ~/day11-practice
cd ~/day11-practice

touch devops-file.txt
ls -l devops-file.txt

sudo chown tokyo devops-file.txt
ls -l devops-file.txt

sudo chown berlin devops-file.txt
ls -l devops-file.txt
```

The file owner was changed from the original user to tokyo and then to berlin.

The original group remained unchanged.

Final ownership:

```text
berlin:mdizan_mahefuj_khan
```

## Task 3 – Basic chgrp Operations

```bash
touch team-notes.txt
ls -l team-notes.txt

sudo groupadd heist-team
getent group heist-team

sudo chgrp heist-team team-notes.txt
ls -l team-notes.txt
```

The group ownership was changed to heist-team while the original file owner remained unchanged.

Final ownership:

```text
mdizan_mahefuj_khan:heist-team
```

## Task 4 – Combined Owner and Group Change

The configuration file was initially created with the .yml extension. The final verification confirmed the required .yaml filename.

```bash
touch project-config.yml
sudo chown professor:heist-team project-config.yml
ls -l project-config.yml

mkdir -p app-logs
ls -ld app-logs

sudo chown berlin:heist-team app-logs
ls -ld app-logs
```

Final verified ownership:

| File / Directory | Owner | Group |
|---|---|---|
| project-config.yaml | professor | heist-team |
| app-logs/ | berlin | heist-team |

The chown owner:group syntax allows both ownership values to be changed using a single command.

## Task 5 – Recursive Ownership

```bash
mkdir -p heist-project/vault
mkdir -p heist-project/plans

touch heist-project/vault/gold.txt
touch heist-project/plans/strategy.conf

ls -ld heist-project
ls -lR heist-project/

sudo groupadd planners
getent group planners

sudo chown -R professor:planners heist-project/

ls -ld heist-project
ls -lR heist-project/
```

The recursive ownership change was successfully applied to the parent directory, both subdirectories and both files.

All five entries were verified with owner professor and group planners.

## Task 6 – Practice Challenge

```bash
sudo groupadd vault-team
sudo groupadd tech-team

getent group vault-team
getent group tech-team

mkdir -p bank-heist

touch bank-heist/access-codes.txt
touch bank-heist/blueprints.pdf
touch bank-heist/escape-plan.txt

ls -l bank-heist/

sudo chown tokyo:vault-team bank-heist/access-codes.txt
sudo chown berlin:tech-team bank-heist/blueprints.pdf
sudo chown nairobi:vault-team bank-heist/escape-plan.txt

ls -l bank-heist/
stat -c '%U:%G %n' bank-heist/*
```

Actual verified output:

```text
tokyo:vault-team bank-heist/access-codes.txt
berlin:tech-team bank-heist/blueprints.pdf
nairobi:vault-team bank-heist/escape-plan.txt
```

All three files were assigned the required owners and groups.

The files were empty practice placeholders.

## Groups Created

| Group | GID |
|---|---|
| heist-team | 1008 |
| planners | 1009 |
| vault-team | 1010 |
| tech-team | 1011 |

## Files and Directories Created

```text
day11-practice/
├── devops-file.txt
├── team-notes.txt
├── project-config.yaml
├── app-logs/
├── heist-project/
│   ├── plans/
│   │   └── strategy.conf
│   └── vault/
│       └── gold.txt
└── bank-heist/
    ├── access-codes.txt
    ├── blueprints.pdf
    └── escape-plan.txt
```

## Ownership Changes

In the following table, original user and original group refer to mdizan_mahefuj_khan.

| File / Directory | Original Owner | Original Group | Final Owner | Final Group |
|---|---|---|---|---|
| devops-file.txt | Original user | Original group | berlin | Original group |
| team-notes.txt | Original user | Original group | Original user | heist-team |
| project-config.yaml | Original user | Original group | professor | heist-team |
| app-logs/ | Original user | Original group | berlin | heist-team |
| heist-project/ | Original user | Original group | professor | planners |
| heist-project/plans/ | Original user | Original group | professor | planners |
| heist-project/vault/ | Original user | Original group | professor | planners |
| strategy.conf | Original user | Original group | professor | planners |
| gold.txt | Original user | Original group | professor | planners |
| bank-heist/ | Original user | Original group | Original user | Original group |
| access-codes.txt | Original user | Original group | tokyo | vault-team |
| blueprints.pdf | Original user | Original group | berlin | tech-team |
| escape-plan.txt | Original user | Original group | nairobi | vault-team |

## Final Verification

```bash
cd ~/day11-practice

ls -l
ls -ld app-logs heist-project bank-heist
ls -lR heist-project/
ls -l bank-heist/

getent group heist-team planners vault-team tech-team

find . -printf '%u:%g %p\n'
```

Actual ownership output:

```text
mdizan_mahefuj_khan:mdizan_mahefuj_khan .
mdizan_mahefuj_khan:heist-team ./team-notes.txt
professor:heist-team ./project-config.yaml
mdizan_mahefuj_khan:mdizan_mahefuj_khan ./bank-heist
nairobi:vault-team ./bank-heist/escape-plan.txt
berlin:tech-team ./bank-heist/blueprints.pdf
tokyo:vault-team ./bank-heist/access-codes.txt
professor:planners ./heist-project
professor:planners ./heist-project/plans
professor:planners ./heist-project/plans/strategy.conf
professor:planners ./heist-project/vault
professor:planners ./heist-project/vault/gold.txt
berlin:heist-team ./app-logs
berlin:mdizan_mahefuj_khan ./devops-file.txt
```

## Troubleshooting

### 1. Permission Denied While Creating a Directory

An attempt to create /day11-practice failed because the normal user did not have permission to create directories directly under the root directory.

The issue was resolved by creating the directory inside the user's home directory.

```bash
mkdir -p ~/day11-practice
```

### 2. Invalid Group Name

A typing mistake used hesist-team instead of heist-team.

Actual error:

```text
chgrp: invalid group: 'hesist-team'
```

Corrected command:

```bash
sudo chgrp heist-team team-notes.txt
```

### 3. Incorrect Group Lookup

The initial lookup used planner instead of planners and returned no output.

Corrected command:

```bash
getent group planners
```

### 4. Configuration Filename Verification

An attempt to rename project-config.yml returned:

```text
mv: cannot stat 'project-config.yml': No such file or directory
```

The final directory listing confirmed that project-config.yaml already existed with the correct ownership. No further rename was required.

## Commands Used

| Command | Purpose |
|---|---|
| pwd | Display current directory |
| whoami | Display current user |
| id | Verify user and group information |
| mkdir | Create directories |
| touch | Create empty files |
| ls -l | Display file ownership and permissions |
| ls -ld | Display directory ownership |
| ls -lR | Recursively list directory contents |
| sudo chown | Change file owner |
| sudo chgrp | Change file group |
| sudo chown owner:group | Change owner and group together |
| sudo chown -R | Apply ownership recursively |
| groupadd | Create a group |
| getent group | Verify group information |
| stat | Display detailed ownership information |
| find | Verify ownership across the directory structure |
| mv | Rename or move files |

## What I Learned

1. Linux file ownership determines which user and group are associated with a file or directory, while permissions determine their allowed access.
2. The chown and chgrp commands allow administrators to manage user and group ownership independently or together.
3. Recursive ownership changes using chown -R are useful for managing complete application directories and must be applied carefully to the intended path.

## Real-World DevOps Use Cases

- Managing ownership of application deployment directories.
- Configuring shared team workspaces.
- Troubleshooting container file ownership issues.
- Managing CI/CD pipeline artifacts.
- Assigning appropriate ownership to application logs.

## Screenshots

- [Understanding Ownership](understanding-ownership.png)
- [Basic chown Operations](basic-chown.png)
- [Basic chgrp Operations](basic-chgrp.png)
- [Combined Ownership](combined-ownership.png)
- [Recursive Ownership](recursive-ownership.png)
- [Practice Challenge](practice-challenge.png)
- [Final Verification](final-verification.png)

## Conclusion

Successfully completed all six Linux file ownership challenge tasks using chown, chgrp and recursive ownership operations.

Created four new groups, reused four existing users, and verified the ownership of eight files and five directories using ls, stat and find.

All required final ownership values were successfully verified.
