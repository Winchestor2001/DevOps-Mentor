#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 4-dars lab — Grafana (G1–G6)
#  Foydalanish:
#    ./monitoring-part4-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part4-lab.sh --task G1 | --hint G1
#    ./monitoring-part4-lab.sh --check G1 | --check all
#    ./monitoring-part4-lab.sh --lang latn|cyrl
#  Loyiha: 4-grafana.zip ni  unzip 4-grafana.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  Dashboard JSON: UI da yasab, Export → Export as JSON → Save to file bilan dashboards/shop.json ga saqlaysiz.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/4-grafana}"
GF="${GF:-http://127.0.0.1:3000}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

DASH="$LAB_DIR/dashboards/shop.json"
# dashboard JSON dagi barcha panel ifodalari (expr), bitta qatorda
exprs() { python3 -I -c 'import sys,json
try:
    d=json.load(open(sys.argv[1]))
    def walk(ps):
        for p in ps:
            for t in p.get("targets",[]) or []:
                yield t.get("expr","")
            yield from walk(p.get("panels",[]) or [])
    print("\n".join(walk(d.get("panels",[]))))
except Exception:
    pass' "$DASH" 2>/dev/null; }
npanels() { python3 -I -c 'import sys,json
try:
    d=json.load(open(sys.argv[1])); print(len([p for p in d.get("panels",[]) if p.get("type")!="row"]))
except Exception:
    print(0)' "$DASH" 2>/dev/null; }

do_setup() {
  head1 "Monitoring · 4-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 4-grafana.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 4-grafana.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    G1) pick "Stackni koʻtaring: docker compose up -d --build. Grafana http://127.0.0.1:3000 da ochilsin." \
             "Stack ни кўтаринг: docker compose up -d --build. Grafana http://127.0.0.1:3000 да очилсин." ;;
    G2) pick "provisioning/datasources/prometheus.yml: Prometheus datasource (uid: prometheus, url http://prometheus:9090, default). docker compose restart grafana." \
             "provisioning/datasources/prometheus.yml: Prometheus datasource (uid: prometheus, url http://prometheus:9090, default). docker compose restart grafana." ;;
    G3) pick "Dashboard «Shop API» (uid shop-api) da panel «Request rate»: sum(rate(http_requests_total[5m])). Export as JSON → dashboards/shop.json." \
             "Dashboard «Shop API» (uid shop-api) да panel «Request rate»: sum(rate(http_requests_total[5m])). Export as JSON → dashboards/shop.json." ;;
    G4) pick "RED: shop.json da yana 2 panel — Errors (5xx ulushi, status=~\"5..\") va Duration (histogram_quantile). Jami kamida 3 panel." \
             "RED: shop.json да яна 2 panel — Errors (5xx улуши, status=~\"5..\") ва Duration (histogram_quantile). Жами камида 3 panel." ;;
    G5) pick "Dashboard ga o‘zgaruvchi route (label_values(http_requests_total, route)) qo‘shing va kamida bitta panelda \$route dan foydalaning." \
             "Dashboard га ўзгарувчи route (label_values(http_requests_total, route)) қўшинг ва камида битта panel да \$route дан фойдаланинг." ;;
    G6) pick "Panel ifodalarida qo‘lda [5m] o‘rniga \$__rate_interval ishlating (barcha rate(...) larda)." \
             "Panel ифодаларида қўлда [5m] ўрнига \$__rate_interval ишлатинг (барча rate(...) ларда)." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    G1) echo "docker compose up -d --build" ;;
    G2) echo "apiVersion: 1 / datasources: - name: Prometheus, type: prometheus, uid: prometheus, access: proxy, url: http://prometheus:9090, isDefault: true" ;;
    G3) echo "Grafana → Dashboards → Shop API → Add visualization; keyin Export → Export as JSON (Export for sharing externally NI YOQMANG) → Save to file" ;;
    G4) echo "Errors: sum(rate(...{status=~\"5..\"}[5m])) / sum(rate(...[5m]));  Duration: histogram_quantile(0.95, sum by (le) (rate(..._bucket[5m])))" ;;
    G5) echo "Dashboard settings → Variables → Add: Type Query, Query: label_values(http_requests_total, route); panelda {route=\"\$route\"}" ;;
    G6) echo "rate(http_requests_total[\$__rate_interval])" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" uid r e
  case "$id" in
    G1) if curl -fsS -m 3 "$GF/api/health" 2>/dev/null | grep -q '"database": *"ok"'; then ok "G1 — Grafana ishlayapti"; else bad "G1 — Grafana ishlamayapti (docker compose up -d --build)"; return 1; fi ;;
    G2) [[ -s "$LAB_DIR/provisioning/datasources/prometheus.yml" ]] || { bad "G2 — provisioning/datasources/prometheus.yml yo'q"; return 1; }
        uid=$(curl -fsS -m 5 "$GF/api/datasources/uid/prometheus" 2>/dev/null | python3 -I -c 'import sys,json
try:
    d=json.load(sys.stdin); print(d["type"], d["url"])
except Exception:
    print("")')
        if [[ "$uid" != "prometheus http://prometheus:9090" ]]; then bad "G2 — datasource (uid prometheus, url http://prometheus:9090) topilmadi; restart qildingizmi?"; return 1; fi
        r=$(curl -fsS -m 8 "$GF/api/datasources/proxy/uid/prometheus/api/v1/query?query=up" 2>/dev/null | grep -c '"status":"success"')
        if [[ "$r" == "1" ]]; then ok "G2 — datasource ulangan va Prometheus javob beryapti"; else bad "G2 — datasource Prometheus ga ulana olmayapti"; return 1; fi ;;
    G3) [[ -s "$DASH" ]] || { bad "G3 — dashboards/shop.json yo'q"; return 1; }
        e=$(exprs)
        if ! grep -q 'rate(http_requests_total' <<<"$e"; then bad "G3 — shop.json da rate(http_requests_total ... ) panel topilmadi"; return 1; fi
        r=$(curl -fsS -m 5 "$GF/api/dashboards/uid/shop-api" 2>/dev/null | grep -c '"uid":"shop-api"')
        if [[ "$r" -ge 1 ]]; then ok "G3 — dashboard shop-api yuklangan, panel bor"; else bad "G3 — Grafana da dashboard shop-api yo'q (provisioning, 10 s kuting)"; return 1; fi ;;
    G4) [[ -s "$DASH" ]] || { bad "G4 — dashboards/shop.json yo'q"; return 1; }
        e=$(exprs); r=$(npanels)
        if (( r >= 3 )) && grep -q 'status=~"5' <<<"$e" && grep -q 'histogram_quantile' <<<"$e"; then ok "G4 — RED: $r panel (Rate, Errors, Duration)"; \
        else bad "G4 — kamida 3 panel, status=~\"5..\" va histogram_quantile kerak (hozir panel: $r)"; return 1; fi ;;
    G5) [[ -s "$DASH" ]] || { bad "G5 — dashboards/shop.json yo'q"; return 1; }
        e=$(exprs)
        if python3 -I -c 'import sys,json
d=json.load(open(sys.argv[1]))
sys.exit(0 if any(v.get("name")=="route" for v in d.get("templating",{}).get("list",[])) else 1)' "$DASH" 2>/dev/null && grep -q '\$route\|\${route}' <<<"$e"
        then ok "G5 — route o'zgaruvchisi bor va panelda ishlatilgan"; else bad "G5 — templating da route yo'q yoki panelda \$route ishlatilmagan"; return 1; fi ;;
    G6) [[ -s "$DASH" ]] || { bad "G6 — dashboards/shop.json yo'q"; return 1; }
        e=$(exprs)
        if grep -q 'rate(' <<<"$e" && grep -q '__rate_interval' <<<"$e" && ! grep 'rate(' <<<"$e" | grep -qE '\[[0-9]+[smh]\]'
        then ok "G6 — barcha rate lar \$__rate_interval da"; else bad "G6 — qo‘lda [5m] qolgan yoki \$__rate_interval yo'q"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 4-dars — tekshiruv"; for id in G1 G2 G3 G4 G5 G6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "G1..G6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "G1..G6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
