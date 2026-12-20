#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · GitLab · Dars 7 — prod VM ni ikki slotga oʻtkazish
#  Prod VM da ishga tushiring:  sudo bash prod-setup.sh
#  Oldin OʻQING — bu fayl Dars 7 slaydlaridagi (4–5) buyruqlarning yigʻindisi.
#
#  Nima qiladi:
#   1. nginx oʻrnatadi (agar yoʻq boʻlsa)
#   2. Dars 6 dagi hello.service ni toʻxtatadi (:8000 ni nginx egallaydi)
#   3. hello@.service — shablon birligi (slotlar: blue = 8001, green = 8002)
#   4. /opt/hello/slots/{blue,green}, /opt/hello/active, /opt/hello/upstream.conf
#   5. nginx konfigi (:8000 → upstream hello), sudoers — 4 ta aniq buyruq
#  Birinchi deploy (v1.1.0) dan oldin :8000 javob bermaydi — bu normal.
#  Qayta ishga tushirish xavfsiz (idempotent), slotlardagi reliz fayllariga tegmaydi.
# =====================================================================
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "root huquqi kerak: sudo bash $0"; exit 1; }
id deploy >/dev/null 2>&1 || { echo "deploy foydalanuvchisi yoʻq — avval Dars 6 (G7) prod VM tayyorlash"; exit 1; }
id hello  >/dev/null 2>&1 || { echo "hello foydalanuvchisi yoʻq — avval Dars 6 (G7) prod VM tayyorlash"; exit 1; }

echo "[1/5] nginx"
if ! command -v nginx >/dev/null; then
  apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nginx
fi
rm -f /etc/nginx/sites-enabled/default      # standart :80 sayti kerak emas

echo "[2/5] eski hello.service (Dars 6)"
systemctl disable --now hello 2>/dev/null || true

echo "[3/5] hello@.service (shablon: %i = slot nomi)"
cat > /etc/systemd/system/hello@.service <<'UNIT'
[Unit]
Description=FBA hello (%i slot)
After=network.target
[Service]
User=hello
WorkingDirectory=/opt/hello/slots/%i
EnvironmentFile=/opt/hello/slots/%i/hello.env
Environment=HOST=127.0.0.1
ExecStart=/usr/bin/python3 -m app.server
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable hello@blue hello@green >/dev/null 2>&1   # ishga tushirishni birinchi deploy qiladi

echo "[4/5] papkalar va boshlangʻich holat"
mkdir -p /opt/hello/slots/blue /opt/hello/slots/green
chown deploy: /opt/hello /opt/hello/slots /opt/hello/slots/blue /opt/hello/slots/green
[[ -f /opt/hello/active ]] || echo green > /opt/hello/active   # birinchi deploy blue (8001) ga tushadi
if [[ ! -f /opt/hello/upstream.conf ]]; then
  cat > /opt/hello/upstream.conf <<'UP'
upstream hello {
    server 127.0.0.1:8001 down;
    server 127.0.0.1:8002 weight=100;
}
UP
fi
chown deploy: /opt/hello/active /opt/hello/upstream.conf
chmod 644 /opt/hello/active /opt/hello/upstream.conf

echo "[5/5] nginx konfigi va sudoers"
cat > /etc/nginx/conf.d/hello.conf <<'NGX'
include /opt/hello/upstream.conf;
server {
    listen 8000;
    location / {
        proxy_pass http://hello;
        add_header X-Upstream $upstream_addr always;
    }
}
NGX
cat > /etc/sudoers.d/hello <<'SUDO'
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart hello@blue, /usr/bin/systemctl restart hello@green, /usr/sbin/nginx -t, /usr/bin/systemctl reload nginx
SUDO
chmod 440 /etc/sudoers.d/hello
visudo -c >/dev/null
nginx -t
systemctl enable nginx >/dev/null 2>&1
systemctl reload nginx 2>/dev/null || systemctl restart nginx

echo
echo "Tayyor. Holat: active=$(cat /opt/hello/active); slotlar boʻsh — birinchi deploy: git tag v1.1.0 && git push origin v1.1.0"
echo "Tekshiruv:  sudo nginx -t   ·   systemctl status nginx   ·   cat /opt/hello/upstream.conf"
