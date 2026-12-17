#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 3-dars lab — PromQL va recording rules (Q1–Q6)
#  Foydalanish:
#    ./monitoring-part3-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part3-lab.sh --task Q1 | --hint Q1
#    ./monitoring-part3-lab.sh --check Q1 | --check all
#    ./monitoring-part3-lab.sh --lang latn|cyrl
#  Loyiha: 3-promql.zip ni  unzip 3-promql.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  Soʻrovlarni q1.promql ... q6.promql fayllariga yozasiz; skript ularni Prometheus API orqali ishga tushiradi.
#  Stack ~3 daqiqa ishlagach tekshiring (rate/increase uchun maʼlumot yigʻilishi kerak).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/3-promql}"
PROM="${PROM:-http://127.0.0.1:9090}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

# qrun <fayl|-q ifoda>: "<natija soni> <birinchi qiymat> <hamma seriyada route label bormi 0/1>"
qrun() {
  local arg=("--data-urlencode" "query@$1")
  [[ "$1" == "-q" ]] && arg=("--data-urlencode" "query=$2")
  curl -fsS -m 8 -G "$PROM/api/v1/query" "${arg[@]}" 2>/dev/null | python3 -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]
    has=1 if r and all("route" in x["metric"] for x in r) else 0
    print(len(r), r[0]["value"][1] if r else "nan", has)
except Exception:
    print(0, "nan", 0)'
}
inrange() { awk -v v="$1" -v lo="$2" -v hi="$3" 'BEGIN{exit !(v!="nan" && v+0>=lo && v+0<=hi)}'; }
qfile() { [[ -s "$LAB_DIR/$1" ]] || return 1; }

do_setup() {
  head1 "Monitoring · 3-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 3-promql.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 3-promql.zip -d ~/monitoring-lab")"; return 1; }
  curl -fsS -m 3 "$PROM/-/ready" >/dev/null 2>&1 && ok "Prometheus tayyor" || bad "Prometheus ishlamayapti (docker compose up -d --build)"
}

