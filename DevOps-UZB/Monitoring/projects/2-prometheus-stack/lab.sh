#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 2-dars lab — Prometheus, scrape, exporterlar (P1–P6)
#  Foydalanish:
#    ./monitoring-part2-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part2-lab.sh --task P1 | --hint P1
#    ./monitoring-part2-lab.sh --check P1 | --check all
#    ./monitoring-part2-lab.sh --lang latn|cyrl
#  Loyiha: 2-prometheus-stack.zip ni  unzip 2-prometheus-stack.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/2-prometheus-stack}"
PROM="${PROM:-http://127.0.0.1:9090}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

# Prometheus API: oxirgi qiymat (instant) va oxirgi 30 daqiqadagi eng kichik qiymat (range)
qlast() { curl -fsS -m 5 -G "$PROM/api/v1/query" --data-urlencode "query=$1" 2>/dev/null \
  | python3 -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]
    print(r[0]["value"][1] if r else "")
except Exception:
    print("")'; }
qmin30() { local now; now=$(date +%s)
  curl -fsS -m 8 -G "$PROM/api/v1/query_range" --data-urlencode "query=$1" --data-urlencode "start=$((now-1800))" --data-urlencode "end=$now" --data-urlencode "step=5" 2>/dev/null \
  | python3 -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]
    v=[float(x[1]) for s in r for x in s["values"]]
    print(min(v) if v else "")
except Exception:
    print("")'; }
is1() { [[ "$1" == "1" || "$1" == "1.0" ]]; }

do_setup() {
  head1 "Monitoring · 2-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 2-prometheus-stack.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 2-prometheus-stack.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    P1) pick "Stackni koʻtaring: docker compose up -d --build. http://127.0.0.1:9090 (Prometheus) va http://127.0.0.1:8000/metrics ochilsin." \
             "Stack ни кўтаринг: docker compose up -d --build. http://127.0.0.1:9090 (Prometheus) ва http://127.0.0.1:8000/metrics очилсин." ;;
    P2) pick "curl http://127.0.0.1:8000/metrics chiqishidagi # TYPE qatorlariga qarab metrics.txt ni toʻldiring: http_requests_total=..., process_resident_memory_bytes=..., http_request_duration_seconds=... (counter | gauge | histogram)." \
             "curl http://127.0.0.1:8000/metrics чиқишидаги # TYPE қаторларига қараб metrics.txt ни тўлдиринг: http_requests_total=..., process_resident_memory_bytes=..., http_request_duration_seconds=... (counter | gauge | histogram)." ;;
    P3) pick "prometheus.yml ga job shop-api qoʻshing (target app:8000), Prometheus ni qayta ishga tushiring. up{job=\"shop-api\"} = 1 boʻlsin." \
             "prometheus.yml га job shop-api қўшинг (target app:8000), Prometheus ни қайта ишга туширинг. up{job=\"shop-api\"} = 1 бўлсин." ;;
    P4) pick "prometheus.yml ga job node qoʻshing (target node-exporter:9100). up{job=\"node\"} = 1 boʻlsin." \
             "prometheus.yml га job node қўшинг (target node-exporter:9100). up{job=\"node\"} = 1 бўлсин." ;;
    P5) pick "docker compose stop app, ~15 soniya kuting, Prometheus da up{job=\"shop-api\"} = 0 ni koʻring; up.txt ga 0 yozing. Soʻng docker compose start app." \
             "docker compose stop app, ~15 сония кутинг, Prometheus да up{job=\"shop-api\"} = 0 ни кўринг; up.txt га 0 ёзинг. Сўнг docker compose start app." ;;
    P6) pick "Tayyor blackbox job: probe_success{job=\"blackbox\"} qiymatini koʻring va probe.txt ga yozing." \
             "Тайёр blackbox job: probe_success{job=\"blackbox\"} қийматини кўринг ва probe.txt га ёзинг." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    P1) echo "docker compose up -d --build" ;;
    P2) echo "curl -s http://127.0.0.1:8000/metrics | grep '^# TYPE'" ;;
    P3) echo "- job_name: shop-api  /  static_configs: - targets: [\"app:8000\"]  — keyin: docker compose restart prometheus" ;;
    P4) echo "- job_name: node  /  static_configs: - targets: [\"node-exporter:9100\"]  — keyin: docker compose restart prometheus" ;;
    P5) echo "docker compose stop app  →  kuting  →  Prometheus UI: up{job=\"shop-api\"}  →  docker compose start app" ;;
    P6) echo "Prometheus UI: probe_success{job=\"blackbox\"}" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" v s
  case "$id" in
    P1) if curl -fsS -m 3 "$PROM/-/ready" >/dev/null 2>&1 && curl -fsS -m 3 http://127.0.0.1:8000/metrics 2>/dev/null | grep -q '^# TYPE http_requests_total counter'
        then ok "P1 — Prometheus va shop-api /metrics ishlayapti"; else bad "P1 — stack ishlamayapti (docker compose up -d --build)"; return 1; fi ;;
    P2) [[ -s "$LAB_DIR/metrics.txt" ]] || { bad "P2 — metrics.txt yo'q"; return 1; }
        s=$(tr 'A-Z' 'a-z' < "$LAB_DIR/metrics.txt" | tr -d ' \r')
        if grep -qx 'http_requests_total=counter' <<<"$s" && grep -qx 'process_resident_memory_bytes=gauge' <<<"$s" && grep -qx 'http_request_duration_seconds=histogram' <<<"$s"
        then ok "P2 — metrika turlari to'g'ri"; else bad "P2 — kamida bitta tur noto'g'ri"; return 1; fi ;;
    P3) v=$(qlast 'up{job="shop-api"}'); if is1 "$v"; then ok "P3 — shop-api scrape qilinyapti (up=1)"; else bad "P3 — up{job=\"shop-api\"} = 1 emas (job va restart ni tekshiring)"; return 1; fi ;;
    P4) v=$(qlast 'up{job="node"}'); if is1 "$v"; then ok "P4 — node-exporter scrape qilinyapti (up=1)"; else bad "P4 — up{job=\"node\"} = 1 emas"; return 1; fi ;;
    P5) [[ -s "$LAB_DIR/up.txt" ]] && [[ "$(tr -d ' \r\n' < "$LAB_DIR/up.txt")" == "0" ]] || { bad "P5 — up.txt da 0 yo'q"; return 1; }
        v=$(qmin30 'up{job="shop-api"}'); s=$(qlast 'up{job="shop-api"}')
        if [[ "$v" == "0" || "$v" == "0.0" ]] && is1 "$s"; then ok "P5 — up=0 kuzatilgan va ilova qayta ishga tushirilgan"; \
        else bad "P5 — oxirgi 30 daqiqada up=0 yo'q yoki ilova hali to'xtab turibdi (docker compose start app)"; return 1; fi ;;
    P6) v=$(qlast 'probe_success{job="blackbox"}'); [[ -s "$LAB_DIR/probe.txt" ]] || { bad "P6 — probe.txt yo'q"; return 1; }
        if is1 "$v" && [[ "$(tr -d ' \r\n' < "$LAB_DIR/probe.txt")" == "1" ]]; then ok "P6 — probe_success = 1"; else bad "P6 — probe_success yoki probe.txt noto'g'ri"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 2-dars — tekshiruv"; for id in P1 P2 P3 P4 P5 P6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "P1..P6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "P1..P6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,10p "$0"; exit 2 ;;
esac
