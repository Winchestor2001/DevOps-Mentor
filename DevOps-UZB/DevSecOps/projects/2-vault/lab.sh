#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · DevSecOps · 2-dars lab — sirlar: Vault va gitleaks (V1–V6)
#  Foydalanish:
#    ./devsecops-part2-lab.sh --setup                  muhitni tekshirish (docker, ~/devsecops-lab/2-vault)
#    ./devsecops-part2-lab.sh --task V1 | --hint V1
#    ./devsecops-part2-lab.sh --check V1 | --check all
#    ./devsecops-part2-lab.sh --lang latn|cyrl
#  Loyiha: 2-vault.zip ni  unzip 2-vault.zip -d ~/devsecops-lab  bilan oching; zip ichida lab.sh ham bor.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-18)"
LAB_DIR="${LAB_DIR:-$HOME/devsecops-lab/2-vault}"
VAULT="${VAULT:-http://127.0.0.1:8200}"
ROOT_TOKEN="lab-root-token"
GL_IMAGE="zricethezav/gitleaks:v8.21.2"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_B=$'\e[1m'; C_0=$'\e[0m'; else C_OK=""; C_BAD=""; C_B=""; C_0=""; fi
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()  { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad() { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }

dc() { (cd "$LAB_DIR" && docker compose "$@"); }
# vapi METHOD PATH TOKEN [JSON] -> V_CODE, V_BODY
vapi() {
  local m="$1" p="$2" t="$3" d="${4:-}" out
  local args=(-s -m 8 -w $'\n%{http_code}' -X "$m" "$VAULT/v1/$p" -H "X-Vault-Token: $t")
  [[ -n "$d" ]] && args+=(-H 'content-type: application/json' -d "$d")
  out=$(curl "${args[@]}" 2>/dev/null) || out=$'\n000'
  V_CODE="${out##*$'\n'}"; V_BODY="${out%$'\n'*}"
}
jget() { python3 -I -c 'import sys,json
try:
    v=json.loads(sys.argv[1])
    for k in sys.argv[2].split("."):
        v=v[int(k)] if isinstance(v,list) else v[k]
    print(v)
except Exception: print("")' "$1" "$2"; }

do_setup() {
  head1 "DevSecOps · 2-dars lab — muhit"
  command -v docker >/dev/null 2>&1 && ok "docker bor" || { bad "docker topilmadi"; return 1; }
  command -v git >/dev/null 2>&1 && ok "git bor" || { bad "git topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 && ok "python3 bor" || { bad "python3 topilmadi (tekshiruv uchun kerak)"; return 1; }
  [[ -f "$LAB_DIR/compose.yaml" ]] && ok "$LAB_DIR tayyor" \
    || { bad "$(pick "loyiha topilmadi: unzip 2-vault.zip -d ~/devsecops-lab" "лойиҳа топилмади: unzip 2-vault.zip -d ~/devsecops-lab")"; return 1; }
}

task_text() {
  case "$1" in
    V1) pick "Stackni ko'taring: docker compose up -d. Vault (dev rejim) unsealed bo'lsin va postgres tayyor. Shu papkada ./setup-leak.sh ni ham ishga tushiring (leaky-repo yaratiladi)." \
             "Stack ни кўтаринг: docker compose up -d. Vault (dev режим) unsealed бўлсин ва postgres тайёр. Шу папкада ./setup-leak.sh ни ҳам ишга туширинг (leaky-repo яратилади)." ;;
    V2) pick "KV: secret/shop/db yo'liga username va password (kamida 12 belgi) yozing. Qaytarib o'qing." \
             "KV: secret/shop/db йўлига username ва password (камида 12 белги) ёзинг. Қайтариб ўқинг." ;;
    V3) pick "Policy: shop-read — faqat secret/shop/* ni o'qish. Shu policy li token yarating va shop-token.txt ga yozing (root token emas!)." \
             "Policy: shop-read — фақат secret/shop/* ни ўқиш. Шу policy ли token яратинг ва shop-token.txt га ёзинг (root token эмас!)." ;;
    V4) pick "Dinamik sirlar: database engine ni yoqing, postgres ulanishini (shop) va shop-ro rolini (SELECT huquqi, default_ttl ≤ 5m) sozlang. vault read database/creds/shop-ro ishlasin." \
             "Динамик сирлар: database engine ни ёқинг, postgres уланишини (shop) ва shop-ro ролини (SELECT ҳуқуқи, default_ttl ≤ 5m) созланг. vault read database/creds/shop-ro ишласин." ;;
    V5) pick "gitleaks bilan leaky-repo ni skanerlang. Sir qaysi commit da kiritilgan? Uning qisqa sha sini (≥ 7 belgi) leak-commit.txt ga yozing." \
             "gitleaks билан leaky-repo ни сканерланг. Сир қайси commit да киритилган? Унинг қисқа sha сини (≥ 7 белги) leak-commit.txt га ёзинг." ;;
    V6) pick "Tuzatish: config.py dagi sirlarni koddan olib tashlang (env dan o'qing), commit qiling; gitleaks (--no-git) ish daraxtida topmasin; api_key ni Vault ga (secret/shop/api, kalit api_key) joylang." \
             "Тузатиш: config.py даги сирларни коддан олиб ташланг (env дан ўқинг), commit қилинг; gitleaks (--no-git) иш дарахтида топмасин; api_key ни Vault га (secret/shop/api, калит api_key) жойланг." ;;
    *) return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    V1) echo "docker compose up -d   ·   docker compose exec vault vault status   ·   ./setup-leak.sh" ;;
    V2) echo "docker compose exec vault vault kv put secret/shop/db username=... password=...   ·   vault kv get secret/shop/db" ;;
    V3) echo "policies/shop-read.hcl faylini yozing: path \"secret/data/shop/*\" { capabilities = [\"read\"] }  →  vault policy write shop-read /policies/shop-read.hcl  →  vault token create -policy=shop-read -field=token > shop-token.txt (tokenni hostga yozing)" ;;
    V4) echo "vault secrets enable database  ·  vault write database/config/shop plugin_name=postgresql-database-plugin allowed_roles=shop-ro connection_url=... username=postgres password=...  ·  vault write database/roles/shop-ro db_name=shop creation_statements=@/sql/shop-ro.sql default_ttl=1m max_ttl=5m" ;;
    V5) echo "docker run --rm -v \"\$PWD/leaky-repo:/repo\" $GL_IMAGE detect --source /repo -v   (Commit: qatoriga qarang)" ;;
    V6) echo "config.py: os.environ[\"AWS_ACCESS_KEY_ID\"] ...; git add/commit; gitleaks ... detect --no-git --source /repo; vault kv put secret/shop/api api_key=..." ;;
    *) return 1 ;;
  esac
}

