#!/usr/bin/env bash
# IaC gate (P6): tanlangan xavfsizlik tekshiruvlaridan biri yiqilsa chiqish kodi 1.
# Ishlatish: ./iac-gate.sh [papka]     (standart: terraform)
set -u
cd "$(dirname "$0")"
DIR="${1:-terraform}"
CHECKS="CKV_AWS_24,CKV_AWS_20,CKV_AWS_16,CKV_AWS_17,CKV2_AWS_6,CKV_AWS_382"

# TODO: checkov ni $DIR da $CHECKS tekshiruvlari bilan ishga tushiring (docker compose run --rm -T checkov ...);
#       checkov ning chiqish kodi skriptning chiqish kodi bo'lsin.
exit 0
