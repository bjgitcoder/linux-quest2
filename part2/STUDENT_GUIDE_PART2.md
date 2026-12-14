# 🐧 LINUX QUEST: The System Administrator's Odyssey
## Part 2 — Operations & Defense
### Student Mission Guide — PenguinForge Inc.

---

> **Your Story, continued:** You survived your first quarter at PenguinForge. The CEO is happy, the startup is growing — and growth attracts attention. In Part 2 you learn to *run* a server (processes, backups, networks) and to *defend* one. It ends with a real intrusion. 🚨

---

## Where Part 2 fits

| | Part 1 — Foundations | **Part 2 — Operations & Defense** (this guide) |
|---|---|---|
| Missions | 1–6 + Boss 1 | **7–11 + Final Boss** |
| Textbook modules | 1–7 | **8–14** |
| Points | 200 | **200** (combined total: 400) |

### 🚦 Part 2 start line
Part 2 begins from a **known starting state**, the same for everyone:

```bash
cd ~/tools
sudo bash quest_setup.sh part2
bash check.sh part2-start        # every line should show ✔
```
- **If you submitted Part 1 on this VM**, setup runs in *carry-over* mode: your files, scripts and crontab are kept. (A few things Part 2 depends on — like `app.conf` — are put back to their original state; the old copy is saved as `app.conf.part1.bak`.)
- **If your VM was lost, reset, or you never finished Part 1**, setup runs in *fast-forward* mode: it builds the Part 1 end state for you. You lose nothing.

If you downloaded the lab from the course repository, run `sudo bash start.sh part2` from the repository folder instead. It does this whole step for you.

> 🧠 **Rusty?** Skim the Part 1 command reference, then do **Mission 7 — Re-entry Briefing**. It's short, worth 10 points, and wakes your fingers up.

### 🏁 Part 2 finish line
1. `bash check.sh part2` — no ✘ marks
2. `~/quest/answers_part2.txt` filled in
3. Your Final Boss report `~/incident_report_final.txt` written
4. `bash submit.sh part2` → upload the `.tar.gz`

---

## Your helpers (same as Part 1)

