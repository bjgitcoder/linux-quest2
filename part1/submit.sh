#!/bin/bash
# ============================================================
#  LINUX QUEST v2 — Submission Script (run as `student`, NOT with sudo)
#  Usage:  bash submit.sh part1      
#          bash submit.sh part2      
#          options:  --name "Full Name"   --id "student-id-or-email"
#
#  What it does
#   1. Runs the mission checker for the part
#   2. Gathers your work files + the answer sheet
#   3. Builds ONE file:  ~/quest/submit/<id>_<part>_<time>.tar.gz
#   4. Stamps it with a tamper-evident signature and writes a receipt
#   You then upload that single .tar.gz to your course site.
#
#  The signature catches accidental edits and casual tampering. It is not
#  a security boundary — you are root on your own VM. Your instructor also
#  grades the free-response answers and reports by hand.
# ============================================================
COHORT_KEY="${QUEST_CLASS_CODE:-}"   # the class code your instructor gives you (never stored in the repo)
QUEST_VERSION="2.0.0"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE="/var/lib/penguinforge-quest"
PFROOT="/opt/penguinforge"
S="/home/student"; Q="$S/quest"

PART=""; NAME=""; SID=""
while [ $# -gt 0 ]; do
    case "$1" in
        part1|part2) PART="$1" ;;
        --name) NAME="${2:-}"; shift ;;
        --id)   SID="${2:-}"; shift ;;
        -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
    shift
done
[ -z "$PART" ] && { echo "Usage: bash submit.sh part1|part2"; exit 1; }
if [ "$EUID" -eq 0 ]; then echo "  ❌ Run this as the student user (no sudo):  bash submit.sh $PART"; exit 1; fi
[ -f "$HERE/check.sh" ] || { echo "  ❌ check.sh must be in the same folder as submit.sh"; exit 1; }
[ -f "$STATE/$PART.setup" ] || { echo "  ❌ $PART has not been set up on this VM."; exit 1; }

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║   🐧  LINUX QUEST v2 — Submission                ║"
printf "║   %-46s ║\n" "$( [ "$PART" = part1 ] && echo 'PART 1' || echo 'PART 2')"
echo "╚══════════════════════════════════════════════════╝"

# ── who are you ──────────────────────────────────────────────
if [ -z "$NAME" ]; then read -r -p "  Your full name: " NAME; fi
if [ -z "$SID" ];  then read -r -p "  Your student ID or school email: " SID; fi
[ -z "$NAME" ] && NAME="unknown"; [ -z "$SID" ] && SID="unknown"
if [ -z "$COHORT_KEY" ]; then read -r -p "  Class code (from your instructor): " COHORT_KEY; fi
[ -z "$COHORT_KEY" ] && { echo "  ❌ A class code is required (ask your instructor)."; exit 1; }
SAFE_ID=$(printf '%s' "${SID%%@*}" | tr -c 'A-Za-z0-9_.-' '_' | cut -c1-40)
STAMP=$(date +%Y%m%d-%H%M%S)
W=$(mktemp -d); PKG="$W/pkg"; mkdir -p "$PKG/files"

# ── 1. run the checker ───────────────────────────────────────
echo ""; echo "  [1/4] Running the checker..."
export QUEST_RESULTS_FILE="$PKG/results.csv"
bash "$HERE/check.sh" "$PART" > "$PKG/checker_output.txt" 2>&1
LAB=$(awk -F, '{s+=$5} END{print s+0}' "$PKG/results.csv")
LABMAX=$(awk -F, '{s+=$6} END{print s+0}' "$PKG/results.csv")
MANMAX=$(awk -F, '{s+=$7} END{print s+0}' "$PKG/results.csv")
FAILS=$(awk -F, '{s+=$3} END{print s+0}' "$PKG/results.csv")
echo "        Lab points: $LAB / $LABMAX   (${FAILS} checks still failing)"
if [ "$FAILS" -gt 0 ]; then
    read -r -p "        Some checks are failing. Submit anyway? [y/N] " yn
    [[ "$yn" =~ ^[Yy] ]] || { echo "  Cancelled — fix the ✘ items (bash check.sh $PART) and try again."; rm -rf "$W"; exit 1; }
fi

