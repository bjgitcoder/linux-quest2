# 🐧 LINUX QUEST v2 — Command Reference · PART 2
## PenguinForge Inc. | Quick Command Guide

> All commands only — no explanations. Use alongside the full Student Guide.
> Login: `student` / `penguin2026` | Base dir: `/opt/penguinforge/` | Tools: `~/tools/`

---

## MISSION 7 — Re-entry Briefing

```bash
# Task 7.1
whoami
id
date
uptime
df -h /

# Task 7.2
cd ~/tools && bash check.sh part2-start

# Task 7.3  (shape of each line)
echo "user=$(whoami)" > ~/quest/warmup.txt
echo "key=$(command)" >> ~/quest/warmup.txt
stat -c %a PATH
```

---

## MISSION 8 — Process Patrol

```bash
# Task 8.1
ps aux
ps aux | wc -l
ps aux | grep student
top

# Task 8.2
nohup /usr/local/bin/penguinforge_monitor.sh &
ps aux | grep penguinforge_monitor
sleep 35 && tail /tmp/pf_heartbeat.log

# Task 8.3
MONITOR_PID=$(pgrep -f penguinforge_monitor)
echo "Monitor PID: $MONITOR_PID"
kill -15 $MONITOR_PID
sleep 2
ps aux | grep penguinforge_monitor | grep -v grep

# Task 8.4
systemctl list-units --type=service --state=running
systemctl status ssh
systemctl status cron
systemctl is-enabled cron

# Task 8.5
crontab -e
crontab -l

# Task 8.6
nice -n 10 sleep 300 &
SLEEP_PID=$!
ps -o pid,ni,comm -p $SLEEP_PID
sudo renice -n 5 -p $SLEEP_PID
kill $SLEEP_PID

# Task 8.7
{ systemctl is-enabled cron; systemctl is-active cron; } > ~/quest/cron_status.txt
cat ~/quest/cron_status.txt
```

---

## MISSION 9 — Backup & Deploy

```bash
# Task 9.1
tar -cvf /home/student/penguinforge_backup.tar /opt/penguinforge/
tar -tvf /home/student/penguinforge_backup.tar | head -20
ls -lh /home/student/penguinforge_backup.tar

# Task 9.2
gzip /home/student/penguinforge_backup.tar
ls -lh /home/student/penguinforge_backup.tar.gz
tar -czvf /home/student/penguinforge_full.tar.gz /opt/penguinforge/

# Task 9.3
tar -cjvf /home/student/penguinforge_bz2.tar.bz2 /opt/penguinforge/
ls -lh /home/student/penguinforge*.tar*

# Task 9.4
mkdir /tmp/restore_test
tar -xzvf /home/student/penguinforge_full.tar.gz -C /tmp/restore_test/
ls /tmp/restore_test/opt/penguinforge/

# Task 9.5
sudo apt-get update
apt-cache search "text editor" | head -10
sudo apt-get install -y htop
which htop
htop --version
apt-cache show htop | head -20

# Task 9.6
gzip -v -9 /home/student/disk_report.txt
zcat /home/student/disk_report.txt.gz
gunzip /home/student/disk_report.txt.gz

# Task 9.7
cd ~
sha256sum penguinforge_full.tar.gz > ~/quest/backup.sha256
sha256sum -c ~/quest/backup.sha256
```

---

## MISSION 10 — Network Operations

```bash
# Task 10.1
ip addr show
ip addr show | grep "inet "
ifconfig 2>/dev/null

# Task 10.2
ip route show
ip route show | grep default

# Task 10.3
ping -c 4 <your-gateway-ip>
ping -c 4 8.8.8.8
ping -c 2 google.com
traceroute google.com 2>/dev/null || tracepath google.com

# Task 10.4
host google.com
nslookup google.com
dig google.com
cat /etc/resolv.conf

# Task 10.5
ss -tuln
netstat -tuln 2>/dev/null
ss -tuln | grep :22

# Task 10.6
nmap localhost
nmap 127.0.0.1
nmap -sV localhost 2>/dev/null | head -20

# Task 10.7
cat /etc/hostname
cat /etc/hosts
cat /etc/resolv.conf

# Task 10.8
systemctl status apache2 2>/dev/null
curl -s http://google.com | head -5
wget -q -O - http://example.com | head -10
```

