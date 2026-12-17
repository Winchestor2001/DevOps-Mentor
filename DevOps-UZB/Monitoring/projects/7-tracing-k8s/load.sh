#!/usr/bin/env bash
# Trafik: 50 ta GET /products + 30 ta POST /checkout (payments har 10-chisida xato beradi).
set -u
BASE="${1:-http://127.0.0.1:8000}"
for i in $(seq 1 50); do curl -s -o /dev/null "$BASE/products"; done
for i in $(seq 1 30); do curl -s -o /dev/null -X POST "$BASE/checkout"; done
echo "tayyor: 80 ta so'rov yuborildi"
