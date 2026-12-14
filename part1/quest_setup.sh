#!/bin/bash
# ============================================================
#  LINUX QUEST v2: PenguinForge Inc. — Setup Engine
#  One script for students AND instructors (v1 had two that drifted).
#
#  Usage:  sudo bash quest_setup.sh <part1|part2|status> [options]
#
#    part1          Build the Part 1 environment.
#    part2          Build the Part 2 environment. If Part 1 was not
#                   completed on this VM, the Part 1 END STATE is rebuilt first
#                   ("fast-forward") so every student starts Part 2 identically.
#    status         Show which parts are set up on this VM.
#
#  Options:
#    -v, --verbose      Show every file/user change (instructor view).
#    --repair           Re-create any missing seed file (e.g. junk files).
#    --fast-forward     Force the Part 2 fast-forward even if a receipt exists.
#    --no-packages      Skip apt (offline labs).
#    --with-key DIR     Instructor only: install answer keys from DIR into /root.
#                       NOTE: student has sudo, so never use this on student VMs.
#
#  Safe to re-run: files are only written when missing.
# ============================================================

QUEST_VERSION="2.0.0"
PFROOT="/opt/penguinforge"
STATE="/var/lib/penguinforge-quest"
SHOME="/home/student"
QDIR="$SHOME/quest"
VERBOSE=0; REPAIR=0; FF=0; NOPKG=0; KEYDIR=""; MODE=""
CHANGED=0

usage() { sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
    case "$1" in
        part1|part2|status) MODE="$1" ;;
        -v|--verbose)   VERBOSE=1 ;;
        --repair)       REPAIR=1 ;;
        --fast-forward) FF=1 ;;
        --no-packages)  NOPKG=1 ;;
        --with-key)     KEYDIR="${2:-}"; shift ;;
        -h|--help)      usage 0 ;;
        *) echo "Unknown option: $1"; usage 1 ;;
    esac
    shift
done
[ -z "$MODE" ] && usage 1

if [ "$EUID" -ne 0 ]; then
    echo ""
    echo "  ❌  Please run with sudo:  sudo bash quest_setup.sh $MODE"
    echo ""
    exit 1
fi

# ── output helpers ───────────────────────────────────────────
vsay()    { [ "$VERBOSE" = 1 ] && echo "$@"; return 0; }
changed() { CHANGED=1; vsay "    [+] $1"; }
step()    { echo "  [$1/$2] $3"; }
quiet()   { "$@" &>/dev/null; }

# ── file helpers ─────────────────────────────────────────────
# put DEST OWNER MODE  < content   → writes only if DEST is missing
put() {
    local dest="$1" owner="$2" mode="$3"
    if [ -e "$dest" ]; then cat >/dev/null; return 0; fi
    mkdir -p "$(dirname "$dest")"
    cat > "$dest"
    chown "$owner" "$dest"; chmod "$mode" "$dest"
    changed "Created file: $dest"
}
# mkd DIR... → create directory (student-owned) if missing
mkd() {
    local d
    for d in "$@"; do
        if [ ! -d "$d" ]; then
            mkdir -p "$d"; chown student:student "$d"
            changed "Created directory: $d"
        fi
    done
}
pristine() {   # keep a pristine copy for reset/diff
    local f
    mkdir -p "$STATE/pristine"
    for f in "$@"; do
        [ -e "$f" ] && [ ! -e "$STATE/pristine/$(echo "$f" | tr '/' '_')" ] \
            && cp -p "$f" "$STATE/pristine/$(echo "$f" | tr '/' '_')"
    done
    return 0
}

