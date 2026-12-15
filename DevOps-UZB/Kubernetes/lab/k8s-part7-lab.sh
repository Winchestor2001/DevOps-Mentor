#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 7-dars lab — PV/PVC, StatefulSet (K32–K36)
#  Foydalanish:
#    ./k8s-part7-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part7-lab.sh --task K33 | --hint K33
#    ./k8s-part7-lab.sh --check K33 | --check all
#    ./k8s-part7-lab.sh --lang latn|cyrl
#  Default StorageClass: standard (kind, local-path, WaitForFirstConsumer).
#  Oxirida: kubectl delete namespace st-lab
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"
NS="st-lab"
UID_FILE="$LAB_DIR/vol-uid.txt"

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
  head1 "Kubernetes · 7-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  if k get storageclass standard >/dev/null 2>&1; then ok "StorageClass standard bor"; else bad "StorageClass standard yoq"; return 1; fi
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K32) say "$(pick "K32 — PVC data-pvc (st-lab): accessMode ReadWriteOnce, storage 100Mi. Eslatma: PVC pod uni ishlatmaguncha Pending boʻladi (WaitForFirstConsumer)." \
                     "K32 — PVC data-pvc (st-lab): accessMode ReadWriteOnce, storage 100Mi. Эслатма: PVC под уни ишлатмагунча Pending бўлади (WaitForFirstConsumer).")" ;;
    K33) say "$(pick "K33 — Pod vol-demo (st-lab, busybox:1.36): data-pvc ni /data ga mount qiling; /data/hello.txt ichiga 'saqlandi' yozing. Pod UID sini ~/k8s-lab/vol-uid.txt ga yozing." \
                     "K33 — Pod vol-demo (st-lab, busybox:1.36): data-pvc ни /data га mount қилинг; /data/hello.txt ичига 'saqlandi' ёзинг. Pod UID ни ~/k8s-lab/vol-uid.txt га ёзинг.")" ;;
    K34) say "$(pick "K34 — vol-demo podni oʻchirib, qayta yarating (yangi UID). /data/hello.txt da 'saqlandi' hali bor boʻlsin." \
                     "K34 — vol-demo подни ўчириб, қайта яратинг (янги UID). /data/hello.txt да 'saqlandi' ҳали бор бўлсин.")" ;;
    K35) say "$(pick "K35 — StatefulSet db (st-lab): replicas 2, serviceName db-hl; headless Service db-hl (clusterIP: None); volumeClaimTemplates: data, 50Mi. db-0 va db-1 Running boʻlsin." \
                     "K35 — StatefulSet db (st-lab): replicas 2, serviceName db-hl; headless Service db-hl (clusterIP: None); volumeClaimTemplates: data, 50Mi. db-0 ва db-1 Running бўлсин.")" ;;
    K36) say "$(pick "K36 — PVC data-db-0 va data-db-1 Bound holatda boʻlsin (StatefulSet har bir pod uchun oʻz PVC sini yaratdi)." \
                     "K36 — PVC data-db-0 ва data-db-1 Bound ҳолатда бўлсин (StatefulSet ҳар бир под учун ўз PVC сини яратди).")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K32) say "kind: PersistentVolumeClaim; spec: accessModes: [ReadWriteOnce], resources.requests.storage: 100Mi (storageClassName ko'rsatilmasa default ishlaydi)" ;;
    K33) say "spec.volumes: - name: data, persistentVolumeClaim.claimName: data-pvc; containers: volumeMounts: mountPath /data; command: sh -c 'echo saqlandi > /data/hello.txt; sleep 3600'. UID: kubectl get pod vol-demo -n st-lab -o jsonpath='{.metadata.uid}' > ~/k8s-lab/vol-uid.txt" ;;
    K34) say "kubectl delete pod vol-demo -n st-lab; keyin K33 dagi manifest ni qayta apply qiling (yoki pod ni yangidan yarating)" ;;
    K35) say "StatefulSet: spec.serviceName: db-hl, replicas: 2, selector/template labels app=db, volumeClaimTemplates: [metadata.name: data, spec: accessModes/resources]; Service db-hl: clusterIP: None, port 80" ;;
    K36) say "kubectl get pvc -n st-lab (data-db-0, data-db-1 — StatefulSet nomi + '-' + pod nomi)" ;;
  esac
}

