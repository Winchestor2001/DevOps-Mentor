#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 3-dars lab — state: remote (GitLab), import, drift (T11–T15)
#  Foydalanish:
#    ./iac-part3-lab.sh --setup T                   muhit: ~/iac-lab/t3, provider.tf, main.tf (app VM), legacy VM (qoʻlda yaratilgan)
#    ./iac-part3-lab.sh --task T11                  topshiriq matni
#    ./iac-part3-lab.sh --hint T11                  maslahat
#    ./iac-part3-lab.sh --check T11                 bitta topshiriqni tekshirish
#    ./iac-part3-lab.sh --check all                 hammasini tekshirish
#    ./iac-part3-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Faqat Proxmox + GitLab. ~/.fba-iac.env da: PROXMOX_VE_*, PVE_*, GITLAB_URL, GITLAB_PROJECT_ID,
#  TF_HTTP_USERNAME, TF_HTTP_PASSWORD (namuna: .env.example). Muhitni oʻqish uchun: source ~/.fba-iac.env
#  Tartib: T11 (local state) → T12 (GitLab ga koʻchirish) → T13 → T14 (import) → T15 (drift).
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/iac-lab/t3"
ENV_FILE="${FBA_IAC_ENV:-$HOME/.fba-iac.env}"
STATE_NAME="t3"
LAB_LANG="${LAB_LANG:-latn}"

[[ -f "$ENV_FILE" ]] && { set -a; . "$ENV_FILE"; set +a; }

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_B=""; C_0=""
fi
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

BASE="${PVE_VMID_BASE:-0}"
APP=$((BASE + 5)); LEGACY=$((BASE + 9))
GL_STATE_URL="${GITLAB_URL:-http://<GitLab IP>}/api/v4/projects/${GITLAB_PROJECT_ID:-<ID>}/terraform/state/$STATE_NAME"

# ---------------------------------------------------------------- Proxmox API
pve_url() { printf '%s/api2/json/%s' "${PROXMOX_VE_ENDPOINT%/}" "$1"; }
pve_curl() { curl -sk -m 30 -H "Authorization: PVEAPIToken=${PROXMOX_VE_API_TOKEN:-}" "$@"; }
pve_code() { pve_curl -o /dev/null -w '%{http_code}' "$(pve_url "$1")" 2>/dev/null; }
pve_get()  { pve_curl "$(pve_url "$1")" 2>/dev/null; }
pve_send() { pve_curl -X "$1" --data "$3" "$(pve_url "$2")" 2>/dev/null; }
jdata() { python3 -c 'import sys,json
try:
    d=json.load(sys.stdin)["data"]
    if d is None:
        d = ""
    print(d if not isinstance(d,dict) else d.get(sys.argv[1],"") if len(sys.argv)>1 else d)
except Exception:
    print("")' "$@"; }
vm_state() {
  case "$(pve_code "nodes/$PVE_NODE/qemu/$1/status/current")" in
    200) echo yes ;; 500|404) echo no ;; *) echo err ;;
  esac
}
need_env() {
  local v miss=0
  for v in PROXMOX_VE_ENDPOINT PROXMOX_VE_API_TOKEN PVE_NODE PVE_POOL PVE_TEMPLATE_ID PVE_VMID_BASE \
           GITLAB_URL GITLAB_PROJECT_ID TF_HTTP_USERNAME TF_HTTP_PASSWORD; do
    [[ -n "${!v:-}" ]] || { bad "$v $(pick "berilmagan ($ENV_FILE)" "берилмаган ($ENV_FILE)")"; miss=1; }
  done
  return $miss
}
gl_code() { curl -s -m 20 -o /dev/null -w '%{http_code}' -u "$TF_HTTP_USERNAME:$TF_HTTP_PASSWORD" "$GL_STATE_URL" 2>/dev/null; }
gl_state() { curl -s -m 20 -u "$TF_HTTP_USERNAME:$TF_HTTP_PASSWORD" "$GL_STATE_URL" 2>/dev/null; }

