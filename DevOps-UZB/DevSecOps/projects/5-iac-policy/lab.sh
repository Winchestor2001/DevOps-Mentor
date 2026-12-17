#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 5-dars lab — IaC xavfsizligi va policy as code: checkov, trivy config, OPA/conftest (P1–P6)
#  Foydalanish:
#    ./devsecops-part5-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/5-iac-policy)
#    ./devsecops-part5-lab.sh --task P1 | --hint P1
#    ./devsecops-part5-lab.sh --check P1 | --check all
#    ./devsecops-part5-lab.sh --lang latn|cyrl
#  Loyiha: 5-iac-policy.zip ni  unzip 5-iac-policy.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Muhim: P1 ni terraform/ ni tuzatishdan OLDIN bajaring.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/5-iac-policy}"
LAB_LANG="${LAB_LANG:-latn}"
CORE="CKV_AWS_24,CKV_AWS_20,CKV_AWS_16,CKV_AWS_17,CKV2_AWS_6"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
# ck DIR CHECKS -> "passed failed skipped" (JSON natijadan)
ck() {
  dc run --rm -T checkov -d "$1" ${2:+--check "$2"} --quiet -o json 2>/dev/null | python3 -I -c 'import sys,json
try:
    d=json.load(sys.stdin)
    if isinstance(d,list): d=[x for x in d if x.get("check_type")=="terraform"][0]
    s=d["summary"]; print(s["passed"],s["failed"],s["skipped"])
except Exception: print("-1 -1 -1")'
}
conf() { dc run --rm -T conftest test --policy policy "$1" 2>&1; }

