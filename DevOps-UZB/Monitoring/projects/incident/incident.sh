#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · MODUL INSIDENTI — buzilgan monitoring stack (I1–I10)
#  Foydalanish:
#    ./incident.sh --setup                  muhitni tekshirish
#    ./incident.sh --task I1 | --hint I1    topshiriq / yoʻnaltiruvchi maslahat (javob emas)
#    ./incident.sh --check I1 | --check all
#    ./incident.sh --lang latn|cyrl
#  Loyiha: incident.zip ni  unzip incident.zip -d ~/monitoring-lab  bilan oching.
#  Stack buzilgan: README dagi alomatlarga qarab sababni toping va tuzating. Tartib erkin, lekin baʼzi nosozliklar boshqalarni yashiradi (masalan, Prometheus ishga tushmasa, qolganini koʻrib boʻlmaydi).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/incident}"
PROM="${PROM:-http://127.0.0.1:9090}"
GF="${GF:-http://127.0.0.1:3000}"
LOKI="${LOKI:-http://127.0.0.1:3100}"
SINK="${SINK:-http://127.0.0.1:5001}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
pq() { curl -fsS -m 8 -G "$PROM/api/v1/query" --data-urlencode "query=$1" 2>/dev/null | python3 -I -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]; print(r[0]["value"][1] if r else "")
except Exception: print("")'; }
now_ns() { python3 -I -c 'import time; print(int(time.time()*1e9))'; }
loki_get() { local n w="${2:-900000000000}"; n=$(now_ns); curl -fsS -m 8 -G "$LOKI$1" --data-urlencode "start=$((n-w))" --data-urlencode "end=$n" 2>/dev/null | python3 -I -c 'import sys,json
try: print(" ".join(json.load(sys.stdin)["data"]))
except Exception: print("")'; }
sink_has() { curl -fsS -m 5 "$SINK/received" 2>/dev/null | python3 -I -c 'import sys,json
p,n=sys.argv[1],sys.argv[2]
for l in sys.stdin:
    try: r=json.loads(l)
    except ValueError: continue
    if r.get("path")==p and n in r.get("alerts",[]): sys.exit(0)
sys.exit(1)' "$1" "$2"; }

do_setup() {
  head1 "Monitoring · modul insidenti — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip incident.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip incident.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    I1) pick "Prometheus metrikalarni juda siyrak yigʻyapti (rate soʻrovlari boʻsh). Yigʻish oraligʻini normal holatga keltiring (≤ 30 s)." \
             "Prometheus метрикаларни жуда сийрак йиғяпти (rate сўровлари бўш). Йиғиш оралиғини нормал ҳолатга келтиринг (≤ 30 с)." ;;
    I2) pick "up{job=\"shop-api\"} = 1 boʻlsin: Prometheus ilovani koʻrsin." \
             "up{job=\"shop-api\"} = 1 бўлсин: Prometheus иловани кўрсин." ;;
    I3) pick "Alert qoidalari yuklanmayapti. Fayl promtool check rules dan oʻtsin va ikkala alert (HighErrorRate, LatencyHigh) Prometheus da koʻrinsin." \
             "Alert қоидалари юкланмаяпти. Файл promtool check rules дан ўтсин ва иккала alert (HighErrorRate, LatencyHigh) Prometheus да кўринсин." ;;
    I4) pick "Ilovada xatolar bor (har 10-chi toʻlov), lekin HighErrorRate hech qachon yonmayapti. Yonsin (firing)." \
             "Иловада хатолар бор (ҳар 10-чи тўлов), лекин HighErrorRate ҳеч қачон ёнмаяпти. Ёнсин (firing)." ;;
    I5) pick "Critical alertlar notoʻgʻri receiver ga ketyapti. severity=critical → oncall." \
             "Critical alertлар нотўғри receiver га кетяпти. severity=critical → oncall." ;;
    I6) pick "oncall receiver ga yuborilgan xabar sink ga yetib kelmayapti. HighErrorRate sink ning /oncall iga kelsin." \
             "oncall receiver га юборилган хабар sink га етиб келмаяпти. HighErrorRate sink нинг /oncall ига келсин." ;;
    I7) pick "Grafana da Prometheus datasource «Save & test» xato beryapti. Datasource sogʻlom (OK) boʻlsin." \
             "Grafana да Prometheus datasource «Save & test» хато беряпти. Datasource соғлом (OK) бўлсин." ;;
    I8) pick "Dashboard «Shop API» da kamida bitta panel «No data» koʻrsatyapti. Hamma panel soʻrovi maʼlumot qaytarsin." \
             "Dashboard «Shop API» да камида битта panel «No data» кўрсатяпти. Ҳамма panel сўрови маълумот қайтарсин." ;;
    I9) pick "Loki da job=shop-api loglari yoʻq. Loglar Loki ga yetib borsin." \
             "Loki да job=shop-api логлари йўқ. Логлар Loki га етиб борсин." ;;
    I10) pick "Loki sekinlashadi: koʻp qiymatli maydon label ga aylangan. Label lar faqat kam qiymatli boʻlsin (level qolsin, order_id label boʻlmasin)." \
              "Loki секинлашади: кўп қийматли майдон label га айланган. Label лар фақат кам қийматли бўлсин (level қолсин, order_id label бўлмасин)." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    I1) echo "docker compose exec prometheus promtool check config ...; Prometheus UI → Status → Configuration: global bo'limi" ;;
    I2) echo "Prometheus UI → Status → Targets: xato matni (connection refused?). Ilova qaysi portda tinglayapti?" ;;
    I3) echo "docker compose logs prometheus; docker compose exec prometheus promtool check rules /etc/prometheus/rules/alerts.yml — qavslar va davomiylik birliklari" ;;
    I4) echo "Prometheus UI → Graph da status label qiymatlari qanday koʻrinadi? Regex mos keladimi?" ;;
    I5) echo "docker compose exec alertmanager amtool config routes test --config.file=/etc/alertmanager/alertmanager.yml severity=critical" ;;
    I6) echo "Alertmanager loglari: docker compose logs alertmanager — webhook xato matni; sink qaysi portda?" ;;
    I7) echo "Grafana konteyneri ichidan «localhost» nimani anglatadi? (Dars 4: compose tarmogʻida nom)" ;;
    I8) echo "Panel soʻrovini Prometheus UI da sinab koʻring; metrika nomini /metrics bilan solishtiring" ;;
    I9) echo "docker compose exec alloy ls /var/log/shop; Alloy UI :12345 — komponentlar holati; config.alloy dagi yoʻl" ;;
    I10) echo "Loki: /loki/api/v1/labels; config.alloy dagi stage.labels — qaysi maydonlar label boʻlyapti?" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" v r
  case "$id" in
    I1) v=$(curl -fsS -m 5 "$PROM/api/v1/status/config" 2>/dev/null | python3 -I -c 'import sys,json,re
try:
    y=json.load(sys.stdin)["data"]["yaml"]
    m=re.search(r"scrape_interval:\s*(\d+)(ms|s|m|h)",y)
    f={"ms":0.001,"s":1,"m":60,"h":3600}
    print(int(m.group(1))*f[m.group(2)] if m else "")
except Exception: print("")')
        if [[ -n "$v" ]] && awk -v x="$v" 'BEGIN{exit !(x<=30)}'; then ok "I1 — scrape_interval normal (${v}s)"; else bad "I1 — scrape_interval juda katta yoki Prometheus ishlamayapti (hozir: ${v:-?} s)"; return 1; fi ;;
    I2) v=$(pq 'up{job="shop-api"}'); if [[ "$v" == "1" ]]; then ok "I2 — shop-api scrape qilinyapti (up=1)"; else bad "I2 — up{job=\"shop-api\"} = 1 emas"; return 1; fi ;;
    I3) dc exec -T prometheus promtool check rules /etc/prometheus/rules/alerts.yml >/dev/null 2>&1 || { bad "I3 — promtool check rules xato beryapti (yoki Prometheus ishlamayapti)"; return 1; }
        v=$(curl -fsS -m 5 "$PROM/api/v1/rules" 2>/dev/null | python3 -I -c 'import sys,json
try:
    names=[x["name"] for g in json.load(sys.stdin)["data"]["groups"] for x in g["rules"]]
    print(1 if "HighErrorRate" in names and "LatencyHigh" in names else 0)
except Exception: print(0)')
        if [[ "$v" == "1" ]]; then ok "I3 — qoidalar yuklangan (HighErrorRate, LatencyHigh)"; else bad "I3 — Prometheus da ikkala alert koʻrinmayapti (restart qildingizmi?)"; return 1; fi ;;
    I4) v=$(pq 'ALERTS{alertname="HighErrorRate",alertstate="firing"}'); if [[ "$v" == "1" ]]; then ok "I4 — HighErrorRate firing"; else bad "I4 — HighErrorRate yonmayapti (~1.5 daqiqa kuting; ifoda xatolarni tutyaptimi?)"; return 1; fi ;;
    I5) r=$(dc exec -T alertmanager amtool config routes test --config.file=/etc/alertmanager/alertmanager.yml severity=critical 2>/dev/null | tr -d '\r\n ')
        if [[ "$r" == "oncall" ]]; then ok "I5 — severity=critical → oncall"; else bad "I5 — severity=critical → '${r:-?}' (oncall emas)"; return 1; fi ;;
    I6) if sink_has /oncall HighErrorRate; then ok "I6 — HighErrorRate sink /oncall ga yetib kelgan"; else bad "I6 — /oncall ga HighErrorRate kelmagan (I3–I5 ham kerak; Alertmanager restart)"; return 1; fi ;;
    I7) v=$(curl -fsS -m 8 "$GF/api/datasources/uid/prometheus/health" 2>/dev/null | python3 -I -c 'import sys,json
try: print(json.load(sys.stdin).get("status",""))
except Exception: print("")')
        if [[ "$v" == "OK" ]]; then ok "I7 — Grafana datasource sogʻlom"; else bad "I7 — datasource sogʻlom emas ('${v:-?}')"; return 1; fi ;;
    I8) v=$(curl -fsS -m 8 "$GF/api/dashboards/uid/shop-api" 2>/dev/null | python3 -I -c 'import sys,json,urllib.request,urllib.parse
prom=sys.argv[1]; bad=0; total=0
try:
    d=json.load(sys.stdin)["dashboard"]
    for p in d.get("panels",[]):
        for t in p.get("targets",[]):
            e=t.get("expr","").replace("$__rate_interval","1m"); total+=1
            u=prom+"/api/v1/query?"+urllib.parse.urlencode({"query":e})
            r=json.load(urllib.request.urlopen(u,timeout=8))["data"]["result"]
            if not r: bad+=1
    print(f"{total} {bad}")
except Exception: print("0 1")' "$PROM")
        read -r r v <<<"$v"
        if (( r >= 3 )) && [[ "$v" == "0" ]]; then ok "I8 — dashboard ning hamma ($r) paneli maʼlumot qaytaryapti"; else bad "I8 — bo'sh panel lar: $v / $r (yoki dashboard/Prometheus ishlamayapti)"; return 1; fi ;;
    I9) v=$(loki_get /loki/api/v1/label/job/values); if grep -qw 'shop-api' <<<"$v"; then ok "I9 — Loki da job=shop-api loglari bor"; else bad "I9 — Loki da job=shop-api yo'q"; return 1; fi ;;
    I10) v=$(loki_get /loki/api/v1/labels 120000000000)
        if grep -qw 'level' <<<"$v" && ! grep -qw 'order_id' <<<"$v"; then ok "I10 — label lar toza (level bor, order_id yo'q)"; else bad "I10 — label lar: ${v:-yoq} (level kerak, order_id bo'lmasligi kerak; faqat oxirgi 2 daqiqadagi loglar hisobga olinadi — ~2 daqiqa kuting)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · modul insidenti — tekshiruv"; for id in I1 I2 I3 I4 I5 I6 I7 I8 I9 I10; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "I1..I10"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "I1..I10"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,10p "$0"; exit 2 ;;
esac
