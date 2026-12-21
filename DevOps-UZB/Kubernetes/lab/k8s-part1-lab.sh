#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 1-dars lab — klaster va kubectl (K1–K3)
#  Foydalanish:
#    ./k8s-part1-lab.sh --setup K                   tekshirish: docker, kind, kubectl
#    ./k8s-part1-lab.sh --task K1                   topshiriq matni
#    ./k8s-part1-lab.sh --hint K1                   maslahat
#    ./k8s-part1-lab.sh --check K1
#    ./k8s-part1-lab.sh --check all
#    ./k8s-part1-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Klaster nomi: fido (kind context: kind-fido). Lokal klaster — akademiya serveri (k3s) keyingi darslarda.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-27)"
CLUSTER="fido"
CTX="kind-$CLUSTER"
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

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Kubernetes · 1-dars lab — muhit"
  local bad_tool=0
  for t in docker kind kubectl; do
    if command -v "$t" >/dev/null 2>&1; then ok "$t: $(command -v "$t")"; else bad "$t topilmadi"; bad_tool=1; fi
  done
  [[ $bad_tool -eq 0 ]] || { warn "Oʻrnatish: macOS — brew install kind kubectl; Linux — saytdagi Kubernetes 1.4-boʻlim (kind va kubectl binar). docker — Docker moduli"; return 1; }
  docker info >/dev/null 2>&1 && ok "docker ishlayapti" || { bad "docker ishlamayapti (Docker Desktop ni yoqing)"; return 1; }
  say "  K1 dan boshlang: kind create cluster --name $CLUSTER"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K1) say "$(pick "K1 — kind klaster \`fido\` yarating; \`kubectl get nodes\` da node Ready boʻlsin." \
                    "K1 — kind кластер \`fido\` яратинг; \`kubectl get nodes\` да node Ready бўлсин.")" ;;
    K2) say "$(pick "K2 — Joriy context \`kind-fido\` boʻlsin." \
                    "K2 — Жорий context \`kind-fido\` бўлсин.")" ;;
    K3) say "$(pick "K3 — kube-system namespace dagi hamma pod lar Running boʻlsin." \
                    "K3 — kube-system namespace даги ҳамма pod лар Running бўлсин.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K1) say "kind create cluster --name $CLUSTER   (keyin: kubectl --context $CTX get nodes)" ;;
    K2) say "kubectl config use-context $CTX   (tekshirish: kubectl config current-context)" ;;
    K3) say "kubectl --context $CTX get pods -n kube-system" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K1)
      if ! kind get clusters 2>/dev/null | grep -qx "$CLUSTER"; then bad "$(pick "kind klaster $CLUSTER yoq (kind create cluster --name $CLUSTER)" "kind кластер $CLUSTER йўқ")"; return 1; fi
      out="$(kubectl --context "$CTX" get nodes --no-headers 2>/dev/null)"
      if [[ -n "$out" ]] && ! grep -qv ' Ready ' <<<"$out"; then ok "$(pick "klaster $CLUSTER: node lar Ready" "кластер $CLUSTER: node лар Ready")"; rc=0
      else bad "$(pick "node lar Ready emas yoki kubectl ulanmadi" "node лар Ready эмас ёки kubectl уланмади")"; fi ;;
    K2)
      out="$(kubectl config current-context 2>/dev/null)"
      if [[ "$out" == "$CTX" ]]; then ok "$(pick "context: $CTX" "context: $CTX")"; rc=0
      else bad "$(pick "joriy context: ${out:-yoq} (kutilgan: $CTX)" "жорий context: ${out:-йўқ} (кутилган: $CTX)")"; fi ;;
    K3)
      # Klaster yangi yaratilgan bo'lsa pod lar hali ishga tushayotgan bo'lishi mumkin — 60 soniyagacha kutamiz
      local i
      for i in $(seq 1 30); do
        out="$(kubectl --context "$CTX" get pods -n kube-system --no-headers 2>/dev/null)"
        if [[ -n "$out" ]] && ! grep -vE ' Running | Completed ' <<<"$out" | grep -q .; then break; fi
        sleep 2
      done
      if [[ -n "$out" ]] && ! grep -vE ' Running | Completed ' <<<"$out" | grep -q .; then ok "$(pick "kube-system: hamma pod Running" "kube-system: ҳамма pod Running")"; rc=0
      else bad "$(pick "kube-system da Running boʻlmagan pod lar bor yoki klaster yoq" "kube-system да Running бўлмаган pod лар бор ёки кластер йўқ")"; fi ;;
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
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K1 K2 K3"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
