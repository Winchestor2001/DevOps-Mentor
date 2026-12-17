#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 6-dars lab — Loglar: Loki, Alloy, LogQL (L1–L6)
#  Foydalanish:
#    ./monitoring-part6-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part6-lab.sh --task L1 | --hint L1
#    ./monitoring-part6-lab.sh --check L1 | --check all
#    ./monitoring-part6-lab.sh --lang latn|cyrl
#  Loyiha: 6-loki.zip ni  unzip 6-loki.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  LogQL soʻrovlarni l3.logql, l4.logql, l6.logql fayllariga yozasiz; skript ularni Loki API orqali ishga tushiradi.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/6-loki}"
LOKI="${LOKI:-http://127.0.0.1:3100}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
now_ns() { python3 -I -c 'import time; print(int(time.time()*1e9))'; }
# lines FAYL|-q IFODA -> "<qatorlar soni> <hammasi JSON va shart bajarildimi>" (shart: argv[2] = level=<x> yoki order=<n>)
qlines() { local arg=("--data-urlencode" "query@$1"); [[ "$1" == "-q" ]] && arg=("--data-urlencode" "query=$2")
  local n; n=$(now_ns)
  curl -fsS -m 10 -G "$LOKI/loki/api/v1/query_range" "${arg[@]}" --data-urlencode "limit=200" --data-urlencode "start=$((n-86400000000000))" --data-urlencode "end=$n" 2>/dev/null \
  | python3 -I -c 'import sys,json
want=sys.argv[1]
try:
    res=json.load(sys.stdin)["data"]["result"]
    lines=[v[1] for s in res for v in s["values"]]
    good=0
    for l in lines:
        try: j=json.loads(l)
        except ValueError: continue
        if want.startswith("level=") and j.get("level")==want[6:]: good+=1
        elif want.startswith("order=") and str(j.get("order_id"))==want[6:] and j.get("level")=="error": good+=1
    print(len(lines), good)
except Exception:
    print(0, 0)' "$3"; }
label_values() { local n; n=$(now_ns)
  curl -fsS -m 8 -G "$LOKI/loki/api/v1/label/$1/values" --data-urlencode "start=$((n-86400000000000))" --data-urlencode "end=$n" 2>/dev/null | python3 -I -c 'import sys,json
try: print(" ".join(json.load(sys.stdin)["data"]))
except Exception: print("")'; }

do_setup() {
  head1 "Monitoring · 6-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 6-loki.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 6-loki.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    L1) pick "Stackni koʻtaring: docker compose up -d --build. Loki (:3100/ready) va Alloy (:12345) ishlasin; ilova JSON log yozayotganini docker compose logs app da koʻring." \
             "Stack ни кўтаринг: docker compose up -d --build. Loki (:3100/ready) ва Alloy (:12345) ишласин; илова JSON лог ёзаётганини docker compose logs app да кўринг." ;;
    L2) pick "config.alloy: local.file_match (path /var/log/shop/app.log, job=\"shop-api\") va loki.source.file; forward_to loki.write ga. Alloy ni restart qiling. {job=\"shop-api\"} Loki da qatorlar bersin." \
             "config.alloy: local.file_match (path /var/log/shop/app.log, job=\"shop-api\") ва loki.source.file; forward_to loki.write га. Alloy ни restart қилинг. {job=\"shop-api\"} Loki да қаторлар берсин." ;;
    L3) pick "l3.logql: faqat level=error qatorlari (| json va level filtri), oxirgi 15 daqiqa." \
             "l3.logql: фақат level=error қаторлари (| json ва level фильтри), охирги 15 дақиқа." ;;
    L4) pick "l4.logql: oxirgi 1 daqiqadagi error qatorlari SONI (count_over_time, sum bilan bitta raqam)." \
             "l4.logql: охирги 1 дақиқадаги error қаторлари СОНИ (count_over_time, sum билан битта рақам)." ;;
    L5) pick "config.alloy ga loki.process (stage.json + stage.labels) qoʻshing: level label boʻlsin; source ning forward_to ini unga yoʻnaltiring. {job=\"shop-api\", level=\"error\"} ishlasin." \
             "config.alloy га loki.process (stage.json + stage.labels) қўшинг: level label бўлсин; source нинг forward_to ини унга йўналтиринг. {job=\"shop-api\", level=\"error\"} ишласин." ;;
    L6) pick "l6.logql: buyurtma №10 muvaffaqiyatsiz boʻlgan log satri (order_id=10, error). Sababini (reason) reason.txt ga yozing." \
             "l6.logql: буюртма №10 муваффақиятсиз бўлган лог сатри (order_id=10, error). Сабабини (reason) reason.txt га ёзинг." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    L1) echo "docker compose up -d --build; docker compose logs app | tail" ;;
    L2) echo 'local.file_match "shop" { path_targets = [{"__path__" = "/var/log/shop/app.log", "job" = "shop-api"}] }  loki.source.file "shop" { targets = local.file_match.shop.targets  forward_to = [loki.write.default.receiver] }' ;;
    L3) echo '{job="shop-api"} | json | level="error"' ;;
    L4) echo 'sum(count_over_time({job="shop-api"} | json | level="error" [1m]))' ;;
    L5) echo 'loki.process "shop" { stage.json { expressions = { level = "level" } }  stage.labels { values = { level = "" } }  forward_to = [loki.write.default.receiver] }' ;;
    L6) echo '{job="shop-api"} |= "payment failed" | json | order_id="10"' ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" n g v
  case "$id" in
    L1) local lr ar lg
        lr=$(curl -fsS -m 3 "$LOKI/ready" 2>/dev/null); ar=$(curl -fsS -m 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:12345/-/ready 2>/dev/null); lg=$(dc logs app 2>/dev/null)
        if [[ "$lr" == "ready" && "$ar" == "200" && "$lg" == *'"level"'* ]]
        then ok "L1 — Loki, Alloy ishlayapti, ilova JSON log yozyapti"; else bad "L1 — stack ishlamayapti (docker compose up -d --build; Loki ~30 s da tayyor)"; return 1; fi ;;
    L2) v=$(label_values job); read -r n g <<<"$(qlines -q '{job="shop-api"}' level=info)"
        if grep -qw 'shop-api' <<<"$v" && (( n >= 5 )); then ok "L2 — Loki da {job=\"shop-api\"} qatorlari bor ($n)"; else bad "L2 — Loki da job=shop-api qatorlari yo'q (config.alloy va restart: docker compose restart alloy)"; return 1; fi ;;
    L3) [[ -s "$LAB_DIR/l3.logql" ]] || { bad "L3 — l3.logql yo'q"; return 1; }
        grep -qE '\|=|\| json|\|~' "$LAB_DIR/l3.logql" || { bad "L3 — qator filtri (|= yoki | json) ishlatilmagan"; return 1; }
        read -r n g <<<"$(qlines "$LAB_DIR/l3.logql" "" level=error)"
        if (( n >= 1 )) && [[ "$n" == "$g" ]]; then ok "L3 — faqat error qatorlari ($n ta)"; else bad "L3 — natijada error bo'lmagan qatorlar bor yoki bo'sh (qator: $n, error: $g)"; return 1; fi ;;
    L4) [[ -s "$LAB_DIR/l4.logql" ]] || { bad "L4 — l4.logql yo'q"; return 1; }
        grep -q 'count_over_time' "$LAB_DIR/l4.logql" || { bad "L4 — count_over_time ishlatilmagan"; return 1; }
        v=$(curl -fsS -m 10 -G "$LOKI/loki/api/v1/query" --data-urlencode "query@$LAB_DIR/l4.logql" 2>/dev/null | python3 -I -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]
    print(len(r), r[0]["value"][1] if r else 0)
