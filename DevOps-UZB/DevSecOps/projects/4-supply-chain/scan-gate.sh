#!/usr/bin/env bash
# Image gate (T4): HIGH yoki CRITICAL (tuzatilgan) zaiflik bo'lsa chiqish kodi 1.
# Ishlatish: ./scan-gate.sh shop:2.0
set -u
cd "$(dirname "$0")"
IMAGE="${1:?image nomi kerak, masalan shop:2.0}"

# TODO: trivy image ni --severity HIGH,CRITICAL, --ignore-unfixed va --exit-code 1 bilan $IMAGE da ishga tushiring;
#       natijaning chiqish kodi skriptning chiqish kodi bo'lsin.
exit 0
