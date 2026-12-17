#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 3-dars lab — SAST va SCA: semgrep, pip-audit, quality gate (A1–A6)
#  Foydalanish:
#    ./devsecops-part3-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/3-sast-sca)
#    ./devsecops-part3-lab.sh --task A1 | --hint A1
#    ./devsecops-part3-lab.sh --check A1 | --check all
#    ./devsecops-part3-lab.sh --lang latn|cyrl
#  Loyiha: 3-sast-sca.zip ni  unzip 3-sast-sca.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Muhim: A1 ni kodni tuzatishdan OLDIN bajaring (semgrep.json da topilmalar bo'lishi kerak).
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/3-sast-sca}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
# sg CONFIG TARGET -> stdout JSON
sg() { dc run --rm -T semgrep --config "$1" "$2" --metrics=off --quiet --json 2>/dev/null; }
nres() { python3 -I -c 'import sys,json
try: print(len(json.load(sys.stdin)["results"]))
except Exception: print(-1)'; }
# vuln paketlar soni (pip-audit JSON)
nvuln() { python3 -I -c 'import sys,json
try: print(sum(1 for d in json.load(sys.stdin)["dependencies"] if d.get("vulns")))
except Exception: print(-1)'; }
audit_json() { dc run --rm -T audit -r "$1" --no-deps --disable-pip -f json 2>/dev/null; }

do_setup() {
  head1 "DevSecOps · 3-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 3-sast-sca.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 3-sast-sca.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    A1) pick "SAST: semgrep ni rules/ qoidalari bilan app/ da ishga tushiring, natijani semgrep.json ga yozing (JSON). Kamida 4 ta topilma bo'lishi kerak." \
             "SAST: semgrep ни rules/ қоидалари билан app/ да ишга туширинг, натижани semgrep.json га ёзинг (JSON). Камида 4 та топилма бўлиши керак." ;;
    A2) pick "app/server.py dagi 4 ta topilmani tuzating (funksiyalar saqlansin): shell=True, yaml.load, verify=False, eval. rules/python-basics.yml bo'yicha 0 topilma bo'lsin." \
             "app/server.py даги 4 та топилмани тузатинг (функциялар сақлансин): shell=True, yaml.load, verify=False, eval. rules/python-basics.yml бўйича 0 топилма бўлсин." ;;
    A3) pick "O'z qoidangiz: rules/no-debug.yml — app.run(..., debug=True, ...) ni topsin (samples/bad_app.py da ≥ 1), app/ da esa 0 bo'lsin (debug ni olib tashlang)." \
             "Ўз қоидангиз: rules/no-debug.yml — app.run(..., debug=True, ...) ни топсин (samples/bad_app.py да ≥ 1), app/ да эса 0 бўлсин (debug ни олиб ташланг)." ;;
    A4) pick "SCA: pip-audit ni samples/requirements.txt da ishga tushiring. Nechta paket zaif? Sonni vuln-count.txt ga yozing." \
             "SCA: pip-audit ни samples/requirements.txt да ишга туширинг. Нечта пакет заиф? Сонни vuln-count.txt га ёзинг." ;;
    A5) pick "app/requirements.txt dagi zaif paketlarni yangilang (hammasi ro'yxatda qolsin). pip-audit hisobotidagi Fix Versions ga qarang. Natija: zaiflik 0." \
             "app/requirements.txt даги заиф пакетларни янгиланг (ҳаммаси рўйхатда қолсин). pip-audit ҳисоботидаги Fix Versions га қаранг. Натижа: заифлик 0." ;;
    A6) pick "Quality gate: gate.sh ni to'ldiring — semgrep yoki pip-audit topilma bersa chiqish kodi 1. ./gate.sh app → 0, ./gate.sh samples → 0 emas." \
             "Quality gate: gate.sh ни тўлдиринг — semgrep ёки pip-audit топилма берса чиқиш коди 1. ./gate.sh app → 0, ./gate.sh samples → 0 эмас." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    A1) echo "docker compose run --rm semgrep --config rules/ app/ --metrics=off --json -o semgrep.json" ;;
    A2) echo "subprocess.run([\"ping\",\"-c1\",host]) · yaml.safe_load · verify=False ni olib tashlang · ast.literal_eval (import ast)" ;;
    A3) echo "rules/no-debug.yml.template ni nusxalang: pattern: app.run(..., debug=True, ...)  ·  docker compose run --rm semgrep --config rules/no-debug.yml samples/" ;;
    A4) echo "docker compose run --rm audit -r samples/requirements.txt --no-deps --disable-pip   (zaif paketlarni sanang, versiyalarni emas)" ;;
    A5) echo "Eng yangi versiya: flask 3.1.x, requests 2.3x, pyyaml 6.x, jinja2 3.1.x, urllib3 2.x (pip-audit Fix Versions ustuni)" ;;
    A6) echo "docker compose run --rm semgrep --config rules/python-basics.yml \"\$DIR\" --metrics=off --error || fail=1  ·  docker compose run --rm audit -r \"\$DIR/requirements.txt\" --no-deps --disable-pip || fail=1" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" v j n
  case "$id" in
    A1) [[ -f "$LAB_DIR/semgrep.json" ]] || { bad "A1 — semgrep.json yo'q"; return 1; }
        n=$(nres < "$LAB_DIR/semgrep.json"); v=$(python3 -I -c 'import sys,json
try: print(len({r["check_id"].split(".")[-1] for r in json.load(sys.stdin)["results"]}))
except Exception: print(0)' < "$LAB_DIR/semgrep.json")
        if (( n >= 4 && v >= 4 )); then ok "A1 — semgrep.json: $n ta topilma, $v xil qoida"; else bad "A1 — semgrep.json da topilma yetarli emas ($n ta, $v xil qoida; JSON formatda va tuzatishdan OLDIN yozilganmi?)"; return 1; fi ;;
    A2) grep -qE '/ping|/config|/fetch|/calc' "$LAB_DIR/app/server.py" 2>/dev/null && (( $(grep -cE '^@app\.(get|post)' "$LAB_DIR/app/server.py") >= 4 )) \
          || { bad "A2 — app/server.py da 4 ta endpoint saqlanishi kerak (o'chirib tashlamang)"; return 1; }
        n=$(sg rules/python-basics.yml app/ | nres)
        if [[ "$n" == "0" ]]; then ok "A2 — python-basics.yml bo'yicha topilma yo'q, endpointlar saqlangan"; else bad "A2 — hali $n ta topilma bor (semgrep ishlayaptimi? docker compose run --rm semgrep ...)"; return 1; fi ;;
    A3) [[ -f "$LAB_DIR/rules/no-debug.yml" ]] || { bad "A3 — rules/no-debug.yml yo'q (template dan nusxa oling)"; return 1; }
        grep -q 'TODO' "$LAB_DIR/rules/no-debug.yml" && { bad "A3 — rules/no-debug.yml da TODO qolgan"; return 1; }
        n=$(sg rules/no-debug.yml samples/ | nres); (( n >= 1 )) || { bad "A3 — qoida samples/bad_app.py dagi debug=True ni topa olmadi ($n)"; return 1; }
        n=$(sg rules/no-debug.yml app/ | nres)
        if [[ "$n" == "0" ]]; then ok "A3 — qoida samples da topadi, app/ da debug yo'q"; else bad "A3 — app/ da hamon debug=True bor ($n)"; return 1; fi ;;
    A4) v=$(cat "$LAB_DIR/vuln-count.txt" 2>/dev/null | tr -d ' \r\n'); [[ "$v" =~ ^[0-9]+$ ]] || { bad "A4 — vuln-count.txt yo'q yoki son emas"; return 1; }
        j=$(audit_json samples/requirements.txt); n=$(nvuln <<<"$j")
        (( n >= 0 )) || { bad "A4 — pip-audit ishlamadi (internet bormi?)"; return 1; }
        if [[ "$v" == "$n" ]]; then ok "A4 — zaif paketlar soni to'g'ri: $n"; else bad "A4 — $v emas (pip-audit: zaif paketlar soni boshqa; versiyalar emas, paketlarni sanang)"; return 1; fi ;;
    A5) for p in flask requests pyyaml jinja2 urllib3; do grep -qiE "^$p([=<>~! ]|$)" "$LAB_DIR/app/requirements.txt" 2>/dev/null || { bad "A5 — $p requirements.txt da yo'q (o'chirmang, yangilang)"; return 1; }; done
        j=$(audit_json app/requirements.txt); n=$(nvuln <<<"$j")
        (( n >= 0 )) || { bad "A5 — pip-audit ishlamadi (versiyalar aniq == bilan yozilganmi? internet bormi?)"; return 1; }
        if [[ "$n" == "0" ]]; then ok "A5 — zaif paket yo'q"; else bad "A5 — hali $n ta zaif paket bor"; return 1; fi ;;
    A6) local g="$LAB_DIR/gate.sh"; [[ -x "$g" ]] || { bad "A6 — gate.sh yo'q yoki ishga tushmaydi"; return 1; }
        grep -q 'TODO' "$g" && { bad "A6 — gate.sh da TODO qolgan"; return 1; }
        (cd "$LAB_DIR" && ./gate.sh app >/dev/null 2>&1); v=$?
        (( v == 0 )) || { bad "A6 — ./gate.sh app → $v (0 kutilgan; A2 va A5 ni bajardingizmi?)"; return 1; }
        (cd "$LAB_DIR" && ./gate.sh samples >/dev/null 2>&1); v=$?
        if (( v != 0 )); then ok "A6 — gate: app → 0, samples → $v"; else bad "A6 — ./gate.sh samples ham 0 qaytardi: gate zaiflikni to'xtatmayapti"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 3-dars — tekshiruv"; for id in A1 A2 A3 A4 A5 A6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "A1..A6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "A1..A6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,12p "$0"; exit 2 ;;
esac
