#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · MODUL INSIDENTI — zaif shop-api va uning quvuri (I1–I10)
#  Foydalanish:
#    ./incident.sh --setup                  muhitni tekshirish
#    ./incident.sh --task I1 | --hint I1    topshiriq / yo'naltiruvchi maslahat (javob emas)
#    ./incident.sh --check I1 | --check all
#    ./incident.sh --lang latn|cyrl
#  Loyiha: incident.zip ni  unzip incident.zip -d ~/devsecops-lab  bilan oching; zip ichida incident.sh ham bor.
#  Tartib erkin. Kodni tuzatgach:  docker compose up -d --build --wait
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/incident}"
BASE="${BASE:-http://127.0.0.1:8000}"
LAB_LANG="${LAB_LANG:-latn}"
CORE="CKV_AWS_24,CKV_AWS_20,CKV_AWS_16,CKV_AWS_17,CKV2_AWS_6"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
app_up() { curl -s -m 5 -o /dev/null -w '%{http_code}' "$BASE/health" 2>/dev/null | grep -q 200; }

# http METHOD PATH [TOKEN] [JSON] -> HTTP_CODE, HTTP_BODY
http() {
  local m="$1" p="$2" t="${3:-}" d="${4:-}" out
  local args=(-s -m 8 -w $'\n%{http_code}' -X "$m" "$BASE$p")
  [[ -n "$t" ]] && args+=(-H "Authorization: Bearer $t")
  [[ -n "$d" ]] && args+=(-H 'content-type: application/json' -d "$d")
  out=$(curl "${args[@]}" 2>/dev/null) || out=$'\n000'
  HTTP_CODE="${out##*$'\n'}"; HTTP_BODY="${out%$'\n'*}"
}
login() { # user pass -> token
  http POST /login "" "{\"username\":\"$1\",\"password\":\"$2\"}"
  python3 -I -c 'import sys,json
try: print(json.loads(sys.argv[1]).get("token",""))
except Exception: print("")' "$HTTP_BODY"
}
jlen() { python3 -I -c 'import sys,json
try:
    v=json.loads(sys.argv[1]); print(len(v) if isinstance(v,list) else -1)
except Exception: print(-1)' "$1"; }
dbq() { (cd "$LAB_DIR" && docker compose exec -T app python -I -c "import sqlite3,sys;c=sqlite3.connect('/tmp/shop.db');print(c.execute(sys.argv[1]).fetchone()[0])" "$1" 2>/dev/null); }
hdrs() { HDRS=$(curl -s -m 8 -D - -o /dev/null "$BASE$1" 2>/dev/null | tr -d '\r' | tr 'A-Z' 'a-z'); }
hval() { grep -m1 "^$1:" <<<"$HDRS" | cut -d: -f2- | sed 's/^ *//'; }
check_headers_on() {
  local path="$1" v
  hdrs "$path"
  [[ -n "$HDRS" ]] || { echo "$path: javob yo'q"; return 1; }
  v=$(hval content-security-policy);   [[ "$v" == *default-src* && "$v" == *frame-ancestors* && "$v" == *form-action* && "$v" == *base-uri* ]] || { echo "$path: Content-Security-Policy yo'q yoki to'liq emas (default-src, frame-ancestors, form-action, base-uri kerak)"; return 1; }
  v=$(hval x-content-type-options);    [[ "$v" == nosniff ]] || { echo "$path: X-Content-Type-Options: nosniff yo'q"; return 1; }
  v=$(hval x-frame-options);           [[ "$v" == deny || "$v" == sameorigin ]] || { echo "$path: X-Frame-Options (DENY/SAMEORIGIN) yo'q"; return 1; }
  v=$(hval strict-transport-security | grep -o 'max-age=[0-9]*' | cut -d= -f2); [[ -n "$v" && "$v" -ge 15552000 ]] || { echo "$path: Strict-Transport-Security max-age ≥ 15552000 yo'q"; return 1; }
  v=$(hval permissions-policy);        [[ -n "$v" ]] || { echo "$path: Permissions-Policy yo'q"; return 1; }
  v=$(hval cache-control);             [[ "$v" == *no-store* ]] || { echo "$path: Cache-Control: no-store yo'q"; return 1; }
  return 0
}
# tuzatish versiyasi bor zaif paketlar soni (tuzatmasi hali yo'q zaiflik hisobga olinmaydi)
nvuln() { python3 -I -c 'import sys,json
try: print(sum(1 for d in json.load(sys.stdin)["dependencies"] if any(v.get("fix_versions") for v in d.get("vulns", []))))
except Exception: print(-1)'; }
ck() {
  dc run --rm -T checkov -d "$1" ${2:+--check "$2"} --quiet -o json 2>/dev/null | python3 -I -c 'import sys,json
try:
    d=json.load(sys.stdin)
    if isinstance(d,list): d=[x for x in d if x.get("check_type")=="terraform"][0]
    s=d["summary"]; print(s["passed"],s["failed"],s["skipped"])
except Exception: print("-1 -1 -1")'
}
conf() { dc run --rm -T conftest test --policy policy "$1" 2>&1; }

do_setup() {
  head1 "DevSecOps · modul insidenti — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip incident.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip incident.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    I1) pick "SQL injection: app/main.py dagi /products so'rovini parametrlangan (?) qiling. Oddiy qidiruv (name=Laptop) ishlashda qolsin." \
             "SQL injection: app/main.py даги /products сўровини параметрланган (?) қилинг. Оддий қидирув (name=Laptop) ишлашда қолсин." ;;
    I2) pick "Kirish nazorati: foydalanuvchi faqat O'Z buyurtmasini ko'rsin (boshqasiniki — 403 yoki 404) va /admin/users faqat role=admin uchun bo'lsin (oddiy foydalanuvchiga 403)." \
             "Кириш назорати: фойдаланувчи фақат ЎЗ буюртмасини кўрсин (бошқасиники — 403 ёки 404) ва /admin/users фақат role=admin учун бўлсин (оддий фойдаланувчига 403)." ;;
    I3) pick "Parol xeshlash: md5 o'rniga tuzli (salt) va sekin xesh. Bir xil parolli ikki foydalanuvchida xesh turlicha bo'lsin; login ishlasin." \
             "Парол хешлаш: md5 ўрнига тузли (salt) ва секин хеш. Бир хил паролли икки фойдаланувчида хеш турлича бўлсин; login ишласин." ;;
    I4) pick "Kodda sir: app/ dagi to'lov kaliti gitleaks topadi. Uni koddan olib tashlang va muhit o'zgaruvchisidan o'qing (compose.yaml da PAYMENT_API_KEY bor). Ilova ishlashda qolsin." \
             "Кодда сир: app/ даги тўлов калити gitleaks топади. Уни коддан олиб ташланг ва муҳит ўзгарувчисидан ўқинг (compose.yaml да PAYMENT_API_KEY бор). Илова ишлашда қолсин." ;;
    I5) pick "Zaif kutubxonalar: app/requirements.txt da pip-audit zaiflik topyapti. Paketlarni o'chirmasdan, versiyalarini yangilang (== bilan) — zaiflik qolmasin." \
             "Заиф кутубхоналар: app/requirements.txt да pip-audit заифлик топяпти. Пакетларни ўчирмасдан, версияларини янгиланг (== билан) — заифлик қолмасин." ;;
    I6) pick "Dockerfile: docker/Dockerfile trivy config bilan MEDIUM+ topilma beryapti. Tuzating; image yig'ilishda va ilova ishlashda qolsin." \
             "Dockerfile: docker/Dockerfile trivy config билан MEDIUM+ топилма беряпти. Тузатинг; image йиғилишда ва илова ишлашда қолсин." ;;
    I7) pick "Terraform: terraform/main.tf da 5 ta xavfsizlik tekshiruvi (CKV_AWS_24, _20, _16, _17, CKV2_AWS_6) yiqilyapti. Hammasi o'tsin — skip emas, tuzatish." \
             "Terraform: terraform/main.tf да 5 та хавфсизлик текширув (CKV_AWS_24, _20, _16, _17, CKV2_AWS_6) йиқиляпти. Ҳаммаси ўтсин — skip эмас, тузатиш." ;;
    I8) pick "Kubernetes manifest: k8s/deploy.yaml policy/k8s.rego (conftest) dan o'tmayapti. Siyosatni emas, manifestni tuzating — hamma qoida o'tsin." \
             "Kubernetes manifest: k8s/deploy.yaml policy/k8s.rego (conftest) дан ўтмаяпти. Сиёсатни эмас, манифестни тузатинг — ҳамма қоида ўтсин." ;;
    I9) pick "Sarlavhalar: ilovaning har javobiga (/, /health, 404 ham) 6 ta xavfsizlik sarlavhasi qo'shilsin: CSP (default-src, frame-ancestors, form-action, base-uri), nosniff, X-Frame-Options, HSTS (≥ 15552000), Permissions-Policy, Cache-Control: no-store." \
             "Сарлавҳалар: илованинг ҳар жавобига (/, /health, 404 ҳам) 6 та хавфсизлик сарлавҳаси қўшилсин: CSP (default-src, frame-ancestors, form-action, base-uri), nosniff, X-Frame-Options, HSTS (≥ 15552000), Permissions-Policy, Cache-Control: no-store." ;;
    I10) pick "Audit va sir: ilova loginda parolni logga yozyapti. Buni to'xtating va audit trail qo'shing: stdout ga JSON qatorlar (ts, event, user, ip, outcome) — login_ok, login_fail, order_created, admin_denied. Logda parol yoki token bo'lmasin. user — foydalanuvchi nomi (alice). admin_denied hodisasi uchun I2 (403) ham bajarilgan bo'lishi kerak." \
              "Аудит ва сир: илова логинда паролни логга ёзяпти. Буни тўхтатинг ва audit trail қўшинг: stdout га JSON қаторлар (ts, event, user, ip, outcome) — login_ok, login_fail, order_created, admin_denied. Логда парол ёки токен бўлмасин. user — фойдаланувчи номи (alice). admin_denied ҳодисаси учун I2 (403) ҳам бажарилган бўлиши керак." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    I1) echo "f-string o'rniga: db.execute(\"... WHERE name = ?\", (name,))" ;;
    I2) echo "get_order: qator user_id si current_user() id siga teng bo'lsin, aks holda 404; admin_users: user[\"role\"] ni tekshiring → 403" ;;
    I3) echo "salt = secrets.token_hex(16); hashlib.pbkdf2_hmac('sha256', ...) ; saqlang: salt\$xesh; verify da qayta hisoblang (hmac.compare_digest)" ;;
    I4) echo "docker compose run --rm gitleaks detect --no-git --source /src/app; os.environ.get(\"PAYMENT_API_KEY\", \"\")" ;;
    I5) echo "docker compose run --rm audit -r app/requirements.txt --no-deps --disable-pip — fix_versions ustuniga qarang" ;;
    I6) echo "docker compose run --rm trivy config docker — apt-get qatori va foydalanuvchi (USER) haqida nima deydi?" ;;
    I7) echo "docker compose run --rm checkov -d terraform --check $CORE — S3 ACL, SG 22-port, RDS (ochiq, shifrlash...)" ;;
    I8) echo "docker compose run --rm conftest test --policy policy k8s/deploy.yaml — har FAIL qatorini manifestda tuzating" ;;
    I9) echo "@app.middleware(\"http\") async def headers(request, call_next): resp = await call_next(request); resp.headers[...] = ...; return resp" ;;
    I10) echo "audit(event, user, outcome, ip) — print(json.dumps({...}), flush=True); login(), create_order(), admin_users() da chaqiring; print(... password ...) ni olib tashlang" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" t1 t2 ta v r p f s n inj h1 h2 md msg log mark
  case "$id" in
    I1) app_up || { bad "I1 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; }
        http GET "/products?name=Laptop"; v=$(jlen "$HTTP_BODY")
        [[ "$v" == "1" ]] || { bad "I1 — oddiy qidiruv (name=Laptop) 1 ta natija qaytarishi kerak (hozir: $v)"; return 1; }
        inj=$(curl -s -m 8 -G "$BASE/products" --data-urlencode "name=' OR '1'='1")
        v=$(jlen "$inj"); if [[ "$v" == "0" ]]; then ok "I1 — SQL injection to'xtatildi, oddiy qidiruv ishlaydi"; else bad "I1 — injection hamon ishlayapti (qaytgan: $v)"; return 1; fi ;;
    I2) app_up || { bad "I2 — ilova ishlamayapti"; return 1; }
        t1=$(login alice alice-pass-1); ta=$(login admin admin-pass-3); [[ -n "$t1" && -n "$ta" ]] || { bad "I2 — login ishlamayapti"; return 1; }
        http GET /orders/1 "$t1"; [[ "$HTTP_CODE" == "200" ]] || { bad "I2 — alice o'z buyurtmasini (1) ko'ra olmayapti (kod $HTTP_CODE)"; return 1; }
        http GET /orders/2 "$t1"; [[ "$HTTP_CODE" == "403" || "$HTTP_CODE" == "404" ]] || { bad "I2 — alice bob ning buyurtmasini ko'ryapti (kod $HTTP_CODE)"; return 1; }
        http GET /admin/users "$ta"; [[ "$HTTP_CODE" == "200" ]] || { bad "I2 — admin o'zi ham kira olmayapti (kod $HTTP_CODE)"; return 1; }
        http GET /admin/users "$t1"; if [[ "$HTTP_CODE" == "403" ]]; then ok "I2 — o'zinikiga kirish bor, boshqaniki va /admin/users oddiy foydalanuvchiga yopiq"; else bad "I2 — /admin/users oddiy foydalanuvchi uchun kod $HTTP_CODE (403 kutilgan)"; return 1; fi ;;
    I3) app_up || { bad "I3 — ilova ishlamayapti"; return 1; }
        http POST /register "" '{"username":"carol","password":"Same-Pass-9"}'; http POST /register "" '{"username":"dave","password":"Same-Pass-9"}'
        h1=$(dbq "select pw from users where username='carol'"); h2=$(dbq "select pw from users where username='dave'")
        md=$(python3 -I -c 'import hashlib;print(hashlib.md5(b"Same-Pass-9").hexdigest())')
        [[ -n "$h1" && -n "$h2" ]] || { bad "I3 — bazadan xesh o'qib bo'lmadi (/register ishlayaptimi? ilova qayta yig'ilganmi?)"; return 1; }
        if [[ "$h1" == "$md" || "$h2" == "$md" || "${#h1}" -le 32 ]]; then bad "I3 — parol hamon oddiy md5 (yoki juda qisqa xesh)"; return 1; fi
        if [[ "$h1" == "$h2" ]]; then bad "I3 — bir xil parol = bir xil xesh: salt yo'q"; return 1; fi
        t1=$(login carol "Same-Pass-9"); [[ -n "$t1" ]] || { bad "I3 — yangi xesh bilan login ishlamayapti"; return 1; }
        t2=$(login alice alice-pass-1); [[ -n "$t2" ]] && ok "I3 — tuzli xesh, login ishlaydi" || { bad "I3 — alice (seed) login qila olmayapti"; return 1; } ;;
    I4) dc run --rm -T gitleaks detect --no-git --source /src/app --no-banner >/dev/null 2>&1; v=$?
        (( v == 0 )) || { bad "I4 — gitleaks app/ da hamon sir topyapti (chiqish kodi $v)"; return 1; }
        ls "$LAB_DIR"/app/.gitleaks* >/dev/null 2>&1 && { bad "I4 — app/ da gitleaks sozlama fayli bor: sirni yashirmang, olib tashlang"; return 1; }
        grep -vE '^[[:space:]]*#' "$LAB_DIR/app/settings.py" 2>/dev/null | grep -qE 'os\.environ|getenv' || { bad "I4 — app/settings.py kalitni muhit o'zgaruvchisidan o'qimayapti (os.environ / os.getenv)"; return 1; }
        app_up && ok "I4 — koddan sir olib tashlandi (gitleaks toza), kalit muhitdan o'qiladi, ilova ishlaydi" || { bad "I4 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; } ;;
    I5) for p in fastapi uvicorn requests urllib3 jinja2 python-multipart; do grep -qiE "^$p==" "$LAB_DIR/app/requirements.txt" 2>/dev/null || { bad "I5 — $p == bilan requirements.txt da yo'q (o'chirmang, yangilang)"; return 1; }; done
        dc build -q audit >/dev/null 2>&1
        n=$(dc run --rm -T audit -r app/requirements.txt --no-deps --disable-pip -f json 2>/dev/null | nvuln)
        (( n >= 0 )) || { bad "I5 — pip-audit ishlamadi (internet bormi? versiyalar == bilan yozilganmi?)"; return 1; }
        if [[ "$n" == "0" ]]; then ok "I5 — zaif paket yo'q"; else bad "I5 — hali $n ta zaif paket bor"; return 1; fi ;;
    I6) [[ -f "$LAB_DIR/docker/Dockerfile" ]] || { bad "I6 — docker/Dockerfile yo'q"; return 1; }
        dc run --rm -T trivy config --severity MEDIUM,HIGH,CRITICAL --exit-code 5 -q docker >/dev/null 2>&1; v=$?
        (( v == 0 )) || { if (( v == 5 )); then bad "I6 — trivy config hamon MEDIUM+ topilma beryapti"; else bad "I6 — trivy ishlamadi (internet? docker?) — kod $v"; fi; return 1; }
        dc build -q app >/dev/null 2>&1 || { bad "I6 — image yig'ilmayapti (docker compose build app)"; return 1; }
        app_up && ok "I6 — Dockerfile: MEDIUM+ topilma yo'q, image yig'iladi" || { bad "I6 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; } ;;
    I7) r=$(ck terraform "$CORE"); read -r p f s <<<"$r"
        (( p >= 0 )) || { bad "I7 — checkov ishlamadi (docker, internet?)"; return 1; }
        if (( f == 0 && s == 0 && p >= 5 )); then ok "I7 — 5 ta xavfsizlik tekshiruvi o'tadi (passed $p, skip yo'q)"; else bad "I7 — failed $f, skipped $s (5 ta tekshiruv passed bo'lishi kerak; skip emas, tuzatish)"; return 1; fi ;;
    I8) [[ -f "$LAB_DIR/k8s/deploy.yaml" ]] || { bad "I8 — k8s/deploy.yaml yo'q"; return 1; }
        (( $(grep -c '^deny contains' "$LAB_DIR/policy/k8s.rego" 2>/dev/null) >= 5 )) || { bad "I8 — policy/k8s.rego o'zgartirilgan (qoidalar kamaygan): siyosatni emas, manifestni tuzating"; return 1; }
        grep -q 'kind: Deployment' "$LAB_DIR/k8s/deploy.yaml" || { bad "I8 — k8s/deploy.yaml Deployment bo'lib qolishi kerak"; return 1; }
        grep -qE 'image: *[^ ]+:[^ ]+' "$LAB_DIR/k8s/deploy.yaml" && grep -q 'limits:' "$LAB_DIR/k8s/deploy.yaml" && grep -q 'runAsNonRoot: true' "$LAB_DIR/k8s/deploy.yaml" && grep -q 'team:' "$LAB_DIR/k8s/deploy.yaml" \
          || { bad "I8 — manifestda image (tag bilan), resources.limits, labels.team va runAsNonRoot: true bo'lishi kerak (o'chirib tashlamang)"; return 1; }
        r=$(conf k8s/deploy.yaml); f=$(grep -c 'FAIL' <<<"$r"); n=$(grep -oE '[0-9]+ passed' <<<"$r" | grep -oE '[0-9]+' | head -1)
        if (( f == 0 && ${n:-0} >= 4 )); then ok "I8 — manifest hamma siyosat qoidasidan o'tadi"; else bad "I8 — conftest: $f ta FAIL (docker compose run --rm conftest test --policy policy k8s/deploy.yaml)"; return 1; fi ;;
    I9) app_up || { bad "I9 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; }
        for p in / /health /nope; do msg=$(check_headers_on "$p") || { bad "I9 — $msg"; return 1; }; done
        t1=$(login alice alice-pass-1); http GET "/products?name=Laptop"
        if [[ -n "$t1" && "$HTTP_CODE" == "200" ]]; then ok "I9 — 6 ta sarlavha barcha javoblarda (/, /health, 404), ilova ishlaydi"; else bad "I9 — sarlavhalar bor, lekin ilova buzilgan (login/products)"; return 1; fi ;;
    I10) app_up || { bad "I10 — ilova ishlamayapti"; return 1; }
        mark="auditcheck$RANDOM"
        http POST /login "" "{\"username\":\"alice\",\"password\":\"wrong-$mark\"}"
        t1=$(login alice alice-pass-1); [[ -n "$t1" ]] || { bad "I10 — alice login qila olmayapti"; return 1; }
        http POST /orders "$t1" '{"product_id":2,"quantity":1}'
        http GET /admin/users "$t1"
        sleep 1
        log=$(dc logs --no-log-prefix --tail 400 app 2>/dev/null)
        msg=$(python3 -I -c '
import sys, json
need = {"login_ok", "login_fail", "order_created", "admin_denied"}
got, bad_fields = set(), False
raw = sys.stdin.read()
for line in raw.splitlines():
    line = line.strip()
    if not line.startswith("{"): continue
    try: e = json.loads(line)
    except Exception: continue
    if not isinstance(e, dict) or "event" not in e: continue
    if not all(k in e for k in ("ts", "event", "user", "ip", "outcome")): bad_fields = True; continue
    if e["event"] in need and e["user"] == "alice": got.add(e["event"])
if any(x in raw for x in ("alice-pass-1", "wrong-" + sys.argv[1], sys.argv[2])): print("LEAK"); sys.exit(1)
if bad_fields: print("FIELDS"); sys.exit(1)
miss = need - got
if miss: print("MISSING " + ",".join(sorted(miss))); sys.exit(1)
' "$mark" "$t1" <<<"$log" 2>&1); v=$?
        if [[ $v -eq 0 ]]; then ok "I10 — audit hodisalari JSON da: login_ok, login_fail, order_created, admin_denied; sir yo'q"
        elif [[ "$msg" == FIELDS* ]]; then bad "I10 — har audit qatorida ts, event, user, ip, outcome maydonlari bo'lishi kerak"
        elif [[ "$msg" == LEAK* ]]; then bad "I10 — logda parol yoki token bor (logga sir yozilmaydi)"
        else bad "I10 — logda yetishmaydi: ${msg#MISSING } (docker compose logs app ni ko'ring; user=alice)"; fi
        [[ $v -eq 0 ]] ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · modul insidenti — tekshiruv"; for id in I1 I2 I3 I4 I5 I6 I7 I8 I9 I10; do check_one "$id" || fail=1; done
  else check_one "$1" || fail=1; fi
  return $fail
}

ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LAB_LANG="${2:-latn}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    --setup) ACTION=setup; shift ;;
    --task|--hint|--check) ACTION="${1#--}"; ARG="${2:-}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    -h|--help) sed -n 2,11p "$0"; exit 0 ;;
    *) echo "noma'lum flag: $1"; exit 2 ;;
  esac
done
case "$ACTION" in
  setup) do_setup ;;
  task)  task_text "$ARG" || { echo "I1..I10"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "I1..I10"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
