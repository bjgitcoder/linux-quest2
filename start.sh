#!/bin/bash
# ============================================================
#  LINUX QUEST — start here.
#     sudo bash start.sh            # begin Part 1
#     sudo bash start.sh part2      # begin Part 2 (when released)
# ============================================================
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PART="${1:-part1}"
if [ "$PART" = part2 ]; then FIRST=7; else FIRST=1; fi
case "$PART" in part1|part2) ;; *) echo "Usage: sudo bash start.sh [part1|part2]"; exit 1 ;; esac

if [ "$EUID" -ne 0 ]; then
    echo ""; echo "  ❌  Please run with sudo:  sudo bash start.sh $PART"; echo ""; exit 1
fi
if [ ! -d "$HERE/$PART" ]; then
    echo ""; echo "  ⏳  $PART isn't available yet. Check back when your instructor releases it."; echo ""; exit 1
fi
if ! grep -qi ubuntu /etc/os-release 2>/dev/null; then
    echo "  ⚠️  This lab is built for Ubuntu (22.04 LTS recommended). Continuing anyway..."
fi

# 1. Build the environment (creates the 'student' account and the PenguinForge world)
bash "$HERE/$PART/quest_setup.sh" "$PART" || { echo "Setup failed — see messages above."; exit 1; }

# 2. Put the tools where the guide says they are:  ~/tools
T=/home/student/tools
if [ "$PART" = part2 ] && [ -d "$T" ]; then rm -rf "$T.part1"; mv "$T" "$T.part1"; fi
install -d -o student -g student "$T"
cp -r "$HERE/$PART/." "$T/"
chown -R student:student "$T"
chmod +x "$T"/*.sh

# 3. The 'lesson' command + a one-time welcome at first login
install -m 755 "$HERE/lesson.sh" /usr/local/bin/lesson
# (re)write the welcome block so it is correct for whichever part was just started
if grep -q "LINUX-QUEST-WELCOME" /home/student/.bashrc 2>/dev/null; then
    awk '/# LINUX-QUEST-WELCOME/{skip=1} skip&&/^fi$/{skip=0; next} !skip' /home/student/.bashrc > /tmp/.bashrc.$$ && cat /tmp/.bashrc.$$ > /home/student/.bashrc; rm -f /tmp/.bashrc.$$
fi
cat >> /home/student/.bashrc <<'RC'

# LINUX-QUEST-WELCOME (safe to delete)
if [ -t 1 ] && [ ! -f "$HOME/.quest_welcomed_$QUEST_PART" ]; then
    echo ""; echo "  🐧 Welcome, Sysadmin!  Type   lesson   to see your missions, or   lesson FIRSTLESSON   to begin."; echo ""
fi
RC
sed -i "s|FIRSTLESSON|$FIRST|g" /home/student/.bashrc
sed -i "s|\$QUEST_PART|$PART|g" /home/student/.bashrc
chown student:student /home/student/.bashrc

# 4. Hand over to the student
L1=$(printf '%-45s' "lesson $FIRST"); L2=$(printf '%-45s' "bash ~/tools/check.sh $FIRST")
cat <<EOM

  ┌──────────────────────────────────────────────────────┐
  │  🐧  You're all set.  Your adventure starts now.      │
  │                                                      │
  │   1. Log in as the student user:                     │
  │         su - student        (password: penguin2026)  │
  │   2. Start your first lesson:                        │
  │         $L1│
  │                                                      │
  │   Tools live in  ~/tools   ·  check your work with   │
  │         $L2│
  └──────────────────────────────────────────────────────┘

EOM
