# Day 17 – Shell Scripting: Loops, Arguments & Error Handling

**90 Days of DevOps 2026 | TrainWithShubham**  
**Date:** 17 December 2026  
**Author:** Mohammad Izan Khan

## Objective

Practice Bash loops, positional arguments, package automation, input validation and error handling.

## Environment

- Ubuntu 24.04 on WSL2 (Windows)
- GNU Bash 5.2.21
- Working directory: `~/day17-practice`
- All seven scripts were granted execute permission using `chmod +x`.

## Task 1 – For loops

### `for_loop.sh`

Iterate over five fruits.

**Source code**

```bash
#!/bin/bash

for FRUIT in Apple Banana Mango Orange Grapes
do
    echo "$FRUIT"
done
```

**Observed output**

```text
$ ./for_loop.sh
Apple
Banana
Mango
Orange
Grapes
```

### `count.sh`

Use Bash brace expansion to iterate from 1 to 10.

**Source code**

```bash
#!/bin/bash

for NUMBER in {1..10}
do
    echo "$NUMBER"
done
```

**Observed output**

```text
$ ./count.sh
1
2
3
4
5
6
7
8
9
10
```

![for loop verification](./for-loop-verification.webp)

## Task 2 – While loop

### `countdown.sh`

Read input, validate integers from 0 to 9999 (without leading zeros except zero itself), and decrement until zero.

**Source code**

```bash
#!/bin/bash

read -r -p "Enter a non-negative number: " NUMBER

if ! [[ "$NUMBER" =~ ^(0|[1-9][0-9]{0,3})$ ]]; then
    echo "Invalid input. Please enter an integer from 0 to 9999."
    exit 1
fi

while [ "$NUMBER" -ge 0 ]
do
    echo "$NUMBER"
    NUMBER=$((NUMBER - 1))
done

echo "Done!"
```

**Observed output**

```text
$ ./countdown.sh
Enter a non-negative number: 5
5
4
3
2
1
0
Done!

$ ./countdown.sh
Enter a non-negative number: 0
0
Done!

$ ./countdown.sh
Enter a non-negative number: -5
Invalid input. Please enter an integer from 0 to 9999.

$ ./countdown.sh
Enter a non-negative number: abc.
Invalid input. Please enter an integer from 0 to 9999.
```

![while loop countdown](./while-loop-countdown.webp)

## Task 3 – Command-line arguments

### `greet.sh`

Accept a name as the first argument and reject missing arguments.

**Source code**

```bash
#!/bin/bash

if [ "$#" -eq 0 ]; then
    echo "Usage: ./greet.sh <name>"
    exit 1
fi

NAME="$1"

echo "Hello, $NAME!"
```

**Observed output**

```text
$ ./greet.sh Izan
Hello, Izan!
$ ./greet.sh "Mohammad Izan Khan"
Hello, Mohammad Izan Khan!
$ ./greet.sh
Usage: ./greet.sh <name>
$ echo "Exit code: $?"
Exit code: 1
```

![greet arguments](./greet-arguments.webp)

### `args_demo.sh`

Display script name, argument count, combined arguments and individual arguments. Quoted "$@" preserves argument boundaries.

**Source code**

```bash
#!/bin/bash

echo "Script name: $0"
echo "Total arguments: $#"
echo "All arguments: $*"

echo "First argument: ${1:-Not provided}"
echo "Second argument: ${2:-Not provided}"

echo ""
echo "Individual arguments:"

for ARG in "$@"
do
    echo "$ARG"
done
```

**Observed output**

```text
$ ./args_demo.sh Docker Kubernetes AWS
Script name: ./args_demo.sh
Total arguments: 3
All arguments: Docker Kubernetes AWS
First argument: Docker
Second argument: Kubernetes

Individual arguments:
Docker
Kubernetes
AWS

$ ./args_demo.sh Linux
Script name: ./args_demo.sh
Total arguments: 1
All arguments: Linux
First argument: Linux
Second argument: Not provided

Individual arguments:
Linux

$ ./args_demo.sh
Script name: ./args_demo.sh
Total arguments: 0
All arguments:
First argument: Not provided
Second argument: Not provided

Individual arguments:

$ ./args_demo.sh "Cloud Engineer" AWS
Script name: ./args_demo.sh
Total arguments: 2
All arguments: Cloud Engineer AWS
First argument: Cloud Engineer
Second argument: AWS

Individual arguments:
Cloud Engineer
AWS
```

![arguments demo](./arguments-demo.webp)

| Parameter | Meaning |
|---|---|
| `$0` | Script name |
| `$1`, `$2` | First and second arguments |
| `$#` | Argument count |
| `"$@"` | Each argument separately |
| `"$*"` | Arguments joined into one string |
| `$?` | Previous command exit status |
| `$EUID` | Effective user ID |

## Task 4 – Package automation

### `install_packages.sh`

Check root privileges, refresh APT metadata, inspect installed package status and install missing packages. Track installation failures.

**Source code**

