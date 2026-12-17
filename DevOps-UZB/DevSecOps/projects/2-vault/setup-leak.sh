#!/usr/bin/env bash
# "Sizib chiqqan sir" bor git repozitoriy yaratadi: ./leaky-repo (3 ta commit).
set -euo pipefail
cd "$(dirname "$0")"
rm -rf leaky-repo && mkdir leaky-repo && cd leaky-repo
git init -q -b main
git config user.email dev@example.test && git config user.name dev
cat > app.py <<'EOF'
import os

def storage():
    return os.environ.get("S3_BUCKET", "shop-assets")
EOF
git add . && git commit -q -m "feat: storage helper"
cat > config.py <<'EOF'
# TODO: keyin env ga ko'chirish
AWS_ACCESS_KEY_ID = "AKIAQ3EXMPLR7ZK2N5VD"
AWS_SECRET_ACCESS_KEY = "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"
api_key = "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
EOF
git add . && git commit -q -m "wip: config"
echo "# shop" > README.md
git add . && git commit -q -m "docs: readme"
echo "leaky-repo tayyor: $(git log --oneline | wc -l | tr -d ' ') ta commit"
