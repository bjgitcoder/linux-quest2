# 🐧 LINUX QUEST: The System Administrator's Odyssey
## Part 1 — Foundations
### Student Mission Guide — PenguinForge Inc.

---

> **Your Story:** PenguinForge Inc. is a scrappy open-source tech startup. You've just been hired as a junior sysadmin. The servers are a mess, the old admin quit, and the CEO needs everything running by Friday. Each mission is a real job task. Finish them all to earn your **PenguinForge Certified Sysadmin** badge.

---

## How this works

Work through the missions **in order, at your own pace**. There is no schedule and nothing is timed. Open a mission with `lesson 1`, `lesson 2`, and so on, do the tasks, run the checker, and move on when you are ready.

Part 1 has 6 missions plus a final challenge, **Boss 1: The Night Shift**, worth **200 points** in all. Part 2 comes later and starts from a *known, identical* starting state no matter how Part 1 went.

### 🧭 How to work through a mission

1. **Read it:** run `lesson 1`. The mission opens in a reader. Use the arrow keys or space bar to scroll.
2. **Close it:** press **`q`** to return to the normal prompt. (You can't type commands while the reader is open.)
3. **Do the tasks:** run the commands and make the changes the mission describes.
4. **Re-read any time:** run `lesson 1` again. It always opens the same mission.
5. **Check your work:** run `bash ~/tools/check.sh 1`. ✔ means done, ✘ means not yet. Fix the ✘ items and run it again as often as you like. It never costs points.

> 💡 **Tip:** open a **second terminal** (a new window or tab) and keep the lesson open in one while you work in the other. Or run `lesson 1 | cat` to print the whole mission and keep it on screen.

### 🏁 Part 1 finish line
You are done with Part 1 when:
1. `bash check.sh part1` shows no ✘ marks (or you've done all you can),
2. your answer sheet is filled in,
3. your Boss 1 incident report is written, and
4. you've run **`bash submit.sh part1`** and uploaded the file it produces.

Then take a **VM snapshot** named *"Part 1 complete"* and keep the receipt file it prints. That's your save point for Part 2.

---

## Before You Begin

### 1. Log into your Ubuntu VM
```
Username: student
Password: penguin2026
```
Your home base is `/opt/penguinforge/`. Your home directory is `/home/student/`.

### 2. Set up the environment (once)
You get everything with one command (your instructor gives you the link):
```bash
git clone https://github.com/bjgitcoder/linux-quest2.git && cd linux-quest2 && sudo bash start.sh
```
Then `su - student` and run `lesson 1`. (If you were given a zip instead: unzip it into `~/tools/` and use the commands below.) When it is time to submit you will need the **class code** from your instructor.
```bash
cd ~/tools
sudo bash quest_setup.sh part1
```
It prints a short progress list and finishes with a ✅ box. It is safe to run again if something gets deleted by accident (`--repair` re-creates missing mission files).

### 3. Meet your three helpers

| Helper | What it does | How to use it |
|---|---|---|
| **Answer sheet** | The written questions for every mission | `nano ~/quest/answers_part1.txt` — type after each `ANSWER:` line and keep the `[M2-Q1]`-style tags |
| **Checker** | Looks at *your* work and tells you what's right (✔) or missing (✘) | `bash ~/tools/check.sh 3` (one mission) or `bash ~/tools/check.sh part1` (all) |
| **Scoreboard** | Your own progress tracker | `nano /opt/penguinforge/SCOREBOARD.txt` |

> 💡 The checker never changes anything and never costs points. **Run it as often as you like.** Think of it as a teammate who says "not yet" until you've got it.

### How points work
Your whole Part 1 grade is **out of 200** and the checker works it out for you. It verifies what you built and the objective answers on your answer sheet, and the Boss 1 incident report is checked too. Run `bash ~/tools/check.sh part1` any time to see your score.

---

---

# 🎯 MISSION 1 — Boot Camp: Orientation Day
**Points: 20**

> *The HR manager wants a quick report on the Linux system you'll be managing.*

### Objectives
- Learn your way around the terminal
- Understand the system you're on
- Find command help

### Tasks

**Task 1.1 — Who are you?**
```bash
whoami
id
```
Record what user you are and what groups you belong to.

**Task 1.2 — Where are you?**
```bash
pwd
hostname
uname -a
```
Write down: the kernel version, the machine architecture, and the hostname.

**Task 1.3 — Explore the shell**
```bash
echo "PenguinForge is LIVE"
echo $SHELL
echo $HOME
```

**Task 1.4 — Get help**
```bash
man ls
```
Use the manual page to answer: *What does the `-h` option do for `ls`?*
Press `q` to quit the manual.

**Task 1.5 — Proper shutdown practice**
```bash
# DO NOT run this now, but know the commands:
# sudo shutdown -h now        ← Halt the system
# sudo shutdown -r now        ← Reboot the system
# sudo shutdown -h +5         ← Halt in 5 minutes
```

**Task 1.6 — Leave a note for the next admin**
```bash
whoami > ~/quest/sysinfo.txt
hostname >> ~/quest/sysinfo.txt
uname -r >> ~/quest/sysinfo.txt
cat ~/quest/sysinfo.txt
```
📝 `>` creates the file (or **overwrites** it); `>>` **appends** to it. You'll master redirection in Mission 6 — this is a preview. The checker looks for this file.

**Task 1.7 — Meet your answer sheet and the checker**
```bash
nano ~/quest/answers_part1.txt      # fill in the four [M1-…] answers
cd ~/tools && bash check.sh 1       # see your Mission 1 results
```

### ✅ Mission 1 Complete When
- `bash check.sh 1` shows no ✘
- Your answer sheet (`~/quest/answers_part1.txt`) has **[M1-Q1] … [M1-Q4]** filled in:
  1. What is your kernel version?
  2. What shell are you using? (full path)
  3. What does `uname -r` show, and how is it different from `uname -a`?
  4. What does the `-h` option do for `ls`?

---

---

# 🎯 MISSION 2 — The Great File Hunt
**Points: 30**

> *The previous sysadmin hid important files everywhere. Find them using your filesystem navigation skills. There are 5 clues hidden across the system.*

### Objectives
- Navigate the Linux directory structure
- Use `ls`, `cat`, `grep`, `find`, `file`
- Understand hidden files and wildcards

### Background Knowledge
The PenguinForge working directory is `/opt/penguinforge/`. Start there.

---

**Task 2.1 — Map the territory**
```bash
cd /opt/penguinforge
ls
ls -l
ls -la          # The -a flag shows hidden files. Notice anything?
tree            # Shows full directory tree (if installed)
```
📝 Question: How many hidden files/directories do you see in `/opt/penguinforge/`?

---

**Task 2.2 — Reveal the hidden clue**
```bash
cat /opt/penguinforge/.hidden_clue
```
Follow the instructions in the file.

---

**Task 2.3 — Investigate the logs (Clue from above)**
```bash
cat /var/log/penguinforge_access.log
```
Look for anything suspicious. The access log has HTTP status codes:
- `200` = success
- `403` = forbidden (someone tried something they shouldn't)
- `401` = unauthorized

```bash
grep "403" /var/log/penguinforge_access.log
grep "401" /var/log/penguinforge_access.log
```
📝 Question: What username appears in the `401` (unauthorized) entry?

---

**Task 2.4 — Use wildcards to find temp junk**
```bash
ls /opt/penguinforge/temp/
ls /opt/penguinforge/temp/*.tmp
ls /opt/penguinforge/temp/junk_[1-5].tmp   # Only 1-5
```

**Count the junk files:**
```bash
ls /opt/penguinforge/temp/*.tmp | wc -l
```

---

**Task 2.5 — Identify file types**
```bash
file /opt/penguinforge/configs/app.conf
file /opt/penguinforge/webroot/html/index.html
file /opt/penguinforge/hr/employees.txt
```

---

**Task 2.6 — Search inside files with grep**
```bash
# Find which employee is in IT
grep "IT" /opt/penguinforge/hr/employees.txt

# Find the database config setting
grep "DB_" /opt/penguinforge/configs/app.conf

# Count how many successful (200) requests were in the log
grep -c "200" /var/log/penguinforge_access.log
```

---

**Task 2.6b — Audit the config file for security issues**
```bash
# View the full config file
cat /opt/penguinforge/configs/app.conf

# Look specifically for the SECRET_KEY setting
grep "SECRET_KEY" /opt/penguinforge/configs/app.conf
```

📝 Notice anything wrong with that value? Flag it in your notes — you will be fixing it in Mission 11.

---

**Task 2.7 — Use find to locate files by name**
```bash
# Find all .txt files anywhere under /opt/penguinforge/
find /opt/penguinforge -name "*.txt"

# Find all files modified in the last day
find /opt/penguinforge -mtime -1

# Find the secret_vault directory (2>/dev/null hides permission errors)
find /opt -type d -name "secret_vault" 2>/dev/null
```

📝 Notice the `2>/dev/null` at the end — this redirects error messages like "Permission denied" away from your screen. The `2>` sends stderr somewhere else, and `/dev/null` is Linux's trash can. You will learn more about redirection in Mission 6.

---

**Task 2.8 — Display file contents different ways**
```bash
cat /opt/penguinforge/hr/employees.txt       # All at once
more /opt/penguinforge/hr/employees.txt      # One page at a time
head -3 /opt/penguinforge/hr/employees.txt   # First 3 lines
tail -3 /opt/penguinforge/hr/employees.txt   # Last 3 lines
```

### ✅ Mission 2 Complete When
- `bash check.sh 2` shows no ✘
- Your answer sheet (`~/quest/answers_part1.txt`) has **[M2-Q1] … [M2-Q5]** filled in:
  1. Who is the suspicious user in the access log?
  2. How many `.tmp` junk files are in `/opt/penguinforge/temp/`?
  3. What `DB_PORT` is configured in `app.conf`?
  4. What is the `SECRET_KEY` value, and why is it a security concern?
  5. How many hidden **files** (not counting `.` and `..`) are in `/opt/penguinforge/`?

> ⚠️ Answer these **now** — some facts (like the junk-file count) change after Mission 3 deletes them!

---

---

# 🎯 MISSION 3 — Project Folder Setup
**Points: 30**

> *Project Apollo is launching next month. You need to set up the proper directory structure, assign permissions, and clean up old files.*

### Objectives
- Create and remove directories (`mkdir`, `rmdir`, `rm`)
- Copy and move files (`cp`, `mv`)
- Change ownership (`chown`)
- Set permissions (`chmod`)
- Find files with `find` and `locate`

---

**Task 3.1 — Build the Apollo project structure**
```bash
mkdir -p /opt/penguinforge/projects/apollo/{src,docs,tests,build}
ls /opt/penguinforge/projects/apollo/
```
The `-p` flag creates parent directories as needed.

---

**Task 3.2 — Populate with starter files**
```bash
# Copy the company config into apollo/docs as a reference
cp /opt/penguinforge/configs/app.conf /opt/penguinforge/projects/apollo/docs/

# Create a README for the project
echo "# Project Apollo" > /opt/penguinforge/projects/apollo/docs/README.md
echo "Launch date: Q2 2025" >> /opt/penguinforge/projects/apollo/docs/README.md

# Verify
cat /opt/penguinforge/projects/apollo/docs/README.md
```

---

**Task 3.3 — Move files (rename them)**
```bash
# The config copy needs a better name
mv /opt/penguinforge/projects/apollo/docs/app.conf \
   /opt/penguinforge/projects/apollo/docs/app.conf.reference

ls /opt/penguinforge/projects/apollo/docs/
```

---

**Task 3.4 — Set proper permissions**
```bash
# View current permissions
ls -l /opt/penguinforge/projects/apollo/

# Give the student user full control, group read/execute, no others
chmod 750 /opt/penguinforge/projects/apollo
chmod -R 750 /opt/penguinforge/projects/apollo/

# Take ownership
sudo chown -R student:student /opt/penguinforge/projects/apollo/

# Verify
ls -la /opt/penguinforge/projects/
```

📝 What does `750` mean in terms of rwx permissions?
- Owner: `7` = rwx (read + write + execute)
- Group: `5` = r-x (read + execute)
- Others: `0` = --- (no access)

---

**Task 3.5 — Clean up the temp directory**
```bash
# Remove individual junk files
rm /opt/penguinforge/temp/junk_1.tmp

# Remove all remaining .tmp files using wildcard
rm /opt/penguinforge/temp/*.tmp

# Verify it's empty
ls /opt/penguinforge/temp/
```

---

**Task 3.6 — Understand file ownership**
```bash
# Check who owns what
ls -la /opt/penguinforge/hr/
ls -la /opt/penguinforge/finance/

# Try to read the secret vault (this should fail or show restricted contents)
ls -la /opt/penguinforge/secret_vault/
```

📝 Question: Why can't `student` read the `secret_vault` contents?

---

**Task 3.7 — Use locate and which**
```bash
# Update the file database first (indexes all files on the system)
sudo updatedb

# Find where the bash shell is
which bash
whereis bash

# Find all config files on the system
locate "*.conf" | head -20

# Find specifically penguinforge config files
locate "penguinforge" | head -20
```

📝 `updatedb` builds an index of every file on the system. `locate` then searches that index instantly — much faster than `find` for simple filename searches.

### ✅ Mission 3 Complete When
- `bash check.sh 3` shows no ✘
- Your answer sheet (`~/quest/answers_part1.txt`) has **[M3-Q1] … [M3-Q4]** filled in:
  1. What's the difference between `cp` and `mv`?
  2. What permissions does `chmod 644` give? (owner / group / others)
  3. Why would a sysadmin use `chmod 700` on a sensitive directory?
  4. Why can't `student` read the `secret_vault` contents?

---

---

# 🎯 MISSION 4 — Disk Operations Lab
**Points: 20**

> *Management wants a disk usage report and needs you to verify the filesystem health.*

### Objectives
- Check disk space (`df`, `du`)
- Understand filesystems and mount points
- Use `lsblk` to see block devices

---

**Task 4.1 — Check available disk space**
```bash
df -h            # Human-readable disk free space
df -hT           # Shows filesystem type too
```
📝 Note: What filesystem type is your root `/` partition using?

---

**Task 4.2 — Find what's using space**
```bash
# Check size of the entire penguinforge directory
du -sh /opt/penguinforge/

# Check each subdirectory individually
du -sh /opt/penguinforge/*/

# Find the top 5 biggest subdirectories inside penguinforge, sorted by size
du -sh /opt/penguinforge/*/ | sort -rh | head -5

# Check your home directory size
du -sh /home/student/

# Check sizes of everything in your home directory
du -sh /home/student/*/ 2>/dev/null
du -sh /home/student/.* 2>/dev/null
```

📝 `sort -rh` sorts in reverse human-readable order — so 1G comes before 500M which comes before 12K. This is how sysadmins quickly find what's eating disk space.

---

**Task 4.3 — Explore block devices**
```bash
lsblk                  # List block devices
lsblk --fs             # Show filesystem info
cat /proc/partitions   # Raw partition table
```

---

**Task 4.4 — View mounted filesystems**
```bash
# Clean tree view of all mounted filesystems (easiest to read)
findmnt

# Full list of all mounts
mount

# Filter to just the most relevant mounts
mount | grep -E -v "cgroup|tmpfs|proc|sys|dev" | head -10
```

📝 `findmnt` is the modern way to view mounts — it shows the hierarchy clearly. `mount` shows the raw full list.

---

**Task 4.5 — Inspect the /dev directory**
```bash
ls -la /dev/sd* 2>/dev/null || ls -la /dev/vd* 2>/dev/null
# These are your disk device files
```

---

**Task 4.6 — Generate a disk report**
```bash
# Write a disk usage report to a file
echo "=== PenguinForge Disk Report ===" > /home/student/disk_report.txt
echo "Generated: $(date)" >> /home/student/disk_report.txt
echo "" >> /home/student/disk_report.txt
echo "--- Filesystem Usage ---" >> /home/student/disk_report.txt
df -h >> /home/student/disk_report.txt
echo "" >> /home/student/disk_report.txt
echo "--- PenguinForge Directory Sizes ---" >> /home/student/disk_report.txt
du -sh /opt/penguinforge/*/ >> /home/student/disk_report.txt

cat /home/student/disk_report.txt
```

### ✅ Mission 4 Complete When
- `bash check.sh 4` shows no ✘
- Your answer sheet (`~/quest/answers_part1.txt`) has **[M4-Q1] … [M4-Q3]** filled in:
  1. What filesystem type is your root (`/`) partition?
  2. How much space is used on the root filesystem (from `df -h`)?
  3. What's the difference between `df` and `du`?

---

---

# 🎯 MISSION 5 — Editor Wars: vi / vim
**Points: 20**

> *Every server you will ever log into has `vi`. Sometimes it is the ONLY editor. The old admin's favourite line was "just vi it". Time to learn to survive — and then to enjoy it.*

### Objectives
- Understand vi's **modes** (Normal / Insert / Command-line)
- Open, edit, save and quit without panic
- Move quickly, delete / copy / paste / undo
- Search and replace
- Configure vim with `~/.vimrc` and set it as your default editor

### The one idea that makes vi make sense
vi has **modes**. Keys mean different things in each mode.

```
          i  a  o  I  A  O
 ┌────────┐ ───────────────▶ ┌────────┐
 │ NORMAL │                  │ INSERT │   ← you type text here
 │ (home) │ ◀─────────────── │        │
 └────────┘        Esc       └────────┘
     │  :
     ▼
 ┌──────────────┐
 │ COMMAND-LINE │   :w save   :q quit   :wq both   :q! quit, discard
 └──────────────┘   (Enter runs it, Esc cancels)
```
**When in doubt, press `Esc` twice.** You are now in Normal mode and safe.

> 🎓 Highly recommended before you start: run `vimtutor` in your terminal. It is an interactive lesson built into vim. Do at least lessons 1–3.

All files for this mission live in **`~/vi_lab/`**.

---

**Task 5.1 — Open, edit, save, quit**
```bash
vim ~/vi_lab/welcome.txt
```
Now, without touching your mouse:
1. Press `G` — jump to the last line.
2. Press `o` — open a new line *below* and enter Insert mode.
3. Type: `Signed: ` followed by your name.
4. Press `Esc` — back to Normal mode.
5. Type `:wq` and press Enter — write (save) and quit.

Reopen the file to check your line is there. Now practise getting OUT without saving:
open it again, press `x` a few times (deleting characters), then type `:q!` + Enter. Reopen — nothing changed.

| Command | Meaning |
|---|---|
| `:w` | write (save) |
| `:q` | quit (refuses if there are unsaved changes) |
| `:wq` or `ZZ` | save and quit |
| `:q!` | quit and **discard** changes |

---

**Task 5.2 — Moving around fast**

| Keys | Moves |
|---|---|
| `h` `j` `k` `l` | left, down, up, right |
| `w` / `b` | next / previous word |
| `0` / `$` | start / end of line |
| `gg` / `G` | first / last line |
| `Ctrl-f` / `Ctrl-b` | page down / up |
| `:42` + Enter | go to line 42 |
| `/text` + Enter | search forward (then `n` = next, `N` = previous) |
| `?text` | search backward |

Hunt for the treasure:
```bash
vim ~/vi_lab/navigation.txt
```
Inside vim: type `/TREASURE` and press Enter. Then type `:set number` + Enter to display line numbers (or press `Ctrl-g` to see your position).

📝 **On which line is the word TREASURE?** The line is different on every student's VM — write yours in answer **[M5-Q5]**. Quit with `:q`.

---

**Task 5.3 — Four ways into Insert mode**

| Key | Starts typing… |
|---|---|
| `i` | before the cursor |
| `a` | after the cursor |
| `I` / `A` | at the start / end of the line |
| `o` / `O` | on a new line below / above |

Practise in a scratch file (no points, just play):
```bash
vim ~/vi_lab/scratch.txt
```
Type a few lines using each key. Try `cw` (change word), `cc` (change whole line) and `r` (replace one character).

---

**Task 5.4 — Delete, copy, paste, undo (the editing grammar)**

| Keys | Does |
|---|---|
| `x` | delete the character under the cursor |
| `dd` | delete (cut) the whole line |
| `dw` / `d$` | delete a word / to end of line |
| `yy` | yank (copy) the line |
| `p` / `P` | paste below / above the cursor |
| `u` / `Ctrl-r` | undo / redo |
| `.` | repeat the last change |
| `3dd`, `5yy`, `2p` | put a **number** in front to repeat |

**Your job:** `~/vi_lab/roster.txt` has a *duplicate line* (Lina Shell appears twice) and the CEO (`001,Tux Torvalds`) is at the bottom instead of the top.
Using only vim: delete the duplicate line, then move the CEO's line to the top. Save and quit.

*Hint: `dd` cuts a line, `gg` jumps to the top, `P` pastes above.*

---

**Task 5.5 — Search and replace**

| Command | Does |
|---|---|
| `:s/old/new/` | replace first match on **this line** |
| `:%s/old/new/g` | replace **every** match in the **whole file** |
| `:%s/old/new/gc` | same, but ask for confirmation (`y`/`n`/`a`) |
| `:5,10s/old/new/g` | only on lines 5–10 |

**Your job:** `~/vi_lab/server.conf` is pointed at *staging*. Move it to *production*:
1. Replace **every** `staging` with `prod` (four lines change — one command!).
2. Change `PORT=8080` to `PORT=443`.
3. Change `DEBUG=true` to `DEBUG=false`.

Save and quit. Then check your work from the shell: `cat ~/vi_lab/server.conf`.

---

**Task 5.6 — Make vim yours**

Create your personal config:
```bash
vim ~/.vimrc
```
Add these three lines, save, and quit:
```
set number
set tabstop=4
syntax on
```
Open any file in vim — you now have line numbers and syntax colours automatically.

Make vim your default editor for tools that ask (`crontab -e`, `visudo`, `git commit`…):
```bash
echo 'export EDITOR=vim' >> ~/.bashrc
source ~/.bashrc
echo $EDITOR
```

---

**Task 5.7 — When things go wrong (read, don't skip)**
- **"E37: No write since last change"** → you tried `:q` with unsaved edits. Use `:wq` or `:q!`.
- **"Swap file … already exists!"** → vim was closed unexpectedly (or the file is open elsewhere). Choose **(R)ecover**, or **(D)elete it** if you're sure.
- **Weird characters appear when you type** → you're in Normal mode. Press `i` first.
- **Stuck?** `Esc` `Esc` `:q!` Enter always gets you out.

> 🧗 *Stretch (no points):* a file needs root to edit and you forgot `sudo`. In vim, `:w !sudo tee %` saves it anyway. Why does that work? (Hint: `%` is the current file name; `tee` is a pipe fitting.)

### ✅ Mission 5 Complete When
- `bash check.sh 5` is all ✔
- Your answer sheet has **[M5-Q1] … [M5-Q5]** filled in:
  1. Which command quits vi **without** saving?
  2. Which key returns you from Insert mode to Command (Normal) mode?
  3. Write the command that replaces every "foo" with "bar" in the whole file.
  4. Which key opens a new line **below** the cursor and enters Insert mode?
  5. On which line number of `vi_lab/navigation.txt` is the word TREASURE?

---

---

# 🎯 MISSION 6 — Shell Sorcery
**Points: 30**

> *The CEO wants to automate the daily startup report. Time to write your first shell scripts and master redirection.*

### Objectives
- Use I/O redirection (`>`, `>>`, `<`, `|`)
- Work with environment variables
- Write and run shell scripts
- Use `grep`, `sed`, `awk`

---

**Task 6.1 — Redirection basics**
```bash
# Write to a file (overwrites)
echo "Server started" > /tmp/server.log

# Append to a file
echo "Database connected" >> /tmp/server.log
echo "Web service ready" >> /tmp/server.log

# View it
cat /tmp/server.log

# Count lines using pipe
cat /tmp/server.log | wc -l

# Redirect stdin: sort a file
sort < /opt/penguinforge/hr/employees.txt
```

---

**Task 6.2 — Pipe chains**
```bash
# Find the IT employee and show only their name
grep "IT" /opt/penguinforge/hr/employees.txt | cut -d',' -f2

# Count the lines containing 200 (successful requests) in the access log
cat /var/log/penguinforge_access.log | grep "200" | wc -l

# Find config settings and sort them alphabetically
grep "=" /opt/penguinforge/configs/app.conf | sort

# Save pipeline output to file
ps aux | grep bash | tee /home/student/bash_processes.txt
```

---

**Task 6.3 — Environment variables**
```bash
# View all environment variables
env | head -20
set | head -20

# Key variables
echo "My shell: $SHELL"
echo "My home: $HOME"
echo "My path: $PATH"
echo "My user: $USER"

# Create your own variable
COMPANY="PenguinForge Inc."
echo $COMPANY

# Export it so child processes can see it
export COMPANY
bash -c 'echo "Subshell sees: $COMPANY"'
```

---

**Task 6.4 — Use sed and awk**
```bash
# sed: replace text in output (doesn't modify the file)
sed 's/info/INFO/' /opt/penguinforge/configs/app.conf

# sed: remove comment lines (lines starting with #)
sed '/^#/d' /opt/penguinforge/configs/app.conf

# awk: print only the name column from employees.txt (CSV, column 2)
awk -F',' '{print $2}' /opt/penguinforge/hr/employees.txt

# awk: print only employees in Engineering
awk -F',' '$4 ~ /Engineering/ {print $2, $3}' /opt/penguinforge/hr/employees.txt
```

---

**Task 6.5 — Write a shell script**
Open the starter script:
```bash
nano /home/student/mission6_starter.sh
```

Complete the TODOs to make it work. When done:
```bash
chmod +x /home/student/mission6_starter.sh
bash /home/student/mission6_starter.sh
```

**Hints:**
- `date +"%Y-%m-%d"` gives today's date
- A for loop: `for i in $(seq 1 5); do echo $i; done`
- Redirect with `echo "text" > file.txt`

---

**Task 6.6 — Write a log parser script**
Create a new script from scratch:
```bash
nano /home/student/log_parser.sh
```

Write a script that:
1. Counts how many `200` (success) events are in the access log
2. Counts how many `403` (forbidden) events
3. Prints a summary to the screen
4. Saves the summary to `/opt/penguinforge/logs/app/daily_summary.txt`

**Skeleton to help:**
```bash
#!/bin/bash
LOGFILE="/var/log/penguinforge_access.log"
SUCCESS=$(grep -c "200" "$LOGFILE")
FORBIDDEN=$(grep -c "403" "$LOGFILE")
echo "Success: $SUCCESS"
echo "Forbidden: $FORBIDDEN"
# TODO: also count 401 unauthorized
# TODO: write all results to the summary file
```

### ✅ Mission 6 Complete When
- `bash check.sh 6` shows no ✘
- Your answer sheet (`~/quest/answers_part1.txt`) has **[M6-Q1] … [M6-Q3]** filled in:
  1. What's the difference between `>` and `>>`?
  2. What does a pipe `|` do?
  3. How do you make a script executable?

---

---

# 🏆 BOSS 1 — The Night Shift
**Part 1 Finale · Points: 50**

> *It's 2 AM. The pager screams. The old admin's "cleanup scripts" went rogue before he quit, and PenguinForge is limping. Four things are broken. Take your time and work through it. Nobody is coming to help.*

### Rules of engagement
- **Start it yourself, when you are ready** — nothing is broken until you run the launcher. There is no time limit:
  ```bash
  cd ~/tools
  sudo bash boss1_start.sh
  ```
  (You only get one go. It prints the alert box and quietly breaks four things.)
- You fix your own VM and write your own report.
- Everything you learned is fair game: man pages, the command reference, your notes.
- **All text edits happen in `vim`.** (Yes, really. That's Mission 5's payoff.)
- Don't re-run `quest_setup.sh` — that would be cheating the incident.
- Keep your terminal history. Your report needs the commands you used.

### What the pager says
1. 🔴 **Disk space alarms** are firing.
2. 🔴 **The application won't start** — it complains about its configuration.
3. 🔴 **Project files are missing or unreadable.**
4. 🔴 **The nightly job crashes** every night.

Four symptoms, four stages. They are independent — tackle them in any order.

---

### Stage 1 — Disk 💾
Something is eating disk space inside PenguinForge's tree.
- Which directory is the biggest? (Mission 4 gave you the tools.)
- Which *file* in it is the culprit?
- A real sysadmin doesn't always delete first — the company may want to keep the log. What are your options for making it small without losing it?

**Done when:** `/opt/penguinforge` is back under ~40 MB.

### Stage 2 — The config 🛠
The app reads `/opt/penguinforge/configs/app.conf` and chokes on it. Typos, formatting mistakes and a duplicate line crept in.
- You *do* have a known-good copy somewhere in the Apollo project (you made it in Mission 3). Compare the two with `diff`.
- Fix the real file **in vim** using the commands from Mission 5 — don't just overwrite it with `cp`.

**Done when:** `app.conf` matches the reference exactly.

### Stage 3 — Missing & misplaced files 🔍
- Part of Project Apollo has vanished. Which expected directories are missing? Recreate them.
- HR says `employees.txt` can't be opened by anyone. Why? Fix it with the *least* permission change that makes it readable again for its owner and group.
- Finance can't find `q3_report.txt`. It was moved *somewhere* on the system. Find it — and **move** it back (don't copy; leave no stray duplicate).

**Done when:** the checker's Stage 3 lines are ✔.

### Stage 4 — The broken nightly script 📜
`/opt/penguinforge/projects/hermes/nightly.sh` has been crashing. Open it in vim. There is more than one problem — a missing piece at the top, a missing piece at the end of a loop, a misspelled variable, a permissions issue, and a redirection mistake that destroys data. Fix them all, run it, and read its log at `/opt/penguinforge/logs/app/nightly.log`.

*Tip:* `bash -n nightly.sh` checks syntax without running the script.

**Done when:** running the script writes **3 step lines plus `NIGHTLY OK`** to `nightly.log`.

---

### Stage 5 — Write the Post-Incident Report 📝
Create **`~/incident_report_part1.txt`** with these headings:

```
INCIDENT REPORT — Part 1: The Night Shift
Name:
Date/Time of discovery:

WHAT I FOUND            (each of the 4 problems, in your own words)
COMMANDS I USED         (the diagnosing commands, per problem)
ACTIONS I TOOK          (what you changed to fix it)
HOW TO PREVENT THIS     (at least one idea per problem)
```
Be specific: "I ran `du -sh /opt/penguinforge/*/` and saw `logs` was 200 MB" beats "I checked the disk".

### ✅ Boss 1 Complete When
```bash
bash check.sh boss1        # all four stages ✔
```
…and your report exists. Then **run `bash submit.sh part1`** (it asks for your name, ID and the **class code** your instructor told you).

---

---

# 📊 Part 1 Score Tracker

| Mission | Points |
|---|---|
| 1 — Boot Camp | 20 |
| 2 — The Great File Hunt | 30 |
| 3 — Project Folder Setup | 30 |
| 4 — Disk Operations Lab | 20 |
| 5 — Editor Wars: vi/vim | 20 |
| 6 — Shell Sorcery | 30 |
| **Boss 1 — The Night Shift** | 50 |
| **PART 1 TOTAL** | **200** |

**Part 1 ranks**
- 176–200: 🐧🏆 **Master Sysadmin (so far!)**
- 144–175: 🐧🥈 **Senior Linux Technician**
- 112–143: 🐧🥉 **Junior Sysadmin**
- Below 112: 🐧 **Keep Practicing** (Part 2 will still start you from a clean slate)

---

# 🏁 Finish Line — Submitting Part 1

1. Check your work: `bash ~/tools/check.sh part1`
2. Re-read your answer sheet: `~/quest/answers_part1.txt` (the objective answers are checked for points)
3. Make sure `~/incident_report_part1.txt` exists (the checker looks for the report and its five sections)
4. **Submit:**
   ```bash
   cd ~/tools
   bash submit.sh part1
   ```
   It asks for your name and ID, runs the checker, packs your work into **one `.tar.gz`**, signs it, and prints where it is. **Upload that file** to your course site.
5. **Take a VM snapshot** called *Part 1 complete* and **keep** `~/quest/part1_receipt.txt`.

> 🌅 **More to come.** Part 2 — *Operations & Defense* — covers processes, backups, networking and security, and ends with a full-blown intrusion to investigate. When it starts, your instructor will tell you to run `sudo bash quest_setup.sh part2`.
>
> *If you ever lose your VM before Part 2, don't worry: Part 2 rebuilds a clean starting point for you.*

---

## Quick Command Reference Card

| Category | Command | What it does |
|----------|---------|--------------|
| Navigation | `pwd` | Print working directory |
| Navigation | `cd /path` | Change directory |
| Navigation | `ls -la` | List all files with details |
| Files | `cat file` | Display file contents |
| Files | `grep "text" file` | Search inside files |
| Files | `find / -name "*.txt"` | Find files by name |
| Files | `cp src dst` | Copy file |
| Files | `mv src dst` | Move/rename file |
| Files | `rm file` | Remove file |
| Permissions | `chmod 755 file` | Set permissions |
| Permissions | `chown user:group file` | Change ownership |
| Disk | `df -h` | Disk free space |
| Disk | `du -sh dir/` | Directory size |
| Editor | `vim file` | Edit (i = insert, Esc, :wq = save+quit) |
| Shell | `echo $VAR` | Print variable |
| Shell | `export VAR=val` | Set environment variable |
| Shell | `cmd > file` | Redirect output to file |
| Shell | `cmd1 \| cmd2` | Pipe output to next command |

---

*Good luck, Sysadmin. PenguinForge is counting on you.* 🐧
