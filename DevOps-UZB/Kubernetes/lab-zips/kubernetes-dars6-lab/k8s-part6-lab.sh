#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 6-dars lab — Gateway API, TLS (K24–K31)
#  Foydalanish:
#    ./k8s-part6-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part6-lab.sh --task K26 | --hint K26
#    ./k8s-part6-lab.sh --check K26 | --check all
#    ./k8s-part6-lab.sh --lang latn|cyrl
#  Gateway API CRD: v1.7.0. Controller: NGINX Gateway Fabric v2.8.1 (GatewayClass nginx).
#  TLS sertifikati ~/k8s-lab/tls/ ichida (fayllar gitga qoʻshilmaydi).
#  Oxirida: kubectl delete namespace gw-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"
NS="gw-lab"
GWAPI_CRDS="https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml"
NGF_CRDS="https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.8.1/deploy/crds.yaml"
NGF_DEPLOY="https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.8.1/deploy/default/deploy.yaml"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_DIM=""; C_B=""; C_0=""
fi
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

k() { kubectl --context "$CTX" "$@"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Kubernetes · 6-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR/tls"
  ok "~/k8s-lab tayyor"
  warn "$(pick "Gateway API CRD va NGINX Gateway Fabric 7-darsdan keyin ham qoladi; kerak boʻlmasa oʻchirishni lab oxirida koʻrsating." "Gateway API CRD ва NGINX Gateway Fabric 7-дарсдан кейин ҳам қолади; керак бўлмаса ўчиришни лаб охирида кўрсатинг.")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K24) say "$(pick "K24 — GatewayClass nginx qabul qilingan (Accepted=True). Gateway API CRD va NGINX Gateway Fabric v2.8.1 ni oʻrnating." \
                     "K24 — GatewayClass nginx қабул қилинган (Accepted=True). Gateway API CRD ва NGINX Gateway Fabric v2.8.1 ни ўрнатинг.")" ;;
    K25) say "$(pick "K25 — Namespace gw-lab; Deployment web6 (busybox:1.36, 8080 da 'salom-web' javob beradi); ClusterIP Service web6 (port 80 → targetPort 8080)." \
                     "K25 — Namespace gw-lab; Deployment web6 (busybox:1.36, 8080 да 'salom-web' жавоб беради); ClusterIP Service web6 (port 80 → targetPort 8080).")" ;;
    K26) say "$(pick "K26 — Gateway web-gw (gw-lab): gatewayClassName nginx, HTTP listener port 80, hostname web.lab.local. Programmed=True boʻlsin." \
                     "K26 — Gateway web-gw (gw-lab): gatewayClassName nginx, HTTP listener port 80, hostname web.lab.local. Programmed=True бўлсин.")" ;;
    K27) say "$(pick "K27 — HTTPRoute web6 (gw-lab): parentRefs web-gw, hostname web.lab.local, path / → Service web6 port 80." \
                     "K27 — HTTPRoute web6 (gw-lab): parentRefs web-gw, hostname web.lab.local, path / → Service web6 port 80.")" ;;
    K28) say "$(pick "K28 — Klaster ichidan Gateway orqali HTTP so'rov: Host: web.lab.local bilan javob 'salom-web' boʻlsin (servis nomi: web-gw-nginx)." \
                     "K28 — Кластер ичидан Gateway орқали HTTP сўров: Host: web.lab.local билан жавоб 'salom-web' бўлсин (сервис номи: web-gw-nginx).")" ;;
    K29) say "$(pick "K29 — TLS Secret web6-tls (gw-lab, turi kubernetes.io/tls). Oʻz-oʻzidan imzolangan sertifikat ~/k8s-lab/tls/ da yarating." \
                     "K29 — TLS Secret web6-tls (gw-lab, тури kubernetes.io/tls). Ўз-ўзидан имзоланган сертификат ~/k8s-lab/tls/ да яратинг.")" ;;
    K30) say "$(pick "K30 — Gateway web-gw ga HTTPS listener qoʻshing: port 443, protocol HTTPS, hostname web.lab.local, tls certificateRefs web6-tls. Programmed=True boʻlsin." \
                     "K30 — Gateway web-gw га HTTPS listener қўшинг: port 443, protocol HTTPS, hostname web.lab.local, tls certificateRefs web6-tls. Programmed=True бўлсин.")" ;;
    K31) say "$(pick "K31 — Klaster ichidan HTTPS orqali (sertifikat tekshirilmasin) web.lab.local uchun javob 'salom-web' boʻlsin." \
                     "K31 — Кластер ичидан HTTPS орқали (сертификат текширилмасин) web.lab.local учун жавоб 'salom-web' бўлсин.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K24) say "kubectl apply --server-side -f $GWAPI_CRDS ; kubectl apply --server-side -f $NGF_CRDS ; kubectl apply -f $NGF_DEPLOY" ;;
    K25) say "YAML: Namespace → Deployment (command: sh -c 'mkdir -p /www && echo salom-web > /www/index.html && httpd -f -p 8080 -h /www') → Service (port 80, targetPort 8080)" ;;
    K26) say "spec: gatewayClassName: nginx; listeners: - name: http, port: 80, protocol: HTTP, hostname: web.lab.local" ;;
    K27) say "spec: parentRefs: [{name: web-gw}]; hostnames: [web.lab.local]; rules: - matches: [path: {type: PathPrefix, value: /}], backendRefs: [{name: web6, port: 80}]" ;;
    K28) say "kubectl run t --rm -i --restart=Never -n gw-lab --image=busybox:1.36 -- wget -qO- --header='Host: web.lab.local' http://web-gw-nginx.gw-lab.svc.cluster.local/" ;;
    K29) say "openssl req -x509 -newkey rsa:2048 -nodes -keyout ~/k8s-lab/tls/key.pem -out ~/k8s-lab/tls/cert.pem -days 1 -subj '/CN=web.lab.local' ; kubectl create secret tls web6-tls -n gw-lab --cert=... --key=..." ;;
    K30) say "listeners ro'yxatiga qo'shing: name: https, port: 443, protocol: HTTPS, hostname: web.lab.local, tls: {mode: Terminate, certificateRefs: [{kind: Secret, name: web6-tls}]}" ;;
    K31) say "kubectl run t --rm -i --restart=Never -n gw-lab --image=curlimages/curl:8.11.1 -- curl -sk --connect-to web.lab.local:443:web-gw-nginx.gw-lab.svc.cluster.local:443 https://web.lab.local/" ;;
  esac
}