# ============================================================
#  status
# ============================================================
do_status() {
    echo ""
    echo "  Linux Quest v$QUEST_VERSION — status on $(hostname)"
    for p in part1 part2; do
        if [ -f "$STATE/$p.setup" ]; then echo "    $p : set up  ($(cat "$STATE/$p.setup"))"
        else echo "    $p : not set up"; fi
    done
    for b in boss1 final; do
        [ -f "$STATE/$b.started" ] && echo "    boss '$b' started: $(cat "$STATE/$b.started")"
    done
    [ -f "$QDIR/part1_receipt.txt" ] && echo "    Part 1 receipt present (submitted)"
    [ -f "$QDIR/part2_receipt.txt" ] && echo "    Part 2 receipt present (submitted)"
    echo ""
    exit 0
}
[ "$MODE" = "status" ] && do_status

# ============================================================
#  Banner
# ============================================================
case "$MODE" in
    part1) PTITLE="PART 1 - Foundations" ;;
    part2) PTITLE="PART 2 - Operations & Defense" ;;
esac
echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║   🐧  LINUX QUEST v2 — PenguinForge Environment  ║"
printf "║   %-46s ║\n" "$PTITLE"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# ============================================================
#  Shared seeding (used by both parts; write-if-missing)
# ============================================================
seed_users() {
    local u
    for u in alice bob charlie student; do
        if ! id "$u" &>/dev/null; then
            useradd -m -s /bin/bash "$u"
            echo "${u}:penguin2026" | chpasswd
            changed "Created user: $u (password: penguin2026)"
        fi
    done
    if ! id -nG student | tr ' ' '\n' | grep -qx sudo; then
        usermod -aG sudo student
        changed "Added student to sudo group"
    fi
    mkdir -p "$STATE"; chmod 755 "$STATE"
}

seed_dirs() {
    # Parents listed before children so mkd's chown covers every level.
    mkd "$PFROOT" \
        "$PFROOT/webroot" "$PFROOT/logs" "$PFROOT/backups" "$PFROOT/configs" \
        "$PFROOT/projects" "$PFROOT/hr" "$PFROOT/finance" "$PFROOT/temp" \
        "$PFROOT/webroot/html" "$PFROOT/webroot/css" "$PFROOT/webroot/assets" \
        "$PFROOT/logs/app" "$PFROOT/logs/access" "$PFROOT/logs/error" \
        "$PFROOT/projects/apollo" "$PFROOT/projects/hermes" "$PFROOT/projects/zeus"
    if [ ! -d "$PFROOT/secret_vault" ]; then
        mkdir -p "$PFROOT/secret_vault"
        changed "Created directory: $PFROOT/secret_vault"
    fi
    chown root:root "$PFROOT/secret_vault"; chmod 700 "$PFROOT/secret_vault"
    mkd "$QDIR"
    chown student:student "$SHOME" 2>/dev/null
}

seed_base_files() {
    put "$PFROOT/webroot/html/index.html" student:student 644 <<'EOF'
<html><head><title>PenguinForge Inc.</title></head>
<body><h1>Welcome to PenguinForge Inc.</h1>
<p>Forging the future with open source.</p>
</body></html>
EOF

    put "$PFROOT/configs/app.conf" student:student 644 <<'EOF'
# PenguinForge Application Config
DB_HOST=localhost
DB_PORT=5432
DB_NAME=penguinforge_db
LOG_LEVEL=info
MAX_CONNECTIONS=100
SECRET_KEY=CHANGE_ME_BEFORE_PROD
EOF

    put "$PFROOT/hr/employees.txt" student:student 644 <<'EOF'
# PenguinForge Employee List
ID,Name,Role,Department
001,Tux Torvalds,CEO,Executive
002,Lina Shell,CTO,Engineering
003,Daemon Duke,SysAdmin,IT
004,Penelope Forge,Designer,Product
005,Greg Repman,DevOps,Engineering
EOF

    echo 'PenguinForge Q3 Revenue: $2,400,000' | put "$PFROOT/finance/q3_report.txt" student:student 644
    echo "CONFIDENTIAL: merger negotiations underway" | put "$PFROOT/secret_vault/merger.txt" root:root 600
    echo "🐧 You found it! Clue #3: Check /var/log for something unusual." | put "$PFROOT/.hidden_clue" student:student 644

    put /var/log/penguinforge_access.log root:root 644 <<'EOF'
2024-01-15 08:23:11 GET /index.html 200 alice
2024-01-15 08:45:02 POST /api/data 200 bob
2024-01-15 09:12:55 GET /admin 403 unknown_user
2024-01-15 09:13:01 GET /admin 403 unknown_user
2024-01-15 09:13:02 GET /admin 403 unknown_user
2024-01-15 10:30:44 DELETE /api/users 401 hacker_mcface
2024-01-15 11:00:00 GET /index.html 200 charlie
EOF
    pristine "$PFROOT/configs/app.conf" "$PFROOT/hr/employees.txt" \
             "$PFROOT/finance/q3_report.txt" "$PFROOT/webroot/html/index.html"
}