# ── 2. gather files ──────────────────────────────────────────
echo "  [2/4] Collecting your work..."
grab() { local f; for f in "$@"; do [ -e "$f" ] && { mkdir -p "$PKG/files/$(dirname "${f#/}")"; cp -a "$f" "$PKG/files/${f#/}" 2>/dev/null; }; done; }
if [ "$PART" = part1 ]; then
    grab "$Q/answers_part1.txt" "$Q/sysinfo.txt" "$S/disk_report.txt" "$S/vi_lab" "$S/.vimrc" \
         "$S/mission6_starter.sh" "$S/log_parser.sh" "$S/incident_report_part1.txt" \
         "$PFROOT/projects/hermes/nightly.sh" "$PFROOT/logs/app/nightly.log" "$PFROOT/configs/app.conf"
    { echo "## crontab"; crontab -l 2>&1; } > "$PKG/files/snapshot.txt"
else
    grab "$Q/answers_part2.txt" "$Q/warmup.txt" "$Q/cron_status.txt" "$Q/backup.sha256" "$Q/suid_list.txt" \
         "$Q/merger_decrypted.txt" "$Q/final_facts.txt" "$S/evidence/pf_evidence.sha256" \
         "$S/incident_report_final.txt" "$PFROOT/configs/app.conf"
    [ -f "$S/evidence/pf_evidence.tar.gz" ] && [ "$(stat -c %s "$S/evidence/pf_evidence.tar.gz")" -lt 2000000 ] && grab "$S/evidence/pf_evidence.tar.gz"
    {
      echo "## crontab";            crontab -l 2>&1
      echo "## /etc/cron.d";        ls -l /etc/cron.d 2>&1
      echo "## /etc/hosts";         cat /etc/hosts 2>&1
      echo "## sudo group";         getent group sudo
      echo "## SUID helper";        ls -l /usr/local/bin/pf-update-helper 2>&1
      echo "## listening ports";    ss -tuln 2>&1
      echo "## ps (top CPU)";       ps aux --sort=-%cpu 2>&1 | head -6
      echo "## hermes tree";        ls -lR "$PFROOT/projects/hermes" 2>&1
    } > "$PKG/files/snapshot.txt"
fi
[ -f "$S/.bash_history" ] && tail -n 400 "$S/.bash_history" > "$PKG/files/bash_history_tail.txt"

# ── 3. metadata ──────────────────────────────────────────────
. "$STATE/facts.env" 2>/dev/null
{
  echo "student_name=$NAME"
  echo "student_id=$SID"
  echo "part=$PART"
  echo "submitted=$(date -Is)"
  echo "quest_version=$QUEST_VERSION"
  echo "hostname=$(hostname)"
  echo "kernel=$(uname -r)"
  echo "setup=$(cat "$STATE/$PART.setup" 2>/dev/null)"
  echo "start_kind=$(sed -n 's/.*start=//p' "$STATE/part2.setup" 2>/dev/null)"
  echo "boss_started=$(cat "$STATE/$( [ "$PART" = part1 ] && echo boss1 || echo final ).started" 2>/dev/null)"
  echo "treasure_line=${TREASURE_LINE:-}"
  echo "lab_points=$LAB/$LABMAX"
  echo "manual_points_available=$MANMAX"
} > "$PKG/meta.txt"

# ── 4. sign + pack ───────────────────────────────────────────
echo "  [3/4] Signing..."
( cd "$PKG" && find . -type f ! -name MANIFEST.sha256 ! -name SIGNATURE | sort | xargs sha256sum > MANIFEST.sha256 )
hmac() {
    if command -v openssl &>/dev/null; then openssl dgst -sha256 -hmac "$COHORT_KEY" | awk '{print $NF}'
    else python3 -c 'import hmac,hashlib,sys; print(hmac.new(sys.argv[1].encode(), sys.stdin.buffer.read(), hashlib.sha256).hexdigest())' "$COHORT_KEY"; fi
}
cat "$PKG/MANIFEST.sha256" "$PKG/results.csv" "$PKG/meta.txt" | hmac > "$PKG/SIGNATURE"

echo "  [4/4] Packing..."
mkdir -p "$Q/submit"
OUT="$Q/submit/${SAFE_ID}_${PART}_${STAMP}.tar.gz"
tar -czf "$OUT" -C "$PKG" .
SHA=$(sha256sum "$OUT" | awk '{print $1}')
{
  echo "RECEIPT — Linux Quest v2 — $PART"
  echo "name:       $NAME"
  echo "id:         $SID"
  echo "submitted:  $(date -Is)"
  echo "archive:    $OUT"
  echo "sha256:     $SHA"
  echo "lab points: $LAB / $LABMAX"
} > "$Q/${PART}_receipt.txt"
rm -rf "$W"

echo ""
echo "  ✅ Done!  Upload THIS file to your course site:"
echo ""
echo "      $OUT"
echo ""
if [ "$MANMAX" -gt 0 ]; then echo "      lab points: $LAB / $LABMAX      (manual points are added by your instructor)"; else echo "      points: $LAB / $LABMAX"; fi
echo "      receipt:    $Q/${PART}_receipt.txt"
echo ""
if [ "$PART" = part1 ]; then
cat <<'EOF'
  ──────────────  END OF PART 1  ──────────────
  ✔ Take a VM SNAPSHOT now and name it "Part 1 complete".
  ✔ Keep ~/quest/part1_receipt.txt — Part 2 setup looks for it.
  See you in Part 2: Operations & Defense. 🐧
EOF
else
cat <<'EOF'
  ──────────────  END OF THE QUEST  ──────────────
  🐧 PenguinForge Certified Sysadmin — nicely done.
EOF
fi
echo ""
