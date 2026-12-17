#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 5-dars lab — Alert va Alertmanager (A1–A6)
#  Foydalanish:
#    ./monitoring-part5-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part5-lab.sh --task A1 | --hint A1
#    ./monitoring-part5-lab.sh --check A1 | --check all
#    ./monitoring-part5-lab.sh --lang latn|cyrl
#  Loyiha: 5-alertmanager.zip ni  unzip 5-alertmanager.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  «Telegram» oʻrniga sink servisi: xabarlar http://127.0.0.1:5001/received da koʻrinadi.
#  Stack ~2 daqiqa ishlagach tekshiring (alert uchun `for:` kutiladi).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/5-alertmanager}"
PROM="${PROM:-http://127.0.0.1:9090}"
AM="${AM:-http://127.0.0.1:9093}"
SINK="${SINK:-http://127.0.0.1:5001}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
# alert_info NOM -> "<holat> <severity> <summary bormi 0/1>"
alert_info() { curl -fsS -m 5 "$PROM/api/v1/alerts" 2>/dev/null | python3 -I -c 'import sys,json
n=sys.argv[1]
try:
    for a in json.load(sys.stdin)["data"]["alerts"]:
        if a["labels"].get("alertname")==n:
            print(a["state"], a["labels"].get("severity","-"), 1 if a.get("annotations",{}).get("summary") else 0); break
    else:
        print("yoq - 0")
except Exception:
    print("yoq - 0")' "$1"; }
# sink_has YOʻL ALERT -> 0 agar sink shu yoʻlga shu alert ni olgan bo'lsa
sink_has() { curl -fsS -m 5 "$SINK/received" 2>/dev/null | python3 -I -c 'import sys,json
p,n=sys.argv[1],sys.argv[2]
for l in sys.stdin:
    try: r=json.loads(l)
    except ValueError: continue
    if r.get("path")==p and n in r.get("alerts",[]): sys.exit(0)
sys.exit(1)' "$1" "$2"; }
amtool_ok() { dc exec -T alertmanager amtool check-config /etc/alertmanager/alertmanager.yml >/dev/null 2>&1; }

do_setup() {
  head1 "Monitoring · 5-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 5-alertmanager.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 5-alertmanager.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    A1) pick "Stackni koʻtaring: docker compose up -d --build. Prometheus :9090, Alertmanager :9093 va sink :5001 ochilsin." \
             "Stack ни кўтаринг: docker compose up -d --build. Prometheus :9090, Alertmanager :9093 ва sink :5001 очилсин." ;;
    A2) pick "rules/alerts.yml: alert HighErrorRate — 5xx ulushi (1m) > 0.01, for: 30s, severity: critical, annotations.summary. prometheus.yml ga rule_files va alerting (alertmanager:9093). promtool check rules, restart. Alert firing boʻlsin." \
             "rules/alerts.yml: alert HighErrorRate — 5xx улуши (1m) > 0.01, for: 30s, severity: critical, annotations.summary. prometheus.yml га rule_files ва alerting (alertmanager:9093). promtool check rules, restart. Alert firing бўлсин." ;;
    A3) pick "alertmanager.yml: route — severity=critical alertlar receiver oncall ga (webhook http://sink:5001/oncall), qolganlari team ga. group_by: [alertname]. amtool check-config. HighErrorRate sink ning /oncall iga kelsin." \
             "alertmanager.yml: route — severity=critical alertlar receiver oncall га (webhook http://sink:5001/oncall), қолганлари team га. group_by: [alertname]. amtool check-config. HighErrorRate sink нинг /oncall ига келсин." ;;
    A4) pick "rules/alerts.yml ga ikkinchi alert LatencyHigh: p95 (1m) > 0.1, for: 30s, severity: warning. U sink ning /team iga kelsin." \
             "rules/alerts.yml га иккинчи alert LatencyHigh: p95 (1m) > 0.1, for: 30s, severity: warning. У sink нинг /team ига келсин." ;;
    A5) pick "Silence: alertname=LatencyHigh uchun 1 soatlik silence yarating (amtool silence add yoki UI). Faol boʻlsin." \
             "Silence: alertname=LatencyHigh учун 1 соатлик silence яратинг (amtool silence add ёки UI). Фаол бўлсин." ;;
    A6) pick "alertmanager.yml ga inhibit_rules: critical alert firing boʻlsa, warning alert yuborilmasin (equal: [service]; ikkala alert ga label service: shop qoʻshing). amtool check-config." \
             "alertmanager.yml га inhibit_rules: critical alert firing бўлса, warning alert юборилмасин (equal: [service]; иккала alert га label service: shop қўшинг). amtool check-config." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    A1) echo "docker compose up -d --build" ;;
    A2) echo 'groups: - name: shop  rules: - alert: HighErrorRate  expr: (5xx rate[1m]) / (hamma rate[1m]) > 0.01  for: 30s  labels: {severity: critical}  annotations: {summary: "..."}; prometheus.yml: rule_files + alerting: alertmanagers: - static_configs: - targets: ["alertmanager:9093"]' ;;
    A3) echo 'route: receiver: team / group_by: [alertname] / routes: - matchers: [severity="critical"] receiver: oncall;  receivers: - name: oncall  webhook_configs: - url: http://sink:5001/oncall' ;;
    A4) echo 'histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket[1m]))) > 0.1' ;;
    A5) echo 'docker compose exec alertmanager amtool silence add alertname=LatencyHigh --duration=1h --comment=lab --alertmanager.url=http://localhost:9093' ;;
    A6) echo 'inhibit_rules: - source_matchers: [severity="critical"]  target_matchers: [severity="warning"]  equal: [service]' ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" st sv sm n
  case "$id" in
    A1) if curl -fsS -m 3 "$PROM/-/ready" >/dev/null 2>&1 && curl -fsS -m 3 "$AM/-/ready" >/dev/null 2>&1 && curl -fsS -m 3 "$SINK/received" >/dev/null 2>&1
        then ok "A1 — Prometheus, Alertmanager va sink ishlayapti"; else bad "A1 — stack ishlamayapti (docker compose up -d --build)"; return 1; fi ;;
    A2) [[ -s "$LAB_DIR/rules/alerts.yml" ]] || { bad "A2 — rules/alerts.yml yo'q"; return 1; }
        dc exec -T prometheus promtool check rules /etc/prometheus/rules/alerts.yml >/dev/null 2>&1 || { bad "A2 — promtool check rules xato beryapti"; return 1; }
        n=$(curl -fsS -m 5 "$PROM/api/v1/alertmanagers" 2>/dev/null | python3 -I -c 'import sys,json
try: print(len(json.load(sys.stdin)["data"]["activeAlertmanagers"]))
except Exception: print(0)')
        [[ "$n" -ge 1 ]] || { bad "A2 — Prometheus Alertmanager ni ko'rmayapti (alerting bo'limi va restart)"; return 1; }
        read -r st sv sm <<<"$(alert_info HighErrorRate)"
        if [[ "$st" == "firing" && "$sv" == "critical" && "$sm" == "1" ]]; then ok "A2 — HighErrorRate firing (critical, summary bor)"; \
        else bad "A2 — HighErrorRate: holat=$st severity=$sv summary=$sm (firing/critical/1 kerak; ~1.5 daqiqa kuting)"; return 1; fi ;;
    A3) amtool_ok || { bad "A3 — amtool check-config xato beryapti"; return 1; }
        if sink_has /oncall HighErrorRate; then ok "A3 — HighErrorRate sink /oncall ga yetib kelgan"; else bad "A3 — /oncall ga HighErrorRate kelmagan (route va restart: docker compose restart alertmanager)"; return 1; fi ;;
    A4) read -r st sv sm <<<"$(alert_info LatencyHigh)"
        [[ "$sv" == "warning" ]] || { bad "A4 — LatencyHigh (severity: warning) topilmadi (holat=$st)"; return 1; }
        if sink_has /team LatencyHigh; then ok "A4 — LatencyHigh sink /team ga yetib kelgan"; else bad "A4 — /team ga LatencyHigh kelmagan (kuting yoki route ni tekshiring)"; return 1; fi ;;
    A5) n=$(curl -fsS -m 5 "$AM/api/v2/silences" 2>/dev/null | python3 -I -c 'import sys,json
try:
    c=0
    for s in json.load(sys.stdin):
        if s["status"]["state"]=="active" and any(m["name"]=="alertname" and m["value"]=="LatencyHigh" for m in s["matchers"]): c+=1
    print(c)
except Exception: print(0)')
        if [[ "$n" -ge 1 ]]; then ok "A5 — LatencyHigh uchun faol silence bor"; else bad "A5 — faol silence topilmadi"; return 1; fi ;;
    A6) amtool_ok || { bad "A6 — amtool check-config xato beryapti"; return 1; }
        n=$(curl -fsS -m 5 "$AM/api/v2/status" 2>/dev/null | python3 -I -c 'import sys,json
try:
    o=json.load(sys.stdin)["config"]["original"]
    print(1 if all(k in o for k in ("inhibit_rules","critical","warning","equal")) else 0)
except Exception: print(0)')
        if [[ "$n" == "1" ]]; then ok "A6 — inhibit_rules (critical → warning) faol"; else bad "A6 — Alertmanager da inhibit_rules yo'q (restart qildingizmi?)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 5-dars — tekshiruv"; for id in A1 A2 A3 A4 A5 A6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "A1..A6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "A1..A6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
