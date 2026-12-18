#!/usr/bin/env bash
# Shu darsning barcha topshiriqlarini tekshiradi.
cd "$(dirname "$0")" || exit 1
rc=0
bash ./gitlab-part3-lab.sh --check G6 || rc=1
bash ./gitlab-part3-lab.sh --check G7 || rc=1
bash ./gitlab-part3-lab.sh --check G8 || rc=1
echo; [ $rc -eq 0 ] && echo "Hammasi ✓" || echo "Ba’zi topshiriqlar ✗ — ./<skript> --task ID / --hint ID"
exit $rc
