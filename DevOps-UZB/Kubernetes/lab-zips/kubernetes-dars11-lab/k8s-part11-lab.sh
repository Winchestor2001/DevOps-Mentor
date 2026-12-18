#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 11-dars lab — GitOps (ArgoCD), troubleshooting (K54–K60)
#  Foydalanish:
#    ./k8s-part11-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part11-lab.sh --task K55 | --hint K55
#    ./k8s-part11-lab.sh --check K55 | --check all
#    ./k8s-part11-lab.sh --lang latn|cyrl
#  ArgoCD: argocd namespace (v3.6.1). Application: guestbook (ommaviy repo: argoproj/argocd-example-apps).
#  Troubleshooting: ts-lab namespace. Tashxis fayli: ~/k8s-lab/diagnosis.txt
#  Oxirida: kubectl delete application guestbook -n argocd; kubectl delete namespace guestbook ts-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"
NS_TS="ts-lab"
DIAG="$LAB_DIR/diagnosis.txt"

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
  head1 "Kubernetes · 11-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
  warn "$(pick "GitOps sinovi ommaviy GitHub repo ga bogʻliq (internet kerak)." "GitOps синови оммавий GitHub repo га боғлиқ (интернет керак).")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K54) say "$(pick "K54 — ArgoCD klasterda o'rnatilgan: argocd namespace da argocd-server Deployment tayyor (available)." \
                     "K54 — ArgoCD кластерда ўрнатилган: argocd namespace да argocd-server Deployment тайёр (available).")" ;;
    K55) say "$(pick "K55 — Application guestbook (argocd ns): repoURL https://github.com/argoproj/argocd-example-apps, path guestbook, destination namespace guestbook. Status: Synced va Healthy." \
                     "K55 — Application guestbook (argocd ns): repoURL https://github.com/argoproj/argocd-example-apps, path guestbook, destination namespace guestbook. Status: Synced ва Healthy.")" ;;
    K56) say "$(pick "K56 — guestbook uchun avtomatik sinxronlash yoqilsin: syncPolicy.automated (Git dagi o'zgarish klasterga avtomatik tushadi)." \
                     "K56 — guestbook учун автоматик синхронлаш ёқилсин: syncPolicy.automated (Git даги ўзгариш кластерга автоматик тушади).")" ;;
    K57) say "$(pick "K57 — ts-lab namespace: pod img-demo (busybox:nosuchtag — xato tag). Pod ning holatini toping: ImagePullBackOff yoki ErrImagePull." \
                     "K57 — ts-lab namespace: pod img-demo (busybox:nosuchtag — хато tag). Под ҳолатини топинг: ImagePullBackOff ёки ErrImagePull.")" ;;
    K58) say "$(pick "K58 — pod crash-demo (ts-lab, busybox:1.36, command: sh -c 'exit 1'). Konteyner qayta-qayta ishdan chiqsin (restartCount ≥ 2, CrashLoopBackOff)." \
                     "K58 — pod crash-demo (ts-lab, busybox:1.36, command: sh -c 'exit 1'). Конteyнер қайта-қайта ишдан чиқсин (restartCount ≥ 2, CrashLoopBackOff).")" ;;
    K59) say "$(pick "K59 — ~/k8s-lab/diagnosis.txt yozing: ikkala holat nomi (ImagePullBackOff, CrashLoopBackOff) va tashxis buyrug'i (kubectl describe yoki kubectl logs)." \
                     "K59 — ~/k8s-lab/diagnosis.txt ёзинг: икки ҳолат номи (ImagePullBackOff, CrashLoopBackOff) ва ташхис буйруғи (kubectl describe ёки kubectl logs).")" ;;
    K60) say "$(pick "K60 — to'g'ri tag bilan tuzatilgan pod img-fixed (ts-lab, busybox:1.36, command sleep 3600) Running bo'lsin. (Pod image o'zgarmaydi — yangi pod yarating.)" \
                     "K60 — тўғри tag билан тузатилган под img-fixed (ts-lab, busybox:1.36, command sleep 3600) Running бўлсин. (Под image ўзгармайди — янги под яратинг.)")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K54) say "kubectl create namespace argocd; kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.1/manifests/install.yaml" ;;
    K55) say "kind: Application (apiVersion: argoproj.io/v1alpha1); spec: project: default, source: {repoURL, path: guestbook, targetRevision: HEAD}, destination: {server: https://kubernetes.default.svc, namespace: guestbook}; syncPolicy.syncOptions: [CreateNamespace=true]" ;;
    K56) say "spec.syncPolicy.automated: {} (kerak bo'lsa prune: true, selfHeal: true)" ;;
    K57) say "kubectl get pod img-demo -n ts-lab (STATUS ustuni); kubectl describe pod img-demo -n ts-lab (Events bo'limi)" ;;
    K58) say "restartPolicy: Always (standart); kubectl get pod crash-demo -n ts-lab -w" ;;
    K59) say "printf 'ImagePullBackOff: image tag topilmadi; kubectl describe pod ...\\nCrashLoopBackOff: konteyner chiqdi; kubectl logs --previous ...\\n' > ~/k8s-lab/diagnosis.txt" ;;
    K60) say "Eski pod ni o'chiring (kubectl delete pod img-demo -n ts-lab), image: busybox:1.36 bilan yangi pod img-fixed yarating" ;;
  esac
}

