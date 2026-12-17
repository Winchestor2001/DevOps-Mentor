#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 7-dars lab — DAST (ZAP), xavfsizlik sarlavhalari, audit trail, compliance (D1–D6)
#  Foydalanish:
#    ./devsecops-part7-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/7-dast-compliance)
#    ./devsecops-part7-lab.sh --task D1 | --hint D1
#    ./devsecops-part7-lab.sh --check D1 | --check all
#    ./devsecops-part7-lab.sh --lang latn|cyrl
#  Loyiha: 7-dast-compliance.zip ni  unzip 7-dast-compliance.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Muhim: D1 ni app/main.py ni tuzatishdan OLDIN bajaring. ZAP image ~2 GB (birinchi marta yuklanishi uzoq).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/7-dast-compliance}"
BASE="${BASE:-http://127.0.0.1:8000}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
HDRS=""
hdrs() { HDRS=$(curl -s -m 8 -D - -o /dev/null "$BASE$1" 2>/dev/null | tr -d '\r' | tr 'A-Z' 'a-z'); }
hval() { grep -m1 "^$1:" <<<"$HDRS" | cut -d: -f2- | sed 's/^ *//'; }
http() { # METHOD PATH [TOKEN] [JSON] -> HTTP_CODE, HTTP_BODY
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
# zap_ids FAYL -> JSON dagi pluginid lar (vergul bilan), o'qib bo'lmasa bo'sh
zap_ids() {
  python3 -I -c 'import sys,json
try:
    d=json.load(open(sys.argv[1]))
    print(",".join(sorted({a["pluginid"] for s in d["site"] for a in s["alerts"]})) or "-")
except Exception: print("")' "$1"
}
has_all() { local ids=",$1,"; shift; local x; for x in "$@"; do [[ "$ids" == *",$x,"* ]] || return 1; done; return 0; }
has_any() { local ids=",$1,"; shift; local x; for x in "$@"; do [[ "$ids" == *",$x,"* ]] && return 0; done; return 1; }
app_up() { curl -s -m 5 -o /dev/null -w '%{http_code}' "$BASE/health" 2>/dev/null | grep -q 200; }

do_setup() {
  head1 "DevSecOps · 7-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 7-dast-compliance.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 7-dast-compliance.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    D1) pick "Ilovani ko'taring (docker compose up -d --build --wait). ZAP baseline bilan http://app:8000 ni skanerlang; JSON natijani reports/zap-before.json ga yozing (CSP, anti-clickjacking va X-Content-Type-Options topilmalari bo'lishi kerak)." \
             "Иловани кўтаринг (docker compose up -d --build --wait). ZAP baseline билан http://app:8000 ни сканерланг; JSON натижани reports/zap-before.json га ёзинг (CSP, anti-clickjacking ва X-Content-Type-Options топилмалари бўлиши керак)." ;;
    D2) pick "app/main.py ga middleware qo'shing: HAR javobga (404 ga ham) Content-Security-Policy (default-src, frame-ancestors, form-action, base-uri), X-Content-Type-Options: nosniff, X-Frame-Options, Strict-Transport-Security (max-age ≥ 15552000), Permissions-Policy va Cache-Control: no-store. Ilova ishlashda qolsin." \
             "app/main.py га middleware қўшинг: ҲАР жавобга (404 га ҳам) Content-Security-Policy (default-src, frame-ancestors, form-action, base-uri), X-Content-Type-Options: nosniff, X-Frame-Options, Strict-Transport-Security (max-age ≥ 15552000), Permissions-Policy ва Cache-Control: no-store. Илова ишлашда қолсин." ;;
    D3) pick "Ilovani qayta yig'ing va ZAP ni yana ishga tushiring: natija reports/zap-after.json. Sarlavha topilmalari (10038, 10020, 10021, 10055, 10063) qolmasligi kerak." \
             "Иловани қайта йиғинг ва ZAP ни яна ишга туширинг: натижа reports/zap-after.json. Сарлавҳа топилмалари (10038, 10020, 10021, 10055, 10063) қолмаслиги керак." ;;
    D4) pick "DAST gate: zap.conf da 10038, 10020, 10021 ni FAIL qiling; dast-gate.sh ni to'ldiring: ./dast-gate.sh http://app:8000 → 0, ./dast-gate.sh http://app-bad:8000 → 0 emas (app-bad — sarlavhasiz nusxa; skript uni o'zi ko'taradi)." \
             "DAST gate: zap.conf да 10038, 10020, 10021 ни FAIL қилинг; dast-gate.sh ни тўлдиринг: ./dast-gate.sh http://app:8000 → 0, ./dast-gate.sh http://app-bad:8000 → 0 эмас (app-bad — сарлавҳасиз нусха; скрипт уни ўзи кўтаради)." ;;
    D5) pick "Audit trail: app/main.py da audit() funksiyasi — stdout ga JSON qator (ts, event, user, ip, outcome). Hodisalar: login_ok, login_fail, order_created, admin_denied. Parol va token logga tushmasin." \
             "Audit trail: app/main.py да audit() функцияси — stdout га JSON қатор (ts, event, user, ip, outcome). Ҳодисалар: login_ok, login_fail, order_created, admin_denied. Парол ва токен логга тушмасин." ;;
    D6) pick "compliance.md ni to'ldiring: har 6 nazorat uchun «bizdagi amaliyot» (qaysi dars) va «dalil» (fayl/buyruq). TODO qolmasin; dalillar orasida reports/zap-after.json va audit log bo'lsin." \
             "compliance.md ни тўлдиринг: ҳар 6 назорат учун «биздаги амалиёт» (қайси дарс) ва «далил» (файл/буйруқ). TODO қолмасин; далиллар орасида reports/zap-after.json ва audit log бўлсин." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    D1) echo "docker compose run --rm zap zap-baseline.py -t http://app:8000 -J reports/zap-before.json -m 1" ;;
    D2) echo "@app.middleware(\"http\") async def headers(request, call_next): resp = await call_next(request); resp.headers[\"X-Content-Type-Options\"] = \"nosniff\"; ... return resp" ;;
    D3) echo "docker compose up -d --build --wait  ·  keyin ZAP: ... -J reports/zap-after.json -m 1" ;;
    D4) echo "zap.conf: <id> TAB FAIL TAB izoh  ·  dast-gate.sh: docker compose run --rm -T zap zap-baseline.py -t \"\$URL\" -c zap.conf -I -m 1; exit \$?" ;;
    D5) echo "def audit(event, user, outcome, ip): print(json.dumps({\"ts\": ..., \"event\": event, ...}), flush=True)  ·  ip: request.client.host (endpointga request: Request qo'shing)" ;;
    D6) echo "Masalan «Audit logi»: amaliyot — «5-bo'lim: JSON audit hodisalari», dalil — «docker compose logs app | grep login_fail»" ;;
    *) return 1 ;;
  esac
}

