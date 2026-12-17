#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Monitoring · 8-dars lab — Incident, postmortem, chaos, capacity (C1–C7)
#  Foydalanish:
#    ./monitoring-part8-lab.sh --setup                  muhitni tekshirish
#    ./monitoring-part8-lab.sh --task C1 | --hint C1
#    ./monitoring-part8-lab.sh --check C1 | --check all
#    ./monitoring-part8-lab.sh --lang latn|cyrl
#  Loyiha: 8-incident-chaos.zip ni  unzip 8-incident-chaos.zip -d ~/monitoring-lab  bilan oching; zip ichida lab.sh ham bor.
#  Hujjatlarda (experiment.md, postmortem.md, runbook.md) hamma «TODO:» ni oʻz matningiz bilan almashtiring.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-17)"
LAB_DIR="${LAB_DIR:-$HOME/monitoring-lab/8-incident-chaos}"
PROM="${PROM:-http://127.0.0.1:9090}"
TOXI="${TOXI:-http://127.0.0.1:8474}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
# md_check FAYL MIN_BELGI "Sarlavha1|Sarlavha2|..."  -> 0 agar hamma ## sarlavha bor, matni >= MIN_BELGI va "TODO" yo'q
md_check() { python3 -I -c 'import sys,re
path,minlen,heads=sys.argv[1],int(sys.argv[2]),sys.argv[3].split("|")
try: text=open(path,encoding="utf-8").read()
except OSError: print("fayl yoq"); sys.exit(1)
parts=re.split(r"^## +",text,flags=re.M)[1:]
secs={p.split("\n",1)[0].strip():(p.split("\n",1)[1] if "\n" in p else "") for p in parts}
for h in heads:
    key=[k for k in secs if re.fullmatch(h,k)]
    if not key: print("sarlavha yoq: "+h); sys.exit(1)
    body=secs[key[0]].strip()
    if "TODO" in body or len(body)<minlen: print("to‘ldirilmagan: "+key[0]); sys.exit(1)
print("ok")' "$1" "$2" "$3"; }
num() { tr -d ' %\r' < "$1" | grep -oE '^[0-9]+([.,][0-9]+)?' | head -1 | tr ',' '.'; }

do_setup() {
  head1 "Monitoring · 8-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 8-incident-chaos.zip -d ~/monitoring-lab" "лойиҳа топилмади: unzip 8-incident-chaos.zip -d ~/monitoring-lab")"; return 1; }
}

