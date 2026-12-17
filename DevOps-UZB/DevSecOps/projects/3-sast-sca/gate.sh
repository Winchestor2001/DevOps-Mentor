#!/usr/bin/env bash
# Quality gate (A6): xavfsizlik tekshiruvlaridan biri topilma bersa — chiqish kodi 1.
# Ishlatish: ./gate.sh [papka]     (standart: app)
set -u
cd "$(dirname "$0")"
DIR="${1:-app}"
fail=0

# TODO 1: semgrep ni rules/ qoidalari bilan $DIR da ishga tushiring; topilma bo'lsa fail=1 qiling
# TODO 2: pip-audit ni $DIR/requirements.txt da ishga tushiring; zaiflik bo'lsa fail=1 qiling

exit "$fail"
