# 🐧 LINUX QUEST v2 — Command Reference · PART 1
## PenguinForge Inc. | Quick Command Guide

> All commands only — no explanations. Use alongside the full Student Guide.
> Login: `student` / `penguin2026` | Base dir: `/opt/penguinforge/` | Tools: `~/tools/`

---

## MISSION 1 — Boot Camp

```bash
# Task 1.1
whoami
id

# Task 1.2
pwd
hostname
uname -a

# Task 1.3
echo "PenguinForge is LIVE"
echo $SHELL
echo $HOME

# Task 1.4
man ls

# Task 1.6
whoami > ~/quest/sysinfo.txt
hostname >> ~/quest/sysinfo.txt
uname -r >> ~/quest/sysinfo.txt
cat ~/quest/sysinfo.txt

# Task 1.7
nano ~/quest/answers_part1.txt
bash ~/tools/check.sh 1

# Task 1.5 (reference only — do not run)
# sudo shutdown -h now
# sudo shutdown -r now
# sudo shutdown -h +5
```

---

## MISSION 2 — The Great File Hunt

```bash
# Task 2.1
cd /opt/penguinforge
ls
ls -l
ls -la
tree

# Task 2.2
cat /opt/penguinforge/.hidden_clue

# Task 2.3
cat /var/log/penguinforge_access.log
grep "403" /var/log/penguinforge_access.log
grep "401" /var/log/penguinforge_access.log

# Task 2.4
ls /opt/penguinforge/temp/
ls /opt/penguinforge/temp/*.tmp
ls /opt/penguinforge/temp/junk_[1-5].tmp
ls /opt/penguinforge/temp/*.tmp | wc -l

# Task 2.5
file /opt/penguinforge/configs/app.conf
file /opt/penguinforge/webroot/html/index.html
file /opt/penguinforge/hr/employees.txt

# Task 2.6
grep "IT" /opt/penguinforge/hr/employees.txt
grep "DB_" /opt/penguinforge/configs/app.conf
grep -c "200" /var/log/penguinforge_access.log

# Task 2.6b
cat /opt/penguinforge/configs/app.conf
grep "SECRET_KEY" /opt/penguinforge/configs/app.conf

# Task 2.7
find /opt/penguinforge -name "*.txt"
find /opt/penguinforge -mtime -1
find /opt -type d -name "secret_vault" 2>/dev/null

# Task 2.8
cat /opt/penguinforge/hr/employees.txt
more /opt/penguinforge/hr/employees.txt
head -3 /opt/penguinforge/hr/employees.txt
tail -3 /opt/penguinforge/hr/employees.txt
```

---

## MISSION 3 — Project Folder Setup

```bash
# Task 3.1
mkdir -p /opt/penguinforge/projects/apollo/{src,docs,tests,build}
ls /opt/penguinforge/projects/apollo/

# Task 3.2
cp /opt/penguinforge/configs/app.conf /opt/penguinforge/projects/apollo/docs/
echo "# Project Apollo" > /opt/penguinforge/projects/apollo/docs/README.md
echo "Launch date: Q2 2025" >> /opt/penguinforge/projects/apollo/docs/README.md
cat /opt/penguinforge/projects/apollo/docs/README.md

# Task 3.3
mv /opt/penguinforge/projects/apollo/docs/app.conf /opt/penguinforge/projects/apollo/docs/app.conf.reference
ls /opt/penguinforge/projects/apollo/docs/

# Task 3.4
ls -l /opt/penguinforge/projects/apollo/
chmod 750 /opt/penguinforge/projects/apollo
chmod -R 750 /opt/penguinforge/projects/apollo/
sudo chown -R student:student /opt/penguinforge/projects/apollo/
ls -la /opt/penguinforge/projects/

# Task 3.5
rm /opt/penguinforge/temp/junk_1.tmp
rm /opt/penguinforge/temp/*.tmp
ls /opt/penguinforge/temp/

# Task 3.6
ls -la /opt/penguinforge/hr/
ls -la /opt/penguinforge/finance/
ls -la /opt/penguinforge/secret_vault/

# Task 3.7
sudo updatedb
which bash
whereis bash
locate "*.conf" | head -20
locate "penguinforge" | head -20
```

---

## MISSION 4 — Disk Operations Lab

