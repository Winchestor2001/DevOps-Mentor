#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 5-dars lab — Namespace, ConfigMap, Secret (K19–K23)
#  Foydalanish:
#    ./k8s-part5-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part5-lab.sh --task K14 | --hint K14
#    ./k8s-part5-lab.sh --check K14 | --check all
#    ./k8s-part5-lab.sh --lang latn|cyrl
#  Secret qiymati ~/k8s-lab/secret.txt dan olinadi (fayl gitga qoʻshilmaydi).
#  Oxirida: kubectl delete namespace fido-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-27)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"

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
  head1 "Kubernetes · 5-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K19) say "$(pick "K19 — Namespace fido-lab yarating." "K19 — Namespace fido-lab яратинг.")" ;;
    K20) say "$(pick "K20 — ConfigMap app-config (fido-lab): APP_MODE=prod." "K20 — ConfigMap app-config (fido-lab): APP_MODE=prod.")" ;;
    K21) say "$(pick "K21 — Secret app-secret (fido-lab): kalit DB_PASS bor. Qiymat ~/k8s-lab/secret.txt dan olinsin (fayl gitga qoʻshilmasin)." \
                     "K21 — Secret app-secret (fido-lab): калит DB_PASS бор. Қиймат ~/k8s-lab/secret.txt дан олинсин (файл гитга қўшилмасин).")" ;;
    K22) say "$(pick "K22 — Pod cfg-demo (fido-lab, busybox:1.36): ConfigMap va Secret envFrom bilan; APP_MODE va DB_PASS bor." \
                     "K22 — Pod cfg-demo (fido-lab, busybox:1.36): ConfigMap ва Secret envFrom билан; APP_MODE ва DB_PASS бор.")" ;;
    K23) say "$(pick "K23 — cfg-demo default namespace da yoq, faqat fido-lab da bor." \
                     "K23 — cfg-demo default namespace да йўқ, фақат fido-lab да бор.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K19) say "kubectl --context kind-fido create namespace fido-lab" ;;
    K20) say "kubectl --context kind-fido create configmap app-config -n fido-lab --from-literal=APP_MODE=prod" ;;
    K21) say "kubectl --context kind-fido create secret generic app-secret -n fido-lab --from-file=DB_PASS=\$HOME/k8s-lab/secret.txt" ;;
    K22) say "pod manifest: spec.containers[0].envFrom: [configMapRef: app-config, secretRef: app-secret]; command: [sh, -c, sleep 3600]" ;;
    K23) say "kubectl --context kind-fido get pods -n fido-lab; kubectl get pods -n default (cfg-demo bo'lmasin)" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K19)
      if k get namespace fido-lab >/dev/null 2>&1; then ok "$(pick "namespace fido-lab bor" "namespace fido-lab бор")"; rc=0
      else bad "$(pick "namespace fido-lab yoq" "namespace fido-lab йўқ")"; fi ;;
    K20)
      out="$(k get configmap app-config -n fido-lab -o jsonpath='{.data.APP_MODE}' 2>/dev/null)"
      if [[ "$out" == "prod" ]]; then ok "$(pick "app-config: APP_MODE=prod" "app-config: APP_MODE=prod")"; rc=0
      else bad "$(pick "app-config yoq yoki APP_MODE=prod emas (${out:-yoq})" "app-config йўқ ёки APP_MODE=prod эмас (${out:-йўқ})")"; fi ;;
    K21)
      out="$(k get secret app-secret -n fido-lab -o jsonpath='{.data.DB_PASS}' 2>/dev/null)"
      if [[ -n "$out" ]]; then ok "$(pick "app-secret: DB_PASS bor" "app-secret: DB_PASS бор")"; rc=0
      else bad "$(pick "app-secret yoq yoki DB_PASS kaliti yoq" "app-secret йўқ ёки DB_PASS калити йўқ")"; fi ;;
    K22)
      out="$(k exec -n fido-lab cfg-demo -- sh -c 'test -n "$DB_PASS" && echo "$APP_MODE"' 2>/dev/null)"
      if [[ "$out" == "prod" ]]; then ok "$(pick "cfg-demo: APP_MODE=prod, DB_PASS bor" "cfg-demo: APP_MODE=prod, DB_PASS бор")"; rc=0
      else bad "$(pick "cfg-demo yoq yoki env qiymatlari yoq (${out:-yoq})" "cfg-demo йўқ ёки env қийматлари йўқ (${out:-йўқ})")"; fi ;;
    K23)
      if k get pod cfg-demo -n fido-lab >/dev/null 2>&1 && ! k get pod cfg-demo -n default >/dev/null 2>&1; then ok "$(pick "cfg-demo faqat fido-lab da" "cfg-demo фақат fido-lab да")"; rc=0
      else bad "$(pick "cfg-demo fido-lab da yoq yoki default da ham bor" "cfg-demo fido-lab да йўқ ёки default да ҳам бор")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K19 K20 K21 K22 K23"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
