#!/usr/bin/env bash
# Har N-xxx papkadan zip yig'adi (macOS metadata siz). Ishlatish: ./build-zips.sh
set -euo pipefail
cd "$(dirname "$0")"
for d in [0-9]*/ incident/; do
  [[ -d "$d" ]] || continue
  d="${d%/}"; rm -f "$d.zip"
  zip -qr -X "$d.zip" "$d" -x '*/.DS_Store' '*/__pycache__/*' '*/.venv/*'
  echo "$d.zip  $(du -h "$d.zip" | cut -f1)"
done