```bash
# Task 4.1
df -h
df -hT

# Task 4.2
du -sh /opt/penguinforge/
du -sh /opt/penguinforge/*/
du -sh /opt/penguinforge/*/ | sort -rh | head -5
du -sh /home/student/
du -sh /home/student/*/ 2>/dev/null
du -sh /home/student/.* 2>/dev/null

# Task 4.3
lsblk
lsblk --fs
cat /proc/partitions

# Task 4.4
findmnt
mount
mount | grep -E -v "cgroup|tmpfs|proc|sys|dev" | head -10

# Task 4.5
ls -la /dev/sd* 2>/dev/null || ls -la /dev/vd* 2>/dev/null

# Task 4.6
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

---

## MISSION 5 — Editor Wars: vi / vim

```bash
# Task 5.1
vimtutor
vim ~/vi_lab/welcome.txt
#   G   o   (type)   Esc   :wq

# Task 5.2
vim ~/vi_lab/navigation.txt
#   /TREASURE   n   N   :set number   Ctrl-g   :42   gg   G

# Task 5.3
vim ~/vi_lab/scratch.txt
#   i a I A o O   cw cc r   Esc

# Task 5.4
vim ~/vi_lab/roster.txt
#   x dd dw d$ yy p P u Ctrl-r . 3dd gg G

# Task 5.5
vim ~/vi_lab/server.conf
#   :s/old/new/   :%s/old/new/g   :%s/old/new/gc   :5,10s/old/new/g

# Task 5.6
vim ~/.vimrc
echo 'export EDITOR=vim' >> ~/.bashrc
source ~/.bashrc
echo $EDITOR

# Quit cheat-sheet
#   :w   :q   :wq   ZZ   :q!
```

---

## MISSION 6 — Shell Sorcery

```bash
# Task 6.1
echo "Server started" > /tmp/server.log
echo "Database connected" >> /tmp/server.log
echo "Web service ready" >> /tmp/server.log
cat /tmp/server.log
cat /tmp/server.log | wc -l
sort < /opt/penguinforge/hr/employees.txt

# Task 6.2
grep "IT" /opt/penguinforge/hr/employees.txt | cut -d',' -f2
cat /var/log/penguinforge_access.log | grep "200" | wc -l
grep "=" /opt/penguinforge/configs/app.conf | sort
ps aux | grep bash | tee /home/student/bash_processes.txt

# Task 6.3
env | head -20
set | head -20
echo "My shell: $SHELL"
echo "My home: $HOME"
echo "My path: $PATH"
echo "My user: $USER"
COMPANY="PenguinForge Inc."
echo $COMPANY
export COMPANY
bash -c 'echo "Subshell sees: $COMPANY"'

# Task 6.4
sed 's/info/INFO/' /opt/penguinforge/configs/app.conf
sed '/^#/d' /opt/penguinforge/configs/app.conf
awk -F',' '{print $2}' /opt/penguinforge/hr/employees.txt
awk -F',' '$4 ~ /Engineering/ {print $2, $3}' /opt/penguinforge/hr/employees.txt

# Task 6.5
nano /home/student/mission6_starter.sh
chmod +x /home/student/mission6_starter.sh
bash /home/student/mission6_starter.sh

# Task 6.6
nano /home/student/log_parser.sh
chmod +x /home/student/log_parser.sh
bash /home/student/log_parser.sh
```

---

## BOSS 1 — The Night Shift

```bash
# Start (once!)
cd ~/tools && sudo bash boss1_start.sh

# Stage 1 — Disk
df -h
du -sh /opt/penguinforge/*/ | sort -rh | head
find /opt/penguinforge -type f -size +10M
ls -lh FILE
gzip FILE                 # or: truncate -s 0 FILE

# Stage 2 — Config
diff FILE1 FILE2
vim FILE

# Stage 3 — Files
ls -la DIR
mkdir -p DIR
chmod MODE FILE
find / -name "PATTERN" 2>/dev/null
locate PATTERN
mv SOURCE DEST

# Stage 4 — Script
bash -n SCRIPT
vim SCRIPT
chmod +x SCRIPT
./SCRIPT
cat LOGFILE

# Stage 5 — Report
vim ~/incident_report_part1.txt
history | tail -50

# Check yourself / submit
bash ~/tools/check.sh boss1
bash ~/tools/submit.sh part1
```
