#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 8-dars lab — Probes, resources, HPA (K37–K42)
#  Foydalanish:
#    ./k8s-part8-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part8-lab.sh --task K38 | --hint K38
#    ./k8s-part8-lab.sh --check K38 | --check all
#    ./k8s-part8-lab.sh --lang latn|cyrl
#  Eslatma: HPA haqiqiy masshtablash uchun metrics-server kerak (kind da odatda yoʻq);
#  lab faqat HPA obyektining toʻgʻriligini tekshiradi.
#  Oxirida: kubectl delete namespace pr-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"
NS="pr-lab"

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
  head1 "Kubernetes · 8-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
  warn "$(pick "HPA ni haqiqiy ishlatish uchun metrics-server kerak; lab da faqat HPA manifest tekshiriladi." "HPA ни ҳақиқий ишлатиш учун metrics-server керак; лабда фақат HPA манифест текширилади.")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K37) say "$(pick "K37 — Deployment probe-demo (pr-lab, busybox:1.36, command: sleep 3600): readinessProbe — exec: test -f /tmp/ready. Pod hozir Ready EMAS boʻlsin." \
                     "K37 — Deployment probe-demo (pr-lab, busybox:1.36, command: sleep 3600): readinessProbe — exec: test -f /tmp/ready. Под ҳозир Ready ЭМАС бўлсин.")" ;;
    K38) say "$(pick "K38 — probe-demo podiga /tmp/ready faylini yarating (kubectl exec). Pod Ready boʻlsin: deployment availableReplicas ≥ 1." \
                     "K38 — probe-demo подига /tmp/ready файлини яратинг (kubectl exec). Под Ready бўлсин: deployment availableReplicas ≥ 1.")" ;;
    K39) say "$(pick "K39 — Deployment live-demo (pr-lab, busybox:1.36, command: sleep 3600): livenessProbe — exec: test -f /tmp/alive, periodSeconds 5. Pod restart boʻlsin (restartCount ≥ 1)." \
                     "K39 — Deployment live-demo (pr-lab, busybox:1.36, command: sleep 3600): livenessProbe — exec: test -f /tmp/alive, periodSeconds 5. Под restart бўлсин (restartCount ≥ 1).")" ;;
    K40) say "$(pick "K40 — Pod res-demo (pr-lab, busybox:1.36, command: sleep 3600): requests cpu 100m, memory 64Mi; limits memory 128Mi." \
                     "K40 — Pod res-demo (pr-lab, busybox:1.36, command: sleep 3600): requests cpu 100m, memory 64Mi; limits memory 128Mi.")" ;;
    K41) say "$(pick "K41 — Pod startup-demo (pr-lab, busybox:1.36): command sh -c 'sleep 5; touch /tmp/started; sleep 3600'; startupProbe — exec: test -f /tmp/started, periodSeconds 2. Pod Ready boʻlsin." \
                     "K41 — Pod startup-demo (pr-lab, busybox:1.36): command sh -c 'sleep 5; touch /tmp/started; sleep 3600'; startupProbe — exec: test -f /tmp/started, periodSeconds 2. Под Ready бўлсин.")" ;;
    K42) say "$(pick "K42 — HorizontalPodAutoscaler web-hpa (pr-lab): scaleTargetRef Deployment probe-demo, minReplicas 1, maxReplicas 3." \
                     "K42 — HorizontalPodAutoscaler web-hpa (pr-lab): scaleTargetRef Deployment probe-demo, minReplicas 1, maxReplicas 3.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K37) say "spec.template.spec.containers[0].readinessProbe: exec: command: [sh, -c, 'test -f /tmp/ready'], periodSeconds: 5" ;;
    K38) say "kubectl exec -n pr-lab deploy/probe-demo -- touch /tmp/ready" ;;
    K39) say "livenessProbe: exec: command: [sh, -c, 'test -f /tmp/alive'], periodSeconds: 5, failureThreshold: 1 (fayl yoʻq — konteyner qayta ishga tushadi)" ;;
    K40) say "resources: requests: {cpu: 100m, memory: 64Mi}, limits: {memory: 128Mi}" ;;
    K41) say "startupProbe: exec: command: [sh, -c, 'test -f /tmp/started'], periodSeconds: 2, failureThreshold: 10" ;;
    K42) say "apiVersion: autoscaling/v2; kind: HorizontalPodAutoscaler; spec: scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: probe-demo}, minReplicas: 1, maxReplicas: 3" ;;
  esac
}

