#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 6-dars lab — Kubernetes xavfsizligi: Pod Security, securityContext, NetworkPolicy, RBAC, admission (K1–K6)
#  Foydalanish:
#    ./devsecops-part6-lab.sh --setup                  muhitni tekshirish (docker, kind, kubectl, ~/devsecops-lab/6-k8s-security)
#    ./devsecops-part6-lab.sh --task K1 | --hint K1
#    ./devsecops-part6-lab.sh --check K1 | --check all
#    ./devsecops-part6-lab.sh --lang latn|cyrl
#  Loyiha: 6-k8s-security.zip ni  unzip 6-k8s-security.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Klaster: kind `sec` (kontekst kind-sec). Tugagach: kind delete cluster --name sec
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/6-k8s-security}"
KCTX="${KCTX:-kind-sec}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

k() { kubectl --context "$KCTX" "$@"; }
# req POD -> "OK" yoki "FAIL" (shop:8080 ga HTTP so'rov, 3 soniya kutadi)
req() { k -n shop exec "$1" -- python -c 'import urllib.request
try:
    urllib.request.urlopen("http://shop:8080", timeout=3); print("OK")
except Exception:
    print("FAIL")' 2>/dev/null || echo FAIL; }
# sc -> Deployment shop ning konteyner/pod xavfsizlik holati (JSON dan)
sc() { k -n shop get deploy shop -o json 2>/dev/null | python3 -I -c 'import sys,json
try:
    d=json.load(sys.stdin); sp=d["spec"]["template"]["spec"]; c=sp["containers"][0]; s=c.get("securityContext",{}); ps=sp.get("securityContext",{})
    nr=s.get("runAsNonRoot", ps.get("runAsNonRoot"))
    sec=s.get("seccompProfile", ps.get("seccompProfile",{})).get("type")
    drop=s.get("capabilities",{}).get("drop",[])
    print("ok" if (not s.get("privileged") and nr is True and s.get("allowPrivilegeEscalation") is False and s.get("readOnlyRootFilesystem") is True and "ALL" in drop and sec in ("RuntimeDefault","Localhost")) else "no",
          d.get("status",{}).get("availableReplicas",0), (sp.get("serviceAccountName") or "-"), sp.get("automountServiceAccountToken"))
except Exception: print("no 0 - None")'; }

do_setup() {
  head1 "DevSecOps · 6-dars lab — muhit"
  local c; for c in docker kind kubectl python3; do command -v "$c" >/dev/null 2>&1 && ok "$c bor" || { bad "$c topilmadi (oʻrnatish: macOS — brew install kind kubectl; Linux — saytdagi DevSecOps 6.1-boʻlim; docker — Docker moduli)"; return 1; }; done
  [[ -f "$LAB_DIR/k8s/insecure.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 6-k8s-security.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 6-k8s-security.zip -d ~/devsecops-lab")"; return 1; }
  kind get clusters 2>/dev/null | grep -qx sec && ok "kind klaster sec bor" || echo "  · klaster hali yo'q: kind create cluster --name sec (K1)"
}

task_text() {
  case "$1" in
    K1) pick "kind klaster 'sec' yarating va k8s/insecure.yaml ni qo'llang. Namespace shop da Deployment shop tayyor (Available) bo'lsin." \
             "kind кластер 'sec' яратинг ва k8s/insecure.yaml ни қўлланг. Namespace shop да Deployment shop тайёр (Available) бўлсин." ;;
    K2) pick "Namespace shop ga Pod Security Admission ni qo'ying: enforce=restricted. So'ng k8s/test-pod.yaml ni --dry-run=server bilan qo'llab ko'ring — rad etilishi kerak." \
             "Namespace shop га Pod Security Admission ни қўйинг: enforce=restricted. Сўнг k8s/test-pod.yaml ни --dry-run=server билан қўллаб кўринг — рад этилиши керак." ;;
    K3) pick "k8s/secure.yaml yozing (insecure.yaml dan nusxa): privileged yo'q; runAsNonRoot, runAsUser, allowPrivilegeEscalation=false, readOnlyRootFilesystem, capabilities drop ALL, seccompProfile RuntimeDefault. Qo'llang — Deployment restricted namespace da tayyor bo'lsin." \
             "k8s/secure.yaml ёзинг (insecure.yaml дан нусха): privileged йўқ; runAsNonRoot, runAsUser, allowPrivilegeEscalation=false, readOnlyRootFilesystem, capabilities drop ALL, seccompProfile RuntimeDefault. Қўлланг — Deployment restricted namespace да тайёр бўлсин." ;;
    K4) pick "k8s/clients.yaml ni qo'llang (frontend va intruder). k8s/netpol.yaml yozing: shop namespace da default-deny (Ingress) + faqat role=frontend podlariga app=shop ning 8080 portiga ruxsat. frontend → shop ishlasin, intruder → shop to'xtasin." \
             "k8s/clients.yaml ни қўлланг (frontend ва intruder). k8s/netpol.yaml ёзинг: shop namespace да default-deny (Ingress) + фақат role=frontend подларига app=shop нинг 8080 портига рухсат. frontend → shop ишласин, intruder → shop тўхтасин." ;;
    K5) pick "k8s/rbac.yaml yozing: ServiceAccount shop-sa, Role pod-reader (faqat pods: get, list), RoleBinding. secure.yaml da serviceAccountName: shop-sa va automountServiceAccountToken: false; qayta qo'llang. delete pods va get secrets taqiqlangan bo'lsin." \
             "k8s/rbac.yaml ёзинг: ServiceAccount shop-sa, Role pod-reader (фақат pods: get, list), RoleBinding. secure.yaml да serviceAccountName: shop-sa ва automountServiceAccountToken: false; қайта қўлланг. delete pods ва get secrets тақиқланган бўлсин." ;;
    K6) pick "Admission qoidasi: k8s/policy.yaml (template dan, CEL): shop namespace da Deployment replicas 3 dan oshmasin. replicas: 5 rad etilsin, replicas: 2 o'tsin." \
             "Admission қоидаси: k8s/policy.yaml (template дан, CEL): shop namespace да Deployment replicas 3 дан ошмасин. replicas: 5 рад этилсин, replicas: 2 ўтсин." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    K1) echo "kind create cluster --name sec  ·  kubectl apply -f k8s/insecure.yaml  ·  kubectl -n shop get pods" ;;
    K2) echo "kubectl label ns shop pod-security.kubernetes.io/enforce=restricted  ·  kubectl apply --dry-run=server -f k8s/test-pod.yaml" ;;
    K3) echo "securityContext (container ichida): runAsNonRoot: true · runAsUser: 10001 · allowPrivilegeEscalation: false · readOnlyRootFilesystem: true · capabilities: {drop: [\"ALL\"]} · seccompProfile: {type: RuntimeDefault}" ;;
    K4) echo "kind: NetworkPolicy · podSelector: {} + policyTypes: [Ingress] (deny) · ingress: - from: - podSelector: {matchLabels: {role: frontend}} · ports: - port: 8080  ·  kubectl -n shop exec frontend -- python -c ..." ;;
    K5) echo "kubectl auth can-i delete pods -n shop --as=system:serviceaccount:shop:shop-sa  ·  Role rules: apiGroups [\"\"], resources [\"pods\"], verbs [\"get\",\"list\"]" ;;
    K6) echo "cp k8s/policy.yaml.template k8s/policy.yaml  ·  expression: \"object.spec.replicas <= 3\"  ·  kubectl apply -f k8s/policy.yaml" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" r s a sa am
  case "$id" in
    K1) k get ns shop >/dev/null 2>&1 || { bad "K1 — klaster kind-sec yoki namespace shop yo'q (kind create cluster --name sec; kubectl apply -f k8s/insecure.yaml)"; return 1; }
        r=$(k -n shop get deploy shop -o jsonpath='{.status.availableReplicas}' 2>/dev/null)
        if [[ "${r:-0}" -ge 1 ]]; then ok "K1 — klaster sec, Deployment shop tayyor"; else bad "K1 — Deployment shop tayyor emas (kubectl -n shop get pods)"; return 1; fi ;;
    K2) r=$(k get ns shop -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)
        [[ "$r" == "restricted" ]] || { bad "K2 — ns shop da pod-security.kubernetes.io/enforce=restricted yo'q (hozir: '${r:-yoq}')"; return 1; }
        s=$(cd "$LAB_DIR" && k apply --dry-run=server -f k8s/test-pod.yaml 2>&1)
        if grep -q 'violates PodSecurity' <<<"$s"; then ok "K2 — enforce=restricted, privileged pod rad etildi"; else bad "K2 — test-pod.yaml rad etilmadi"; return 1; fi ;;
    K3) [[ -s "$LAB_DIR/k8s/secure.yaml" ]] || { bad "K3 — k8s/secure.yaml yo'q"; return 1; }
        read -r r a _ < <(sc)
        if [[ "$r" == "ok" && "${a:-0}" -ge 1 ]]; then ok "K3 — Deployment restricted ga mos va tayyor"; else bad "K3 — securityContext to'liq emas yoki pod tayyor emas ($r, tayyor=$a); secure.yaml ni qo'llaganmisiz?"; return 1; fi ;;
    K4) [[ -s "$LAB_DIR/k8s/netpol.yaml" ]] || { bad "K4 — k8s/netpol.yaml yo'q"; return 1; }
        k -n shop get pod frontend intruder >/dev/null 2>&1 || { bad "K4 — frontend/intruder yo'q (kubectl apply -f k8s/clients.yaml)"; return 1; }
        k -n shop wait --for=condition=Ready pod/frontend pod/intruder --timeout=60s >/dev/null 2>&1 || { bad "K4 — clients tayyor emas"; return 1; }
        r=$(req frontend); s=$(req intruder)
        if [[ "$r" == "OK" && "$s" == "FAIL" ]]; then ok "K4 — frontend → shop ✓, intruder → shop ✗"
        else bad "K4 — frontend=$r (OK kerak), intruder=$s (FAIL kerak); netpol.yaml qo'llanganmi?"; return 1; fi ;;
    K5) read -r r a sa am < <(sc)
        [[ "$sa" == "shop-sa" && "$am" == "False" ]] || { bad "K5 — Deployment da serviceAccountName: shop-sa va automountServiceAccountToken: false kerak (hozir: '$sa', '$am')"; return 1; }
        local u="system:serviceaccount:shop:shop-sa" g l d x
        g=$(k auth can-i get pods -n shop --as="$u" 2>/dev/null); l=$(k auth can-i list pods -n shop --as="$u" 2>/dev/null)
        d=$(k auth can-i delete pods -n shop --as="$u" 2>/dev/null); x=$(k auth can-i get secrets -n shop --as="$u" 2>/dev/null)
        if [[ "$g" == yes && "$l" == yes && "$d" == no && "$x" == no ]]; then ok "K5 — shop-sa: get/list pods ✓, delete pods ✗, get secrets ✗"
        else bad "K5 — get=$g list=$l delete=$d secrets=$x (yes yes no no kerak)"; return 1; fi ;;
    K6) [[ -s "$LAB_DIR/k8s/policy.yaml" ]] || { bad "K6 — k8s/policy.yaml yo'q"; return 1; }
        k get validatingadmissionpolicy >/dev/null 2>&1 && [[ -n "$(k get validatingadmissionpolicybinding -o name 2>/dev/null)" ]] || { bad "K6 — ValidatingAdmissionPolicy/Binding qo'llanmagan (kubectl apply -f k8s/policy.yaml)"; return 1; }
        local big small
        big=$(k -n shop patch deploy shop --dry-run=server -p '{"spec":{"replicas":5}}' 2>&1); small=$(k -n shop patch deploy shop --dry-run=server -p '{"spec":{"replicas":2}}' 2>&1)
        if grep -q 'denied request' <<<"$big" && ! grep -qi 'denied\|error' <<<"$small"; then ok "K6 — replicas 5 rad etildi, 2 o'tdi"
        else bad "K6 — replicas 5: $(head -c 90 <<<"$big" | tr '\n' ' ') | replicas 2: $(head -c 60 <<<"$small" | tr '\n' ' ')"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 6-dars — tekshiruv"; for id in K1 K2 K3 K4 K5 K6; do check_one "$id" || fail=1; done
  else check_one "$1" || fail=1; fi
  return $fail
}

ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LAB_LANG="${2:-latn}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    --setup) ACTION=setup; shift ;;
    --task|--hint|--check) ACTION="${1#--}"; ARG="${2:-}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    -h|--help) sed -n 2,12p "$0"; exit 0 ;;
    *) echo "noma'lum flag: $1"; exit 2 ;;
  esac
done
case "$ACTION" in
  setup) do_setup ;;
  task)  task_text "$ARG" || { echo "K1..K6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "K1..K6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