except Exception: print(0, 0)')
        read -r n g <<<"$v"
        if [[ "$n" == "1" ]] && awk -v x="$g" 'BEGIN{exit !(x+0>0)}'; then ok "L4 — oxirgi 1 daqiqadagi error soni: $g"; else bad "L4 — bitta raqam > 0 bo'lishi kerak (natija soni: $n, qiymat: $g)"; return 1; fi ;;
    L5) v=$(label_values level)
        if grep -qw 'error' <<<"$v"; then ok "L5 — level label ga aylangan ($v)"; else bad "L5 — Loki da level label yo'q (loki.process va restart; yangi qatorlarni kuting)"; return 1; fi ;;
    L6) [[ -s "$LAB_DIR/l6.logql" ]] || { bad "L6 — l6.logql yo'q"; return 1; }
        read -r n g <<<"$(qlines "$LAB_DIR/l6.logql" "" order=10)"
        [[ -s "$LAB_DIR/reason.txt" ]] || { bad "L6 — reason.txt yo'q"; return 1; }
        if (( g >= 1 )) && [[ "$n" == "$g" ]] && [[ "$(tr -d ' \r\n' < "$LAB_DIR/reason.txt")" == "gateway_timeout" ]]; then ok "L6 — buyurtma №10 xatosi topildi, sabab: gateway_timeout"; \
        else bad "L6 — natijada faqat order_id=10 error qatori bo'lishi va reason.txt = sabab (qator: $n, mos: $g)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 6-dars — tekshiruv"; for id in L1 L2 L3 L4 L5 L6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "L1..L6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "L1..L6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
