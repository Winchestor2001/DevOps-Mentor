#!/usr/bin/env bash
# Talaba yechimini README dagi qabul mezonlari boʻyicha tekshiradi.
# Ishlatish (loyiha papkasi ichida, `docker compose up -d` dan keyin):
#   ../check.sh 1     # Loyiha 1 (FastAPI + PostgreSQL), port 8000
#   ../check.sh 2     # Loyiha 2 (Node.js + Redis),      port 3000
set -u

case "${1:-}" in
  1) PORT=8000; DB=db;    DBPORT=5432 ;;
  2) PORT=3000; DB=cache; DBPORT=6379 ;;
  *) echo "Ishlatish: $0 <1|2>"; exit 2 ;;
esac
P="$1"
BASE="http://127.0.0.1:${PORT}"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS+1)); }
bad()  { echo "  ✗ $1"; FAIL=$((FAIL+1)); }
check() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }

CF=""
for f in compose.yaml compose.yml docker-compose.yaml docker-compose.yml; do [ -f "$f" ] && { CF="$f"; break; }; done
[ -n "$CF" ] || { echo "compose.yaml topilmadi (loyiha papkasidamisiz?)"; exit 2; }
CID=$(docker compose ps -q app 2>/dev/null)
[ -n "$CID" ] || { echo "app konteyneri ishlamayapti: avval 'docker compose up -d'"; exit 2; }

echo "Loyiha $P tekshiruvi"
check "Dockerfile bor"                         "[ -f Dockerfile ]"
check ".dockerignore bor"                      "[ -f .dockerignore ]"
check "app holati healthy"                     "[ \"\$(docker inspect -f '{{.State.Health.Status}}' $CID)\" = healthy ]"
check "GET /health → ok"                       "curl -fs $BASE/health | grep -q '\"ok\"'"
check "jarayon root emas"                      "[ \"\$(docker compose exec -T app id -u | tr -d '\r')\" != 0 ]"
check "app porti faqat 127.0.0.1 da"           "docker port $CID | grep -q '127.0.0.1:'  && ! docker port $CID | grep -q '0.0.0.0:'"
check "$DB servisi bor va porti hostda ochilmagan" "docker compose config --services | grep -qx '$DB' && [ -z \"\$(docker compose port $DB $DBPORT 2>/dev/null | sed 's/^:0\$//')\" ]"
check ".env .gitignore da"                     "grep -qs '^\.env\$' .gitignore ../.gitignore"
check "Dockerfile/compose da parol yoʻq"       "[ -f Dockerfile ] && ! grep -Eqi '(PASSWORD|PASSWD|SECRET)[\"'\\'']? *[:=] *[\"'\\'']?[^\$\"'\\'' ]|://[^:@/\$ ]+:[^@\$ ]+@' Dockerfile $CF"

if [ "$P" = 1 ]; then
  TXT="check-$$-$(date +%s)"
  check "POST /notes → 201" "[ \"\$(curl -s -o /dev/null -w '%{http_code}' -X POST -H 'content-type: application/json' -d '{\"text\":\"$TXT\"}' $BASE/notes)\" = 201 ]"
  check "GET /notes yangi qaydni qaytaradi" "curl -fs $BASE/notes | grep -q '$TXT'"
else
  A=$(curl -fs "$BASE/visits" | tr -dc '0-9'); B=$(curl -fs "$BASE/visits" | tr -dc '0-9')
  check "GET /visits har safar oshadi" "[ -n '$A' ] && [ -n '$B' ] && [ '$B' -gt '$A' ]"
  IMG=$(docker inspect -f '{{.Image}}' "$CID")
  SZ=$(docker image inspect "$IMG" -f '{{.Size}}')
  check "image < 200 MB" "[ '$SZ' -lt 200000000 ]"
  check "fayl tizimi faqat oʻqish"       "[ \"\$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' $CID)\" = true ]"
  check "cap_drop ALL"                   "docker inspect -f '{{.HostConfig.CapDrop}}' $CID | grep -q ALL"
  check "no-new-privileges"              "docker inspect -f '{{.HostConfig.SecurityOpt}}' $CID | grep -q no-new-privileges"
  check "xotira cheklovi"                "[ \"\$(docker inspect -f '{{.HostConfig.Memory}}' $CID)\" -gt 0 ]"
  check "CPU cheklovi"                   "[ \"\$(docker inspect -f '{{.HostConfig.NanoCpus}}' $CID)\" -gt 0 ]"
fi

echo; echo "Natija: $PASS ✓, $FAIL ✗"
if [ "$P" = 1 ]; then
  echo "Qoʻlda tekshiriladigan: 'docker compose down' + 'up -d' dan keyin qaydlar saqlanishi."
else
  echo "Qoʻlda tekshiriladigan: restartdan keyin hisoblagich saqlanishi, registry teglari (1.0.0/1.0.1) va rollback, skan."
fi
[ "$FAIL" -eq 0 ]
