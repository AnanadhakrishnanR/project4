# Automated System Monitoring on AWS EC2 using a Bash Script, Cron and Git

## Overview

A hands-on Linux and shell scripting project that monitors the health of an AWS EC2 server. A single Bash script, `monitor.sh`, reports running services, CPU usage, memory usage and disk usage. Its output is saved to a log file, scheduled to run automatically with cron, and version-controlled with Git and GitHub.

The script is intentionally small and uses only common Linux commands; the focus is on writing a working script, automating it and managing it properly.

**Repository:** https://github.com/AnanadhakrishnanR/project4
**Server:** AWS EC2 (Ubuntu), accessed over SSH using MobaXterm

### Workflow

```
Write script → Make executable → Run → Save output to log → Schedule with cron → Commit and push to GitHub
```

## Submission Requirements

| # | Requirement | Where to find it |
|---|-------------|------------------|
| 1 | GitHub repo link | https://github.com/AnanadhakrishnanR/project4 |
| 2 | Screenshots | Submitted with the project (list below) |
| 3 | Script files | `monitor.sh` in the repository root |
| 4 | README file | This file (`README.md`) |

**Screenshots included:**

| Screenshot | What it proves |
|------------|----------------|
| `cat monitor_logs.txt` output | The script runs and its formatted report is saved to the log file |
| `crontab -l` output | The script is scheduled with cron (`*/2 * * * *` during testing) |

## Architecture

```
Developer workstation (MobaXterm)
        |
        |  SSH
        v
AWS EC2 instance (Ubuntu)
        |
        |  cron (scheduled run)
        v
┌──────────────────────────────┐        ┌──────────────────────────────┐
│ monitor.sh                   │        │ monitor_logs.txt             │
│  - services                  │ -----> │  - output of every run is    │
│  - CPU usage                 │  >>    │    appended to the end       │
│  - memory usage              │        │    of this file              │
│  - disk usage                │        └──────────────────────────────┘
└──────────────────────────────┘
        |
        |  git add / commit / push
        v
GitHub repository (project4)
```

## Tech Stack

| Area | Technology |
|------|------------|
| Cloud | AWS EC2 (Ubuntu) |
| Scripting | Bash |
| Monitoring commands | `systemctl`, `top`, `free`, `df` |
| Automation | cron (`crontab`) |
| Version control | Git, GitHub (HTTPS with a Personal Access Token) |
| Server access | OpenSSH, MobaXterm |
| Operating system | Linux (Ubuntu) |

## The Monitoring Script

`monitor.sh` prints a formatted report with a header and five sections.

| Section | Command | What it shows |
|---------|---------|---------------|
| Header | `hostname`, `date` | Which machine was checked and when |
| Uptime and load | `uptime` | How long the server has been up, logged-in users and the load average |
| Running services | `systemctl list-units --type=service --state=running --no-pager` | Services that are currently running (falls back to `ps aux` if systemd is not available) |
| CPU usage | `nproc`, `top -bn1 \| grep "Cpu(s)"` | Number of CPU cores and the `%Cpu(s)` line (`id` = idle, so 100 minus `id` is the CPU in use) |
| Memory usage | `free -h` | Total, used and free memory in readable units |
| Disk usage | `df -h /` | Size, used and available space on the main disk |

**Output redirection:** `>>` appends the output to `monitor_logs.txt`, so each run adds a new report and the file builds up a history.

## Repository Structure

```
project4/
├── monitor.sh          # monitoring script
├── monitor_logs.txt    # output saved from the script runs
└── README.md
```

## Implementation Summary

### Stage 1: Script creation
- Created `monitor.sh` with a `#!/bin/bash` first line and a header (author, date, version, purpose).
- Added sections for services, CPU, memory and disk using simple, readable commands.
- Tested that the script runs without errors.

### Stage 2: Execution and logging
- Made the script executable with `chmod +x`, which fixed `Permission denied`.
- Saved the output to a log file with `./monitor.sh >> monitor_logs.txt`.
- Formatted the output with clear section headings so the log is easy to read.

### Stage 3: Automation with cron
- Scheduled the script with `crontab -e` using full paths.
- Tested with a short interval (`*/2 * * * *`, every 2 minutes) and confirmed new reports appeared in the log.
- The final schedule is daily (for example `0 9 * * *`).

### Stage 4: Version control
- Initialised the repository, staged the files, committed them and added the GitHub remote.
- Authenticated the push with a fine-grained Personal Access Token (Contents: Read and write on this repository only).
- Pushed all changes to the `main` branch.

## Security Practices

- The push uses a Personal Access Token, not the GitHub account password.
- The token is limited to one repository with only the permission needed (Contents: Read and write) and has an expiry date.
- The token is never written in a file, committed, or shared in chat or screenshots.
- The script file uses `chmod +x` (or 755) instead of `chmod 777`, so other users cannot edit it.

---

## Commands

### Stage 1: Script creation

```bash
# Connect to the server (MobaXterm does the same through its GUI)
ssh -i key.pem ubuntu@<public-ip>

# Create the project folder and script
mkdir shell-assignment
cd shell-assignment
vim monitor.sh             # write the script (i = insert mode, Esc then :wq = save and quit)

# The commands used inside the script
hostname                   # machine name
date                       # current date and time
uptime                     # time up, users and load average
systemctl list-units --type=service --state=running --no-pager   # running services
nproc                      # number of CPU cores
top -bn1 | grep "Cpu(s)"   # CPU usage line (one snapshot)
free -h                    # memory in human-readable units
df -h /                    # disk usage of the main disk
```