```bash
#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Please run this script as root."
    exit 1
fi

PACKAGES=("nginx" "curl" "wget")

echo "Updating package lists..."

apt-get update || {
    echo "Error: Failed to update package lists."
    exit 1
}

FAILED=0

for PACKAGE in "${PACKAGES[@]}"
do
    echo ""
    echo "Checking $PACKAGE..."

    if dpkg -s "$PACKAGE" 2>/dev/null | grep -q "^Status: install ok installed$"; then
        echo "$PACKAGE is already installed. Skipping."
    else
        echo "Installing $PACKAGE..."

        if apt-get install -y "$PACKAGE"; then
            echo "$PACKAGE installed successfully."
        else
            echo "Error: Failed to install $PACKAGE."
            FAILED=1
        fi
    fi
done

echo ""

if [ "$FAILED" -eq 0 ]; then
    echo "All package checks completed successfully."
else
    echo "Some package installations failed."
    exit 1
fi
```

**Observed output**

```text
$ sudo ./install_packages.sh
Updating package lists...
[APT repository output omitted]
Reading package lists... Done

Checking nginx...
nginx is already installed. Skipping.

Checking curl...
curl is already installed. Skipping.

Checking wget...
wget is already installed. Skipping.

All package checks completed successfully.
```

All three packages were already present during the recorded run. The skip branch was verified; fresh installation and installation failure branches were not demonstrated in the supplied output.

| Package | Verified version |
|---|---|
| nginx | 1.24.0 (Ubuntu), service active |
| curl | 8.5.0 |
| wget | 1.21.4 |

![package skip verification](./package-skip-verification.webp)

## Task 5 – Error handling

### `safe_script.sh`

Use `set -e` and explicit `||` handlers to stop on failures. Create a directory and file; repeated execution succeeds when the directory already exists.

**Source code**

```bash
#!/bin/bash

set -e

DIRECTORY="/tmp/devops-test"
FILE="test.txt"

echo "Creating directory..."

mkdir -p "$DIRECTORY" || {
    echo "Error: Failed to create directory."
    exit 1
}

echo "Directory created or already exists."

echo "Navigating into directory..."

cd "$DIRECTORY" || {
    echo "Error: Failed to access directory."
    exit 1
}

echo "Creating file..."

touch "$FILE" || {
    echo "Error: Failed to create file."
    exit 1
}

echo "File created successfully."

echo "Current directory:"
pwd

echo "File details:"
ls -l "$FILE"

echo "Script completed successfully."
```

**Observed output**

```text
$ ./safe_script.sh
Creating directory...
Directory created or already exists.
Navigating into directory...
Creating file...
File created successfully.
Current directory:
/tmp/devops-test
File details:
-rw-r--r-- 1 mdizan_mahefuj_khan mdizan_mahefuj_khan 0 Dec 17 07:30 test.txt
Script completed successfully.
$ echo "Exit code: $?"
Exit code: 0
```

![safe script execution](./safe-script-execution.webp)

### Intentional failure test

Create a temporary copy with an invalid directory path, test the failure handler and remove the temporary script.

```bash
sed 's|DIRECTORY="/tmp/devops-test"|DIRECTORY="/dev/null/devops-test"|' safe_script.sh > safe_script_failure_test.sh
bash safe_script_failure_test.sh
echo "Exit code: $?"
rm safe_script_failure_test.sh
```

```text
Creating directory...
mkdir: cannot create directory ‘/dev/null’: Not a directory
Error: Failed to create directory.
Exit code: 1
```
![error handling verification](./error-handling-verification.webp)

### Root privilege validation

```text
$ ./install_packages.sh
Error: Please run this script as root.
$ echo "Exit code: $?"
Exit code: 1
```
![root user validation](./root-user-validation.webp)

![exit code verification](./exit-code-verification.webp)

## Final syntax and permissions verification

```bash
ls -lh *.sh
for SCRIPT in *.sh
do
    if bash -n "$SCRIPT"; then
        echo "$SCRIPT: Syntax OK"
    else
        echo "$SCRIPT: Syntax Error"
    fi
done
```

```text
args_demo.sh: Syntax OK
count.sh: Syntax OK
countdown.sh: Syntax OK
for_loop.sh: Syntax OK
greet.sh: Syntax OK
install_packages.sh: Syntax OK
safe_script.sh: Syntax OK
```

All seven scripts had executable permissions (`-rwxr-xr-x`). Syntax checks do not replace runtime tests.

![all scripts verification](./all-scripts-verification.webp)

## What I learned

1. **Loops and input validation:** For and while loops automate repetitive operations; validating input prevents invalid arithmetic.
2. **Arguments and automation:** Positional parameters and quoted arrays make scripts reusable for tasks such as package management. Checking package state avoids unnecessary installations.
3. **Error handling:** Root checks, explicit failure handlers, `set -e` and exit codes help detect failures and prevent unsafe continuation.

## Conclusion

All seven scripts were created, made executable and passed Bash syntax checks. Runtime tests verified loops, argument handling, package skipping, root validation and successful and failing directory operations.
