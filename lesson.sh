#!/bin/bash
# lesson N      show mission N of your guide      (lesson 1 ... lesson 11)
# lesson boss1  Part 1 boss        lesson final  Part 2 boss        lesson  = list
T="${QUEST_TOOLS:-$HOME/tools}"; [ -d "$T" ] || T=/home/student/tools
shopt -s nullglob; G=("$T"/STUDENT_GUIDE_PART*.md)
[ ${#G[@]} -gt 0 ] || { echo "No guide found in $T. Ask your instructor."; exit 1; }
page() { if [ -t 1 ]; then ${PAGER:-less -R}; else cat; fi; }

if [ -z "${1:-}" ]; then
    echo ""; echo "  Your missions:"; echo ""
    for f in "${G[@]}"; do grep -hE '^# (🎯|🏆) ' "$f" | sed -E 's/^# (🎯|🏆) /    /'; done
    echo ""; echo "  Read one with:  lesson 1   (e.g. lesson 3, or lesson boss1)"; echo ""; exit 0
fi
case "$1" in
  boss1) PFX="# 🏆 BOSS 1" ;;
  final) PFX="# 🏆 FINAL BOSS" ;;
  [0-9]|[0-9][0-9]) PFX="# 🎯 MISSION $1 " ;;
  *) echo "Usage: lesson N | lesson boss1 | lesson final"; exit 1 ;;
esac
for f in "${G[@]}"; do
    out=$(awk -v p="$PFX" 'index($0,p)==1{on=1; print; next}
         on && (index($0,"# 🎯")==1 || index($0,"# 🏆")==1 || index($0,"# 📊")==1 || index($0,"# 🏁")==1){exit}
         on{print}' "$f")
    if [ -n "$out" ]; then touch "$HOME/.quest_welcomed_$(basename "$f" .md | sed 's/.*PART/part/')" 2>/dev/null; printf '%s\n' "$out" | page; exit 0; fi
done
echo "That lesson isn't in your guide yet."; exit 1
