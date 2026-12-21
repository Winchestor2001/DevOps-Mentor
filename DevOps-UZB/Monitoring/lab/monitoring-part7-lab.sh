#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 7-dars lab (qoʻshimcha) — Treys va Kubernetes monitoringi (T1–T7)
#  Foydalanish:
#    ./monitoring-part7-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part7-lab.sh --task T1 | --hint T1
#    ./monitoring-part7-lab.sh --check T1 | --check all
#    ./monitoring-part7-lab.sh --lang latn|cyrl
#  Loyiha: 7-tracing-k8s.zip ni  unzip 7-tracing-k8s.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  T1–T4: docker compose (treys). T5–T7: kind klaster `mon` + kube-prometheus-stack (Kubernetes moduli asosida).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/7-tracing-k8s}"
TEMPO="${TEMPO:-http://127.0.0.1:3200}"
KCTX="${KCTX:-kind-mon}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

k() { kubectl --context "$KCTX" "$@"; }
# trace_info ID -> "<xizmatlar (vergul bilan)> <xato span bormi 0/1>"; trace topilmasa "- 0"
trace_info() { curl -fsS -m 8 -H 'Accept: application/json' "$TEMPO/api/traces/$1" 2>/dev/null | python3 -I -c 'import sys,json
try:
    t=json.load(sys.stdin); svc=set(); err=0
    for b in t["batches"]:
        for a in b["resource"]["attributes"]:
            if a["key"]=="service.name": svc.add(a["value"]["stringValue"])
        for ss in b["scopeSpans"]:
            for sp in ss["spans"]:
                if sp.get("status",{}).get("code")=="STATUS_CODE_ERROR": err=1
    print(",".join(sorted(svc)) or "-", err)
except Exception:
    print("- 0")'; }
idfile() { [[ -s "$LAB_DIR/$1" ]] && tr -d ' \r\n' < "$LAB_DIR/$1" | tr 'A-F' 'a-f'; }
prom_up() { k get --raw '/api/v1/namespaces/monitoring/services/kps-kube-prometheus-stack-prometheus:9090/proxy/api/v1/query?query=up%7Bjob%3D%22shop-api%22%7D' 2>/dev/null \
  | python3 -I -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]; print(r[0]["value"][1] if r else "")
except Exception: print("")'; }

do_setup() {
  head1 "Monitoring · 7-dars lab — muhit"
  local c
  for c in docker python3 kind helm kubectl; do command -v "$c" >/dev/null 2>&1 && ok "$c bor" || { bad "$c topilmadi (oʻrnatish: macOS — brew install kind kubectl helm; Linux — saytdagi Monitoring 7.5-boʻlim; docker — Docker moduli)"; return 1; }; done
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 7-tracing-k8s.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 7-tracing-k8s.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    T1) pick "Treys stackini koʻtaring: docker compose up -d --build; Tempo (:3200/ready ~30 s) tayyor boʻlgach ./load.sh. shop-api → payments soʻrovlari Tempo da paydo boʻlsin." \
             "Treys stack ини кўтаринг: docker compose up -d --build; Tempo (:3200/ready ~30 с) тайёр бўлгач ./load.sh. shop-api → payments сўровлари Tempo да пайдо бўлсин." ;;
    T2) pick "Tempo dan POST /checkout trace ini toping (ikki servis: shop-api va payments); traceID ni trace.txt ga yozing." \
             "Tempo дан POST /checkout trace ини топинг (икки сервис: shop-api ва payments); traceID ни trace.txt га ёзинг." ;;
    T3) pick "Shu trace da qaysi servis eng koʻp vaqt oladi? Servis nomini slow.txt ga yozing." \
             "Шу trace да қайси сервис энг кўп вақт олади? Сервис номини slow.txt га ёзинг." ;;
    T4) pick "Xato bilan tugagan (STATUS_CODE_ERROR) POST /checkout trace ini toping; traceID ni error-trace.txt ga yozing." \
             "Хато билан тугаган (STATUS_CODE_ERROR) POST /checkout trace ини топинг; traceID ни error-trace.txt га ёзинг." ;;
    T5) pick "kind klaster mon yarating, shop-api:7 image ni yigʻib klasterga yuklang, k8s/shop.yaml ni qoʻllang. Deployment shop-api tayyor boʻlsin." \
             "kind кластер mon яратинг, shop-api:7 image ни йиғиб кластерга юкланг, k8s/shop.yaml ни қўлланг. Deployment shop-api тайёр бўлсин." ;;
    T6) pick "helm bilan kube-prometheus-stack ni (release kps, namespace monitoring, -f k8s/values.yaml) oʻrnating. Prometheus pod Running boʻlsin." \
             "helm билан kube-prometheus-stack ни (release kps, namespace monitoring, -f k8s/values.yaml) ўрнатинг. Prometheus pod Running бўлсин." ;;
    T7) pick "k8s/servicemonitor.yaml: shop-api Service ini (app=shop-api, port http, /metrics) Prometheus ga taniting. up{job=\"shop-api\"} = 1 boʻlsin." \
             "k8s/servicemonitor.yaml: shop-api Service ини (app=shop-api, port http, /metrics) Prometheus га таништиринг. up{job=\"shop-api\"} = 1 бўлсин." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T1) echo "docker compose up -d --build; curl -s http://127.0.0.1:3200/ready; ./load.sh" ;;
    T2) echo 'curl -s "http://127.0.0.1:3200/api/search?tags=service.name%3Dshop-api&limit=50" — rootTraceName "POST /checkout" li birini oling' ;;
    T3) echo 'curl -s -H "Accept: application/json" http://127.0.0.1:3200/api/traces/<ID> — span lar davomiyligi (endTimeUnixNano − startTimeUnixNano)' ;;
    T4) echo "trace ichida status.code = STATUS_CODE_ERROR bor (har 10-chi toʻlov)" ;;
    T5) echo "kind create cluster --name mon; docker build -t shop-api:7 .; kind load docker-image shop-api:7 --name mon; kubectl apply -f k8s/shop.yaml" ;;
    T6) echo "helm repo add prometheus-community https://prometheus-community.github.io/helm-charts; helm install kps prometheus-community/kube-prometheus-stack -n monitoring --create-namespace -f k8s/values.yaml" ;;
    T7) echo "ServiceMonitor: spec.selector.matchLabels: {app: shop-api}; spec.endpoints: - port: http, path: /metrics; kubectl apply -f k8s/servicemonitor.yaml" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" t svc err r
  case "$id" in
    T1) r=$(curl -fsS -m 3 "$TEMPO/ready" 2>/dev/null)
        t=$(curl -fsS -m 8 "$TEMPO/api/search?tags=service.name%3Dpayments&limit=5" 2>/dev/null | python3 -I -c 'import sys,json
try: print(len(json.load(sys.stdin)["traces"]))
except Exception: print(0)')
        if [[ "$r" == "ready" && "$t" -ge 1 ]]; then ok "T1 — Tempo tayyor, payments servisi treyslari bor"; else bad "T1 — Tempo tayyor emas yoki treyslar yo'q (30 s kuting, ./load.sh)"; return 1; fi ;;
    T2) t=$(idfile trace.txt) || { bad "T2 — trace.txt yo'q"; return 1; }
        read -r svc err <<<"$(trace_info "$t")"
        if [[ "$svc" == "payments,shop-api" ]]; then ok "T2 — trace topildi: shop-api + payments"; else bad "T2 — bu trace da ikkala servis yo'q ($svc)"; return 1; fi ;;
    T3) [[ -s "$LAB_DIR/slow.txt" ]] || { bad "T3 — slow.txt yo'q"; return 1; }
        if [[ "$(tr -d ' \r\n' < "$LAB_DIR/slow.txt" | tr 'A-Z' 'a-z')" == "payments" ]]; then ok "T3 — eng sekin servis: payments"; else bad "T3 — noto'g'ri servis (span davomiyliklarini solishtiring)"; return 1; fi ;;
    T4) t=$(idfile error-trace.txt) || { bad "T4 — error-trace.txt yo'q"; return 1; }
        read -r svc err <<<"$(trace_info "$t")"
        if [[ "$svc" == "payments,shop-api" && "$err" == "1" ]]; then ok "T4 — xato bilan tugagan trace topildi"; else bad "T4 — bu trace da xato yo'q yoki /checkout trace emas ($svc, xato=$err)"; return 1; fi ;;
    T5) r=$(k get deploy shop-api -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
        if [[ "$r" == "1" ]]; then ok "T5 — klaster mon da Deployment shop-api tayyor"; else bad "T5 — Deployment shop-api tayyor emas (kind klaster mon, image yuklash, kubectl apply)"; return 1; fi ;;
    T6) r=$(k -n monitoring get pod prometheus-kps-kube-prometheus-stack-prometheus-0 -o jsonpath='{.status.phase}' 2>/dev/null)
        if [[ "$r" == "Running" ]]; then ok "T6 — kube-prometheus-stack: Prometheus pod Running"; else bad "T6 — Prometheus pod Running emas (helm install kps ..., 2–4 daqiqa kuting)"; return 1; fi ;;
    T7) [[ -s "$LAB_DIR/k8s/servicemonitor.yaml" ]] && grep -q 'kind: ServiceMonitor' "$LAB_DIR/k8s/servicemonitor.yaml" || { bad "T7 — k8s/servicemonitor.yaml (kind: ServiceMonitor) yo'q"; return 1; }
        r=$(prom_up)
        if [[ "$r" == "1" ]]; then ok "T7 — Prometheus shop-api ni topdi (up=1)"; else bad "T7 — up{job=\"shop-api\"} = 1 emas (kubectl apply va ~2 daqiqa kuting)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 7-dars — tekshiruv"; for id in T1 T2 T3 T4 T5 T6 T7; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "T1..T7"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "T1..T7"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
