#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 4-dars lab — Services va DNS (K14–K18)
#  Foydalanish:
#    ./k8s-part4-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part4-lab.sh --task K14 | --hint K14
#    ./k8s-part4-lab.sh --check K14 | --check all
#    ./k8s-part4-lab.sh --lang latn|cyrl
#  K15 tekshiruvi klaster ichida vaqtinchalik busybox pod ishga tushiradi (birinchi marta image yuklanadi).
#  LoadBalancer (K17) kind da tashqi IP olmaydi — <pending> holati normal.
#  Oxirida: kubectl delete deployment web; kubectl delete svc web web-np web-lb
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
  head1 "Kubernetes · 4-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor — svc.yaml shu yerda yoziladi"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K14) say "$(pick "K14 — ~/k8s-lab/svc.yaml: Deployment web (2 replica, app=web) va ClusterIP Service web (port 80). Apply qiling." \
                     "K14 — ~/k8s-lab/svc.yaml: Deployment web (2 replica, app=web) ва ClusterIP Service web (port 80). Apply қилинг.")" ;;
    K15) say "$(pick "K15 — Klaster ichidan http://web nomi bilan javob olinsin (DNS ishlaydi)." \
                     "K15 — Кластер ичидан http://web номи билан жавоб олинсин (DNS ишлайди).")" ;;
    K16) say "$(pick "K16 — NodePort Service web-np: port 80, nodePort 30080." \
                     "K16 — NodePort Service web-np: port 80, nodePort 30080.")" ;;
    K17) say "$(pick "K17 — LoadBalancer Service web-lb yarating. Kind da EXTERNAL-IP pending boʻlishi normal." \
                     "K17 — LoadBalancer Service web-lb яратинг. Kind да EXTERNAL-IP pending бўлиши нормал.")" ;;
    K18) say "$(pick "K18 — web Service endpoint lari 2 ta boʻlsin (2 ta pod Ready)." \
                     "K18 — web Service endpoint лари 2 та бўлсин (2 та pod Ready).")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K14) say "svc.yaml: ikki hujjat (---): Deployment (replicas 2, labels app: web) va Service (type ClusterIP, selector app: web, port 80)" ;;
    K15) say "kubectl --context kind-fido run dnscheck --rm -i --restart=Never --image=busybox:1.36 -- wget -qO- http://web" ;;
    K16) say "Service: type NodePort, ports: [port 80, targetPort 80, nodePort 30080], selector app: web" ;;
    K17) say "kubectl --context kind-fido expose deployment web --name web-lb --type LoadBalancer --port 80" ;;
    K18) say "kubectl --context kind-fido get endpoints web  (2 ta IP)" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K14)
      if [[ ! -f "$LAB_DIR/svc.yaml" ]]; then bad "$(pick "~/k8s-lab/svc.yaml yoq" "~/k8s-lab/svc.yaml йўқ")"; return 1; fi
      out="$(k get deploy web -o jsonpath='{.spec.replicas}' 2>/dev/null)"
      local st; st="$(k get svc web -o jsonpath='{.spec.type} {.spec.selector.app}' 2>/dev/null)"
      if [[ "$out" == "2" && "$st" == "ClusterIP web" ]]; then ok "$(pick "Deployment web (2 replica), Service web ClusterIP" "Deployment web (2 replica), Service web ClusterIP")"; rc=0
      else bad "$(pick "deployment web (2 replica) yoki ClusterIP service web yoq (${out:-yoq} / ${st:-yoq})" "deployment web (2 replica) ёки ClusterIP service web йўқ (${out:-йўқ} / ${st:-йўқ})")"; fi ;;
    K15)
      out="$(timeout 150 kubectl --context "$CTX" run "dnscheck$(date +%s)" --rm -i --restart=Never --image=busybox:1.36 -- wget -qO- -T 10 http://web 2>/dev/null)"
      if grep -qi 'nginx' <<<"$out"; then ok "$(pick "http://web nomi bilan javob keldi (DNS ishlaydi)" "http://web номи билан жавоб келди (DNS ишлайди)")"; rc=0
      else bad "$(pick "http://web dan javob yoq — web Service va pod lar tekshirilsin" "http://web дан жавоб йўқ — web Service ва pod лар текширилсин")"; fi ;;
    K16)
      out="$(k get svc web-np -o jsonpath='{.spec.type} {.spec.ports[0].nodePort}' 2>/dev/null)"
      if [[ "$out" == "NodePort 30080" ]]; then ok "$(pick "web-np: NodePort 30080" "web-np: NodePort 30080")"; rc=0
      else bad "$(pick "web-np NodePort 30080 emas (${out:-yoq})" "web-np NodePort 30080 эмас (${out:-йўқ})")"; fi ;;
    K17)
      out="$(k get svc web-lb -o jsonpath='{.spec.type}' 2>/dev/null)"
      if [[ "$out" == "LoadBalancer" ]]; then ok "$(pick "web-lb: LoadBalancer" "web-lb: LoadBalancer")"; rc=0
      else bad "$(pick "web-lb LoadBalancer emas (${out:-yoq})" "web-lb LoadBalancer эмас (${out:-йўқ})")"; fi ;;
    K18)
      out="$(k get endpoints web -o jsonpath='{.subsets[0].addresses[*].ip}' 2>/dev/null)"
      local n; n="$(wc -w <<<"$out" | tr -d ' ')"
      if [[ "${n:-0}" == "2" ]]; then ok "$(pick "web endpoint lari: 2 ta" "web endpoint лари: 2 та")"; rc=0
      else bad "$(pick "web endpoint lari ${n:-0} ta (kutilgan: 2)" "web endpoint лари ${n:-0} та (кутилган: 2)")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K14 K15 K16 K17 K18"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
