#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · Yakuniy lab (F1–F4)
#  Modul tushunchalarini birlashtiradi: Deployment + probe + resources, ConfigMap env,
#  Service, HPA. Hammasi bitta namespace (final-lab) da.
#  Foydalanish:
#    ./k8s-final-lab.sh --setup K
#    ./k8s-final-lab.sh --task F2 | --hint F2
#    ./k8s-final-lab.sh --check F2 | --check all
#    ./k8s-final-lab.sh --lang latn|cyrl
#  Oxirida: kubectl delete namespace final-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_LANG="${LAB_LANG:-latn}"
NS="final-lab"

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
  head1 "Kubernetes · yakuniy lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  ok "yakuniy lab tayyor (namespace: $NS)"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    F1) say "$(pick "F1 — Deployment final-app (final-lab): 2 replica, busybox:1.36, command sleep 3600; readinessProbe exec test -f /tmp/ready; requests memory 32Mi." \
                    "F1 — Deployment final-app (final-lab): 2 replica, busybox:1.36, command sleep 3600; readinessProbe exec test -f /tmp/ready; requests memory 32Mi.")" ;;
    F2) say "$(pick "F2 — ConfigMap final-cfg (MSG=salom-final) yarating va final-app ga envFrom orqali ulang. Pod ichida echo \$MSG → salom-final." \
                    "F2 — ConfigMap final-cfg (MSG=salom-final) яратинг ва final-app га envFrom орқали уланг. Под ичида echo \$MSG → salom-final.")" ;;
    F3) say "$(pick "F3 — Service final-svc (ClusterIP): selector app=final-app, port 80 → targetPort 8080. (Deployment ga 8080 da httpd qo'shing yoki sinov uchun port o'zgartiring.)" \
                    "F3 — Service final-svc (ClusterIP): selector app=final-app, port 80 → targetPort 8080. (Deployment га 8080 да httpd қўшинг ёки синов учун порт ўзгартиринг.)")" ;;
    F4) say "$(pick "F4 — HPA final-hpa: final-app ni masshtablash, minReplicas 2, maxReplicas 4." \
                    "F4 — HPA final-hpa: final-app ни масштаблаш, minReplicas 2, maxReplicas 4.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    F1) say "kind: Deployment; spec.replicas: 2; containers[0].readinessProbe.exec.command: [sh, -c, 'test -f /tmp/ready']; resources.requests.memory: 32Mi" ;;
    F2) say "kubectl create configmap final-cfg -n final-lab --from-literal=MSG=salom-final; containers[0].envFrom: [configMapRef: {name: final-cfg}]" ;;
    F3) say "kind: Service; spec.selector: {app: final-app}; ports: [{port: 80, targetPort: 8080}]" ;;
    F4) say "apiVersion: autoscaling/v2; scaleTargetRef: Deployment final-app; minReplicas: 2; maxReplicas: 4" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    F1)
      out="$(k get deployment final-app -n "$NS" -o jsonpath='{.spec.replicas} {.spec.template.spec.containers[0].readinessProbe.exec.command} {.spec.template.spec.containers[0].resources.requests.memory}' 2>/dev/null)"
      if [[ "$out" == 2\ *'/tmp/ready'*" 32Mi" ]]; then ok "$(pick "final-app: 2 replica, readiness, requests 32Mi" "final-app: 2 replica, readiness, requests 32Mi")"; rc=0
      else bad "$(pick "final-app notoʻgʻri (replicas, readinessProbe yoki requests memory)" "final-app нотўғри (replicas, readinessProbe ёки requests memory)")"; fi ;;
    F2)
      out="$(k exec deploy/final-app -n "$NS" -- sh -c 'echo $MSG' 2>/dev/null)"
      if [[ "$out" == "salom-final" ]]; then ok "$(pick "Pod ichida MSG=salom-final" "Под ичида MSG=salom-final")"; rc=0
      else bad "$(pick "MSG env yoʻq yoki qiymat notoʻgʻri (${out:-yoʻq})" "MSG env йўқ ёки қиймат нотўғри (${out:-йўқ})")"; fi ;;
    F3)
      out="$(k get svc final-svc -n "$NS" -o jsonpath='{.spec.type} {.spec.selector.app} {.spec.ports[0].port} {.spec.ports[0].targetPort}' 2>/dev/null)"
      if [[ "$out" == "ClusterIP final-app 80 8080" ]]; then ok "$(pick "final-svc: ClusterIP, app=final-app, 80→8080" "final-svc: ClusterIP, app=final-app, 80→8080")"; rc=0
      else bad "$(pick "final-svc notoʻgʻri (${out:-yoʻq})" "final-svc нотўғри (${out:-йўқ})")"; fi ;;
    F4)
      out="$(k get hpa final-hpa -n "$NS" -o jsonpath='{.spec.scaleTargetRef.name} {.spec.minReplicas} {.spec.maxReplicas}' 2>/dev/null)"
      if [[ "$out" == "final-app 2 4" ]]; then ok "$(pick "final-hpa: final-app, 2–4" "final-hpa: final-app, 2–4")"; rc=0
      else bad "$(pick "final-hpa notoʻgʻri yoki yoʻq (${out:-yoʻq})" "final-hpa нотўғри ёки йўқ (${out:-йўқ})")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="F1 F2 F3 F4"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