### Stage 2: Execution and logging

```bash
chmod +x monitor.sh        # allow the file to be executed (do this once)
./monitor.sh               # run the script
bash monitor.sh            # run it without changing permissions

./monitor.sh >> monitor_logs.txt   # append the output to a log file
cat monitor_logs.txt       # view the log
tail -f monitor_logs.txt   # watch the log update live (Ctrl+C to stop)
ls -l monitor.sh           # check permissions (-rwxr-xr-x means executable)
```

### Stage 3: Automation with cron

```bash
crontab -e                 # edit the schedule (choose 1 for nano)
crontab -l                 # list the saved schedule
sudo systemctl status cron # check that cron is running
date                       # check the server time (usually UTC on AWS)
```

Lines added in the crontab (always use full paths):

```
# Testing: every 2 minutes
*/2 * * * * /home/ubuntu/shell-assignment/monitor.sh >> /home/ubuntu/shell-assignment/monitor_logs.txt 2>&1

# Final: every day at 9:00
0 9 * * * /home/ubuntu/shell-assignment/monitor.sh >> /home/ubuntu/shell-assignment/monitor_logs.txt 2>&1
```

**Reading a cron line:**

| Field | Meaning |
|-------|---------|
| `0` | Minute |
| `9` | Hour |
| `* * *` | Every day of the month, every month, every day of the week |
| `*/2` (in the minute field) | Every 2 minutes |
| `2>&1` | Save error messages in the log as well |

### Stage 4: Version control

```bash
git init                   # start a repository
git status                 # see what is untracked or changed
git add .                  # stage all files (a commit does nothing without this)
git commit -m "first commit"
git branch -M main         # rename the branch to main
git remote add origin https://github.com/AnanadhakrishnanR/project4.git
git push -u origin main    # username = GitHub username, password = access token

# Later updates ("git add ." stages all changed files)
git add .
git commit -m "Add log output, formatting and cron automation"
git push origin main
git log --oneline          # confirm the commits
```

**Where each credential goes:**

| Credential | Where it goes |
|---|---|
| `.pem` key from AWS | Only on my local machine, used by MobaXterm. Never in the repo. |
| GitHub Personal Access Token | Typed as the password when `git push` asks. Nothing is shown while pasting, which is normal. |

---

## Remember

1. **Remember: `Permission denied` when running `./monitor.sh` means the file is not executable.** Run `chmod +x monitor.sh` once. Avoid `chmod 777`, because it lets every user edit the script; `chmod 755` is the safe standard for scripts.

2. **Remember: `git commit` needs `git add` first.** The message `nothing added to commit but untracked files present` means the files were never staged. Without a commit, `git push` fails with `src refspec main does not match any`.

3. **Remember: GitHub no longer accepts a password for `git push`.** Use a Personal Access Token as the password.

4. **Remember: the token is shown only once.** In the fine-grained token form, the first **Generate token** button only opens a confirmation popup; the token is created when the green button inside the popup is clicked. Copy the `github_pat_...` value immediately. If it is lost, use **Regenerate token**.

5. **Remember: cron does not start in your project folder.** Use full paths for both the script and the log file, otherwise the job fails silently.

6. **Remember: `>` overwrites and `>>` appends.** Use `>>` for logs so earlier reports are kept.

7. **Remember: a short cron interval makes the log grow fast.** After testing with `*/2`, change the schedule back to daily with `crontab -e`.

8. **Remember: never put tokens in any file, chat or screenshot.** If a token is ever exposed, delete it and create a new one.

---

## Key Concepts

- **Shebang (`#!/bin/bash`):** the first line that tells Linux which program runs the script.
- **File permissions:** `r` = read, `w` = write, `x` = execute. `chmod +x` adds execute permission; 755 means the owner can edit and everyone can read and run.
- **Redirection:** `>` writes output to a file and replaces it; `>>` adds to the end of the file. `2>&1` sends error messages to the same place as normal output.
- **`systemctl`:** lists and controls services on systems that use systemd.
- **`hostname`, `date`, `uptime`:** machine name, current date and time, and how long the server has been running with its load average.
- **`nproc`:** number of CPU cores, which helps in reading the load average.
- **`top`:** shows live system usage. `-b` is batch mode and `-n1` takes one snapshot; `grep "Cpu(s)"` keeps only the CPU line.
- **`free -h` and `df -h`:** memory and disk usage; `-h` means human-readable (M, G).
- **Cron:** a scheduler that runs commands at set times. The five fields are minute, hour, day of month, month and day of week.
- **`*/N`:** "every N units"; `*/2` in the minute field means every 2 minutes.
- **Git workflow:** `add` stages changes, `commit` saves a snapshot, `push` uploads it to GitHub.
- **Personal Access Token:** a limited, expiring replacement for a password when using Git over HTTPS.
- **Fine-grained token:** a token scoped to chosen repositories and specific permissions, safer than a classic token.

## Scope

- Single EC2 instance; the script reports the state of that one server only.
- The script shows a snapshot each time it runs; it does not send alerts or draw graphs.
- cron uses the server time zone, which is usually UTC on AWS.
- The log file grows with every run and is not rotated or cleaned automatically.
- The project is built to practise Bash scripting, automation and version control rather than to replace a full monitoring tool.

## Timeline

| Date | Milestone |
|------|-----------|
| 2026-12-04 | Wrote `monitor.sh`, ran it, saved output to `monitor_logs.txt`, formatted the output, scheduled it with cron, and pushed the project to GitHub |
