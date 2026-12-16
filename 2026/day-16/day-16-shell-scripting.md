# Day 16 – Shell Scripting Basics

**Challenge:** 90 Days of DevOps 2026  
**Date:** 16 December 2026  
**Environment:** Ubuntu 24.04 (WSL2)

## Task 1 – First Script

### hello.sh
```bash
#!/bin/bash
echo "Hello, DevOps!"
```
```bash
chmod +x hello.sh
./hello.sh
```
Observed output:
```text
Hello, DevOps!
```
The permissions changed from `-rw-r--r--` to `-rwxr-xr-x`.

### Shebang experiment
```bash
tail -n +2 hello.sh > hello_without_shebang.sh
chmod +x hello_without_shebang.sh
./hello_without_shebang.sh
bash hello_without_shebang.sh
rm hello_without_shebang.sh
```
Both executions printed `Hello, DevOps!`. The shebang specifies the interpreter for direct execution. Without it, Bash can fall back to interpreting a text script itself, but other launchers may fail. Explicitly invoking Bash does not require a shebang.

## Task 2 – Variables

### variables.sh
```bash
#!/bin/bash

NAME="Mohammad Izan Khan"
ROLE="DevOps Engineer"

echo "Hello, I am $NAME and I am a $ROLE"
echo ""
echo "Double Quotes Example:"
echo "My name is $NAME"
echo ""
echo "Single Quotes Example:"
echo 'My name is $NAME'
```
Observed output:
```text
Hello, I am Mohammad Izan Khan and I am a DevOps Engineer

Double Quotes Example:
My name is Mohammad Izan Khan

Single Quotes Example:
My name is $NAME
```
Double quotes allow variable expansion; single quotes preserve literal text. The role is an example value for this exercise.

## Task 3 – User Input

### greet.sh
```bash
#!/bin/bash

read -r -p "Enter your name: " NAME
read -r -p "Enter your favourite DevOps tool: " TOOL
echo "Hello $NAME, your favourite tool is $TOOL"
```
Observed output:
```text
Enter your name: Mohammad Izan Khan
Enter your favourite DevOps tool: Docker
Hello Mohammad Izan Khan, your favourite tool is Docker
```
`read -p` displays a prompt and `-r` prevents backslash interpretation.

## Task 4 – If-Else Conditions

### check_number.sh
```bash
#!/bin/bash

read -r -p "Enter a number: " NUMBER

if ! [[ "$NUMBER" =~ ^-?[0-9]+$ ]]; then
    echo "Invalid input. Please enter an integer."
    exit 1
fi

if [ "$NUMBER" -gt 0 ]; then
    echo "$NUMBER is a positive number."
elif [ "$NUMBER" -lt 0 ]; then
    echo "$NUMBER is a negative number."
else
    echo "The number is zero."
fi
```
Observed tests:
| Input | Output |
| --- | --- |
| 25 | 25 is a positive number. |
| -10 | -10 is a negative number. |
| 0 | The number is zero. |
| abc | Invalid input. Please enter an integer. |

The regular expression validates integer-shaped input before comparison. Extremely large integers outside Bash's supported comparison range are not covered by this basic exercise.

### file_check.sh
```bash
#!/bin/bash

read -r -p "Enter filename: " FILE

if [ -f "$FILE" ]; then
    echo "File '$FILE' exists."
else
    echo "Regular file '$FILE' does not exist."
fi
```
Observed output:
```text
Enter filename: hello.sh
File 'hello.sh' exists.
Enter filename: missing.txt
Regular file 'missing.txt' does not exist.
```
The `-f` test checks whether a path refers to a regular file, not merely whether a path exists.

## Task 5 – Service Status Automation

### server_check.sh
```bash
#!/bin/bash

SERVICE="systemd-resolved"
echo "Service to check: $SERVICE"
read -r -p "Do you want to check the status? (y/n): " CHOICE

if [ "$CHOICE" = "y" ]; then
    systemctl status "$SERVICE" --no-pager
    if systemctl is-active --quiet "$SERVICE"; then
        echo "Service '$SERVICE' is active."
    else
        echo "Service '$SERVICE' is not active."
    fi
elif [ "$CHOICE" = "n" ]; then
    echo "Skipped."
else
    echo "Invalid choice. Please enter y or n."
fi
```
Observed output (selected lines from three executions):
```text
Service to check: systemd-resolved
Do you want to check the status? (y/n): y
Active: active (running)
Main PID: 108 (systemd-resolve)
Memory: 3.8M (peak: 6.8M)
Service 'systemd-resolved' is active.

Service to check: systemd-resolved
Do you want to check the status? (y/n): n
Skipped.

Service to check: systemd-resolved
Do you want to check the status? (y/n): abc
Invalid choice. Please enter y or n.
```
The service was enabled and running. The script uses the exit status of `systemctl is-active --quiet` to determine whether the service is active. The inactive branch was not exercised; no service was stopped or restarted.

## Script Verification

The following commands can be used to check permissions and syntax for each script:
```bash
ls -l *.sh
for script in *.sh; do
    bash -n "$script" || break
done
```

## Key Learnings

1. Shebangs and execute permissions help scripts run with the intended interpreter.
2. Variables, quoting and `read` enable reusable and interactive scripts.
3. Conditional logic, file tests and service exit statuses can automate basic Linux support checks.

**Status:** All six scripts executed successfully for the observed test cases.
