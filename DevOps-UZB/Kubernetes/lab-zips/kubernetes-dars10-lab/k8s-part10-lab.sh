#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 10-dars lab — Helm (K49–K53)
#  Foydalanish:
#    ./k8s-part10-lab.sh --setup K                   tekshirish: kind-fido klaster, helm, ~/k8s-lab
#    ./k8s-part10-lab.sh --task K50 | --hint K50
#    ./k8s-part10-lab.sh --check K50 | --check all
#    ./k8s-part10-lab.sh --lang latn|cyrl
#  Chart: ~/k8s-lab/hello-chart (oʻz chartingiz). Release: hello, namespace: helm-lab.
#  Oxirida: helm uninstall hello -n helm-lab; kubectl delete namespace helm-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
CHART="$LAB_DIR/hello-chart"
LAB_LANG="${LAB_LANG:-latn}"
NS="helm-lab"
REL="hello"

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
h() { helm --kube-context "$CTX" "$@"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Kubernetes · 10-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  command -v helm >/dev/null 2>&1 && ok "helm bor ($(helm version --short 2>/dev/null))" || { bad "helm yoq (macOS: brew install helm; Linux: curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash)"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K49) say "$(pick "K49 — ~/k8s-lab/hello-chart chart yarating: Chart.yaml (name: hello-chart), values.yaml (replicaCount: 1, image: busybox:1.36), templates/deployment.yaml (Deployment hello-app). helm lint o'tsin." \
                     "K49 — ~/k8s-lab/hello-chart chart яратинг: Chart.yaml (name: hello-chart), values.yaml (replicaCount: 1, image: busybox:1.36), templates/deployment.yaml (Deployment hello-app). helm lint ўтсин.")" ;;
    K50) say "$(pick "K50 — hello-chart ni helm install qiling: release nomi hello, namespace helm-lab (--create-namespace). Status: deployed." \
                     "K50 — hello-chart ni helm install қилинг: release номи hello, namespace helm-lab (--create-namespace). Status: deployed.")" ;;
    K51) say "$(pick "K51 — helm upgrade bilan replicaCount ni 2 ga o'zgartiring. Deployment hello-app da 2 replica bo'lsin, revision ≥ 2." \
                     "K51 — helm upgrade билан replicaCount ни 2 га ўзгартиринг. Deployment hello-app да 2 replica бўлсин, revision ≥ 2.")" ;;
    K52) say "$(pick "K52 — helm rollback bilan 1-revisionga qayting: hello-app 1 replica, tarixda kamida 3 ta yozuv (install, upgrade, rollback)." \
                     "K52 — helm rollback билан 1-revisionга қайтинг: hello-app 1 replica, тарихда камида 3 та ёзув (install, upgrade, rollback).")" ;;
    K53) say "$(pick "K53 — helm template bilan manifestni chiqaring (klasterga tegmasdan): ~/k8s-lab/rendered.yaml ichida 'kind: Deployment' bo'lsin." \
                     "K53 — helm template билан манифестни чиқаринг (кластерга тегмасдан): ~/k8s-lab/rendered.yaml ичида 'kind: Deployment' бўлсин.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K49) say "helm create emas — qo'lda: Chart.yaml (apiVersion: v2, name, version: 0.1.0); values.yaml; templates/deployment.yaml ichida {{ .Values.replicaCount }} va {{ .Release.Name }}-app. Tekshirish: helm lint ~/k8s-lab/hello-chart" ;;
    K50) say "helm install hello ~/k8s-lab/hello-chart -n helm-lab --create-namespace --kube-context kind-fido" ;;
    K51) say "helm upgrade hello ~/k8s-lab/hello-chart -n helm-lab --set replicaCount=2 --kube-context kind-fido" ;;
    K52) say "helm history hello -n helm-lab --kube-context kind-fido; helm rollback hello 1 -n helm-lab --kube-context kind-fido" ;;
    K53) say "helm template hello ~/k8s-lab/hello-chart > ~/k8s-lab/rendered.yaml" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K49)
      if [[ -f "$CHART/Chart.yaml" && -f "$CHART/values.yaml" && -f "$CHART/templates/deployment.yaml" ]] && \
         grep -q '^name: hello-chart' "$CHART/Chart.yaml" && helm lint "$CHART" >/dev/null 2>&1; then
        ok "$(pick "hello-chart: fayllar bor, helm lint o'tdi" "hello-chart: файллар бор, helm lint ўтди")"; rc=0
      else bad "$(pick "hello-chart yo'q yoki helm lint xato beradi" "hello-chart йўқ ёки helm lint хато беради")"; fi ;;
    K50)
      out="$(h list -n "$NS" -o json 2>/dev/null)"
      if [[ "$out" == *'"name":"hello"'* && "$out" == *'"status":"deployed"'* ]]; then ok "$(pick "release hello: deployed" "release hello: deployed")"; rc=0
      else bad "$(pick "release hello deployed emas yoki yoʻq" "release hello deployed эмас ёки йўқ")"; fi ;;
    K51)
      # Tarixga qarab: 2-revisionda replicaCount=2 saqlangan bo'lishi kerak (keyingi rollback ga bog'liq emas)
      out="$(h get values "$REL" -n "$NS" --revision 2 -o json 2>/dev/null)"
      if [[ "$out" == *'"replicaCount":2'* ]]; then ok "$(pick "upgrade: revision 2 da replicaCount=2" "upgrade: revision 2 да replicaCount=2")"; rc=0
      else bad "$(pick "upgrade topilmadi: revision 2 da replicaCount=2 yoʻq" "upgrade топилмади: revision 2 да replicaCount=2 йўқ")"; fi ;;
    K52)
      out="$(k get deployment hello-app -n "$NS" -o jsonpath='{.spec.replicas}' 2>/dev/null)"
      local revs; revs="$(h history "$REL" -n "$NS" -o json 2>/dev/null | grep -o '"revision":' | wc -l | tr -d ' ')"
      if [[ "$out" == "1" && "${revs:-0}" -ge 3 ]]; then ok "$(pick "rollback: 1 replica, tarixda ≥ 3 yozuv" "rollback: 1 replica, тарихда ≥ 3 ёзув")"; rc=0
      else bad "$(pick "rollback bajarilmagan: replicas=${out:-yoʻq}, yozuvlar=${revs:-0}" "rollback бажарилмаган: replicas=${out:-йўқ}, ёзувлар=${revs:-0}")"; fi ;;
    K53)
      if [[ -f "$LAB_DIR/rendered.yaml" ]] && grep -q '^kind: Deployment' "$LAB_DIR/rendered.yaml"; then ok "$(pick "rendered.yaml: Deployment bor" "rendered.yaml: Deployment бор")"; rc=0
      else bad "$(pick "~/k8s-lab/rendered.yaml yoʻq yoki Deployment yoʻq" "~/k8s-lab/rendered.yaml йўқ ёки Deployment йўқ")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K49 K50 K51 K52 K53"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
