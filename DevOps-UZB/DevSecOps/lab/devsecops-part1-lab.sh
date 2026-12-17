#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 1-dars lab — shift-left, threat model, zaif ilovani tuzatish (S1–S8)
#  Foydalanish:
#    ./devsecops-part1-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/1-shift-left)
#    ./devsecops-part1-lab.sh --task S1 | --hint S1
#    ./devsecops-part1-lab.sh --check S1 | --check all
#    ./devsecops-part1-lab.sh --lang latn|cyrl
#  Loyiha: 1-shift-left.zip ni  unzip 1-shift-left.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
#  Kodni tuzatgach:  docker compose up -d --build   (ilova qayta yig'iladi)
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/1-shift-left}"
BASE="${BASE:-http://127.0.0.1:8000}"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

# http METHOD PATH [TOKEN] [JSON] -> HTTP_CODE, HTTP_BODY
http() {
  local m="$1" p="$2" t="${3:-}" d="${4:-}" out
  local args=(-s -m 8 -w $'\n%{http_code}' -X "$m" "$BASE$p")
  [[ -n "$t" ]] && args+=(-H "Authorization: Bearer $t")
  [[ -n "$d" ]] && args+=(-H 'content-type: application/json' -d "$d")
  out=$(curl "${args[@]}" 2>/dev/null) || out=$'\n000'
  HTTP_CODE="${out##*$'\n'}"; HTTP_BODY="${out%$'\n'*}"
}
login() { # user pass -> token
  http POST /login "" "{\"username\":\"$1\",\"password\":\"$2\"}"
  python3 -I -c 'import sys,json
try: print(json.loads(sys.argv[1]).get("token",""))
except Exception: print("")' "$HTTP_BODY"
}
jlen() { python3 -I -c 'import sys,json
try:
    v=json.loads(sys.argv[1]); print(len(v) if isinstance(v,list) else -1)
except Exception: print(-1)' "$1"; }
dbq() { (cd "$LAB_DIR" && docker compose exec -T app python -I -c "import sqlite3,sys;c=sqlite3.connect('/tmp/shop.db');print(c.execute(sys.argv[1]).fetchone()[0])" "$1" 2>/dev/null); }

do_setup() {
  head1 "DevSecOps · 1-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 1-shift-left.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 1-shift-left.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    S1) pick "Loyiha papkasida ilovani ko'taring: docker compose up -d --build. ./exploit.sh bilan 5 ta hujum ishlashini ko'ring." \
             "Лойиҳа папкасида иловани кўтаринг: docker compose up -d --build. ./exploit.sh билан 5 та ҳужум ишлашини кўринг." ;;
    S2) pick "SQL injection: app/main.py dagi /products so'rovini parametrlangan (?) qiling. Oddiy qidiruv (name=Laptop) ishlashda qolsin." \
             "SQL injection: app/main.py даги /products сўровини параметрланган (?) қилинг. Оддий қидирув (name=Laptop) ишлашда қолсин." ;;
    S3) pick "IDOR: foydalanuvchi faqat O'Z buyurtmasini ko'rsin (boshqasiniki — 403 yoki 404)." \
             "IDOR: фойдаланувчи фақат ЎЗ буюртмасини кўрсин (бошқасиники — 403 ёки 404)." ;;
    S4) pick "/admin/users faqat role=admin uchun. Oddiy foydalanuvchiga 403." \
             "/admin/users фақат role=admin учун. Оддий фойдаланувчига 403." ;;
    S5) pick "Parol xeshlash: md5 o'rniga tuzli (salt) va sekin xesh (hashlib.pbkdf2_hmac). Bir xil parolli ikki foydalanuvchida xesh turlicha bo'lsin; login ishlasin." \
             "Парол хешлаш: md5 ўрнига тузли (salt) ва секин хеш (hashlib.pbkdf2_hmac). Бир хил паролли икки фойдаланувчида хеш турлича бўлсин; login ишласин." ;;
    S6) pick "Xato sizdirishi: kutilmagan xatoda javobda traceback va fayl yo'llari bo'lmasin (umumiy xabar), tafsilot faqat serverning logiga." \
             "Хато сиздириши: кутилмаган хатода жавобда traceback ва файл йўллари бўлмасин (умумий хабар), тафсилот фақат сервернинг логига." ;;
    S7) pick "Kiritishni tekshirish: buyurtmada quantity >= 1 bo'lsin (manfiy yoki 0 — 4xx xato). To'g'ri buyurtma ishlayversin." \
             "Киритишни текшириш: буюртмада quantity >= 1 бўлсин (манфий ёки 0 — 4xx хато). Тўғри буюртма ишлаверсин." ;;
    S8) pick "threat-model.md ni to'ldiring: aktivlar, ishonch chegaralari va STRIDE jadvali (kamida 4 kategoriya). TODO qolmasin." \
             "threat-model.md ни тўлдиринг: активлар, ишонч чегаралари ва STRIDE жадвали (камида 4 категория). TODO қолмасин." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    S1) echo "docker compose up -d --build   ·   ./exploit.sh" ;;
    S2) echo "f-string o'rniga: db.execute(\"... WHERE name = ?\", (name,))" ;;
    S3) echo "current_user() qaytargan qatorning id si buyurtmaning user_id siga teng bo'lsin; aks holda HTTPException(404)" ;;
    S4) echo "current_user() ning role maydonini tekshiring: HTTPException(403)" ;;
    S5) echo "salt = secrets.token_hex(16); hashlib.pbkdf2_hmac('sha256', parol.encode(), salt.encode(), 200_000).hex(); saqlang: salt\$xesh; verify_password da shuni qayta hisoblang (secrets.compare_digest)" ;;
    S6) echo "debug_handler da traceback ni logga yozing (traceback.print_exc()), javobga faqat {\"error\": \"internal error\"}. Yoki int() xatosini 400 ga aylantiring." ;;
    S7) echo "pydantic: quantity: int = Field(ge=1)  (from pydantic import Field)  yoki qo'lda if tekshiruv" ;;
    S8) echo "Har qatorda: kategoriyaga mos tahdid va himoya (masalan Tampering → qiymatni serverda tekshirish)" ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" t1 t2 ta v
  case "$id" in
    S1) http GET /health; [[ "$HTTP_CODE" == "200" ]] || { bad "S1 — /health 200 emas (ilova ishlayaptimi?)"; return 1; }
        t1=$(login alice alice-pass-1); [[ -n "$t1" ]] && ok "S1 — ilova ishlayapti, alice login qila oladi" || { bad "S1 — alice login qila olmayapti"; return 1; } ;;
    S2) http GET "/products?name=Laptop"; v=$(jlen "$HTTP_BODY")
        [[ "$v" == "1" ]] || { bad "S2 — oddiy qidiruv (name=Laptop) 1 ta natija qaytarishi kerak (hozir: $v)"; return 1; }
        local inj; inj=$(curl -s -m 8 -G "$BASE/products" --data-urlencode "name=' OR '1'='1")
        v=$(jlen "$inj"); if [[ "$v" == "0" ]]; then ok "S2 — SQL injection to'xtatildi, oddiy qidiruv ishlaydi"; else bad "S2 — injection hamon ishlayapti (qaytgan: $v)"; return 1; fi ;;
    S3) t1=$(login alice alice-pass-1); [[ -n "$t1" ]] || { bad "S3 — alice login qila olmayapti"; return 1; }
        http GET /orders/1 "$t1"; [[ "$HTTP_CODE" == "200" ]] || { bad "S3 — alice o'z buyurtmasini (1) ko'ra olmayapti (kod $HTTP_CODE)"; return 1; }
        http GET /orders/2 "$t1"; if [[ "$HTTP_CODE" == "403" || "$HTTP_CODE" == "404" ]]; then ok "S3 — boshqaning buyurtmasi yopiq ($HTTP_CODE), o'zinikiga kirish bor"; else bad "S3 — alice bob ning buyurtmasini ko'ryapti (kod $HTTP_CODE)"; return 1; fi ;;
    S4) t1=$(login alice alice-pass-1); ta=$(login admin admin-pass-3); [[ -n "$t1" && -n "$ta" ]] || { bad "S4 — login ishlamayapti"; return 1; }
        http GET /admin/users "$ta"; [[ "$HTTP_CODE" == "200" ]] || { bad "S4 — admin o'zi ham kira olmayapti (kod $HTTP_CODE)"; return 1; }
        http GET /admin/users "$t1"; if [[ "$HTTP_CODE" == "403" ]]; then ok "S4 — oddiy foydalanuvchiga 403, admin ga 200"; else bad "S4 — oddiy foydalanuvchi uchun kod $HTTP_CODE (403 kutilgan)"; return 1; fi ;;
    S5) http POST /register "" '{"username":"carol","password":"Same-Pass-9"}'; http POST /register "" '{"username":"dave","password":"Same-Pass-9"}'
        local h1 h2 md; h1=$(dbq "select pw from users where username='carol'"); h2=$(dbq "select pw from users where username='dave'")
        md=$(python3 -I -c 'import hashlib;print(hashlib.md5(b"Same-Pass-9").hexdigest())')
        [[ -n "$h1" && -n "$h2" ]] || { bad "S5 — bazadan xesh o'qib bo'lmadi (/register ishlayaptimi?)"; return 1; }
        if [[ "$h1" == "$md" || "$h2" == "$md" || "${#h1}" -le 32 ]]; then bad "S5 — parol hamon oddiy md5 (yoki juda qisqa xesh)"; return 1; fi
        if [[ "$h1" == "$h2" ]]; then bad "S5 — bir xil parol = bir xil xesh: salt yo'q"; return 1; fi
        t1=$(login carol "Same-Pass-9"); [[ -n "$t1" ]] || { bad "S5 — yangi xesh bilan login ishlamayapti"; return 1; }
        t2=$(login alice alice-pass-1); [[ -n "$t2" ]] && ok "S5 — tuzli xesh, login ishlaydi" || { bad "S5 — alice (seed) login qila olmayapti"; return 1; } ;;
    S6) t1=$(login alice alice-pass-1); [[ -n "$t1" ]] || { bad "S6 — alice login qila olmayapti"; return 1; }
        http GET /orders/abc "$t1"
        if [[ "$HTTP_CODE" =~ ^[45][0-9][0-9]$ ]] && ! grep -qiE 'traceback|\.py|site-packages|File "' <<<"$HTTP_BODY"; then ok "S6 — xato javobida ichki tafsilot yo'q (kod $HTTP_CODE)"; else bad "S6 — javobda traceback/yo'l bor yoki kod $HTTP_CODE: ${HTTP_BODY:0:80}"; return 1; fi ;;
    S7) t1=$(login alice alice-pass-1); [[ -n "$t1" ]] || { bad "S7 — alice login qila olmayapti"; return 1; }
        http POST /orders "$t1" '{"product_id":1,"quantity":-3}'; [[ "$HTTP_CODE" =~ ^4[0-9][0-9]$ ]] || { bad "S7 — manfiy miqdor qabul qilinmoqda (kod $HTTP_CODE)"; return 1; }
        http POST /orders "$t1" '{"product_id":1,"quantity":0}'; [[ "$HTTP_CODE" =~ ^4[0-9][0-9]$ ]] || { bad "S7 — quantity=0 qabul qilinmoqda (kod $HTTP_CODE)"; return 1; }
        http POST /orders "$t1" '{"product_id":2,"quantity":2}'; if [[ "$HTTP_CODE" == "200" ]]; then ok "S7 — noto'g'ri miqdor rad etiladi, to'g'ri buyurtma ishlaydi"; else bad "S7 — to'g'ri buyurtma ham ishlamayapti (kod $HTTP_CODE)"; return 1; fi ;;
    S8) local f="$LAB_DIR/threat-model.md"; [[ -f "$f" ]] || { bad "S8 — threat-model.md yo'q"; return 1; }
        if grep -q 'TODO' "$f"; then bad "S8 — TODO qolgan: $(grep -c TODO "$f") ta joy"; return 1; fi
        v=0; for c in Spoofing Tampering Repudiation 'Information disclosure' 'Denial of service' 'Elevation of privilege'; do
          grep -E "^\|[[:space:]]*$c[[:space:]]*\|[^|]{8,}\|[^|]{5,}\|" "$f" >/dev/null && v=$((v+1)); done
        if (( v >= 4 )); then ok "S8 — threat model to'ldirilgan ($v ta STRIDE kategoriya)"; else bad "S8 — STRIDE jadvalida to'liq qatorlar: $v (kamida 4 kerak: tahdid va himoya yozilgan)"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 1-dars — tekshiruv"; for id in S1 S2 S3 S4 S5 S6 S7 S8; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "S1..S8"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "S1..S8"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