| Helper | How |
|---|---|
| Answer sheet | `nano ~/quest/answers_part2.txt` (use `vim` if you're brave — you should be) |
| Checker | `bash ~/tools/check.sh 8` · `bash ~/tools/check.sh part2` |
| Scoreboard | `/opt/penguinforge/SCOREBOARD.txt` (Part 1's copy is archived as `SCOREBOARD_PART1.txt`) |

Log in as `student` / `penguin2026`. Home base: `/opt/penguinforge/`.

---

---

# 🎯 MISSION 7 — Re-entry Briefing
**Modules: 1–7 refresher | Points: 10** *(all lab)*

> *Welcome back, Sysadmin. Before the new stuff: prove the rust hasn't won.*

**Task 7.1 — Wake up the machine**
```bash
whoami
id
date
uptime
df -h /
```
Anything strange? (Low disk? A clock that's way off? Note it.)

**Task 7.2 — Run the start gate**
```bash
cd ~/tools
bash check.sh part2-start
```
Every line must be ✔. If something is ✘, re-run `sudo bash quest_setup.sh part2` or ask your instructor.

**Task 7.3 — Warm-up from memory**
Create the file `~/quest/warmup.txt` containing **exactly these five `key=value` lines**, each value produced by a *command* (not typed by hand):

| Key | Value should be… |
|---|---|
| `user` | the current user name |
| `kernel` | this VM's kernel release |
| `ok_requests` | how many lines in `/var/log/penguinforge_access.log` contain `200` |
| `vault_perms` | the octal permissions of `/opt/penguinforge/secret_vault` (e.g. `700`) |
| `apollo_dirs` | how many sub-directories are in `/opt/penguinforge/projects/apollo/` |

*Hint: `echo "user=$(whoami)" > ~/quest/warmup.txt` is the shape; `stat -c %a PATH` prints octal permissions.*

```bash
bash check.sh 7        # 5 / 5 and you're warmed up
```

---

---

# 🎯 MISSION 8 — Process Patrol
**Modules: 8 & 9 | Points: 30** *(lab 18 · written 12)*

> *Something is running on the server and eating memory. Find it, manage it, and schedule proper maintenance jobs.*

### Objectives
- View and manage processes (`ps`, `top`, `kill`, `pgrep`)
- Run background processes
- Schedule tasks with `cron`
- Understand `systemctl`

---

**Task 8.1 — Survey all running processes**
```bash
ps aux              # All processes, detailed
ps aux | wc -l      # How many processes total?
ps aux | grep student   # Just your processes

# Interactive process viewer
top
# Press: P = sort by CPU, M = sort by memory, q = quit, k = kill by PID
```

📝 Questions:
- What PID does `bash` have in your current session?
- What process has PID 1? (Hint: it's init/systemd)

---

**Task 8.2 — Run the PenguinForge monitor in the background**
```bash
# Start the monitoring script in the background
nohup /usr/local/bin/penguinforge_monitor.sh &

# Note the PID it prints!

# Verify it's running
ps aux | grep penguinforge_monitor

# See its output
sleep 35 && tail /tmp/pf_heartbeat.log
```

---

**Task 8.3 — Practice kill signals**
```bash
# First, find the monitor's PID
MONITOR_PID=$(pgrep -f penguinforge_monitor)
echo "Monitor PID: $MONITOR_PID"

# Send a graceful stop (SIGTERM = signal 15)
kill -15 $MONITOR_PID

# Verify it stopped
sleep 2
ps aux | grep penguinforge_monitor | grep -v grep
```

📝 Key kill signals:
- `kill -15` (SIGTERM) = politely ask process to stop
- `kill -9` (SIGKILL)  = force kill immediately (last resort)
- `kill -1` (SIGHUP)   = reload config (for daemons)

---

**Task 8.4 — Check systemd services**
```bash
# View all running services
systemctl list-units --type=service --state=running

# Check specific services
systemctl status ssh
systemctl status cron

# See if a service is enabled at boot
systemctl is-enabled cron
```

---

**Task 8.5 — Schedule a maintenance job with cron**
```bash
# Open your personal crontab
crontab -e
```

Add these lines (the editor is whatever `$EDITOR` says — you set that to vim in Mission 5; if asked, choose vim):
```
# Run the log parser every day at 6 AM
0 6 * * * /bin/bash /home/student/log_parser.sh

# Clean up /tmp every Sunday at midnight
0 0 * * 0 find /tmp -name "*.tmp" -mtime +7 -delete

# Save disk report every hour
0 * * * * df -h >> /home/student/hourly_disk.log
```

```bash
# Verify your crontab saved
crontab -l
```

📝 Cron format: `minute hour day-of-month month day-of-week command`

---

**Task 8.6 — Process priority**
```bash
# Start a background job with low priority (nice value 10)
nice -n 10 sleep 300 &
SLEEP_PID=$!

# Check its nice value
ps -o pid,ni,comm -p $SLEEP_PID

# Change priority while running
sudo renice -n 5 -p $SLEEP_PID

# Clean up
kill $SLEEP_PID
```


**Task 8.7 — Are the maintenance services really running?**
Cron only works if the cron *service* is running and enabled. Record what you find:
```bash
{ systemctl is-enabled cron; systemctl is-active cron; } > ~/quest/cron_status.txt
cat ~/quest/cron_status.txt     # should say: enabled / active
```

### ✅ Mission 8 Complete When
- `bash check.sh 8` shows no ✘
- Your answer sheet (`~/quest/answers_part2.txt`) has **[M8-Q1] … [M8-Q3]** filled in:
  1. What's the difference between `kill -9` and `kill -15`?
  2. What does PID 1 represent? (name the program on your VM)
  3. Write a cron expression (5 time fields + a command) to run `/opt/job.sh` every weekday at noon.

---

---

# 🎯 MISSION 9 — Backup & Deploy
**Modules: 10 & 11 | Points: 30** *(lab 18 · written 12)*

> *Before the big deploy, you need to archive the project files, compress the logs, and install the software PenguinForge needs.*

### Objectives
- Create archives with `tar`
- Compress files with `gzip`, `bzip2`, `zip`
- Install software with `apt`
- Understand package management

---

**Task 9.1 — Create a tar backup**
```bash
# Archive the entire penguinforge project directory
tar -cvf /home/student/penguinforge_backup.tar /opt/penguinforge/

# List contents without extracting
tar -tvf /home/student/penguinforge_backup.tar | head -20

# Check the file size
ls -lh /home/student/penguinforge_backup.tar
```

📝 **Read the output carefully.** `tar` complains `Cannot open: Permission denied` for `secret_vault` — `student` can't read the vault, so it is *not* in your archive. Bug or feature? (A `sudo tar` would include it — but then the backup file itself holds secrets and would need `chmod 600` and careful storage.)

---

**Task 9.2 — Compress the archive**
```bash
# Compress with gzip
gzip /home/student/penguinforge_backup.tar
ls -lh /home/student/penguinforge_backup.tar.gz

# OR create a compressed tar in one step (best practice)
tar -czvf /home/student/penguinforge_full.tar.gz /opt/penguinforge/
```

📝 Compare sizes! How much did compression reduce the file?

---

**Task 9.3 — Try different compression tools**
```bash
# bzip2 (often better compression ratio)
tar -cjvf /home/student/penguinforge_bz2.tar.bz2 /opt/penguinforge/

# Compare sizes
ls -lh /home/student/penguinforge*.tar*
```

📝 Which compression format produced the smallest file?

---

**Task 9.4 — Extract an archive**
```bash
mkdir /tmp/restore_test
tar -xzvf /home/student/penguinforge_full.tar.gz -C /tmp/restore_test/
ls /tmp/restore_test/opt/penguinforge/
```

---

**Task 9.5 — Install software with apt**
```bash
# Update the package list
sudo apt-get update

# Search for a package
apt-cache search "text editor" | head -10

# Install a useful tool
sudo apt-get install -y htop

# Check what was installed
which htop
htop --version

# See package info
apt-cache show htop | head -20
```

---

**Task 9.6 — Compress individual log files**
```bash
# Compress the access log
gzip -v -9 /home/student/disk_report.txt

# View compressed file without decompressing
zcat /home/student/disk_report.txt.gz

# Decompress
gunzip /home/student/disk_report.txt.gz
```


**Task 9.7 — Prove your backup is intact (checksums)**
A backup you haven't verified is a hope. Fingerprint it, then verify it:
```bash
cd ~
sha256sum penguinforge_full.tar.gz > ~/quest/backup.sha256
cat ~/quest/backup.sha256
sha256sum -c ~/quest/backup.sha256        # should print: penguinforge_full.tar.gz: OK
```
📝 What would happen to the result if one single byte of the archive changed? (You'll use this in the Final Boss.)

### ✅ Mission 9 Complete When
- `bash check.sh 9` shows no ✘
- Your answer sheet (`~/quest/answers_part2.txt`) has **[M9-Q1] … [M9-Q4]** filled in:
  1. What does each letter in `tar -czvf` mean?
  2. Which command installs software on Ubuntu?
  3. How do you view a `.gz` file **without** extracting it?
  4. Which compression produced the smallest archive on your VM (gzip or bzip2)? Give the sizes.

---

---

# 🎯 MISSION 10 — Network Operations
**Modules: 12 & 13 | Points: 30** *(lab 18 · written 12)*

> *PenguinForge is going online! Verify network connectivity and diagnose the network config.*

### Objectives
- View network configuration (`ip`, `ifconfig`)
- Test connectivity (`ping`, `traceroute`)
- Use network utilities (`netstat`, `ss`, `nmap`)
- Understand DNS resolution

---

**Task 10.1 — Check your network interfaces**
```bash
ip addr show                    # Modern way
ip addr show | grep "inet "     # Just IPv4 addresses
ifconfig 2>/dev/null            # Older method (may need net-tools)
```

📝 Note your IP address and network interface name (e.g., `eth0`, `ens33`, `enp0s3`)

---

**Task 10.2 — Check routing**
```bash
ip route show                   # Routing table
ip route show | grep default    # Find the default gateway
```

---

**Task 10.3 — Test connectivity**
```bash
# Ping your gateway first (the address from Task 10.2)
ping -c 4 <your-gateway-ip>

# Then a well-known public DNS server (tests routing out of your network)
ping -c 4 8.8.8.8

# Test DNS resolution
ping -c 2 google.com

# Trace the route to a destination
traceroute google.com 2>/dev/null || tracepath google.com
```

---

**Task 10.4 — DNS lookups**
```bash
# Look up a hostname
host google.com
nslookup google.com

# Find what's serving a domain
dig google.com

# Check what DNS servers you're using
cat /etc/resolv.conf
```

---

**Task 10.5 — See open connections and ports**
```bash
# Active connections
ss -tuln                        # TCP/UDP listening ports (modern)
netstat -tuln 2>/dev/null       # Older equivalent

# What's listening on port 22 (SSH)?
ss -tuln | grep :22
```

---

**Task 10.6 — Scan for services (local only!)**
```bash
# Scan your own machine
nmap localhost
nmap 127.0.0.1

# See what services are running
nmap -sV localhost 2>/dev/null | head -20
```

> ⚠️ **IMPORTANT:** Only use `nmap` on systems you own or have permission to scan. Using it on other networks without permission is illegal.

---

**Task 10.7 — Inspect key network config files**
```bash
cat /etc/hostname           # Your system's hostname
cat /etc/hosts              # Local hostname resolution
cat /etc/resolv.conf        # DNS configuration
```

---

**Task 10.8 — Test the web server (bonus)**
```bash
# If Apache is installed, check if it's running
systemctl status apache2 2>/dev/null

# Or use curl to fetch a web page
curl -s http://google.com | head -5
wget -q -O - http://example.com | head -10
```

### ✅ Mission 10 Complete When
- `bash check.sh 10` shows no ✘
- Your answer sheet (`~/quest/answers_part2.txt`) has **[M10-Q1] … [M10-Q5]** filled in:
  1. What is your VM's IP address?
  2. What is your default gateway?
  3. What port does SSH listen on by default?
  4. What file maps hostnames to IPs locally?
  5. In your own words: what happens, step by step, when you type `ping google.com`? Name the files/settings from this mission that are involved.

---

---

# 🎯 MISSION 11 — Security Lockdown
**Modules: 14 | Points: 30** *(lab 18 · written 12)*

> *A security audit revealed problems. Lock down the PenguinForge server before the board meeting. (Hint: what you find here will matter again in the Final Boss.)*

### Objectives
- Find insecure file permissions and fix them
- Hunt for unexpected SUID files
- Review authentication logs
- Replace a default secret with a strong one
- Encrypt — and decrypt — a sensitive file with GPG
- Use `sudo` properly (least privilege)

---

**Task 11.1 — Find world-writable files (dangerous!)**
```bash
# Files ANYONE can write to — a security risk
find /opt/penguinforge -perm -o+w -type f 2>/dev/null
```
You should find at least two (`deploy.env` and `hermes/notes.txt`). Look at what is inside each. Then fix them by removing write permission for "others":
```bash
find /opt/penguinforge -perm -o+w -type f -exec chmod o-w {} \;

# Verify — this should now print nothing
find /opt/penguinforge -perm -o+w -type f 2>/dev/null
```
📝 `deploy.env` contains a deployment token. Should it also be readable by everyone? What permission would *you* give it? (`chmod 640`? `600`?) Decide and apply it.

---

**Task 11.2 — Hunt SUID files and keep a record**
```bash
# SUID = the program runs as the file's OWNER (often root), not as you
find / -perm -4000 -type f 2>/dev/null
```
These are normally legitimate (`passwd`, `sudo`, `mount`…). A SUID file in an unexpected place is a classic persistence trick. Save today's list as your **baseline**:
```bash
find / -perm -4000 -type f 2>/dev/null > ~/quest/suid_list.txt
wc -l ~/quest/suid_list.txt
```
*Next time you audit, you can `diff` against this file to spot anything new.*

---

**Task 11.3 — Review authentication logs**
```bash
# Failed login attempts
sudo grep -i "failed\|failure\|invalid" /var/log/auth.log | tail -20

# Successful logins and sudo sessions
sudo grep "Accepted\|session opened" /var/log/auth.log | tail -10

# Who is on right now, and who has been?
who
w
last | head -10
```
📝 No `/var/log/auth.log` on your VM? Some systems log to the journal instead: `sudo journalctl _COMM=sudo | tail` and `sudo journalctl -u ssh | tail`. The idea is the same.

---

**Task 11.4 — Replace the default secret**
`app.conf` still has `SECRET_KEY=CHANGE_ME_BEFORE_PROD`. You flagged that back in Mission 2. Fix it with a **randomly generated** key (never invent one by hand, and never paste a real key into a document like this one!):
```bash
cd /opt/penguinforge/configs
sed -i "s/^SECRET_KEY=.*/SECRET_KEY=$(openssl rand -hex 24)/" app.conf

# Verify (you should see 48 random hex characters)
grep SECRET_KEY app.conf

# Only the owner should be able to read or write it
chmod 600 app.conf
ls -la app.conf
```
📝 Why is the *double* quote important in that `sed` command? (What does the shell do inside `"…$(…)…"` that it wouldn't do inside `'…'`?)

---

**Task 11.5 — What is listening for the world?**
```bash
ss -tuln
sudo ss -tulnp          # -p shows which program owns each port (needs sudo)
```
Do you recognise every listener? In production you'd stop and disable services you don't need:
```bash
# sudo systemctl stop <service_name>
# sudo systemctl disable <service_name>
```
*(Don't stop anything you don't understand — ask your instructor first.)*

---

**Task 11.6 — Encrypt the merger file with GPG**
The vault is `root:700`, so `student` can't read `merger.txt` directly (you proved that in Mission 3). To protect a copy, read it **with sudo** and pipe it straight into GPG.

```bash
# 1. Create a key pair (no passphrase — lab use only!)
gpg --batch --gen-key <<EOF
Key-Type: RSA
Key-Length: 2048
Name-Real: PenguinForge Admin
Name-Email: admin@penguinforge.com
Expire-Date: 0
%no-protection
%commit
EOF

# 2. Confirm the key exists
gpg --list-keys

# 3. Encrypt: sudo reads the vault file, gpg encrypts what it receives
sudo cat /opt/penguinforge/secret_vault/merger.txt | \
  gpg --batch --yes --recipient admin@penguinforge.com \
      --output ~/merger_encrypted.gpg --encrypt

# 4. The encrypted file is unreadable gibberish
file ~/merger_encrypted.gpg
cat ~/merger_encrypted.gpg | head -c 100

# 5. Prove you can decrypt it with your private key
gpg --batch --yes --decrypt ~/merger_encrypted.gpg > ~/quest/merger_decrypted.txt
cat ~/quest/merger_decrypted.txt
```
📝 Why can `student` encrypt this file with `sudo cat … | gpg` but still not simply `cp` it out of the vault? Where is the one place the plain text briefly exists?

---

**Task 11.7 — Check your sudo configuration**
```bash
# What can you run with sudo?
sudo -l

# Proper sudo use: one privileged command, then back to normal
sudo cat /var/log/syslog | tail -5
sudo id          # shows you running AS root
id               # …and you're back to normal immediately
```
📝 Your user is in the `sudo` group. In a real company, who *should* be?

### ✅ Mission 11 Complete When
- `bash check.sh 11` is all ✔
- Your answer sheet has **[M11-Q1] … [M11-Q4]**:
  1. What does `chmod 600` do, and why is it important for config files?
  2. What log file records login attempts on Ubuntu?
  3. Why is it risky to have world-writable files?
  4. What's the principle of "least privilege"?

---

---

# 🏆 FINAL BOSS — The PenguinForge Incident
**Part 2 Finale · Modules 8–14 (and everything before) · Points: 70** *(lab 50 · report 20)*

> *It's 2 AM again. The CEO calls: "The server is crawling, the fans are screaming, and somebody deleted Project Hermes. Fix it. And tell me exactly what happened."*
>
> *This isn't a puzzle with one answer. It's an incident. Contain it, preserve evidence, recover, harden, and explain.*

### Rules of engagement
- Start when you have finished Missions 7–11 and feel ready. There is **no time limit**:
  ```bash
  cd ~/tools
  sudo bash final_start.sh
  ```
- You fix **your own VM** and write **your own report**.
- You may use any tool, man page, or note. You may *not* use `quest_setup.sh` to dodge the incident.
- **Safety:** the "attacker" in this lab is simulated and contained — it listens only on localhost, never touches the network, and expires by itself after a few hours. Nothing here can reach the outside world.
- Keep your terminal history and take notes as you go — your report needs a **timeline**.

### The professional order of operations
Real responders don't just start deleting things. Follow this loop:

```
 1 TRIAGE      what's wrong right now?          (ps, top, ss, w, last, logs)
 2 CONTAIN     stop the bleeding                 (kill? block? remove?)
 3 PRESERVE    save evidence BEFORE you clean    (tar + sha256sum)
 4 ERADICATE   remove the cause — all of it      (not just the symptom)
 5 RECOVER     restore what was lost, verify it  (backup + checksums)
 6 HARDEN      close the doors that were open    (sudo, SUID, hosts…)
 7 REPORT      what happened, why, what next
```

> 🧠 **If you kill it and it comes back, you have treated a symptom.** Ask: *what started it?*

---

### Stage 1 — Triage & contain 🔥
You have a hot CPU, a mysterious open port, and a suspicious feeling.
- Which process is burning CPU, and **who owns it**? Where does its command line point?
- Is anything listening on an unusual port? Which program owns it? (`ss -tulnp` needs `sudo` to show other users' programs.)
- Who is logged in? Who has logged in recently? Which accounts have `sudo`?

**Done when:** no CPU hog, no rogue listener — **and they stay dead for several minutes**.

### Stage 2 — Preserve evidence, then remove the persistence 🕵️
Something keeps restarting the intruder's tools. Find *what*, *where it lives*, and *what it runs*.
- Check user crontabs **and** the system cron locations (`/etc/crontab`, `/etc/cron.d/`).
- Follow the trail from the cron entry to the program it launches.

**Before you delete anything**, create an evidence package:
```bash
mkdir -p ~/evidence
# archive the attacker's toolkit directory into ~/evidence/pf_evidence.tar.gz
# then record its fingerprint:
cd ~/evidence && sha256sum pf_evidence.tar.gz > pf_evidence.sha256
```
(*You pick the right `tar` command and path.* A forensic archive must contain the attacker's scripts, including the one that restarts the others.)

Only then: remove the cron entry and the hidden directory.

**Done when:** `~/evidence/pf_evidence.tar.gz` and `pf_evidence.sha256` exist and `sha256sum -c` passes; the cron entry and hidden directory are gone.

### Stage 3 — Harden 🔒
The intruder (or a helpful accomplice) left more behind. Find and fix:
- `/etc/hosts` — look for fake names pointing at an address you don't recognise.
- **Group membership** — a regular user has `sudo` who shouldn't. Remove *only that privilege*; don't delete the account.
- **SUID files** — compare against your Mission 11 baseline (`~/quest/suid_list.txt`):
  ```bash
  find / -perm -4000 -type f 2>/dev/null | diff ~/quest/suid_list.txt -
  ```
  Remove the unexpected SUID bit (`chmod u-s`) — or the file.

### Stage 4 — Recover Project Hermes 🛟
The Hermes project directory has been emptied. There is a backup in `/opt/penguinforge/backups/` — and a list of SHA-256 checksums for the original files.
1. Restore the project from the backup archive into the right place (look at the archive's paths with `tar -tzf` first).
2. **Verify** every restored file against the checksum list. A restore you haven't verified is a hope, not a recovery.
   ```bash
   cd /opt/penguinforge && sha256sum -c backups/hermes_files.sha256
   ```

**Done when:** every file reports `OK`.

### Stage 5 — Reconstruct what happened 🧩
The web server's access log for the night is at **`/opt/penguinforge/logs/access/incident_access.log`**. Using `grep`, `awk`, `sort`, `uniq`, `wc` — answer these, then record the answers in **`~/quest/final_facts.txt`** exactly in `key=value` form:

```
attacker_ip=
attacker_requests=       (how many log lines came from the attacker's address)
exfil_requests=          (successful downloads of customers.csv: status 200)
compromised_user=        (the account the attacker successfully logged in as)
backdoor_port=           (the port of the rogue listener you found)
```
*(The attacker's address is the one that your `/etc/hosts` clue pointed to.)*

### Stage 6 — The Post-Incident Report 📝
Write **`~/incident_report_final.txt`** (aim for 30–60 lines). Use a professional structure:

```
POST-INCIDENT REPORT — PenguinForge Inc.
Author:                       Date:

1. SUMMARY            (3-4 sentences a CEO could read in 30 seconds)
2. TIMELINE           (what the log + your own notes show, in order)
3. IMPACT             (what was affected? was customer data taken? how do you know?)
4. ROOT CAUSE         (the chain: how did the attacker get a foothold, and what kept them there?)
5. WHAT I DID         (containment, evidence, eradication, recovery, hardening — with commands)
6. LESSONS / PREVENTION  (at least five concrete recommendations)
```
Grading looks for: a clear timeline, the **cron → script → process** chain, the impact on customer data, and recommendations that match what you actually found.

### ✅ Final Boss Complete When
```bash
bash check.sh final       # all stages ✔
```
…and the report exists. Then **`bash submit.sh part2`** (have the **class code** from your instructor ready).

---

---

# 📊 Part 2 Score Tracker

| Mission | Max | Lab (checker) | Written (instructor) |
|---|---|---|---|
| 7 — Re-entry Briefing | 10 | 10 | 0 |
| 8 — Process Patrol | 30 | 18 | 12 |
| 9 — Backup & Deploy | 30 | 18 | 12 |
| 10 — Network Operations | 30 | 18 | 12 |
| 11 — Security Lockdown | 30 | 18 | 12 |
| **Final Boss — The Incident** | 70 | 50 | 20 (report) |
| **PART 2 TOTAL** | **200** | **132** | **68** |

**Combined total = Part 1 + Part 2 (out of 400)**

| Combined total | Rank |
|---|---|
| 352–400 | 🐧🏆 **PenguinForge Master Sysadmin** |
| 288–351 | 🐧🥈 **Senior Linux Technician** |
| 224–287 | 🐧🥉 **Junior Sysadmin** |
| Below 224 | 🐧 **Keep Practicing** |

---

# 🏁 Finish Line — Submitting Part 2

1. `bash ~/tools/check.sh part2`
2. Re-read `~/quest/answers_part2.txt`
3. Confirm `~/incident_report_final.txt` exists
4. ```bash
   cd ~/tools
   bash submit.sh part2
   ```
5. Upload the `.tar.gz` it prints.

---

## Quick Command Reference Card

| Category | Command | What it does |
|----------|---------|--------------|
| Processes | `ps aux --sort=-%cpu \| head` | Biggest CPU users |
| Processes | `kill -15 PID` / `pkill -f name` | Stop gracefully / by name |
| Services | `systemctl status svc` | Check service status |
| Schedule | `crontab -l` · `ls /etc/cron.d/` | User / system scheduled jobs |
| Archive | `tar -czvf out.tar.gz dir/` | Create compressed archive |
| Archive | `tar -xzvf file.tar.gz -C dir/` | Extract into dir |
| Integrity | `sha256sum file` · `sha256sum -c list` | Fingerprint / verify |
| Packages | `sudo apt install pkg` | Install software |
| Network | `ip addr` · `ip route` · `ss -tulnp` | Addresses · routes · listeners |
| Network | `ping` · `dig` · `nmap localhost` | Reachability · DNS · scan (only your own machine!) |
| Security | `find / -perm -4000 -type f` | SUID files |
| Security | `chmod 600 file` | Owner-only access |
| Users | `id user` · `gpasswd -d user sudo` | Show groups · remove from group |
| Crypto | `gpg --encrypt` / `--decrypt` | Encrypt / decrypt |

---

*PenguinForge Certified Sysadmin — you earned it.* 🐧
