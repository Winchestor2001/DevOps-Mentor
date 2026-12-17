#!/usr/bin/env bash
# Trafik generatori: 300 ta GET /products + 100 ta POST /checkout (har 10-chisi xato beradi).
set -u
BASE="${1:-http://127.0.0.1:8000}"
for i in $(seq 1 300); do curl -s -o /dev/null "$BASE/products"; done
for i in $(seq 1 100); do curl -s -o /dev/null -X POST "$BASE/checkout"; done
echo "tayyor: 400 ta so'rov yuborildi"
