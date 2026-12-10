# Day 10 Challenge -- File Permissions & File Operations

**Date:** December 10, 2026\
**Environment:** Ubuntu 24.04 (WSL2)\
**Challenge:** 90 Days of DevOps -- TrainWithShubham

## Objective

Practice Linux file creation, reading, permission management and access testing using standard Linux commands.

## Files Created

  File                  Size Purpose
  -------------- ----------- ---------------------------------
  `devops.txt`       0 bytes Read-only permission testing
  `notes.txt`      136 bytes Text file operations
  `script.sh`       32 bytes Shell script execution
  `project/`       Directory Directory permission management

## Task 1 -- Create Files

``` bash
mkdir -p ~/day10-practice
cd ~/day10-practice
touch devops.txt
vim script.sh
ls -l
```

Created `notes.txt` using echo and created `script.sh` using Vim.

Script content:

``` bash
#!/bin/bash
echo "Hello DevOps"
```

All three files initially had permission `644`.

## Task 2 -- Read Files

``` bash
cat notes.txt
vim -R script.sh
head -n 5 /etc/passwd
tail -n 5 /etc/passwd
```

Read the notes, opened the script in read-only mode, and displayed the first and last five account records. The last five records included the four users created during Day 09.

## Task 3 -- Understand Permissions

``` bash
ls -l devops.txt notes.txt script.sh
```

Initial permission: `644` (`-rw-r--r--`).

  Category   Read   Write   Execute
  ---------- ------ ------- ---------
  Owner      Yes    Yes     No
  Group      Yes    No      No
  Others     Yes    No      No

Numeric permissions are calculated using read = 4, write = 2 and execute = 1.

## Task 4 -- Modify Permissions

``` bash
chmod +x script.sh
ls -l script.sh
./script.sh
chmod a-w devops.txt
ls -l devops.txt
chmod 640 notes.txt
ls -l notes.txt
mkdir -p project
chmod 755 project
ls -ld project
```

### Permission Changes

  File / Directory   Before          After   Final symbolic mode
  ------------------ --------------- ------- ---------------------
  `devops.txt`       644             444     `-r--r--r--`
  `notes.txt`        644             640     `-rw-r-----`
  `script.sh`        644             755     `-rwxr-xr-x`
  `project/`         New directory   755     `drwxr-xr-x`

The script executed successfully and printed `Hello DevOps`.

## Task 5 -- Test Permissions

### Test 1: Write to a read-only file

``` bash
echo "Testing write permission" >> devops.txt
```

Actual output:

``` text
-bash: devops.txt: Permission denied
```

The write operation failed because the file had mode `444`.

### Test 2: Execute a script without execute permission

``` bash
chmod a-x script.sh
ls -l script.sh
./script.sh
```

Actual output:

``` text
-bash: ./script.sh: Permission denied
```

The script had mode `644` after execute permissions were removed.

### Restore execute permission

``` bash
chmod 755 script.sh
./script.sh
```

Actual output:

``` text
Hello DevOps
```

Both access tests were performed as a normal user without sudo.

## Final Verification

``` bash
ls -l
stat -c '%a %A %n' devops.txt notes.txt script.sh project
```

Actual output from stat:

``` text
444 -r--r--r-- devops.txt
640 -rw-r----- notes.txt
755 -rwxr-xr-x script.sh
755 drwxr-xr-x project
```

## Commands Used

  Command              Purpose
  -------------------- -----------------------------------------
  `mkdir`              Create directories
  `cd`                 Navigate directories
  `touch`              Create an empty file
  `echo`               Write text and test access
  `cat`                Read file content
  `vim` / `vim -R`     Edit or view files in read-only mode
  `head` / `tail`      Display first or last lines
  `ls -l` / `ls -ld`   Inspect file or directory permissions
  `chmod`              Modify permissions
  `stat`               Verify numeric and symbolic permissions
  `./script.sh`        Execute a shell script directly

## What I Learned

1.  Linux permissions control read, write and execute access for owners, groups and others.
2.  Symbolic and numeric chmod modes can configure access precisely, including read-only files and executable scripts.
3.  Testing access as a normal user helps verify that permission restrictions work as intended.

## Real-World DevOps Use Cases

-   Restricting access to application configuration files.
-   Configuring executable deployment and automation scripts.
-   Managing directory access and troubleshooting permission denied errors.

## Conclusion

Completed all five challenge tasks, verified the final permissions, reproduced both expected permission errors and restored successful script execution.