# Per-VM "facts": randomised answers so classmates can't just copy a number.
seed_facts() {
    if [ ! -f "$STATE/facts.env" ]; then
        {
            echo "TREASURE_LINE=$((RANDOM % 60 + 31))"
            echo "TREASURE_CODE=PENGUIN-$((RANDOM % 900 + 100))"
            echo "SEEDED=$(date +%F)"
        } > "$STATE/facts.env"
        chmod 644 "$STATE/facts.env"
        changed "Created per-VM facts: $STATE/facts.env"
    fi
    # shellcheck disable=SC1091
    . "$STATE/facts.env"
}

packages() {
    [ "$NOPKG" = 1 ] && { vsay "    (skipping packages: --no-packages)"; return; }
    local want=("$@") missing=() p
    for p in "${want[@]}"; do dpkg -s "$p" &>/dev/null || missing+=("$p"); done
    if [ ${#missing[@]} -gt 0 ]; then
        vsay "    Installing: ${missing[*]}"
        quiet apt-get update
        if DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}" &>/dev/null; then
            changed "Installed packages: ${missing[*]}"
        else
            echo "    [!] Some packages failed to install (offline?): ${missing[*]}"
        fi
    fi
    quiet updatedb
    return 0
}

answer_sheet() {  # answer_sheet N  (reads template from stdin)
    local f="$QDIR/answers_part$1.txt"
    if [ ! -e "$f" ]; then
        cat > "$f"; chown student:student "$f"; chmod 644 "$f"
        changed "Created answer sheet: $f"
    else
        cat >/dev/null
    fi
}

scoreboard() {  # scoreboard N  (stdin = body)
    local f="$PFROOT/SCOREBOARD.txt"
    if [ "$1" = 2 ] && [ -f "$f" ] && ! grep -q "PART 2" "$f"; then
        mv "$f" "$PFROOT/SCOREBOARD_PART1.txt"
        changed "Archived Part 1 scoreboard → SCOREBOARD_PART1.txt"
    fi
    if [ ! -f "$f" ]; then
        cat > "$f"; chown student:student "$f"; chmod 664 "$f"
        changed "Created: $f"
    else
        cat >/dev/null
    fi
}

# ============================================================
#  PART 1 content
# ============================================================
seed_part1() {
    # Junk files for Mission 2 / 3 (only on first setup or --repair)
    if [ ! -f "$STATE/part1.setup" ] || [ "$REPAIR" = 1 ]; then
        local i
        for i in $(seq 1 10); do
            [ -e "$PFROOT/temp/junk_$i.tmp" ] || {
                touch "$PFROOT/temp/junk_$i.tmp" && chown student:student "$PFROOT/temp/junk_$i.tmp"
                changed "Created: $PFROOT/temp/junk_$i.tmp"; }
        done
    fi

    # ── Mission 5: vi/vim lab ───────────────────────────────
    local V="$SHOME/vi_lab"
    mkd "$V"
    put "$V/welcome.txt" student:student 644 <<'EOF'
Welcome to the PenguinForge vi lab!
vi is installed on EVERY Linux server you will ever touch.
Learn it once, use it everywhere.
EOF
    if [ ! -e "$V/navigation.txt" ]; then
        awk -v t="$TREASURE_LINE" -v c="$TREASURE_CODE" 'BEGIN{
            for(i=1;i<=120;i++){
                if(i==t) printf "TREASURE: the vault code is %s\n", c;
                else printf "Archive record %03d: nothing unusual here.\n", i
            }}' > "$V/navigation.txt"
        chown student:student "$V/navigation.txt"; changed "Created: $V/navigation.txt"
    fi
    put "$V/roster.txt" student:student 644 <<'EOF'
005,Greg Repman,DevOps
002,Lina Shell,CTO
003,Daemon Duke,SysAdmin
002,Lina Shell,CTO
004,Penelope Forge,Designer
001,Tux Torvalds,CEO
EOF
    put "$V/server.conf" student:student 644 <<'EOF'
# PenguinForge web server config  (currently pointed at STAGING)
SERVER_NAME=staging.penguinforge.local
UPSTREAM=staging.penguinforge.local:9000
CACHE_HOST=staging.penguinforge.local
ADMIN_CONTACT=ops@staging.penguinforge.local
PORT=8080
DEBUG=true
EOF
    pristine "$V/welcome.txt" "$V/navigation.txt" "$V/roster.txt" "$V/server.conf"

    # ── Mission 6: starter script ───────────────────────────
    put "$SHOME/mission6_starter.sh" student:student 755 <<'EOF'
#!/bin/bash
# Mission 6 Starter Script — Shell Sorcery
# Your job: fill in the blanks marked with TODO

COMPANY="PenguinForge Inc."
LOGFILE="/opt/penguinforge/logs/app/startup.log"

# TODO: Create a variable called DATESTAMP using the date command
# DATESTAMP=???

echo "[$DATESTAMP] $COMPANY server starting up..." # TODO: make this work
echo "Running as user: $USER"

# TODO: Use a loop to create 5 project subdirectories named project_1 through project_5
# inside /opt/penguinforge/projects/zeus/
# for i in ???

# TODO: Write the word "ONLINE" into $LOGFILE using redirection (>)

echo "Done! Check $LOGFILE for results."
EOF

    # ── Answer sheet ────────────────────────────────────────
    answer_sheet 1 <<'EOF'
# ======================================================================
#  LINUX QUEST — PART 1 ANSWER SHEET
#  Student name:
#  Type your answer on the line(s) after "ANSWER:". Keep the [IDs] intact.
#  This file is collected by:  bash submit.sh part1
# ======================================================================

[M1-Q1] What is your kernel version?
ANSWER:

[M1-Q2] What shell are you using? (full path)
ANSWER:

[M1-Q3] What does `uname -r` show, and how is it different from `uname -a`?
ANSWER:

[M1-Q4] What does the -h option do for `ls`?
ANSWER:

[M2-Q1] Who is the suspicious user in the access log?
ANSWER:

[M2-Q2] How many .tmp junk files are in /opt/penguinforge/temp/ ?
ANSWER:

[M2-Q3] What DB_PORT is configured in app.conf?
ANSWER:

[M2-Q4] What is the SECRET_KEY value, and why is it a security concern?
ANSWER:

[M2-Q5] How many hidden FILES (not counting . and ..) are in /opt/penguinforge/ ?
ANSWER:

[M3-Q1] What's the difference between cp and mv?
ANSWER:

[M3-Q2] What permissions does chmod 644 give? (owner / group / others)
ANSWER:

[M3-Q3] Why would a sysadmin use chmod 700 on a sensitive directory?
ANSWER:

[M3-Q4] Why can't `student` read the secret_vault contents?
ANSWER:

[M4-Q1] What filesystem type is your root (/) partition?
ANSWER:

[M4-Q2] How much space is used on the root filesystem (from df -h)?
ANSWER:

[M4-Q3] What's the difference between df and du?
ANSWER:

[M5-Q1] Which command quits vi WITHOUT saving?
ANSWER:

[M5-Q2] Which key returns you from Insert mode to Command mode?
ANSWER:

[M5-Q3] Write the command that replaces every "foo" with "bar" in the whole file.
ANSWER:

[M5-Q4] Which key opens a new line BELOW the cursor and enters Insert mode?
ANSWER:

[M5-Q5] On which line number of vi_lab/navigation.txt is the word TREASURE?
ANSWER:

[M6-Q1] What's the difference between > and >> ?
ANSWER:

[M6-Q2] What does a pipe | do?
ANSWER:

[M6-Q3] How do you make a script executable?
ANSWER:
EOF

    scoreboard 1 <<'EOF'
╔══════════════════════════════════╗
║  PenguinForge Mission Tracker    ║
║  PART 1 · 200 points             ║
╚══════════════════════════════════╝
Update this file as you complete missions!

Student Name: ____________________

[ ] Mission 1 — Boot Camp Orientation        (20)
[ ] Mission 2 — The Great File Hunt          (30)
[ ] Mission 3 — Project Folder Setup         (30)
[ ] Mission 4 — Disk Operations Lab          (20)
[ ] Mission 5 — Editor Wars: vi / vim        (20)
[ ] Mission 6 — Shell Sorcery                (30)
[ ] BOSS 1   — The Night Shift               (50)

PART 1 SCORE: ___/200
EOF
}