wait_task() {
  local upid="$1" i st
  for i in $(seq 1 60); do
    st="$(pve_get "nodes/$PVE_NODE/tasks/$upid/status" | python3 -c 'import sys,json
try:
    d=json.load(sys.stdin)["data"]; print(d.get("status",""), d.get("exitstatus",""))
except Exception:
    print("")')"
    case "$st" in "stopped OK") return 0 ;; stopped*) return 1 ;; esac
    sleep 2
  done
  return 1
}

# "Qoʻlda yaratilgan" VM: Terraform dan tashqarida clone qilinadi (import uchun)
ensure_legacy() {
  if [[ "$(vm_state "$LEGACY")" == yes ]]; then ok "legacy VM $LEGACY $(pick "bor" "бор")"; return 0; fi
  local resp upid
  resp="$(pve_send POST "nodes/$PVE_NODE/qemu/$PVE_TEMPLATE_ID/clone" "newid=$LEGACY&name=iac-legacy&pool=$PVE_POOL&full=1")"
  upid="$(printf '%s' "$resp" | jdata)"
  [[ -n "$upid" ]] || { bad "$(pick "legacy VM clone muvaffaqiyatsiz (token huquqi?)" "legacy VM clone муваффақиятсиз (token ҳуқуқи?)"): $resp"; return 1; }
  wait_task "$upid" || { bad "$(pick "clone vazifasi tugamadi" "clone вазифаси тугамади")"; return 1; }
  pve_send PUT "nodes/$PVE_NODE/qemu/$LEGACY/config" "memory=1536&cores=1" >/dev/null
  ok "legacy VM $LEGACY $(pick "yaratildi (qoʻlda, Terraform siz): memory=1536, cores=1" "яратилди (қўлда, Terraform сиз): memory=1536, cores=1")"
}

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "IaC · 3-dars lab — muhit"
  command -v terraform >/dev/null 2>&1 || { bad "terraform topilmadi"; return 1; }
  command -v curl >/dev/null 2>&1 || { bad "curl topilmadi"; return 1; }
  command -v python3 >/dev/null 2>&1 || { bad "python3 topilmadi"; return 1; }
  need_env || return 1
  [[ "$(pve_code version)" == 200 ]] && ok "Proxmox API: OK" || { bad "$(pick "Proxmox API javob bermayapti" "Proxmox API жавоб бермаяпти")"; return 1; }
  case "$(gl_code)" in
    200|404) ok "GitLab state API: OK ($STATE_NAME)" ;;
    401|403) bad "$(pick "GitLab: token/foydalanuvchi notoʻgʻri (api scope kerak)" "GitLab: token/фойдаланувчи нотўғри (api scope керак)")"; return 1 ;;
    *) bad "$(pick "GitLab ga yetib boʻlmadi: $GITLAB_URL (loyiha ID: $GITLAB_PROJECT_ID)" "GitLab га етиб бўлмади: $GITLAB_URL (лойиҳа ID: $GITLAB_PROJECT_ID)")"; return 1 ;;
  esac
  mkdir -p "$LAB_DIR"
  cat > "$LAB_DIR/provider.tf" <<'EOF'
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
  }
}

provider "proxmox" {}
EOF
  if [[ ! -f "$LAB_DIR/main.tf" ]]; then
    cat > "$LAB_DIR/main.tf" <<EOF