# ---------------------------------------------------------------- checks
pod_ready() { k get pod "$1" -n "$NS" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null; }

check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K37)
      out="$(k get deployment probe-demo -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.exec.command}' 2>/dev/null)"
      if [[ "$out" == *"/tmp/ready"* ]]; then ok "$(pick "probe-demo: readinessProbe (/tmp/ready) bor" "probe-demo: readinessProbe (/tmp/ready) бор")"; rc=0
      else bad "$(pick "probe-demo da readinessProbe yoʻq yoki notoʻgʻri" "probe-demo да readinessProbe йўқ ёки нотўғри")"; fi ;;
    K38)
      out="$(k get deployment probe-demo -n "$NS" -o jsonpath='{.status.availableReplicas}' 2>/dev/null)"
      if [[ "${out:-0}" -ge 1 ]]; then ok "$(pick "probe-demo tayyor (availableReplicas ≥ 1)" "probe-demo тайёр (availableReplicas ≥ 1)")"; rc=0
      else bad "$(pick "probe-demo Ready emas (/tmp/ready ni tekshiring)" "probe-demo Ready эмас (/tmp/ready ни текширинг)")"; fi ;;
    K39)
      out="$(k get pods -n "$NS" -l app=live-demo -o jsonpath='{.items[0].status.containerStatuses[0].restartCount}' 2>/dev/null)"
      if [[ "${out:-0}" -ge 1 ]] && [[ -n "$(k get deployment live-demo -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].livenessProbe}' 2>/dev/null)" ]]; then
        ok "$(pick "live-demo: livenessProbe bor, restart ≥ 1" "live-demo: livenessProbe бор, restart ≥ 1")"; rc=0
      else bad "$(pick "live-demo: livenessProbe yoʻq yoki pod hali restart boʻlmagan (${out:-0})" "live-demo: livenessProbe йўқ ёки под ҳали restart бўлмаган (${out:-0})")"; fi ;;
    K40)
      out="$(k get pod res-demo -n "$NS" -o jsonpath='{.spec.containers[0].resources.requests.cpu} {.spec.containers[0].resources.requests.memory} {.spec.containers[0].resources.limits.memory}' 2>/dev/null)"
      if [[ "$out" == "100m 64Mi 128Mi" ]]; then ok "$(pick "res-demo: requests 100m/64Mi, limits 128Mi" "res-demo: requests 100m/64Mi, limits 128Mi")"; rc=0
      else bad "$(pick "res-demo resurslari notoʻgʻri yoki yoʻq (${out:-yoʻq})" "res-demo ресурслари нотўғри ёки йўқ (${out:-йўқ})")"; fi ;;
    K41)
      out="$(k get pod startup-demo -n "$NS" -o jsonpath='{.spec.containers[0].startupProbe.exec.command}' 2>/dev/null)"
      if [[ "$out" == *"/tmp/started"* ]] && [[ "$(pod_ready startup-demo)" == "True" ]]; then ok "$(pick "startup-demo: startupProbe bor, Ready" "startup-demo: startupProbe бор, Ready")"; rc=0
      else bad "$(pick "startup-demo: startupProbe yoʻq yoki pod Ready emas" "startup-demo: startupProbe йўқ ёки под Ready эмас")"; fi ;;
    K42)
      out="$(k get hpa web-hpa -n "$NS" -o jsonpath='{.spec.scaleTargetRef.name} {.spec.minReplicas} {.spec.maxReplicas}' 2>/dev/null)"
      if [[ "$out" == "probe-demo 1 3" ]]; then ok "$(pick "HPA web-hpa: probe-demo, 1–3" "HPA web-hpa: probe-demo, 1–3")"; rc=0
      else bad "$(pick "HPA web-hpa notoʻgʻri yoki yoʻq (${out:-yoʻq})" "HPA web-hpa нотўғри ёки йўқ (${out:-йўқ})")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K37 K38 K39 K40 K41 K42"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