# ---------------------------------------------------------------- checks
phase_of() { k get pod "$1" -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null; }

check_one() {
  local id="$1" rc=1 out uid
  head1 "$id"
  case "$id" in
    K32)
      out="$(k get pvc data-pvc -n "$NS" -o jsonpath='{.spec.accessModes[0]} {.spec.resources.requests.storage}' 2>/dev/null)"
      if [[ "$out" == "ReadWriteOnce 100Mi" ]]; then ok "$(pick "PVC data-pvc: ReadWriteOnce, 100Mi" "PVC data-pvc: ReadWriteOnce, 100Mi")"; rc=0
      else bad "$(pick "PVC data-pvc yoʻq yoki parametrlari notoʻgʻri (${out:-yoʻq})" "PVC data-pvc йўқ ёки параметрлари нотўғри (${out:-йўқ})")"; fi ;;
    K33)
      out="$(k get pod vol-demo -n "$NS" -o jsonpath='{.spec.volumes[0].persistentVolumeClaim.claimName}' 2>/dev/null)"
      if [[ "$out" == "data-pvc" ]] && [[ "$(k exec vol-demo -n "$NS" -- cat /data/hello.txt 2>/dev/null)" == "saqlandi" ]] && [[ -s "$UID_FILE" ]]; then
        ok "$(pick "vol-demo: data-pvc mount, hello.txt bor, UID yozilgan" "vol-demo: data-pvc mount, hello.txt бор, UID ёзилган")"; rc=0
      else bad "$(pick "vol-demo notoʻgʻri: PVC mount, /data/hello.txt yoki ~/k8s-lab/vol-uid.txt yoʻq" "vol-demo нотўғри: PVC mount, /data/hello.txt ёки ~/k8s-lab/vol-uid.txt йўқ")"; fi ;;
    K34)
      uid="$(k get pod vol-demo -n "$NS" -o jsonpath='{.metadata.uid}' 2>/dev/null)"
      if [[ -n "$uid" && -s "$UID_FILE" && "$uid" != "$(cat "$UID_FILE")" ]] && [[ "$(k exec vol-demo -n "$NS" -- cat /data/hello.txt 2>/dev/null)" == "saqlandi" ]]; then
        ok "$(pick "Pod yangi (UID oʻzgargan), ma'lumot saqlanib qolgan" "Под янги (UID ўзгарган), маълумот сақланиб қолган")"; rc=0
      else bad "$(pick "Pod qayta yaratilmagan yoki hello.txt yoʻqolgan" "Под қайта яратилмаган ёки hello.txt йўқолган")"; fi ;;
    K35)
      if [[ "$(phase_of db-0)" == "Running" && "$(phase_of db-1)" == "Running" ]] && \
         [[ "$(k get svc db-hl -n "$NS" -o jsonpath='{.spec.clusterIP}' 2>/dev/null)" == "None" ]]; then
        ok "$(pick "db-0, db-1 Running; db-hl headless" "db-0, db-1 Running; db-hl headless")"; rc=0
      else bad "$(pick "db-0/db-1 Running emas yoki db-hl headless emas" "db-0/db-1 Running эмас ёки db-hl headless эмас")"; fi ;;
    K36)
      if [[ "$(k get pvc data-db-0 -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null)" == "Bound" && \
            "$(k get pvc data-db-1 -n "$NS" -o jsonpath='{.status.phase}' 2>/dev/null)" == "Bound" ]]; then
        ok "$(pick "data-db-0 va data-db-1 Bound" "data-db-0 ва data-db-1 Bound")"; rc=0
      else bad "$(pick "data-db-0 yoki data-db-1 Bound emas (StatefulSet ni tekshiring)" "data-db-0 ёки data-db-1 Bound эмас (StatefulSet ни текширинг)")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K32 K33 K34 K35 K36"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