resource "proxmox_virtual_environment_vm" "app" {
  name      = "iac-t3"
  node_name = "$PVE_NODE"
  pool_id   = "$PVE_POOL"
  vm_id     = $APP

  clone {
    vm_id = $PVE_TEMPLATE_ID
  }

  agent {
    enabled = false
  }
}
EOF
  fi
  ok "provider.tf, main.tf (app VM, vm_id=$APP) $(pick "yozildi" "ёзилди"): $LAB_DIR"
  ensure_legacy || return 1
  say "  $(pick "Backend manzili (T12 uchun):" "Backend манзили (T12 учун):") $GL_STATE_URL"
  say "  $(pick "Keyingi: T11 — local state bilan apply" "Кейинги: T11 — local state билан apply")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    T11) say "$(pick "T11 — Hozircha local state: ~/iac-lab/t3 da \`terraform init\` va \`apply\` (app VM, vm_id=$APP). Soʻng state roʻyxatini koʻring." \
                     "T11 — Ҳозирча local state: ~/iac-lab/t3 да \`terraform init\` ва \`apply\` (app VM, vm_id=$APP). Сўнг state рўйхатини кўринг.")" ;;
    T12) say "$(pick "T12 — \`backend \"http\"\` yozing (address, lock_address, unlock_address, lock_method, unlock_method — GitLab state \"$STATE_NAME\") va \`terraform init -migrate-state\` bajaring." \
                     "T12 — \`backend \"http\"\` ёзинг (address, lock_address, unlock_address, lock_method, unlock_method — GitLab state \"$STATE_NAME\") ва \`terraform init -migrate-state\` бажаринг.")" ;;
    T13) say "$(pick "T13 — State endi GitLab da: \`terraform state list\` hamon app ni koʻrsatadi, GitLab dagi state da VM bor." \
                     "T13 — State энди GitLab да: \`terraform state list\` ҳамон app ни кўрсатади, GitLab даги state да VM бор.")" ;;
    T14) say "$(pick "T14 — Qoʻlda yaratilgan VM $LEGACY (iac-legacy) ni Terraform ga oling: resource \`legacy\` yozing (vm_id=$LEGACY, pool_id, memory=1536, cpu=1 — VM ga moslang) va \`terraform import\`." \
                     "T14 — Қўлда яратилган VM $LEGACY (iac-legacy) ни Terraform га олинг: resource \`legacy\` ёзинг (vm_id=$LEGACY, pool_id, memory=1536, cpu=1 — VM га мосланг) ва \`terraform import\`.")" ;;
    T15) say "$(pick "T15 — Drift: Proxmox veb-interfeysida VM $LEGACY ning xotirasini oʻzgartiring, \`plan\` farqni koʻrsatsin, \`apply\` kodga qaytarsin. Kod va VM xotirasi mos." \
                     "T15 — Drift: Proxmox веб-интерфейсида VM $LEGACY нинг хотирасини ўзгартиринг, \`plan\` фарқни кўрсатсин, \`apply\` кодга қайтарсин. Код ва VM хотираси мос.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T11) say "cd ~/iac-lab/t3 && terraform init && terraform apply && terraform state list" ;;
    T12) say "backend \"http\" { address = \"$GL_STATE_URL\"  lock_address = \"$GL_STATE_URL/lock\"  unlock_address = \"$GL_STATE_URL/lock\"  lock_method = \"POST\"  unlock_method = \"DELETE\" }   (source ~/.fba-iac.env — TF_HTTP_USERNAME/PASSWORD)" ;;
    T13) say "terraform state list ; terraform state show proxmox_virtual_environment_vm.app" ;;
    T14) say "terraform import proxmox_virtual_environment_vm.legacy $PVE_NODE/$LEGACY   (resource: name, node_name, pool_id, vm_id, memory { dedicated = 1536 }, cpu { cores = 1 }, agent { enabled = false })" ;;
    T15) say "Proxmox UI: VM $LEGACY → Hardware → Memory → 2048; terraform plan (~ memory) ; terraform apply" ;;
  esac
}

# ---------------------------------------------------------------- checks
tf_all() { cat "$LAB_DIR"/*.tf 2>/dev/null; }
has() { grep -Eqs "$1" "$LAB_DIR"/*.tf; }
state_has() { local o; o="$(terraform -chdir="$LAB_DIR" state list 2>/dev/null)"; grep -Eq "$1" <<<"$o"; }

check_one() {
  local id="$1" rc=1 miss="" k
  head1 "$id"
  [[ -f "$LAB_DIR/main.tf" ]] || { bad "$(pick "avval --setup T" "аввал --setup T")"; return 1; }
  case "$id" in
    T11)
      case "$(vm_state "$APP")" in
        yes) ok "$(pick "app VM $APP yaratilgan (apply)" "app VM $APP яратилган (apply)")"; rc=0 ;;
        no)  bad "$(pick "VM $APP yoq — apply bajarilmagan" "VM $APP йўқ — apply бажарилмаган")" ;;
        *)   bad "$(pick "Proxmox API ga yetib boʻlmadi" "Proxmox API га етиб бўлмади")" ;;
      esac ;;
    T12)
      has 'backend[[:space:]]+"http"' || miss+=" backend\"http\""
      for k in address lock_address unlock_address lock_method unlock_method; do has "(^|[[:space:]])$k[[:space:]]*=" || miss+=" $k"; done
      has "terraform/state/$STATE_NAME" || miss+=" state/$STATE_NAME"
      if [[ -n "$miss" ]]; then bad "$(pick "backend blokida yetishmayapti:$miss" "backend блокида етишмаяпти:$miss")"
      elif grep -Eqs '"type":[[:space:]]*"http"' "$LAB_DIR/.terraform/terraform.tfstate"; then
        ok "$(pick "backend http, init bajarilgan" "backend http, init бажарилган")"; rc=0
      else bad "$(pick "init -migrate-state bajarilmagan (.terraform da backend http yoq)" "init -migrate-state бажарилмаган (.terraform да backend http йўқ)")"; fi ;;
    T13)
      if ! state_has '^proxmox_virtual_environment_vm\.app$'; then
        bad "$(pick "state da app yoq (terraform state list — TF_HTTP_* env bormi?)" "state да app йўқ (terraform state list — TF_HTTP_* env борми?)")"
      elif [[ "$(gl_state)" == *proxmox_virtual_environment_vm* ]]; then
        ok "$(pick "GitLab dagi state da VM bor" "GitLab даги state да VM бор")"; rc=0
      else bad "$(pick "GitLab dagi state boʻsh — migratsiya bajarilmagan" "GitLab даги state бўш — миграция бажарилмаган")"; fi ;;
    T14)
      has 'resource[[:space:]]+"proxmox_virtual_environment_vm"[[:space:]]+"legacy"' || miss+=" resource legacy"
      has "vm_id[[:space:]]*=[[:space:]]*$LEGACY([^0-9]|\$)" || miss+=" vm_id=$LEGACY"
      state_has '^proxmox_virtual_environment_vm\.legacy$' || miss+=" import(state)"
      if [[ -z "$miss" ]]; then ok "$(pick "legacy VM state ga olingan" "legacy VM state га олинган")"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T15)
      local code live
      code="$(cat "$LAB_DIR"/*.tf | awk '/^resource[[:space:]]+"proxmox_virtual_environment_vm"[[:space:]]+"legacy"/{f=1;next} /^resource/{f=0} f && /dedicated/ {gsub(/[^0-9]/,""); print; exit}')"
      live="$(pve_get "nodes/$PVE_NODE/qemu/$LEGACY/config" | jdata memory)"
      if ! state_has '^proxmox_virtual_environment_vm\.legacy$'; then
        bad "$(pick "avval T14 (import)" "аввал T14 (import)")"
      elif [[ -z "$code" ]]; then
        bad "$(pick "kodda memory { dedicated = … } yoq" "кодда memory { dedicated = … } йўқ")"
      elif [[ -z "$live" ]]; then
        bad "$(pick "Proxmox dan VM $LEGACY xotirasini olib boʻlmadi" "Proxmox дан VM $LEGACY хотирасини олиб бўлмади")"
      elif [[ "$code" == "$live" ]]; then
        ok "$(pick "kod ($code MB) = VM ($live MB): drift yoʻq" "код ($code MB) = VM ($live MB): drift йўқ")"; rc=0
      else bad "$(pick "drift bor: kodda $code MB, VM da $live MB — plan, keyin apply" "drift бор: кодда $code MB, VM да $live MB — plan, кейин apply")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-T}"; shift ;;
    --task) ACTION=task; ARG="$2"; shift ;;
    --hint) ACTION=hint; ARG="$2"; shift ;;
    --check) ACTION=check; ARG="${2:-all}"; [[ "$ARG" == --* || -z "$ARG" ]] && ARG=all || shift ;;
    --lang) LAB_LANG="$2"; shift ;;
    --version) say "$LAB_VERSION"; exit 0 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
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
    need_env || exit 1
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="T11 T12 T13 T14 T15"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup T | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