do_setup() {
  head1 "DevSecOps · 5-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 5-iac-policy.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 5-iac-policy.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    P1) pick "checkov bilan terraform/ ni skanerlang; JSON natijani checkov-before.json ga yozing (kamida 15 ta failed)." \
             "checkov билан terraform/ ни сканерланг; JSON натижани checkov-before.json га ёзинг (камида 15 та failed)." ;;
    P2) pick "terraform/main.tf ni tuzating: SSH hamma uchun ochiq (CKV_AWS_24), S3 public-read (CKV_AWS_20), RDS shifrlanmagan (CKV_AWS_16) va ochiq (CKV_AWS_17), S3 public access block yo'q (CKV2_AWS_6). Skip ishlatmang — tuzating." \
             "terraform/main.tf ни тузатинг: SSH ҳамма учун очиқ (CKV_AWS_24), S3 public-read (CKV_AWS_20), RDS шифрланмаган (CKV_AWS_16) ва очиқ (CKV_AWS_17), S3 public access block йўқ (CKV2_AWS_6). Skip ишлатманг — тузатинг." ;;
    P3) pick "trivy config bilan docker/ ni skanerlang (MEDIUM, HIGH, CRITICAL) va Dockerfile ni tuzating: topilma 0." \
             "trivy config билан docker/ ни сканерланг (MEDIUM, HIGH, CRITICAL) ва Dockerfile ни тузатинг: топилма 0." ;;
    P4) pick "Policy as code: policy/k8s.rego (template dan) — 3 ta deny qoidasi: :latest tag, resources.limits yo'q, team label yo'q. k8s/bad.yaml da ≥ 3 ta xato, k8s/good.yaml da 0." \
             "Policy as code: policy/k8s.rego (template дан) — 3 та deny қоидаси: :latest tag, resources.limits йўқ, team label йўқ. k8s/bad.yaml да ≥ 3 та хато, k8s/good.yaml да 0." ;;
    P5) pick "Asoslangan istisno: SG ning egress qoidasi (CKV_AWS_382) qabul qilingan xavf. main.tf da inline #checkov:skip=CKV_AWS_382:<sabab> yozing (sabab ≥ 15 belgi). Natija: failed 0, skipped 1." \
             "Асосланган истисно: SG нинг egress қоидаси (CKV_AWS_382) қабул қилинган хавф. main.tf да inline #checkov:skip=CKV_AWS_382:<сабаб> ёзинг (сабаб ≥ 15 белги). Натижа: failed 0, skipped 1." ;;
    P6) pick "IaC gate: iac-gate.sh ni to'ldiring: ./iac-gate.sh terraform → 0, ./iac-gate.sh samples/terraform → 0 emas." \
             "IaC gate: iac-gate.sh ни тўлдиринг: ./iac-gate.sh terraform → 0, ./iac-gate.sh samples/terraform → 0 эмас." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    P1) echo "docker compose run --rm -T checkov -d terraform --quiet -o json > checkov-before.json" ;;
    P2) echo "cidr_blocks = [\"10.0.0.0/8\"] · acl = \"private\" · storage_encrypted = true · publicly_accessible = false · resource \"aws_s3_bucket_public_access_block\" (4 ta true)" ;;
    P3) echo "docker compose run --rm trivy config --severity MEDIUM,HIGH,CRITICAL docker   ·   FROM python:3.12-slim (tag!) va USER" ;;
    P4) echo "cp policy/k8s.rego.template policy/k8s.rego  ·  docker compose run --rm conftest test --policy policy k8s/bad.yaml  ·  some c in input.spec.template.spec.containers" ;;
    P5) echo "egress { ... } bloki oldiga:  #checkov:skip=CKV_AWS_382:sabab matni" ;;
    P6) echo "docker compose run --rm -T checkov -d \"\$DIR\" --check \"\$CHECKS\" --quiet >/dev/null 2>&1; exit \$?" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" r p f s n
  case "$id" in
    P1) [[ -f "$LAB_DIR/checkov-before.json" ]] || { bad "P1 — checkov-before.json yo'q"; return 1; }
        n=$(python3 -I -c 'import sys,json
try:
    d=json.load(open(sys.argv[1]))
    if isinstance(d,list): d=[x for x in d if x.get("check_type")=="terraform"][0]
    print(d["summary"]["failed"])
except Exception: print(-1)' "$LAB_DIR/checkov-before.json")
        if (( n >= 15 )); then ok "P1 — checkov-before.json: $n ta failed tekshiruv"; else bad "P1 — checkov-before.json da topilma kam ($n; JSON formatda va tuzatishdan OLDIN yozilganmi?)"; return 1; fi ;;
    P2) r=$(ck terraform "$CORE"); read -r p f s <<<"$r"
        (( p >= 0 )) || { bad "P2 — checkov ishlamadi (docker, internet?)"; return 1; }
        if (( f == 0 && s == 0 && p >= 5 )); then ok "P2 — 5 ta xavfsizlik tekshiruvi o'tadi (passed $p, skip yo'q)"; else bad "P2 — failed $f, skipped $s (5 ta tekshiruv passed bo'lishi kerak; skip emas, tuzatish)"; return 1; fi ;;
    P3) [[ -f "$LAB_DIR/docker/Dockerfile" ]] || { bad "P3 — docker/Dockerfile yo'q"; return 1; }
        if dc run --rm -T trivy config --severity MEDIUM,HIGH,CRITICAL --exit-code 1 -q docker >/dev/null 2>&1; then ok "P3 — Dockerfile: MEDIUM+ misconfiguration yo'q"; else bad "P3 — trivy config topilma beryapti (tag va USER?)"; return 1; fi ;;
    P4) [[ -f "$LAB_DIR/policy/k8s.rego" ]] || { bad "P4 — policy/k8s.rego yo'q (template dan nusxa oling)"; return 1; }
        grep -q 'TODO' "$LAB_DIR/policy/k8s.rego" && { bad "P4 — k8s.rego da TODO qolgan"; return 1; }
        f=$(conf k8s/bad.yaml | grep -c 'FAIL'); s=$(conf k8s/good.yaml | grep -c 'FAIL'); n=$(conf k8s/good.yaml | grep -c 'passed')
        if (( f >= 3 && s == 0 && n >= 1 )); then ok "P4 — qoidalar: bad.yaml da $f ta xato, good.yaml toza"; else bad "P4 — bad.yaml da $f ta xato (≥3), good.yaml da $s ta xato (0 kerak)"; return 1; fi ;;
    P5) grep -qE '#checkov:skip=CKV_AWS_382:.{15,}' "$LAB_DIR/terraform/main.tf" 2>/dev/null || { bad "P5 — main.tf da '#checkov:skip=CKV_AWS_382:<sabab ≥ 15 belgi>' yo'q"; return 1; }
        r=$(ck terraform CKV_AWS_382); read -r p f s <<<"$r"
        if (( f == 0 && s == 1 )); then ok "P5 — CKV_AWS_382: asoslangan skip (failed 0, skipped 1)"; else bad "P5 — failed $f, skipped $s (0 va 1 kerak; skip egress blokiga tegishlimi?)"; return 1; fi ;;
    P6) local g="$LAB_DIR/iac-gate.sh"; [[ -x "$g" ]] || { bad "P6 — iac-gate.sh yo'q"; return 1; }
        grep -q 'TODO' "$g" && { bad "P6 — iac-gate.sh da TODO qolgan"; return 1; }
        (cd "$LAB_DIR" && ./iac-gate.sh terraform >/dev/null 2>&1); n=$?
        (( n == 0 )) || { bad "P6 — ./iac-gate.sh terraform → $n (0 kutilgan; P2 va P5 bajarilganmi?)"; return 1; }
        (cd "$LAB_DIR" && ./iac-gate.sh samples/terraform >/dev/null 2>&1); n=$?
        if (( n != 0 )); then ok "P6 — gate: terraform → 0, samples/terraform → $n"; else bad "P6 — samples/terraform ham 0 qaytardi: gate to'xtatmayapti"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 5-dars — tekshiruv"; for id in P1 P2 P3 P4 P5 P6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "P1..P6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "P1..P6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