# ---------------------------------------------------------------- checks
avail() { local v; v="$(k get deployment "$1" -n "$2" -o jsonpath='{.status.availableReplicas}' 2>/dev/null)"; printf '%s' "${v:-0}"; }

check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K24)
      out="$(k get gatewayclass nginx -o jsonpath='{.status.conditions[?(@.type=="Accepted")].status}' 2>/dev/null)"
      if [[ "$out" == "True" ]]; then ok "$(pick "GatewayClass nginx: Accepted=True" "GatewayClass nginx: Accepted=True")"; rc=0
      else bad "$(pick "GatewayClass nginx yoʻq yoki qabul qilinmagan (CRD yoki controller ni tekshiring)" "GatewayClass nginx йўқ ёки қабул қилинмаган (CRD ёки controller ни текширинг)")"; fi ;;
    K25)
      if [[ "$(avail web6 "$NS")" -ge 1 && "$(k get svc web6 -n "$NS" -o jsonpath='{.spec.ports[0].port}' 2>/dev/null)" == "80" ]]; then
        ok "$(pick "Deployment web6 tayyor, Service web6 port 80" "Deployment web6 тайёр, Service web6 port 80")"; rc=0
      else bad "$(pick "web6 Deployment tayyor emas yoki Service web6 port 80 da emas" "web6 Deployment тайёр эмас ёки Service web6 port 80 да эмас")"; fi ;;
    K26)
      out="$(k get gateway web-gw -n "$NS" -o jsonpath='{.spec.gatewayClassName} {.spec.listeners[0].port} {.spec.listeners[0].hostname} {.status.conditions[?(@.type=="Programmed")].status}' 2>/dev/null)"
      if [[ "$out" == "nginx 80 web.lab.local True" ]]; then ok "$(pick "Gateway web-gw: nginx, :80, web.lab.local, Programmed" "Gateway web-gw: nginx, :80, web.lab.local, Programmed")"; rc=0
      else bad "$(pick "Gateway web-gw notoʻgʻri yoki Programmed emas (${out:-yoʻq})" "Gateway web-gw нотўғри ёки Programmed эмас (${out:-йўқ})")"; fi ;;
    K27)
      out="$(k get httproute web6 -n "$NS" -o jsonpath='{.spec.parentRefs[0].name} {.spec.hostnames[0]} {.spec.rules[0].backendRefs[0].name} {.spec.rules[0].backendRefs[0].port}' 2>/dev/null)"
      if [[ "$out" == "web-gw web.lab.local web6 80" ]]; then ok "$(pick "HTTPRoute web6: web-gw → web6:80" "HTTPRoute web6: web-gw → web6:80")"; rc=0
      else bad "$(pick "HTTPRoute web6 notoʻgʻri yoki yoʻq (${out:-yoʻq})" "HTTPRoute web6 нотўғри ёки йўқ (${out:-йўқ})")"; fi ;;
    K28)
      out="$(k run "gw-check-$$" -n "$NS" --rm -i --restart=Never --image=busybox:1.36 -- wget -qO- -T 5 --header='Host: web.lab.local' http://web-gw-nginx.$NS.svc.cluster.local/ 2>/dev/null)"
      if [[ "$out" == *salom-web* ]]; then ok "$(pick "Gateway orqali HTTP javob: salom-web" "Gateway орқали HTTP жавоб: salom-web")"; rc=0
      else bad "$(pick "Gateway orqali HTTP javob yoʻq (Gateway, HTTPRoute yoki Host ni tekshiring)" "Gateway орқали HTTP жавоб йўқ (Gateway, HTTPRoute ёки Host ни текширинг)")"; fi ;;
    K29)
      out="$(k get secret web6-tls -n "$NS" -o jsonpath='{.type}' 2>/dev/null)"
      if [[ "$out" == "kubernetes.io/tls" ]]; then ok "$(pick "Secret web6-tls: turi kubernetes.io/tls" "Secret web6-tls: тури kubernetes.io/tls")"; rc=0
      else bad "$(pick "Secret web6-tls yoʻq yoki turi notoʻgʻri (${out:-yoʻq})" "Secret web6-tls йўқ ёки тури нотўғри (${out:-йўқ})")"; fi ;;
    K30)
      out="$(k get gateway web-gw -n "$NS" -o jsonpath='{.spec.listeners[?(@.port==443)].protocol} {.spec.listeners[?(@.port==443)].tls.certificateRefs[0].name} {.status.conditions[?(@.type=="Programmed")].status}' 2>/dev/null)"
      if [[ "$out" == "HTTPS web6-tls True" ]]; then ok "$(pick "Gateway: 443 HTTPS listener, TLS web6-tls, Programmed" "Gateway: 443 HTTPS listener, TLS web6-tls, Programmed")"; rc=0
      else bad "$(pick "443 HTTPS listener yoʻq yoki TLS secret bogʻlanmagan (${out:-yoʻq})" "443 HTTPS listener йўқ ёки TLS secret боғланмаган (${out:-йўқ})")"; fi ;;
    K31)
      out="$(k run "gw-tls-$$" -n "$NS" --rm -i --restart=Never --image=curlimages/curl:8.11.1 -- curl -sk --max-time 10 --connect-to "web.lab.local:443:web-gw-nginx.$NS.svc.cluster.local:443" https://web.lab.local/ 2>/dev/null)"
      if [[ "$out" == *salom-web* ]]; then ok "$(pick "Gateway orqali HTTPS javob: salom-web" "Gateway орқали HTTPS жавоб: salom-web")"; rc=0
      else bad "$(pick "Gateway orqali HTTPS javob yoʻq (TLS secret, listener yoki SNI ni tekshiring)" "Gateway орқали HTTPS жавоб йўқ (TLS secret, listener ёки SNI ни текширинг)")"; fi ;;
    *) bad "$(pick "noma'lum topshiriq: $id" "номаълум топшириқ: $id")" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-K}"; shift ;;
    --task) ACTION=task; ARG="$2"; shift ;;
    --hint) ACTION=hint; ARG="$2"; shift ;;
    --check) ACTION=check; ARG="${2:-all}"; [[ "$ARG" == --* || -z "$ARG" ]] && ARG=all || shift ;;
    --target) shift ;;
    --lang) LAB_LANG="$2"; shift ;;
    --version) say "$LAB_VERSION"; exit 0 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) bad "noma'lum argument: $1"; exit 2 ;;
  esac
  shift
done
[[ "$LAB_LANG" == "latn" || "$LAB_LANG" == "cyrl" ]] || { bad "--lang latn|cyrl bo'lishi kerak"; exit 2; }

case "$ACTION" in
  setup) do_setup ;;
  task) task_text "$ARG" ;;
  hint) hint_text "$ARG" ;;
  check)
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K24 K25 K26 K27 K28 K29 K30 K31"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