task_text() {
  case "$1" in
    C1) pick "Stackni koʻtaring: docker compose up -d --build. Prometheus, ilova va toxiproxy (:8474) ishlasin." \
             "Stack ни кўтаринг: docker compose up -d --build. Prometheus, илова ва toxiproxy (:8474) ишласин." ;;
    C2) pick "Chaos: toxiproxy orqali payments ga +800 ms kechikish (latency toxic) qoʻshing; LatencyHigh alert yonguncha kuting; keyin toxic ni olib tashlang (hammasi tiklansin)." \
             "Chaos: toxiproxy орқали payments га +800 мс кечикиш (latency toxic) қўшинг; LatencyHigh alert ёнгунча кутинг; кейин toxic ни олиб ташланг (ҳаммаси тиклансин)." ;;
    C3) pick "experiment.md: Gipoteza, Tajriba, Natija, Xulosa boʻlimlarini oʻz matningiz bilan toʻldiring (TODO qolmasin)." \
             "experiment.md: Gipoteza, Tajriba, Natija, Xulosa бўлимларини ўз матнингиз билан тўлдиринг (TODO қолмасин)." ;;
    C4) pick "postmortem.md ni (blameless) toʻldiring: C2 tajribasini hodisa deb oling. Kamida 3 ta action item (egasi va muddati bilan)." \
             "postmortem.md ни (blameless) тўлдиринг: C2 тажрибасини ҳодиса деб олинг. Камида 3 та action item (эгаси ва муддати билан)." ;;
    C5) pick "runbook.md ni toʻldiring (Tekshirish da kamida 2 ta konkret buyruq) va rules/alerts.yml dagi HighErrorRate ga annotation runbook_url qoʻshing. Prometheus ni restart qiling." \
             "runbook.md ни тўлдиринг (Tekshirish да камида 2 та аниқ буйруқ) ва rules/alerts.yml даги HighErrorRate га annotation runbook_url қўшинг. Prometheus ни restart қилинг." ;;
    C6) pick "timeline.csv boʻyicha MTTD (boshlanishdan alertgacha) va MTTR (boshlanishdan yopilishgacha) ni daqiqada hisoblang: mttd.txt va mttr.txt." \
             "timeline.csv бўйича MTTD (бошланишдан alertгача) ва MTTR (бошланишдан ёпилишгача) ни дақиқада ҳисобланг: mttd.txt ва mttr.txt." ;;
    C7) pick "Capacity: README dagi shartlar boʻyicha kerakli pod sonini hisoblang va pods.txt ga yozing." \
             "Capacity: README даги шартлар бўйича керакли pod сонини ҳисобланг ва pods.txt га ёзинг." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    C1) echo "docker compose up -d --build; curl -s http://127.0.0.1:8474/proxies" ;;
    C2) echo "curl -s -X POST http://127.0.0.1:8474/proxies/payments/toxics -d '{\"type\":\"latency\",\"attributes\":{\"latency\":800}}'  → kuting →  curl -s -X DELETE http://127.0.0.1:8474/proxies/payments/toxics/latency_downstream" ;;
    C3) echo "Gipoteza → Tajriba (buyruqlar) → Natija (nima koʻrdingiz) → Xulosa" ;;
    C4) echo "blameless: «kim aybdor» emas, «tizim nega buni oʻtkazib yubordi». Action item: - [ ] harakat — egasi: @ism — muddat: 2026-12-31" ;;
    C5) echo "annotations: runbook_url: \"https://wiki.example/runbooks/higherrorrate\" → docker compose restart prometheus" ;;
    C6) echo "MTTD = alert vaqti − boshlanish; MTTR = yopilish vaqti − boshlanish" ;;
    C7) echo "prognoz = hozirgi × (1 + oʻsish); pod ga xavfsiz = limit × maqsadli bandlik; pod = ceil(prognoz / xavfsiz); + N+1" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" r msg v
  case "$id" in
    C1) r=$(curl -fsS -m 3 "$PROM/-/ready" 2>/dev/null); msg=$(curl -fsS -m 3 "$TOXI/proxies" 2>/dev/null)
        if [[ -n "$r" && "$msg" == *'"payments"'* ]] && curl -fsS -m 3 http://127.0.0.1:8000/health >/dev/null 2>&1; then ok "C1 — Prometheus, ilova va toxiproxy ishlayapti"; \
        else bad "C1 — stack ishlamayapti (docker compose up -d --build)"; return 1; fi ;;
    C2) v=$(curl -fsS -m 8 -G "$PROM/api/v1/query" --data-urlencode 'query=max_over_time(ALERTS{alertname="LatencyHigh",alertstate="firing"}[30m])' 2>/dev/null | python3 -I -c 'import sys,json
try:
    r=json.load(sys.stdin)["data"]["result"]; print(r[0]["value"][1] if r else "")
except Exception: print("")')
        msg=$(curl -fsS -m 3 "$TOXI/proxies/payments/toxics" 2>/dev/null)
        if [[ "$v" != "1" ]]; then bad "C2 — oxirgi 30 daqiqada LatencyHigh yonmagan (toxic qoʻshdingizmi? ~1 daqiqa kuting)"; return 1; fi
        if [[ "$msg" != "[]" ]]; then bad "C2 — toxic hali olib tashlanmagan (tajriba tugagach tizimni tiklang)"; return 1; fi
        ok "C2 — LatencyHigh yongan va tizim tiklangan (toxic yo'q)" ;;
    C3) msg=$(md_check "$LAB_DIR/experiment.md" 25 'Gipoteza|Tajriba|Natija|Xulosa') && [[ "$msg" == ok ]] && ok "C3 — tajriba hisoboti toʻldirilgan" || { bad "C3 — $msg"; return 1; } ;;
    C4) msg=$(md_check "$LAB_DIR/postmortem.md" 25 'Xulosa|Ta.sir|Xronologiya|Sabab|Nima yaxshi ketdi|Nima yomon ketdi') || { bad "C4 — $msg"; return 1; }
        v=$(grep -cE '^- \[[ x]\] .+egasi: *@?[^ ]+.+muddat: *[0-9]' "$LAB_DIR/postmortem.md"); r=$(grep -c 'TODO' "$LAB_DIR/postmortem.md")
        if (( v >= 3 )) && (( r == 0 )); then ok "C4 — postmortem toʻldirilgan, action item: $v ta"; else bad "C4 — kamida 3 ta to‘liq action item (egasi: ... muddat: YYYY-...) va TODO qolmasligi kerak (hozir: $v, TODO: $r)"; return 1; fi ;;
    C5) msg=$(md_check "$LAB_DIR/runbook.md" 25 'Simptom|Tekshirish|Tuzatish|Eskalatsiya') || { bad "C5 — $msg"; return 1; }
        v=$(awk '/^## Tekshirish/{f=1;next}/^## /{f=0}f' "$LAB_DIR/runbook.md" | grep -o '`[^`]\+`' | wc -l)
        (( v >= 2 )) || { bad "C5 — Tekshirish da kamida 2 ta konkret buyruq (\`backtick\` ichida) kerak (hozir: $v)"; return 1; }
        r=$(curl -fsS -m 8 "$PROM/api/v1/rules" 2>/dev/null | python3 -I -c 'import sys,json
try:
    for g in json.load(sys.stdin)["data"]["groups"]:
        for x in g["rules"]:
            if x.get("name")=="HighErrorRate": print(1 if x.get("annotations",{}).get("runbook_url") else 0); sys.exit()
    print(0)
except Exception: print(0)')
        if [[ "$r" == "1" ]]; then ok "C5 — runbook va runbook_url annotation tayyor"; else bad "C5 — HighErrorRate da runbook_url yo'q (alerts.yml + docker compose restart prometheus)"; return 1; fi ;;
    C6) [[ -s "$LAB_DIR/mttd.txt" && -s "$LAB_DIR/mttr.txt" ]] || { bad "C6 — mttd.txt yoki mttr.txt yo'q"; return 1; }
        if [[ "$(num "$LAB_DIR/mttd.txt")" == "7" && "$(num "$LAB_DIR/mttr.txt")" == "60" ]]; then ok "C6 — MTTD va MTTR to'g'ri"; else bad "C6 — MTTD/MTTR noto'g'ri (timeline.csv dagi vaqtlarni qayta hisoblang)"; return 1; fi ;;
    C7) [[ -s "$LAB_DIR/pods.txt" ]] || { bad "C7 — pods.txt yo'q"; return 1; }
        if [[ "$(num "$LAB_DIR/pods.txt")" == "8" ]]; then ok "C7 — kerakli pod soni to'g'ri"; else bad "C7 — noto'g'ri (o'sish, maqsadli bandlik va N+1 ni hisobga oling)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "Monitoring · 8-dars — tekshiruv"; for id in C1 C2 C3 C4 C5 C6 C7; do check_one "$id" || fail=1; done
  else check_one "$1" || fail=1; fi
  return $fail
}

ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LAB_LANG="${2:-latn}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    --setup) ACTION=setup; shift ;;
    --task|--hint|--check) ACTION="${1#--}"; ARG="${2:-}"; shift $(( $# >= 2 ? 2 : 1 )) ;;
    -h|--help) sed -n 2,11p "$0"; exit 0 ;;
    *) echo "noma'lum flag: $1"; exit 2 ;;
  esac
done
case "$ACTION" in
  setup) do_setup ;;
  task)  task_text "$ARG" || { echo "C1..C7"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "C1..C7"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