check_one() {
  local id="$1" v u p tok
  case "$id" in
    V1) vapi GET sys/health "$ROOT_TOKEN"; [[ "$V_CODE" == "200" ]] || { bad "V1 — Vault tayyor emas (kod $V_CODE; docker compose up -d?)"; return 1; }
        dc exec -T postgres pg_isready -U postgres >/dev/null 2>&1 || { bad "V1 — postgres tayyor emas"; return 1; }
        [[ -d "$LAB_DIR/leaky-repo/.git" ]] && ok "V1 — Vault unsealed, postgres tayyor, leaky-repo bor" || { bad "V1 — leaky-repo yo'q: ./setup-leak.sh"; return 1; } ;;
    V2) vapi GET secret/data/shop/db "$ROOT_TOKEN"; [[ "$V_CODE" == "200" ]] || { bad "V2 — secret/shop/db topilmadi (kod $V_CODE)"; return 1; }
        u=$(jget "$V_BODY" data.data.username); p=$(jget "$V_BODY" data.data.password)
        if [[ -n "$u" && ${#p} -ge 12 ]]; then ok "V2 — secret/shop/db: username va password (${#p} belgi) bor"; else bad "V2 — username yoki password yo'q / password 12 belgidan qisqa"; return 1; fi ;;
    V3) tok=$(cat "$LAB_DIR/shop-token.txt" 2>/dev/null | tr -d ' \r\n')
        [[ -n "$tok" ]] || { bad "V3 — shop-token.txt yo'q yoki bo'sh"; return 1; }
        [[ "$tok" != "$ROOT_TOKEN" ]] || { bad "V3 — bu root token! shop-read policy li yangi token yarating"; return 1; }
        vapi GET auth/token/lookup-self "$tok"; [[ "$V_CODE" == "200" ]] || { bad "V3 — token ishlamaydi (kod $V_CODE)"; return 1; }
        grep -q 'shop-read' <<<"$V_BODY" && ! grep -q '"root"' <<<"$V_BODY" || { bad "V3 — token shop-read policy ga ega emas (yoki root)"; return 1; }
        vapi POST secret/data/other "$ROOT_TOKEN" '{"data":{"x":"1"}}'
        vapi GET secret/data/shop/db "$tok"; [[ "$V_CODE" == "200" ]] || { bad "V3 — token secret/shop/db ni o'qiy olmayapti (kod $V_CODE)"; return 1; }
        vapi POST secret/data/shop/db "$tok" '{"data":{"x":"y"}}'; [[ "$V_CODE" == "403" ]] || { bad "V3 — token yozishi mumkin (kod $V_CODE) — faqat read bo'lsin"; return 1; }
        vapi GET secret/data/other "$tok"; if [[ "$V_CODE" == "403" ]]; then ok "V3 — token faqat secret/shop/* ni o'qiydi (boshqa yo'l — 403)"; else bad "V3 — token secret/other ni o'qiy oldi (kod $V_CODE) — policy juda keng"; return 1; fi ;;
    V4) vapi GET database/roles/shop-ro "$ROOT_TOKEN"; [[ "$V_CODE" == "200" ]] || { bad "V4 — database/roles/shop-ro yo'q (kod $V_CODE)"; return 1; }
        v=$(jget "$V_BODY" data.default_ttl); [[ "$v" =~ ^[0-9]+$ ]] && (( v > 0 && v <= 300 )) || { bad "V4 — default_ttl ${v:-?} s: 1..300 s oralig'ida bo'lsin"; return 1; }
        vapi GET database/creds/shop-ro "$ROOT_TOKEN"; [[ "$V_CODE" == "200" ]] || { bad "V4 — creds olinmadi (kod $V_CODE; connection to'g'rimi?)"; return 1; }
        u=$(jget "$V_BODY" data.username); p=$(jget "$V_BODY" data.password)
        dc exec -T -e PGPASSWORD="$p" postgres psql -h localhost -U "$u" -d shop -tAc "select count(*) from products" >/dev/null 2>&1 || { bad "V4 — dinamik foydalanuvchi bilan SELECT ishlamadi"; return 1; }
        if dc exec -T -e PGPASSWORD="$p" postgres psql -h localhost -U "$u" -d shop -tAc "insert into products(name,price) values('x',1)" >/dev/null 2>&1; then bad "V4 — dinamik foydalanuvchi yoza oladi: faqat SELECT bo'lsin"; return 1; fi
        ok "V4 — dinamik login ($u): SELECT ishlaydi, yozish yopiq, ttl ${v}s" ;;
    V5) local f="$LAB_DIR/leak-commit.txt" real got
        [[ -d "$LAB_DIR/leaky-repo/.git" ]] || { bad "V5 — leaky-repo yo'q (./setup-leak.sh)"; return 1; }
        got=$(cat "$f" 2>/dev/null | tr -d ' \r\n'); [[ ${#got} -ge 7 ]] || { bad "V5 — leak-commit.txt yo'q yoki 7 belgidan qisqa"; return 1; }
        real=$(git -C "$LAB_DIR/leaky-repo" log --reverse -S'AKIAQ3EXMPLR7ZK2N5VD' --format=%H 2>/dev/null | head -1)
        if [[ -n "$real" && "$real" == "$got"* ]]; then ok "V5 — to'g'ri commit: ${got:0:7}"; else bad "V5 — bu commit sir kiritgan commit emas"; return 1; fi ;;
    V6) [[ -d "$LAB_DIR/leaky-repo/.git" ]] || { bad "V6 — leaky-repo yo'q"; return 1; }
        [[ -z "$(git -C "$LAB_DIR/leaky-repo" status --porcelain 2>/dev/null)" ]] || { bad "V6 — o'zgarishlar commit qilinmagan (git status toza emas)"; return 1; }
        (( $(git -C "$LAB_DIR/leaky-repo" rev-list --count HEAD 2>/dev/null) >= 4 )) || { bad "V6 — tuzatish commit i yo'q (4 ta commit kutilgan)"; return 1; }
        docker run --rm -v "$LAB_DIR/leaky-repo:/repo" "$GL_IMAGE" detect --no-git --source /repo --no-banner >/dev/null 2>&1 \
          || { bad "V6 — ish daraxtida hamon sir bor (gitleaks --no-git topdi)"; return 1; }
        vapi GET secret/data/shop/api "$ROOT_TOKEN"; v=$(jget "$V_BODY" data.data.api_key)
        if [[ -n "$v" ]]; then ok "V6 — koddan sir olib tashlandi, api_key Vault da (secret/shop/api)"; else bad "V6 — Vault da secret/shop/api (api_key) yo'q"; return 1; fi ;;
    *) echo "noma'lum topshiriq: $id"; return 2 ;;
  esac
}

do_check() {
  local fail=0 id
  [[ -d "$LAB_DIR" ]] || { bad "$LAB_DIR yo'q — avval --setup"; return 1; }
  if [[ "$1" == "all" ]]; then head1 "DevSecOps · 2-dars — tekshiruv"; for id in V1 V2 V3 V4 V5 V6; do check_one "$id" || fail=1; done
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
  task)  task_text "$ARG" || { echo "V1..V6"; exit 2; }; echo ;;
  hint)  hint_text "$ARG" || { echo "V1..V6"; exit 2; } ;;
  check) do_check "${ARG:-all}" ;;
  *) sed -n 2,11p "$0"; exit 2 ;;
esac
