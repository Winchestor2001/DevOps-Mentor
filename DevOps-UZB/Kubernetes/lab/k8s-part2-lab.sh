#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 2-dars lab — Pod va manifest (K4–K8)
#  Foydalanish:
#    ./k8s-part2-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab papkasi
#    ./k8s-part2-lab.sh --task K4 | --hint K4
#    ./k8s-part2-lab.sh --check K4 | --check all
#    ./k8s-part2-lab.sh --lang latn|cyrl
#  Avval 1-dars: kind klaster 'fido' (kind-fido context) ishlayotgan bo'lishi kerak.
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
  head1 "Kubernetes · 2-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib bo'lmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor — pod.yaml shu yerda yoziladi"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K4) say "$(pick "K4 — ~/k8s-lab/pod.yaml manifest: pod hello, image nginx:1.27-alpine, port 80. kubectl apply -f bilan qoʻllang." \
                    "K4 — ~/k8s-lab/pod.yaml manifest: pod hello, image nginx:1.27-alpine, port 80. kubectl apply -f билан қўлланг.")" ;;
    K5) say "$(pick "K5 — Pod hello ichida /tmp/fido.txt fayli hi matni bilan yaratilsin (exec orqali)." \
                    "K5 — Pod hello ичида /tmp/fido.txt файли hi матни билан яратилсин (exec орқали).")" ;;
    K6) say "$(pick "K6 — Pod hello da app=web label boʻlsin (manifest ga yozing, qayta apply qiling)." \
                    "K6 — Pod hello да app=web label бўлсин (manifest га ёзинг, қайта apply қилинг).")" ;;
    K7) say "$(pick "K7 — Pod broken yarating: image nginx:bu-tag-yoq. U ishga tushmaydi — describe bilan sababini toping va ~/k8s-lab/broken-reason.txt ga yozing." \
                    "K7 — Pod broken яратинг: image nginx:bu-tag-yoq. У ишга тушмайди — describe билан сабабини топинг.")" ;;
    K8) say "$(pick "K8 — Pod broken ni oʻchiring. hello qolsin." \
                    "K8 — Pod broken ни ўчиринг. hello қолсин.")" ;;
    *) say "$(pick "Nomaʻlum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K4) say "apiVersion: v1 / kind: Pod / metadata.name: hello / spec.containers: [name: web, image: nginx:1.27-alpine, ports: containerPort 80]; keyin kubectl --context kind-fido apply -f ~/k8s-lab/pod.yaml" ;;
    K5) say "kubectl --context kind-fido exec hello -- sh -c 'echo hi > /tmp/fido.txt'" ;;
    K6) say "manifest da metadata.labels: app: web; keyin apply -f (qayta)" ;;
    K7) say "manifest: name broken, image nginx:bu-tag-yoq; keyin kubectl describe pod broken — Events bo'limi" ;;
    K8) say "kubectl --context kind-fido delete pod broken" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K4)
      if [[ ! -f "$LAB_DIR/pod.yaml" ]]; then bad "$(pick "~/k8s-lab/pod.yaml yoq" "~/k8s-lab/pod.yaml йўқ")"; return 1; fi
      out="$(k get pod hello -o jsonpath='{.spec.containers[0].image} {.status.phase}' 2>/dev/null)"
      if [[ "$out" == "nginx:1.27-alpine Running" ]]; then ok "$(pick "pod hello: nginx:1.27-alpine, Running" "pod hello: nginx:1.27-alpine, Running")"; rc=0
      else bad "$(pick "pod hello topilmadi yoki image/holat notoʻgʻri (${out:-yoq})" "pod hello топилмади ёки image/ҳолат нотўғри (${out:-йўқ})")"; fi ;;
    K5)
      out="$(k exec hello -- cat /tmp/fido.txt 2>/dev/null)"
      if [[ "$out" == "hi" ]]; then ok "$(pick "/tmp/fido.txt: hi" "/tmp/fido.txt: hi")"; rc=0
      else bad "$(pick "/tmp/fido.txt yoq yoki matn hi emas" "/tmp/fido.txt йўқ ёки матн hi эмас")"; fi ;;
    K6)
      out="$(k get pod hello -o jsonpath='{.metadata.labels.app}' 2>/dev/null)"
      if [[ "$out" == "web" ]]; then ok "$(pick "label app=web bor" "label app=web бор")"; rc=0
      else bad "$(pick "label app=web yoq (${out:-yoq})" "label app=web йўқ (${out:-йўқ})")"; fi ;;
    K7)
      out="$(k get pod broken -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}' 2>/dev/null)"
      if [[ "$out" == "ErrImagePull" || "$out" == "ImagePullBackOff" ]]; then ok "$(pick "pod broken: image topilmadi ($out)" "pod broken: image топилмади ($out)")"; rc=0
      elif [[ -f "$LAB_DIR/broken-reason.txt" ]] && grep -qiE 'pull|image' "$LAB_DIR/broken-reason.txt"; then ok "$(pick "sabab ~/k8s-lab/broken-reason.txt da yozilgan" "сабаб ~/k8s-lab/broken-reason.txt да ёзилган")"; rc=0
      else bad "$(pick "sabab topilmadi: pod broken yoq yoki broken-reason.txt da image/pull sababi yoq" "сабаб топилмади: pod broken йўқ ёки broken-reason.txt да image/pull сабаби йўқ")"; fi ;;
    K8)
      if k get pod broken >/dev/null 2>&1; then bad "$(pick "pod broken hali bor" "pod broken ҳали бор")"
      elif k get pod hello >/dev/null 2>&1; then ok "$(pick "broken oʻchirilgan, hello bor" "broken ўчирилган, hello бор")"; rc=0
      else bad "$(pick "hello ham yoq (faqat broken oʻchirilishi kerak)" "hello ҳам йўқ (фақат broken ўчирилиши керак)")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K4 K5 K6 K7 K8"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
