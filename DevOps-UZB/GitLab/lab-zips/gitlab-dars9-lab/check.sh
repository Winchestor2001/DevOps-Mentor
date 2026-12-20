#!/usr/bin/env bash
# Shu darsning barcha topshiriqlarini tekshiradi.
cd "$(dirname "$0")" || exit 1
rc=0
bash ./gitlab-part5-lab.sh --check G15 || rc=1
bash ./gitlab-part5-lab.sh --check G16 || rc=1
bash ./gitlab-part5-lab.sh --check G17 || rc=1
echo; [ $rc -eq 0 ] && echo "Hammasi ✓" || echo "Ba’zi topshiriqlar ✗ — ./<skript> --task ID / --hint ID"
exit $rc
