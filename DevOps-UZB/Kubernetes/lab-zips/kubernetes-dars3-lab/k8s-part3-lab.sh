#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 3-dars lab — Deployment, rolling update, rollback (K9–K13)
#  Foydalanish:
#    ./k8s-part3-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part3-lab.sh --task K9 | --hint K9
#    ./k8s-part3-lab.sh --check K9 | --check all
#    ./k8s-part3-lab.sh --lang latn|cyrl
#  Tartib: K9 deploy → K10 rolling update (1.26) → K11 rollback (1.27) → K12 pod o'chirish → K13 tarix.
#  Oxirida: kubectl delete deployment web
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
rs_images() { k get rs -l app=web -o jsonpath='{range .items[*]}{.spec.template.spec.containers[0].image}{"\n"}{end}' 2>/dev/null; }
cur_image() { k get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Kubernetes · 3-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib bo'lmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor — deploy.yaml shu yerda yoziladi"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K9) say "$(pick "K9 — ~/k8s-lab/deploy.yaml: Deployment web, replicas 3, image nginx:1.27-alpine, label app=web. Apply qiling, 3 pod Ready boʻlsin." \
                    "K9 — ~/k8s-lab/deploy.yaml: Deployment web, replicas 3, image nginx:1.27-alpine, label app=web. Apply қилинг, 3 pod Ready бўлсин.")" ;;
    K10) say "$(pick "K10 — web image nginx:1.26-alpine ga yangilansin (ReplicaSet tarixida shu image boʻlsin)." \
                     "K10 — web image nginx:1.26-alpine га янгиланг (ReplicaSet тарихида шу image бўлсин).")" ;;
    K11) say "$(pick "K11 — Rollback: web oldingi versiyaga qaytsin — image nginx:1.27-alpine boʻlsin." \
                     "K11 — Rollback: web олдинги версияга қайтсин — image nginx:1.27-alpine бўлсин.")" ;;
    K12) say "$(pick "K12 — Bitta web podini oʻchiring — ReplicaSet 3 ta podni qayta toʻldirsin (3 ta pod Ready)." \
                     "K12 — Битта web подини ўчиринг — ReplicaSet 3 та подни қайта тўлдирсин (3 та pod Ready).")" ;;
    K13) say "$(pick "K13 — Rollout tarixida revision raqami 3 ga yetsin (yangilash, keyin rollback)." \
                     "K13 — Rollout тарихида revision рақами 3 га етсин (янгилаш, кейин rollback).")" ;;
    *) say "$(pick "Nomaʻlum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K9) say "apiVersion: apps/v1 / kind: Deployment / spec.replicas: 3 / selector.matchLabels: app: web / template (labels app: web, image nginx:1.27-alpine); keyin kubectl --context kind-fido apply -f ~/k8s-lab/deploy.yaml" ;;
    K10) say "kubectl --context kind-fido set image deployment/web web=nginx:1.26-alpine; kubectl rollout status deployment/web" ;;
    K11) say "kubectl --context kind-fido rollout undo deployment/web  (manifest ham 1.27 ga qaytsin)" ;;
    K12) say "kubectl --context kind-fido delete pod <web-pod-nomi>; keyin get pods -l app=web" ;;
    K13) say "kubectl --context kind-fido rollout history deployment/web  (eng katta REVISION raqami 3 ga yetishi kerak)" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out i
  head1 "$id"
  case "$id" in
    K9)
      if [[ ! -f "$LAB_DIR/deploy.yaml" ]]; then bad "$(pick "~/k8s-lab/deploy.yaml yoq" "~/k8s-lab/deploy.yaml йўқ")"; return 1; fi
      for i in $(seq 1 30); do
        out="$(k get deploy web -o jsonpath='{.spec.replicas} {.status.readyReplicas}' 2>/dev/null)"
        [[ "$out" == "3 3" ]] && break; sleep 2
      done
      if [[ "$out" == "3 3" ]]; then ok "$(pick "deployment web: 3 replica, 3 Ready" "deployment web: 3 replica, 3 Ready")"; rc=0
      else bad "$(pick "deployment web yoq yoki 3 ta pod Ready emas (${out:-yoq})" "deployment web йўқ ёки 3 та pod Ready эмас (${out:-йўқ})")"; fi ;;
    K10)
      if rs_images | grep -q 'nginx:1.26-alpine'; then ok "$(pick "ReplicaSet tarixida nginx:1.26-alpine bor" "ReplicaSet тарихида nginx:1.26-alpine бор")"; rc=0
      else bad "$(pick "1.26-alpine image li ReplicaSet topilmadi — set image bajaring" "1.26-alpine image ли ReplicaSet топилмади — set image бажаринг")"; fi ;;
    K11)
      out="$(cur_image)"
      if [[ "$out" == "nginx:1.27-alpine" ]]; then ok "$(pick "joriy image: nginx:1.27-alpine (rollback bajarilgan)" "жорий image: nginx:1.27-alpine (rollback бажарилган)")"; rc=0
      else bad "$(pick "joriy image: ${out:-yoq} (kutilgan: nginx:1.27-alpine)" "жорий image: ${out:-йўқ} (кутилган: nginx:1.27-alpine)")"; fi ;;
    K12)
      for i in $(seq 1 20); do
        out="$(k get pods -l app=web --no-headers 2>/dev/null | awk '$3=="Running"' | wc -l | tr -d ' ')"
        [[ "$out" == "3" ]] && break; sleep 2
      done
      if [[ "$out" == "3" ]]; then ok "$(pick "app=web: 3 ta pod Running" "app=web: 3 та pod Running")"; rc=0
      else bad "$(pick "app=web: ${out:-0} ta Running pod (kutilgan: 3)" "app=web: ${out:-0} та Running pod (кутилган: 3)")"; fi ;;
    K13)
      out="$(k rollout history deployment/web 2>/dev/null | awk '/^[0-9]+/ {if ($1+0 > m) m = $1+0} END {print m+0}')"
      if [[ "${out:-0}" -ge 3 ]]; then ok "$(pick "rollout revision raqami: $out" "rollout revision рақами: $out")"; rc=0
      else bad "$(pick "rollout revision raqami ${out:-0} (kamida 3 kerak: yangilash, keyin rollback)" "rollout revision рақами ${out:-0} (камида 3 керак: янгилаш, кейин rollback)")"; fi ;;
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
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K9 K10 K11 K12 K13"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