---

## MISSION 11 — Security Lockdown

```bash
# Task 11.1
find /opt/penguinforge -perm -o+w -type f 2>/dev/null
find /opt/penguinforge -perm -o+w -type f -exec chmod o-w {} \;
chmod 640 /opt/penguinforge/configs/deploy.env

# Task 11.2
find / -perm -4000 -type f 2>/dev/null
find / -perm -4000 -type f 2>/dev/null > ~/quest/suid_list.txt

# Task 11.3
sudo grep -i "failed\|failure\|invalid" /var/log/auth.log | tail -20
sudo grep "Accepted\|session opened" /var/log/auth.log | tail -10
sudo journalctl _COMM=sudo | tail
who
w
last | head -10

# Task 11.4
cd /opt/penguinforge/configs
sed -i "s/^SECRET_KEY=.*/SECRET_KEY=$(openssl rand -hex 24)/" app.conf
grep SECRET_KEY app.conf
chmod 600 app.conf
ls -la app.conf

# Task 11.5
ss -tuln
sudo ss -tulnp

# Task 11.6
gpg --batch --gen-key <<EOF
Key-Type: RSA
Key-Length: 2048
Name-Real: PenguinForge Admin
Name-Email: admin@penguinforge.com
Expire-Date: 0
%no-protection
%commit
EOF
gpg --list-keys
sudo cat /opt/penguinforge/secret_vault/merger.txt | \
  gpg --batch --yes --recipient admin@penguinforge.com --output ~/merger_encrypted.gpg --encrypt
file ~/merger_encrypted.gpg
gpg --batch --yes --decrypt ~/merger_encrypted.gpg > ~/quest/merger_decrypted.txt
cat ~/quest/merger_decrypted.txt

# Task 11.7
sudo -l
sudo cat /var/log/syslog | tail -5
sudo id
id
```

---

## FINAL BOSS — The PenguinForge Incident

```bash
# Start (once!)
cd ~/tools && sudo bash final_start.sh

# Triage
top
ps aux --sort=-%cpu | head
sudo ss -tulnp
who
w
last | head
getent group sudo

# Find the persistence
crontab -l
sudo crontab -l
cat /etc/crontab
ls -la /etc/cron.d/
cat /etc/cron.d/*
ls -la DIRECTORY

# Evidence (BEFORE deleting!)
mkdir -p ~/evidence
tar -czvf ~/evidence/NAME.tar.gz -C PARENT_DIR DIRNAME
cd ~/evidence && sha256sum NAME.tar.gz > NAME.sha256
sha256sum -c NAME.sha256

# Contain / eradicate
sudo pkill -f NAME
sudo kill -15 PID
sudo rm FILE

# Harden
cat /etc/hosts
sudo vim /etc/hosts
id USER
sudo gpasswd -d USER sudo
find / -perm -4000 -type f 2>/dev/null | diff ~/quest/suid_list.txt -
sudo chmod u-s FILE

# Recover
tar -tzf /opt/penguinforge/backups/hermes_backup.tar.gz | head
tar -xzf ARCHIVE -C DIR
cd /opt/penguinforge && sha256sum -c backups/hermes_files.sha256

# Analyze the log
grep -c "ADDRESS" /opt/penguinforge/logs/access/incident_access.log
grep "ADDRESS" LOG | grep "customers.csv" | grep -c " 200 "
awk '{print $3}' LOG | sort | uniq -c | sort -rn
ss -tuln | grep PORT

# Report / check / submit
vim ~/incident_report_final.txt
bash ~/tools/check.sh final
bash ~/tools/submit.sh part2
```