# D2/D3 uchun: bitta yo'l bo'yicha sarlavhalarni tekshirish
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

check_one() {
  local id="$1" ids v t1 t2 ta msg f
  case "$id" in
    D1) app_up || { bad "D1 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; }
        f="$LAB_DIR/reports/zap-before.json"; [[ -f "$f" ]] || { bad "D1 — reports/zap-before.json yo'q"; return 1; }
        ids=$(zap_ids "$f"); [[ -n "$ids" ]] || { bad "D1 — zap-before.json o'qilmadi (ZAP JSON natijasi emas)"; return 1; }
        if has_all "$ids" 10038 10020 10021; then ok "D1 — ZAP baseline natijasi bor: CSP, anti-clickjacking, X-Content-Type-Options topilmalari"; else bad "D1 — kutilgan topilmalar yo'q (10038, 10020, 10021); bor: $ids. D1 ni D2 dan OLDIN bajaring"; return 1; fi ;;
    D2) app_up || { bad "D2 — ilova ishlamayapti (docker compose up -d --build --wait)"; return 1; }
        for p in / /health /nope; do msg=$(check_headers_on "$p") || { bad "D2 — $msg"; return 1; }; done
        t1=$(login alice alice-pass-1); http GET "/products?name=Laptop"
        if [[ -n "$t1" && "$HTTP_CODE" == "200" ]]; then ok "D2 — 6 ta sarlavha barcha javoblarda (/, /health, 404), ilova ishlaydi"; else bad "D2 — sarlavhalar bor, lekin ilova buzilgan (login/products)"; return 1; fi ;;
    D3) f="$LAB_DIR/reports/zap-after.json"; [[ -f "$f" ]] || { bad "D3 — reports/zap-after.json yo'q"; return 1; }
        ids=$(zap_ids "$f"); [[ -n "$ids" ]] || { bad "D3 — zap-after.json o'qilmadi"; return 1; }
        app_up && msg=$(check_headers_on /) || { bad "D3 — ilova ishlamayapti yoki sarlavhalar yo'q (D2): ${msg:-}"; return 1; }
        if has_any "$ids" 10038 10020 10021 10055 10063; then bad "D3 — sarlavha topilmalari qolgan (ZAP ni tuzatilgan ilovada qayta ishga tushirdingizmi?): $ids"; return 1
        else ok "D3 — zap-after.json da sarlavha topilmalari yo'q (qolgan: $ids)"; fi ;;
    D4) f="$LAB_DIR/zap.conf"
        for v in 10038 10020 10021; do grep -qE "^$v[[:space:]]+FAIL" "$f" 2>/dev/null || { bad "D4 — zap.conf da $v FAIL qilinmagan"; return 1; }; done
        app_up || { bad "D4 — ilova (app) ishlamayapti"; return 1; }
        ids=$(cd "$LAB_DIR" && ./dast-gate.sh http://app:8000 >/dev/null 2>&1; echo $?)
        [[ "$ids" == "0" ]] || { bad "D4 — tuzatilgan ilovada gate $ids qaytardi (0 kutilgan; D2 tayyormi?)"; return 1; }
        dc --profile bad up -d --build --wait app-bad >/dev/null 2>&1 || { bad "D4 — app-bad ko'tarilmadi"; return 1; }
        v=$(cd "$LAB_DIR" && ./dast-gate.sh http://app-bad:8000 >/dev/null 2>&1; echo $?)
        dc --profile bad rm -sf app-bad >/dev/null 2>&1
        if [[ "$v" != "0" ]]; then ok "D4 — gate: tuzatilgan ilova → 0, sarlavhasiz nusxa → $v"; else bad "D4 — sarlavhasiz ilovada gate 0 qaytardi (-c zap.conf ni berdingizmi? exit kodi o'tdimi?)"; return 1; fi ;;
    D5) app_up || { bad "D5 — ilova ishlamayapti"; return 1; }
        local mark="auditcheck$RANDOM"
        http POST /login "" "{\"username\":\"alice\",\"password\":\"wrong-$mark\"}"
        t1=$(login alice alice-pass-1); [[ -n "$t1" ]] || { bad "D5 — alice login qila olmayapti"; return 1; }
        http POST /orders "$t1" '{"product_id":2,"quantity":1}'
        http GET /admin/users "$t1"
        sleep 1
        local log; log=$(dc logs --no-log-prefix --tail 400 app 2>/dev/null)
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
        if [[ $v -eq 0 ]]; then ok "D5 — audit hodisalari JSON da: login_ok, login_fail, order_created, admin_denied; sir yo'q"
        elif [[ "$msg" == FIELDS* ]]; then bad "D5 — har audit qatorida ts, event, user, ip, outcome maydonlari bo'lishi kerak"
        elif [[ "$msg" == LEAK* ]]; then bad "D5 — logda parol yoki token bor (audit logga sir yozilmaydi)"
        else bad "D5 — logda yetishmaydi: ${msg#MISSING } (docker compose logs app ni ko'ring; user=alice)"; fi
        [[ $v -eq 0 ]] ;;
    D6) f="$LAB_DIR/compliance.md"; [[ -f "$f" ]] || { bad "D6 — compliance.md yo'q"; return 1; }
        if grep -q 'TODO' "$f"; then bad "D6 — TODO qolgan: $(grep -c TODO "$f") ta joy"; return 1; fi
        v=$(grep -cE '^\|[[:space:]]*[1-6][[:space:]]*\|[^|]{4,}\|[^|]{4,}\|[^|]{8,}\|[^|]{5,}\|' "$f")
        (( v >= 6 )) || { bad "D6 — to'liq to'ldirilgan qator: $v (6 kerak: amaliyot ≥ 8, dalil ≥ 5 belgi)"; return 1; }
        grep -qi 'zap-after' "$f" || { bad "D6 — dalillar orasida reports/zap-after.json yo'q"; return 1; }
        grep -qi 'audit' <(sed -n '/^| 4 /p' "$f") || { bad "D6 — 4-qator (Audit logi) audit hodisalariga havola qilmaydi"; return 1; }
        ok "D6 — 6 nazorat amaliyot va dalil bilan to'ldirilgan" ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 7-dars — tekshiruv"; for id in D1 D2 D3 D4 D5 D6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "D1..D6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "D1..D6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
