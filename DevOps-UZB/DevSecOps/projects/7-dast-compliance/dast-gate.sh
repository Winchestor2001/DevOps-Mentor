#!/usr/bin/env bash
# DAST gate (D4): ZAP baseline FAIL qoidasi topsa chiqish kodi 1.
# Ishlatish: ./dast-gate.sh [URL]     (standart: http://app:8000 — compose tarmog'i ichidagi manzil)
set -u
cd "$(dirname "$0")"
URL="${1:-http://app:8000}"

# TODO: zap-baseline.py ni $URL ga ishga tushiring:
#   docker compose run --rm -T zap zap-baseline.py -t "$URL" -c zap.conf -I -m 1
#   -c zap.conf : qaysi qoida FAIL/WARN/IGNORE  ·  -I : faqat FAIL chiqish kodini buzsin
#   ZAP ning chiqish kodi skriptning chiqish kodi bo'lsin.
exit 0
