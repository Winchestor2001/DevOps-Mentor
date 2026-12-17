#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 1-dars lab — SLI, SLO, error budget (M1–M5)
#  Foydalanish:
#    ./monitoring-part1-lab.sh --setup                  muhitni tekshirish (docker, ~/monitoring-lab/1-shop-logs)
#    ./monitoring-part1-lab.sh --task M1 | --hint M1
#    ./monitoring-part1-lab.sh --check M1 | --check all
#    ./monitoring-part1-lab.sh --lang latn|cyrl
#  Loyiha: 1-shop-logs.zip ni  unzip 1-shop-logs.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/1-shop-logs}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_B=""; C_0=""
fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

# access log: "GET /products HTTP/1.1" 200 OK  —  jami va 5xx soni
app_logs() { (cd "$LAB_DIR" && docker compose logs --no-log-prefix app 2>/dev/null); }
count_total() { app_logs | grep -cE 'HTTP/1\.1" [0-9]{3}' || true; }
count_5xx()   { app_logs | grep -cE 'HTTP/1\.1" 5[0-9]{2}' || true; }
num() { tr -d ' %\r' < "$1" | grep -oE '^[0-9]+([.,][0-9]+)?' | head -1 | tr ',' '.'; }
near() { awk -v a="$1" -v b="$2" -v t="$3" 'BEGIN{d=a-b; if(d<0)d=-d; exit !(d<=t)}'; }

do_setup() {
  head1 "Monitoring · 1-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  docker compose version >/dev/null 2>&1 && ok "docker compose bor" || { bad "docker compose topilmadi"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 1-shop-logs.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 1-shop-logs.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    M1) pick "Loyiha papkasida stackni ko'taring: docker compose up -d --build. curl http://127.0.0.1:8000/health javob bersin." \
             "Лойиҳа папкасида stack ни кўтаринг: docker compose up -d --build. curl http://127.0.0.1:8000/health жавоб берсин." ;;
    M2) pick "./load.sh ni ishga tushiring. Loglardan SLI ni hisoblang (muvaffaqiyatli so'rovlar foizi) va sli.txt ga yozing (masalan 97.5)." \
             "./load.sh ни ишга туширинг. Логлардан SLI ни ҳисобланг (муваффақиятли сўровлар фоизи) ва sli.txt га ёзинг (масалан 97.5)." ;;
    M3) pick "SLO 99.9% / 30 kun uchun error budget ni daqiqada hisoblang va budget.txt ga yozing." \
             "SLO 99.9% / 30 кун учун error budget ни дақиқада ҳисобланг ва budget.txt га ёзинг." ;;
    M4) pick "signals.txt ga 4 ta stsenariyning javobini yozing: 1=metrika|log|treys (README dagi jadval)." \
             "signals.txt га 4 та сценарийнинг жавобини ёзинг: 1=метрика|лог|трейс (README даги жадвал)." ;;
    M5) pick "Burn rate ni hisoblang (joriy xato ulushi / SLO ruxsat bergan xato ulushi) va burn.txt ga yozing." \
             "Burn rate ни ҳисобланг (жорий хато улуши / SLO рухсат берган хато улуши) ва burn.txt га ёзинг." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    M1) echo "docker compose up -d --build" ;;
    M2) echo "docker compose logs --no-log-prefix app | grep -c 'HTTP/1.1\" 5'   (xatolar)  va  grep -c 'HTTP/1.1\"'  (hammasi)" ;;
    M3) echo "30 kun × 24 soat × 60 daqiqa × (1 − 0.999)" ;;
    M4) echo "xatolar ulushining o'zgarishi — metrika; bitta buyurtma tafsiloti — log; qaysi servisda sekin — treys" ;;
    M5) echo "burn rate = (1 − SLI) / (1 − 0.999); SLI ni M2 dagidek oling, 100 ga bo'ling" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" t b v exp
  case "$id" in
    M1) if (cd "$LAB_DIR" && docker compose ps -q app 2>/dev/null | grep -q .) && curl -fsS -m 3 http://127.0.0.1:8000/health >/dev/null 2>&1
        then ok "M1 — shop-api ishlayapti, /health javob beryapti"; else bad "M1 — stack ishlamayapti (docker compose up -d --build)"; return 1; fi ;;
    M2) t=$(count_total); b=$(count_5xx)
        if (( t < 100 )); then bad "M2 — loglarda so'rovlar kam: avval ./load.sh"; return 1; fi
        [[ -s "$LAB_DIR/sli.txt" ]] || { bad "M2 — sli.txt yo'q"; return 1; }
        exp=$(awk -v t="$t" -v b="$b" 'BEGIN{printf "%.2f", (t-b)/t*100}'); v=$(num "$LAB_DIR/sli.txt")
        if [[ -n "$v" ]] && near "$v" "$exp" 0.2; then ok "M2 — SLI to'g'ri ($v%)"; else bad "M2 — SLI noto'g'ri (loglardan qayta hisoblang)"; return 1; fi ;;
    M3) [[ -s "$LAB_DIR/budget.txt" ]] || { bad "M3 — budget.txt yo'q"; return 1; }
        v=$(num "$LAB_DIR/budget.txt")
        if [[ -n "$v" ]] && near "$v" 43.2 1.2; then ok "M3 — error budget to'g'ri ($v daqiqa)"; else bad "M3 — error budget noto'g'ri"; return 1; fi ;;
    M4) [[ -s "$LAB_DIR/signals.txt" ]] || { bad "M4 — signals.txt yo'q"; return 1; }
        local s; s=$(tr 'A-Z' 'a-z' < "$LAB_DIR/signals.txt" | tr -d ' \r')
        if grep -qx '1=metrika' <<<"$s" && grep -qx '2=log' <<<"$s" && grep -qx '3=treys' <<<"$s" && grep -qx '4=metrika' <<<"$s"
        then ok "M4 — signallar to'g'ri tanlangan"; else bad "M4 — kamida bitta javob noto'g'ri"; return 1; fi ;;
    M5) t=$(count_total); b=$(count_5xx)
        (( t >= 100 )) || { bad "M5 — avval M2 (./load.sh)"; return 1; }
        [[ -s "$LAB_DIR/burn.txt" ]] || { bad "M5 — burn.txt yo'q"; return 1; }
        exp=$(awk -v t="$t" -v b="$b" 'BEGIN{printf "%.2f", (b/t)/0.001}'); v=$(num "$LAB_DIR/burn.txt")
        if [[ -n "$v" ]] && near "$v" "$exp" 1.5; then ok "M5 — burn rate to'g'ri ($v)"; else bad "M5 — burn rate noto'g'ri"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 1-dars — tekshiruv"; for id in M1 M2 M3 M4 M5; do check_one "$id" || fail=1; done
  else check_one "$1" || fail=1; fi
  return $fail
}

ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LAB_LANG="${2:-latn}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    --setup) ACTION=setup; shift ;;
    --task|--hint|--check) ACTION="${1#--}"; ARG="${2:-}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    -h|--help) sed -n 2,10p "$0"; exit 0 ;;
    *) echo "noma'lum flag: $1"; exit 2 ;;
  esac
done
case "$ACTION" in
  setup) do_setup ;;
  task)  task_text "$ARG" || { echo "M1..M5"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "M1..M5"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,10p "$0"; exit 2 ;;
esac