# ---------------------------------------------------------------- checks
app_field() { k get application guestbook -n argocd -o jsonpath="$1" 2>/dev/null; }

check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  case "$id" in
    K54)
      out="$(k get deployment argocd-server -n argocd -o jsonpath='{.status.availableReplicas}' 2>/dev/null)"
      if [[ "${out:-0}" -ge 1 ]]; then ok "$(pick "argocd-server tayyor" "argocd-server тайёр")"; rc=0
      else bad "$(pick "argocd-server tayyor emas (argocd ns, install manifest)" "argocd-server тайёр эмас (argocd ns, install manifest)")"; fi ;;
    K55)
      out="$(app_field '{.spec.source.repoURL} {.spec.source.path} {.spec.destination.namespace} {.status.sync.status} {.status.health.status}')"
      if [[ "$out" == "https://github.com/argoproj/argocd-example-apps guestbook guestbook Synced Healthy" ]]; then
        ok "$(pick "guestbook: Synced, Healthy" "guestbook: Synced, Healthy")"; rc=0
      else bad "$(pick "guestbook holati: ${out:-yoʻq}" "guestbook ҳолати: ${out:-йўқ}")"; fi ;;
    K56)
      out="$(app_field '{.spec.syncPolicy.automated}')"
      if [[ -n "$out" && "$out" != "null" ]]; then ok "$(pick "automated sync yoqilgan" "automated sync ёқилган")"; rc=0
      else bad "$(pick "syncPolicy.automated yoʻq" "syncPolicy.automated йўқ")"; fi ;;
    K57)
      out="$(k get pod img-demo -n "$NS_TS" -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}' 2>/dev/null)"
      if [[ "$out" == "ImagePullBackOff" || "$out" == "ErrImagePull" ]]; then ok "$(pick "img-demo: $out" "img-demo: $out")"; rc=0
      else bad "$(pick "img-demo da ImagePull xatosi yoʻq (${out:-yoʻq})" "img-demo да ImagePull хатоси йўқ (${out:-йўқ})")"; fi ;;
    K58)
      out="$(k get pod crash-demo -n "$NS_TS" -o jsonpath='{.status.containerStatuses[0].restartCount}' 2>/dev/null)"
      if [[ "${out:-0}" -ge 2 ]]; then ok "$(pick "crash-demo: restartCount=$out (CrashLoopBackOff)" "crash-demo: restartCount=$out (CrashLoopBackOff)")"; rc=0
      else bad "$(pick "crash-demo restart boʻlmadi (${out:-0})" "crash-demo restart бўлмади (${out:-0})")"; fi ;;
    K59)
      if [[ -f "$DIAG" ]] && grep -q 'ImagePullBackOff' "$DIAG" && grep -q 'CrashLoopBackOff' "$DIAG" && grep -qE 'kubectl (describe|logs)' "$DIAG"; then
        ok "$(pick "diagnosis.txt: ikki holat va tashxis buyrug'i bor" "diagnosis.txt: икки ҳолат ва ташхис буйруғи бор")"; rc=0
      else bad "$(pick "~/k8s-lab/diagnosis.txt to'liq emas (ikki holat + kubectl describe/logs)" "~/k8s-lab/diagnosis.txt тўлиқ эмас (икки ҳолат + kubectl describe/logs)")"; fi ;;
    K60)
      out="$(k get pod img-fixed -n "$NS_TS" -o jsonpath='{.status.phase} {.spec.containers[0].image}' 2>/dev/null)"
      if [[ "$out" == "Running busybox:1.36" ]]; then ok "$(pick "img-fixed: Running, busybox:1.36" "img-fixed: Running, busybox:1.36")"; rc=0
      else bad "$(pick "img-fixed Running emas yoki image notoʻgʻri (${out:-yoʻq})" "img-fixed Running эмас ёки image нотўғри (${out:-йўқ})")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K54 K55 K56 K57 K58 K59 K60"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
