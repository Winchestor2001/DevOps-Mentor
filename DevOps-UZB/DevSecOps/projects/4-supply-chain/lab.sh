#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 4-dars lab — image xavfsizligi: trivy, SBOM, digest, cosign (T1–T6)
#  Foydalanish:
#    ./devsecops-part4-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/4-supply-chain)
#    ./devsecops-part4-lab.sh --task T1 | --hint T1
#    ./devsecops-part4-lab.sh --check T1 | --check all
#    ./devsecops-part4-lab.sh --lang latn|cyrl
#  Loyiha: 4-supply-chain.zip ni  unzip 4-supply-chain.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Muhim: T1 ni Dockerfile ni o'zgartirishdan OLDIN bajaring (shop:1.0 zaif holatda yig'ilishi kerak).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/4-supply-chain}"
REG="${REG:-http://127.0.0.1:5000}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
have_image() { docker image inspect "$1" >/dev/null 2>&1; }
# registrydagi tag ning digest i
reg_digest() {
  curl -sI -m 8 -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json' \
    "$REG/v2/shop/manifests/$1" 2>/dev/null | tr -d '\r' | awk -F': ' 'tolower($1)=="docker-content-digest"{print $2}'
}
cosign_verify() { dc run --rm -T cosign verify --key cosign.pub --insecure-ignore-tlog "localhost:5000/shop@$1" >/dev/null 2>&1; }
nhigh() { python3 -I -c 'import sys,json
try:
    d=json.load(sys.stdin); print(sum(1 for r in d.get("Results",[]) for v in (r.get("Vulnerabilities") or []) if v.get("Severity") in ("HIGH","CRITICAL")))
except Exception: print(-1)'; }

do_setup() {
  head1 "DevSecOps · 4-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 4-supply-chain.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 4-supply-chain.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    T1) pick "Zaif image ni yig'ing: docker build -t shop:1.0 . Keyin trivy bilan HIGH/CRITICAL zaifliklarni JSON ga yozing: trivy-before.json." \
             "Заиф image ни йиғинг: docker build -t shop:1.0 . Кейин trivy билан HIGH/CRITICAL заифликларни JSON га ёзинг: trivy-before.json." ;;
    T2) pick "Dockerfile va requirements.txt ni tuzating (yangi base, yangilangan paketlar, apt upgrade, non-root USER). shop:2.0 yig'ing: trivy (HIGH,CRITICAL, --ignore-unfixed) topilmasin." \
             "Dockerfile ва requirements.txt ни тузатинг (янги base, янгиланган пакетлар, apt upgrade, non-root USER). shop:2.0 йиғинг: trivy (HIGH,CRITICAL, --ignore-unfixed) топилмасин." ;;
    T3) pick "SBOM: shop:2.0 uchun CycloneDX formatida sbom.json yarating (trivy --format cyclonedx)." \
             "SBOM: shop:2.0 учун CycloneDX форматида sbom.json яратинг (trivy --format cyclonedx)." ;;
    T4) pick "Gate: scan-gate.sh ni to'ldiring: ./scan-gate.sh shop:2.0 → 0, ./scan-gate.sh shop:1.0 → 0 emas." \
             "Gate: scan-gate.sh ни тўлдиринг: ./scan-gate.sh shop:2.0 → 0, ./scan-gate.sh shop:1.0 → 0 эмас." ;;
    T5) pick "Registry: shop:2.0 ni localhost:5000/shop:2.0 sifatida push qiling. Digest bilan to'liq havolani (localhost:5000/shop@sha256:...) pinned-image.txt ga yozing." \
             "Registry: shop:2.0 ни localhost:5000/shop:2.0 сифатида push қилинг. Digest билан тўлиқ ҳаволани (localhost:5000/shop@sha256:...) pinned-image.txt га ёзинг." ;;
    T6) pick "cosign: kalit juftligi (cosign.key/cosign.pub) yarating; shop:2.0 ni digest bo'yicha imzolang; imzolanmagan shop:1.0 ni ham (localhost:5000/shop:1.0) push qiling — verify faqat 2.0 da o'tsin." \
             "cosign: калит жуфтлиги (cosign.key/cosign.pub) яратинг; shop:2.0 ни digest бўйича имзоланг; имзоланмаган shop:1.0 ни ҳам (localhost:5000/shop:1.0) push қилинг — verify фақат 2.0 да ўтсин." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T1) echo "docker build -t shop:1.0 .   ·   docker compose run --rm trivy image --severity HIGH,CRITICAL --ignore-unfixed --format json -o trivy-before.json shop:1.0" ;;
    T2) echo "FROM python:3.12-slim · RUN apt-get update && apt-get -y upgrade ... && useradd --system --uid 10001 app · USER app · requirements: flask==3.1.3, requests==2.34.2, jinja2==3.1.6" ;;
    T3) echo "docker compose run --rm trivy image --format cyclonedx -o sbom.json shop:2.0" ;;
    T4) echo "docker compose run --rm -T trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 \"\$IMAGE\"   — chiqish kodini qaytaring" ;;
    T5) echo "docker compose up -d registry · docker tag · docker push · digest: curl -sI -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' http://127.0.0.1:5000/v2/shop/manifests/2.0  (Docker-Content-Digest)" ;;
    T6) echo "docker compose run --rm cosign generate-key-pair · cosign sign --key cosign.key --tlog-upload=false -y localhost:5000/shop@DIGEST · cosign verify --key cosign.pub --insecure-ignore-tlog localhost:5000/shop@DIGEST" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" n v d pin
  case "$id" in
    T1) have_image shop:1.0 || { bad "T1 — shop:1.0 image yo'q (docker build -t shop:1.0 .)"; return 1; }
        [[ -f "$LAB_DIR/trivy-before.json" ]] || { bad "T1 — trivy-before.json yo'q"; return 1; }
        n=$(nhigh < "$LAB_DIR/trivy-before.json")
        if (( n >= 10 )); then ok "T1 — shop:1.0 hisoboti: $n ta HIGH/CRITICAL zaiflik"; else bad "T1 — trivy-before.json da yetarli topilma yo'q ($n; JSON formatda va zaif Dockerfile bilan yozilganmi?)"; return 1; fi ;;
    T2) have_image shop:2.0 || { bad "T2 — shop:2.0 image yo'q"; return 1; }
        v=$(docker image inspect --format '{{.Config.User}}' shop:2.0 2>/dev/null)
        if [[ -z "$v" || "$v" == "root" || "$v" == "0" || "$v" == "0:0" ]]; then bad "T2 — konteyner root bilan ishlaydi (USER yo'q)"; return 1; fi
        grep -qE '^flask==' "$LAB_DIR/requirements.txt" 2>/dev/null || { bad "T2 — requirements.txt da flask==versiya bo'lishi kerak"; return 1; }
        if dc run --rm -T trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 -q shop:2.0 >/dev/null 2>&1; then ok "T2 — shop:2.0: non-root ($v), tuzatilgan HIGH/CRITICAL yo'q"; else bad "T2 — shop:2.0 da hali tuzatilgan HIGH/CRITICAL bor (apt upgrade, yangi paketlar?)"; return 1; fi ;;
    T3) [[ -f "$LAB_DIR/sbom.json" ]] || { bad "T3 — sbom.json yo'q"; return 1; }
        v=$(python3 -I -c 'import sys,json,re
try:
    d=json.load(open(sys.argv[1])); comps=d.get("components",[])
    pin=re.search(r"^flask==(\S+)",open(sys.argv[2]).read(),re.M|re.I).group(1)
    fl=[c.get("version") for c in comps if c.get("name","").lower()=="flask"]
    print("ok" if d.get("bomFormat")=="CycloneDX" and len(comps)>=10 and pin in fl else "no %s %s %s"%(d.get("bomFormat"),len(comps),fl))
except Exception as e: print("no", e)' "$LAB_DIR/sbom.json" "$LAB_DIR/requirements.txt")
        if [[ "$v" == "ok" ]]; then ok "T3 — CycloneDX SBOM: flask (requirements dagi versiya) va boshqa komponentlar bor"; else bad "T3 — sbom.json to'g'ri emas ($v); shop:2.0 uchun va cyclonedx formatda yarating"; return 1; fi ;;
    T4) local g="$LAB_DIR/scan-gate.sh"; [[ -x "$g" ]] || { bad "T4 — scan-gate.sh yo'q"; return 1; }
        grep -q 'TODO' "$g" && { bad "T4 — scan-gate.sh da TODO qolgan"; return 1; }
        have_image shop:1.0 && have_image shop:2.0 || { bad "T4 — shop:1.0 va shop:2.0 kerak"; return 1; }
        (cd "$LAB_DIR" && ./scan-gate.sh shop:2.0 >/dev/null 2>&1); n=$?
        (( n == 0 )) || { bad "T4 — ./scan-gate.sh shop:2.0 → $n (0 kutilgan)"; return 1; }
        (cd "$LAB_DIR" && ./scan-gate.sh shop:1.0 >/dev/null 2>&1); n=$?
        if (( n != 0 )); then ok "T4 — gate: shop:2.0 → 0, shop:1.0 → $n"; else bad "T4 — ./scan-gate.sh shop:1.0 ham 0 qaytardi: gate to'xtatmayapti"; return 1; fi ;;
    T5) d=$(reg_digest 2.0); [[ -n "$d" ]] || { bad "T5 — registry da shop:2.0 yo'q (docker compose up -d registry; docker push localhost:5000/shop:2.0)"; return 1; }
        pin=$(cat "$LAB_DIR/pinned-image.txt" 2>/dev/null | tr -d ' \r\n')
        if [[ "$pin" == "localhost:5000/shop@$d" ]]; then ok "T5 — registry da shop:2.0, pinned-image.txt digest to'g'ri (${d:0:19}…)"; else bad "T5 — pinned-image.txt kutilgan: localhost:5000/shop@<registrydagi digest>"; return 1; fi ;;
    T6) [[ -f "$LAB_DIR/cosign.pub" && -f "$LAB_DIR/cosign.key" ]] || { bad "T6 — cosign.key / cosign.pub yo'q"; return 1; }
        d=$(reg_digest 2.0); [[ -n "$d" ]] || { bad "T6 — registry da shop:2.0 yo'q (T5)"; return 1; }
        n=$(reg_digest 1.0); [[ -n "$n" ]] || { bad "T6 — registry da shop:1.0 yo'q: uni ham push qiling (imzosiz qoladi)"; return 1; }
        cosign_verify "$d" || { bad "T6 — shop:2.0 imzosi tekshiruvdan o'tmadi (digest bo'yicha imzoladingizmi?)"; return 1; }
        if cosign_verify "$n"; then bad "T6 — shop:1.0 ham verify dan o'tdi: faqat 2.0 imzolanishi kerak"; return 1; else ok "T6 — shop:2.0 imzolangan va verify o'tadi; imzosiz shop:1.0 rad etiladi"; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 4-dars — tekshiruv"; for id in T1 T2 T3 T4 T5 T6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "T1..T6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "T1..T6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