task_text() {
  case "$1" in
    Q1) pick "q1.promql: barcha soʻrovlarning soniyadagi oʻrtacha tezligi (oxirgi 5 daqiqa), BITTA raqam." \
             "q1.promql: барча сўровларнинг сониядаги ўртача тезлиги (охирги 5 дақиқа), БИТТА рақам." ;;
    Q2) pick "q2.promql: 5xx javoblar ulushi (5xx tezligi / barcha soʻrovlar tezligi), oxirgi 5 daqiqa, BITTA raqam." \
             "q2.promql: 5xx жавоблар улуши (5xx тезлиги / барча сўровлар тезлиги), охирги 5 дақиқа, БИТТА рақам." ;;
    Q3) pick "q3.promql: soʻrovlar tezligi route boʻyicha ajratilgan (har route uchun bitta natija)." \
             "q3.promql: сўровлар тезлиги route бўйича ажратилган (ҳар route учун битта натижа)." ;;
    Q4) pick "q4.promql: /products uchun 95-persentil kechikish (sekundda), oxirgi 5 daqiqa, histogram_quantile bilan." \
             "q4.promql: /products учун 95-персентил кечикиш (сонияда), охирги 5 дақиқа, histogram_quantile билан." ;;
    Q5) pick "rules/shop.yml: recording rule shop:http_requests:rate5m = barcha soʻrovlar tezligi (5m). prometheus.yml ga rule_files qoʻshing, promtool bilan tekshiring, restart qiling." \
             "rules/shop.yml: recording rule shop:http_requests:rate5m = барча сўровлар тезлиги (5m). prometheus.yml га rule_files қўшинг, promtool билан текширинг, restart қилинг." ;;
    Q6) pick "q6.promql: oxirgi 2 daqiqada 5xx javoblar SONI (increase), BITTA raqam." \
             "q6.promql: охирги 2 дақиқада 5xx жавоблар СОНИ (increase), БИТТА рақам." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    Q1) echo 'sum(rate(http_requests_total[5m]))' ;;
    Q2) echo 'sum(rate(...{status=~"5.."}[5m])) / sum(rate(...[5m]))' ;;
    Q3) echo 'sum by (route) (rate(http_requests_total[5m]))' ;;
    Q4) echo 'histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{route="/products"}[5m])))' ;;
    Q5) echo 'groups: - name: shop  rules: - record: shop:http_requests:rate5m  expr: sum(rate(http_requests_total[5m]))' ;;
    Q6) echo 'sum(increase(http_requests_total{status=~"5.."}[2m]))' ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" n v h f
  case "$id" in
    Q1) f=q1.promql; qfile $f || { bad "Q1 — $f yo'q"; return 1; }; grep -q 'rate(' "$LAB_DIR/$f" || { bad "Q1 — rate( ishlatilmagan"; return 1; }
        read -r n v h <<<"$(qrun "$LAB_DIR/$f")"
        if [[ "$n" == "1" ]] && inrange "$v" 1.5 6; then ok "Q1 — umumiy tezlik to'g'ri ($v so'rov/s)"; else bad "Q1 — natija bitta raqam bo'lishi va 1.5–6 oralig'ida (soʻrov soni: $n, qiymat: $v)"; return 1; fi ;;
    Q2) f=q2.promql; qfile $f || { bad "Q2 — $f yo'q"; return 1; }
        read -r n v h <<<"$(qrun "$LAB_DIR/$f")"
        if [[ "$n" == "1" ]] && inrange "$v" 0.008 0.03; then ok "Q2 — 5xx ulushi to'g'ri ($v)"; else bad "Q2 — noto'g'ri (natija soni: $n, qiymat: $v)"; return 1; fi ;;
    Q3) f=q3.promql; qfile $f || { bad "Q3 — $f yo'q"; return 1; }
        read -r n v h <<<"$(qrun "$LAB_DIR/$f")"
        if (( n >= 2 )) && [[ "$h" == "1" ]]; then ok "Q3 — route bo'yicha $n ta natija"; else bad "Q3 — har route uchun alohida natija chiqishi kerak (hozir: $n)"; return 1; fi ;;
    Q4) f=q4.promql; qfile $f || { bad "Q4 — $f yo'q"; return 1; }; grep -q 'histogram_quantile' "$LAB_DIR/$f" || { bad "Q4 — histogram_quantile ishlatilmagan"; return 1; }
        read -r n v h <<<"$(qrun "$LAB_DIR/$f")"
        if [[ "$n" == "1" ]] && inrange "$v" 0.1 0.25; then ok "Q4 — p95 to'g'ri ($v s)"; else bad "Q4 — noto'g'ri (natija soni: $n, qiymat: $v)"; return 1; fi ;;
    Q5) [[ -s "$LAB_DIR/rules/shop.yml" ]] || { bad "Q5 — rules/shop.yml yo'q"; return 1; }
        if ! (cd "$LAB_DIR" && docker compose exec -T prometheus promtool check rules /etc/prometheus/rules/shop.yml >/dev/null 2>&1); then bad "Q5 — promtool check rules xato beryapti"; return 1; fi
        read -r n v h <<<"$(qrun -q 'shop:http_requests:rate5m')"
        if [[ "$n" == "1" ]] && inrange "$v" 2 6; then ok "Q5 — recording rule ishlayapti ($v)"; else bad "Q5 — shop:http_requests:rate5m topilmadi (rule_files va restart ni tekshiring)"; return 1; fi ;;
    Q6) f=q6.promql; qfile $f || { bad "Q6 — $f yo'q"; return 1; }; grep -q 'increase(' "$LAB_DIR/$f" || { bad "Q6 — increase( ishlatilmagan"; return 1; }
        read -r n v h <<<"$(qrun "$LAB_DIR/$f")"
        if [[ "$n" == "1" ]] && inrange "$v" 3 15; then ok "Q6 — 5xx soni to'g'ri ($v)"; else bad "Q6 — noto'g'ri (natija soni: $n, qiymat: $v)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 3-dars — tekshiruv"; for id in Q1 Q2 Q3 Q4 Q5 Q6; do check_one "$id" || fail=1; done
  else check_one "$1" || fail=1; fi
  return $fail
}

ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LAB_LANG="${2:-latn}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    --setup) ACTION=setup; shift ;;
    --task|--hint|--check) ACTION="${1#--}"; ARG="${2:-}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    -h|--help) sed -n 2,12p "$0"; exit 0 ;;
    *) echo "noma'lum flag: $1"; exit 2 ;;
  esac
done
case "$ACTION" in
  setup) do_setup ;;
  task)  task_text "$ARG" || { echo "Q1..Q6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "Q1..Q6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