# ============================================================
#  Ownership sweep (first run of each part only)
# ============================================================
ownership_sweep() {
    chown -R student:student "$PFROOT"
    chown root:root "$PFROOT/secret_vault" "$PFROOT/secret_vault/merger.txt"
    chmod 700 "$PFROOT/secret_vault"; chmod 600 "$PFROOT/secret_vault/merger.txt"
    chown -R student:student "$QDIR" "$SHOME/vi_lab" 2>/dev/null
    chown student:student "$SHOME"/*.sh 2>/dev/null
    # Part 2-only deliberately root-owned items are created by boss injectors, not here.
    changed "Ownership sweep complete (secret_vault stays root:700)"
}

install_keys() {
    [ -z "$KEYDIR" ] && return 0
    local k
    for k in "$KEYDIR"/*ANSWER*PART*.md; do
        [ -f "$k" ] || continue
        install -m 600 -o root -g root "$k" "/root/$(basename "$k")"
        echo "    [key] installed /root/$(basename "$k")  (student has sudo — instructor VMs only!)"
    done
}

# ============================================================
#  MAIN
# ============================================================
if [ "$MODE" = "part1" ]; then
    TOTAL=4
    step 1 $TOTAL "Configuring user accounts..."
    seed_users
    step 2 $TOTAL "Building environment..."
    seed_dirs
    step 3 $TOTAL "Loading Part 1 mission data..."
    seed_facts
    seed_base_files
    seed_part1
    step 4 $TOTAL "Installing required packages..."
    packages tree net-tools curl wget vim nano htop plocate
    if [ ! -f "$STATE/part1.setup" ]; then ownership_sweep; fi
    echo "$(date -Is) v$QUEST_VERSION" > "$STATE/part1.setup"
    install_keys
    DONE="Part 1 is ready"
fi

if [ "$MODE" = "part2" ]; then echo ""; echo "  Part 2 is not released yet. Finish Part 1 first."; echo ""; exit 1; fi

echo ""
if [ "$VERBOSE" = 1 ] && [ "$CHANGED" = 0 ]; then
    echo "  ✓ Already up to date — nothing to change."
fi
echo "╔══════════════════════════════════════════════════╗"
printf "║   ✅  %-42s ║\n" "$DONE"
echo "║                                                  ║"
echo "║   Log in as:  student                            ║"
echo "║   Password:   penguin2026                        ║"
echo "║                                                  ║"
echo "║   Good luck, Sysadmin. 🐧                        ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""
exit 0
