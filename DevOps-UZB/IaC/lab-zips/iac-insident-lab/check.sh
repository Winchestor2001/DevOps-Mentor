#!/usr/bin/env bash
# Shu darsning barcha topshiriqlarini tekshiradi.
cd "$(dirname "$0")" || exit 1
rc=0
bash ./iac-insident-lab.sh --check INC1 || rc=1
bash ./iac-insident-lab.sh --check INC2 || rc=1
bash ./iac-insident-lab.sh --check INC3 || rc=1
bash ./iac-insident-lab.sh --check INC4 || rc=1
bash ./iac-insident-lab.sh --check INC5 || rc=1
bash ./iac-insident-lab.sh --check INC6 || rc=1
bash ./iac-insident-lab.sh --check INC7 || rc=1
bash ./iac-insident-lab.sh --check INC8 || rc=1
echo; [ $rc -eq 0 ] && echo "Hammasi ✓" || echo "Ba’zi topshiriqlar ✗ — ./<skript> --task ID / --hint ID"
exit $rc
