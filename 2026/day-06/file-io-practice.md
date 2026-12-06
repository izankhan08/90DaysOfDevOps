# Day 06 - Linux Fundamentals: Read and Write Text Files

Date: 2026-12-06

Environment: Ubuntu Linux (WSL2)

## Objective

Practice basic Linux file creation, reading, writing,
appending and output redirection.

## 1. Create a Text File

```bash
mkdir -p ~/day06-practice
cd ~/day06-practice
touch notes.txt
ls -lh notes.txt
```

Observation: An empty text file was created successfully.

## 2. Write Text Using Redirection

```bash
echo "Line 1: learning Linus file operation" > notes.txt
```

Observation: The > operator writes text to a file
and overwrites existing content.

## 3. Append Text

```bash
echo "Line 2: Practicing output redirection" >> notes.txt
```

Observation: The >> operator appends text without
removing existing content.

## 4. Write and Display Using tee

```bash
echo "Line 3: Learning the tee command" | tee -a notes.txt
```

Output:

```text
Line 3: Learning the tee command
```

Observation: tee -a appends text to the file and
displays it in the terminal simultaneously.

## 5. Append Additional Lines

```bash
echo "Line 4: Reading files using cat" >> notes.txt
echo "Line 5: Reading first lines using head" >> notes.txt
echo "Line 6: Reading last lines using tail" >> notes.txt
echo "Line 7: Understanding Linux file management" >> notes.txt
echo "Line 8: Working with configuration files" >> notes.txt
echo "Line 9: Practicing DevOps fundamentals" >> notes.txt
echo "Line 10: Day 06 Linux practice" >> notes.txt
```

Observation: Seven additional lines were appended
successfully.

## 6. Read the Complete File

```bash
cat notes.txt
```

Output:

```text
Line 1: learning Linus file operation
Line 2: Practicing output redirection
Line 3: Learning the tee command
Line 4: Reading files using cat
Line 5: Reading first lines using head
Line 6: Reading last lines using tail
Line 7: Understanding Linux file management
Line 8: Working with configuration files
Line 9: Practicing DevOps fundamentals
Line 10: Day 06 Linux practice
```

Observation: All 10 lines were displayed successfully.

## 7. Read the First Two Lines

```bash
head -n 2 notes.txt
```

Output:

```text
Line 1: learning Linus file operation
Line 2: Practicing output redirection
```

Observation: Only the first two lines were displayed.

## 8. Read the Last Two Lines

```bash
tail -n 2 notes.txt
```

Output:

```text
Line 9: Practicing DevOps fundamentals
Line 10: Day 06 Linux practice
```

Observation: Only the last two lines were displayed.

## 9. Verify Total Lines

```bash
wc -l notes.txt
```

Output:

```text
10 notes.txt
```

Observation: The file contains exactly 10 lines.

## 10. Troubleshooting

- Used cd instead of cat to enter a directory.
- Corrected the filename typo motes.txt to notes.txt.
- Corrected wc -1 to wc -l.

## Key Learnings

- Creating and reading text files.
- Understanding overwrite and append redirection.
- Writing and displaying output using tee.
- Reading specific sections of text files.
- Counting lines using wc.

## DevOps Relevance

These commands are useful for reading application logs,
managing configuration files, writing scripts and
capturing command outputs during troubleshooting.

## Conclusion

Successfully completed Linux file read/write practice
using fundamental Linux commands.

Status: Completed
