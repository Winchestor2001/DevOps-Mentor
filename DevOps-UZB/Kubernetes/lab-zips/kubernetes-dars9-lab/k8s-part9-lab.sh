#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Kubernetes · 9-dars lab — DaemonSet, Job, CronJob, RBAC (K43–K48)
#  Foydalanish:
#    ./k8s-part9-lab.sh --setup K                   tekshirish: kind-fido klaster, ~/k8s-lab
#    ./k8s-part9-lab.sh --task K46 | --hint K46
#    ./k8s-part9-lab.sh --check K46 | --check all
#    ./k8s-part9-lab.sh --lang latn|cyrl
#  RBAC tekshiruvi kubectl auth can-i bilan (admin kontekstidan, ServiceAccount nomidan).
#  Oxirida: kubectl delete namespace ops-lab; kubectl delete clusterrole node-viewer; kubectl delete clusterrolebinding node-viewer-bind
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
CTX="kind-fido"
LAB_DIR="$HOME/k8s-lab"
LAB_LANG="${LAB_LANG:-latn}"
NS="ops-lab"
SA="system:serviceaccount:$NS:reader"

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
  head1 "Kubernetes · 9-dars lab — muhit"
  if ! kind get clusters 2>/dev/null | grep -qx fido; then bad "kind klaster 'fido' yoq — avval 1-dars (K1)"; return 1; fi
  k get nodes >/dev/null 2>&1 && ok "klaster kind-fido ulanadi" || { bad "kind-fido ga ulanib boʻlmadi"; return 1; }
  mkdir -p "$LAB_DIR"
  ok "~/k8s-lab tayyor"
  warn "$(pick "kind da control-plane node tainted: DaemonSet ga toleration kerak boʻladi." "kind да control-plane node tainted: DaemonSet га toleration керак бўлади.")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    K43) say "$(pick "K43 — DaemonSet node-agent (ops-lab, busybox:1.36, command: sleep 3600): har node da bitta pod. kind control-plane uchun toleration qoʻying. Hamma pod Ready boʻlsin." \
                     "K43 — DaemonSet node-agent (ops-lab, busybox:1.36, command: sleep 3600): ҳар node да битта под. kind control-plane учун toleration қўйинг. Ҳамма под Ready бўлсин.")" ;;
    K44) say "$(pick "K44 — Job once (ops-lab, busybox:1.36): command echo job-done. Job muvaffaqiyatli tugasin (succeeded=1)." \
                     "K44 — Job once (ops-lab, busybox:1.36): command echo job-done. Job муваффақиятли тугасин (succeeded=1).")" ;;
    K45) say "$(pick "K45 — CronJob tick (ops-lab): schedule '*/1 * * * *', busybox:1.36, command echo tick. Kamida bitta Job yaratilsin (lastScheduleTime bor)." \
                     "K45 — CronJob tick (ops-lab): schedule '*/1 * * * *', busybox:1.36, command echo tick. Камида битта Job яратилсин (lastScheduleTime бор).")" ;;
    K46) say "$(pick "K46 — ServiceAccount reader (ops-lab); Role pod-reader (pods: get, list); RoleBinding reader-bind. reader pods ni ko'ra oladi, lekin o'chira olmaydi." \
                     "K46 — ServiceAccount reader (ops-lab); Role pod-reader (pods: get, list); RoleBinding reader-bind. reader подларни кўра олади, лекин ўчира олмайди.")" ;;
    K47) say "$(pick "K47 — ClusterRole node-viewer (nodes: get, list) va ClusterRoleBinding node-viewer-bind: reader ServiceAccount ga. reader nodes ni ko'ra olsin." \
                     "K47 — ClusterRole node-viewer (nodes: get, list) ва ClusterRoleBinding node-viewer-bind: reader ServiceAccount га. reader nodes ни кўра олсин.")" ;;
    K48) say "$(pick "K48 — Eng kam ruxsat: reader deployment yarata olmasin (create deployments — yoʻq). Shu tekshiruv oʻtsin." \
                     "K48 — Энг кам рухсат: reader deployment яратолмасин (create deployments — йўқ). Шу текширув ўтсин.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K43) say "tolerations: - key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule (DaemonSet spec.template.spec)" ;;
    K44) say "kind: Job; spec.template.spec.restartPolicy: Never; command: [sh, -c, 'echo job-done']" ;;
    K45) say "kind: CronJob; spec.schedule: '*/1 * * * *'; spec.jobTemplate.spec.template.spec: containers, restartPolicy: Never" ;;
    K46) say "kubectl create serviceaccount reader -n ops-lab; kubectl create role pod-reader -n ops-lab --verb=get,list --resource=pods; kubectl create rolebinding reader-bind -n ops-lab --role=pod-reader --serviceaccount=ops-lab:reader" ;;
    K47) say "kubectl create clusterrole node-viewer --verb=get,list --resource=nodes; kubectl create clusterrolebinding node-viewer-bind --clusterrole=node-viewer --serviceaccount=ops-lab:reader" ;;
    K48) say "Tekshirish: kubectl auth can-i create deployments -n ops-lab --as=system:serviceaccount:ops-lab:reader (natija: no)" ;;
  esac
}

