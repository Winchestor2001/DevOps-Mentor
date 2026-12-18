#!/usr/bin/env bash
# Shu darsning barcha topshiriqlarini tekshiradi.
cd "$(dirname "$0")" || exit 1
rc=0
bash ./gitlab-part2-lab.sh --check C5 || rc=1
bash ./gitlab-part2-lab.sh --check C6 || rc=1
bash ./gitlab-part2-lab.sh --check C7 || rc=1
bash ./gitlab-part2-lab.sh --check C8 || rc=1
bash ./gitlab-part2-lab.sh --check C9 || rc=1
bash ./gitlab-part3-lab.sh --check G3 || rc=1
bash ./gitlab-part3-lab.sh --check G4 || rc=1
bash ./gitlab-part3-lab.sh --check G5 || rc=1
echo; [ $rc -eq 0 ] && echo "Hammasi ✓" || echo "Ba’zi topshiriqlar ✗ — ./<skript> --task ID / --hint ID"
exit $rc