# ---------------------------------------------------------------- checks
can() { k auth can-i "$@" --as="$SA" 2>/dev/null; }

check_one() {
  local id="$1" rc=1 out desired ready
  head1 "$id"
  case "$id" in
    K43)
      desired="$(k get daemonset node-agent -n "$NS" -o jsonpath='{.status.desiredNumberScheduled}' 2>/dev/null)"
      ready="$(k get daemonset node-agent -n "$NS" -o jsonpath='{.status.numberReady}' 2>/dev/null)"
      if [[ "${desired:-0}" -ge 1 && "${ready:-0}" == "$desired" ]]; then ok "$(pick "node-agent: $ready/$desired pod Ready (har node da)" "node-agent: $ready/$desired под Ready (ҳар node да)")"; rc=0
      else bad "$(pick "node-agent to'liq Ready emas (${ready:-0}/${desired:-0}) — toleration ni tekshiring" "node-agent тўлиқ Ready эмас (${ready:-0}/${desired:-0}) — toleration ни текширинг")"; fi ;;
    K44)
      out="$(k get job once -n "$NS" -o jsonpath='{.status.succeeded}' 2>/dev/null)"
      if [[ "$out" == "1" ]] && k logs job/once -n "$NS" 2>/dev/null | grep -q job-done; then ok "$(pick "Job once: succeeded=1, log: job-done" "Job once: succeeded=1, log: job-done")"; rc=0
      else bad "$(pick "Job once tugamagan yoki log yoʻq (${out:-0})" "Job once тугамаган ёки лог йўқ (${out:-0})")"; fi ;;
    K45)
      out="$(k get cronjob tick -n "$NS" -o jsonpath='{.spec.schedule}' 2>/dev/null)"
      local last
      last="$(k get cronjob tick -n "$NS" -o jsonpath='{.status.lastScheduleTime}' 2>/dev/null)"
      if [[ "$out" == "*/1 * * * *" && -n "$last" ]]; then ok "$(pick "CronJob tick: jadval bor, Job yaratilgan" "CronJob tick: жадвал бор, Job яратилган")"; rc=0
      else bad "$(pick "CronJob tick yoʻq, jadval notoʻgʻri yoki hali Job yaratmagan" "CronJob tick йўқ, жадвал нотўғри ёки ҳали Job яратмаган")"; fi ;;
    K46)
      if [[ "$(can list pods -n "$NS")" == "yes" && "$(can get pods -n "$NS")" == "yes" && "$(can delete pods -n "$NS")" == "no" ]]; then
        ok "$(pick "reader: pods get/list bor, delete yoʻq" "reader: pods get/list бор, delete йўқ")"; rc=0
      else bad "$(pick "reader RBAC notoʻgʻri (pods get/list yoki delete cheklovi)" "reader RBAC нотўғри (pods get/list ёки delete чеклови)")"; fi ;;
    K47)
      if [[ "$(can list nodes)" == "yes" ]]; then ok "$(pick "reader: nodes list mumkin (ClusterRole)" "reader: nodes list мумкин (ClusterRole)")"; rc=0
      else bad "$(pick "reader nodes ni ko'ra olmaydi (ClusterRoleBinding ni tekshiring)" "reader nodes ни кўра олмайди (ClusterRoleBinding ни текширинг)")"; fi ;;
    K48)
      if k get sa reader -n "$NS" >/dev/null 2>&1 && [[ "$(can create deployments -n "$NS")" == "no" ]]; then ok "$(pick "reader deployment yarata olmaydi (eng kam ruxsat)" "reader deployment яратолмайди (энг кам рухсат)")"; rc=0
      else bad "$(pick "reader ServiceAccount yoʻq yoki deployment yarata oladi (ruxsat ortiqcha)" "reader ServiceAccount йўқ ёки deployment яратолади (рухсат ортиқча)")"; fi ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="K43 K44 K45 K46 K47 K48"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Baʻzi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup K | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
