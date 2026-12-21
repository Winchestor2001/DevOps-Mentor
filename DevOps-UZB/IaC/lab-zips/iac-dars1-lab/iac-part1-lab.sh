#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 1-dars lab — Terraform asoslari (T1–T5)
#  Foydalanish:
#    ./iac-part1-lab.sh --setup T                   muhit: ~/iac-lab/t1 + provider.tf (Proxmox yoki local)
#    ./iac-part1-lab.sh --task T1                   topshiriq matni
#    ./iac-part1-lab.sh --hint T1                   maslahat
#    ./iac-part1-lab.sh --check T1 [--target proxmox|local]
#    ./iac-part1-lab.sh --check all [--target proxmox|local]
#    ./iac-part1-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Proxmox qiymatlari (endpoint, token, node, pool, shablon, VMID) ~/.fba-iac.env faylidan olinadi
#  (namuna: .env.example). --target local — Proxmox siz mashq: local_file resursi.
#  Tartib: T1–T4 → (apply holati) → T5 destroy. T1–T4 destroy dan keyin o'tmaydi.
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/iac-lab/t1"
ENV_FILE="${FBA_IAC_ENV:-$HOME/.fba-iac.env}"
TARGET="proxmox"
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

# ---------------------------------------------------------------- Proxmox API
# Token: user@realm!tokenid=secret — Authorization: PVEAPIToken=<token>
pve_code() {
  curl -sk -m 20 -o /dev/null -w '%{http_code}' \
    -H "Authorization: PVEAPIToken=${PROXMOX_VE_API_TOKEN:-}" \
    "${PROXMOX_VE_ENDPOINT%/}/api2/json/$1" 2>/dev/null
}
# yes — VM bor (200); no — VM yo'q (500/404); err — API ga yetib bo'lmadi
vm_state() {
  case "$(pve_code "nodes/$PVE_NODE/qemu/$1/status/current")" in
    200) echo yes ;; 500|404) echo no ;; *) echo err ;;
  esac
}
need_env() {
  local v miss=0
  for v in PROXMOX_VE_ENDPOINT PROXMOX_VE_API_TOKEN PVE_NODE PVE_POOL PVE_TEMPLATE_ID PVE_VMID_BASE; do
    [[ -n "${!v:-}" ]] || { bad "$v $(pick "berilmagan ($ENV_FILE)" "берилмаган ($ENV_FILE)")"; miss=1; }
  done
  return $miss
}
VMID="${PVE_VMID_BASE:-0}"

# ---------------------------------------------------------------- setup
write_provider() {
  if [[ "$TARGET" == "local" ]]; then
    cat > "$LAB_DIR/provider.tf" <<'EOF'
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
  }
}
EOF
  else
    cat > "$LAB_DIR/provider.tf" <<'EOF'
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
  }
}

# endpoint, token va TLS sozlamasi env dan olinadi (PROXMOX_VE_*) — kodda sir yo'q
provider "proxmox" {}
EOF
  fi
}

do_setup() {
  head1 "IaC · 1-dars lab — muhit ($TARGET)"
  command -v terraform >/dev/null 2>&1 || { bad "terraform topilmadi (macOS: brew install hashicorp/tap/terraform; Ubuntu: HashiCorp apt repozitoriysi — saytdagi IaC 1.2-boʻlim)"; return 1; }
  if [[ "$TARGET" == "proxmox" ]]; then
    command -v curl >/dev/null 2>&1 || { bad "curl topilmadi"; return 1; }
    need_env || return 1
    [[ "$(pve_code version)" == 200 ]] && ok "Proxmox API: OK" || { bad "$(pick "Proxmox API javob bermayapti (endpoint/token?)" "Proxmox API жавоб бермаяпти (endpoint/token?)")"; return 1; }
    [[ "$(pve_code "nodes/$PVE_NODE/qemu/$PVE_TEMPLATE_ID/config")" == 200 ]] \
      && ok "$(pick "shablon VM $PVE_TEMPLATE_ID bor" "шаблон VM $PVE_TEMPLATE_ID бор")" \
      || { bad "$(pick "shablon VM $PVE_TEMPLATE_ID topilmadi (node=$PVE_NODE)" "шаблон VM $PVE_TEMPLATE_ID топилмади (node=$PVE_NODE)")"; return 1; }
  fi
  mkdir -p "$LAB_DIR"
  write_provider
  ok "provider.tf $(pick "yozildi" "ёзилди") ($TARGET): $LAB_DIR"
  if [[ "$TARGET" == "proxmox" ]]; then
    say "  node=$PVE_NODE  pool=$PVE_POOL  $(pick "shablon" "шаблон")=$PVE_TEMPLATE_ID  vm_id=$VMID"
  fi
  say "  $(pick "Keyingi: $LAB_DIR/main.tf ni yozing (T1)" "Кейинги: $LAB_DIR/main.tf ни ёзинг (T1)")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    T1) if [[ "$TARGET" == "local" ]]; then
          say "$(pick "T1 — ~/iac-lab/t1/main.tf ga \`local_file\` resource yozing (nomi \`app\`): filename = \"\${path.module}/app.txt\"." \
                      "T1 — ~/iac-lab/t1/main.tf га \`local_file\` resource ёзинг (номи \`app\`): filename = \"\${path.module}/app.txt\".")"
        else
          say "$(pick "T1 — ~/iac-lab/t1/main.tf ga VM resource yozing (nomi \`app\`): shablon ${PVE_TEMPLATE_ID:-<SHABLON>} dan clone, node=${PVE_NODE:-<NODE>}, pool=${PVE_POOL:-<POOL>}, vm_id=$VMID." \
                      "T1 — ~/iac-lab/t1/main.tf га VM resource ёзинг (номи \`app\`): шаблон ${PVE_TEMPLATE_ID:-<SHABLON>} дан clone, node=${PVE_NODE:-<NODE>}, pool=${PVE_POOL:-<POOL>}, vm_id=$VMID.")"
        fi ;;
    T2) say "$(pick "T2 — \`terraform init\` bajaring (papka: ~/iac-lab/t1). \`.terraform.lock.hcl\` yaratiladi." \
                    "T2 — \`terraform init\` бажаринг (папка: ~/iac-lab/t1). \`.terraform.lock.hcl\` яратилади.")" ;;
    T3) say "$(pick "T3 — \`terraform plan\` ni oʻqing, keyin \`terraform apply\` qiling — resurs yaratilsin." \
                    "T3 — \`terraform plan\` ни ўқинг, кейин \`terraform apply\` қилинг — ресурс яратилсин.")" ;;
    T4) say "$(pick "T4 — \`terraform plan\` ni qayta ishga tushiring: oʻzgarish yoʻq (No changes)." \
                    "T4 — \`terraform plan\` ни қайта ишга туширинг: ўзгариш йўқ (No changes).")" ;;
    T5) say "$(pick "T5 — Lab tugadi: \`terraform destroy\` — resurs oʻchirilgan." \
                    "T5 — Лаб тугади: \`terraform destroy\` — ресурс ўчирилган.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T1) if [[ "$TARGET" == "local" ]]; then
          say 'resource "local_file" "app" { filename = "${path.module}/app.txt"  content = "salom" }'
        else
          say 'resource "proxmox_virtual_environment_vm" "app" { name node_name pool_id vm_id  clone { vm_id = <shablon> }  agent { enabled = false } }'
        fi ;;
    T2) say "cd ~/iac-lab/t1 && terraform init" ;;
    T3) say "cd ~/iac-lab/t1 && terraform plan && terraform apply" ;;
    T4) say "cd ~/iac-lab/t1 && terraform plan" ;;
    T5) say "cd ~/iac-lab/t1 && terraform destroy   (T1–T4 ni destroy dan OLDIN tekshiring; T5 — eng oxirida)" ;;
  esac
}

# ---------------------------------------------------------------- checks
# apply qilingan resurs state da bormi (lab ichki tekshiruvi)
state_has() { local o; o="$(terraform -chdir="$LAB_DIR" state list 2>/dev/null)"; grep -q "^$1\$" <<<"$o"; }

check_one() {
  local id="$1" rc=1 res
  head1 "$id"
  [[ "$TARGET" == "local" ]] && res="local_file.app" || res="proxmox_virtual_environment_vm.app"
  case "$id" in
    T1)
      if [[ ! -f "$LAB_DIR/main.tf" ]]; then bad "$(pick "main.tf yoq (~/iac-lab/t1)" "main.tf йўқ (~/iac-lab/t1)")"; return 1; fi
      if [[ "$TARGET" == "local" ]]; then
        if grep -q 'resource "local_file" "app"' "$LAB_DIR/main.tf" && grep -q 'app\.txt' "$LAB_DIR/main.tf"; then
          ok "main.tf: local_file.app → app.txt"; rc=0
        else bad "$(pick "main.tf da local_file \"app\" yoki app.txt topilmadi" "main.tf да local_file \"app\" ёки app.txt топилмади")"; fi
      else
        local f="$LAB_DIR/main.tf" miss=""
        grep -q 'resource "proxmox_virtual_environment_vm" "app"' "$f" || miss+=" resource"
        grep -Eq "vm_id[[:space:]]*=[[:space:]]*$VMID([^0-9]|\$)" "$f" || miss+=" vm_id=$VMID"
        grep -Eq "node_name[[:space:]]*=[[:space:]]*\"$PVE_NODE\"" "$f" || miss+=" node_name"
        grep -Eq "pool_id[[:space:]]*=[[:space:]]*\"$PVE_POOL\"" "$f" || miss+=" pool_id"
        grep -Eq "clone[[:space:]]*\{" "$f" && grep -Eq "vm_id[[:space:]]*=[[:space:]]*$PVE_TEMPLATE_ID([^0-9]|\$)" "$f" || miss+=" clone"
        if [[ -z "$miss" ]]; then ok "main.tf: VM app, vm_id=$VMID, pool=$PVE_POOL, clone=$PVE_TEMPLATE_ID"; rc=0
        else bad "$(pick "main.tf da yetishmayapti:$miss" "main.tf да етишмаяпти:$miss")"; fi
      fi ;;
    T2)
      if [[ -f "$LAB_DIR/.terraform.lock.hcl" ]]; then ok "$(pick ".terraform.lock.hcl bor (init bajarilgan)" ".terraform.lock.hcl бор (init бажарилган)")"; rc=0
      else bad "$(pick "init bajarilmagan (.terraform.lock.hcl yoq)" "init бажарилмаган (.terraform.lock.hcl йўқ)")"; fi ;;
    T3)
      if [[ "$TARGET" == "local" ]]; then
        if [[ -f "$LAB_DIR/app.txt" ]]; then ok "$(pick "app.txt yaratilgan" "app.txt яратилган")"; rc=0
        else bad "$(pick "app.txt topilmadi — apply bajarilmagan" "app.txt топилмади — apply бажарилмаган")"; fi
      else
        case "$(vm_state "$VMID")" in
          yes) ok "$(pick "VM $VMID Proxmox da bor" "VM $VMID Proxmox да бор")"; rc=0 ;;
          no)  bad "$(pick "VM $VMID topilmadi — apply bajarilmagan" "VM $VMID топилмади — apply бажарилмаган")" ;;
          *)   bad "$(pick "Proxmox API ga yetib boʻlmadi" "Proxmox API га етиб бўлмади")" ;;
        esac
      fi ;;
    T4)
      if ! state_has "$res"; then
        bad "$(pick "avval apply bajaring ($res state da yoq)" "аввал apply бажаринг ($res state да йўқ)")"
      else
        terraform -chdir="$LAB_DIR" plan -detailed-exitcode -input=false -no-color >/dev/null 2>&1; local pc=$?
        if [[ $pc -eq 0 ]]; then ok "$(pick "plan: oʻzgarish yoʻq (kod = haqiqat)" "plan: ўзгариш йўқ (код = ҳақиқат)")"; rc=0
        elif [[ $pc -eq 2 ]]; then bad "$(pick "plan oʻzgarish koʻrsatyapti — kod va haqiqat farq qiladi" "plan ўзгариш кўрсатяпти — код ва ҳақиқат фарқ қилади")"
        else bad "$(pick "plan xato berdi — terraform plan ni qoʻlda ishga tushiring" "plan хато берди — terraform plan ни қўлда ишга туширинг")"; fi
      fi ;;
    T5)
      if [[ ! -f "$LAB_DIR/terraform.tfstate" ]]; then
        bad "$(pick "avval apply bajaring (state fayl yoq)" "аввал apply бажаринг (state файл йўқ)")"
      elif [[ "$TARGET" == "local" ]]; then
        if [[ -f "$LAB_DIR/app.txt" ]]; then bad "$(pick "app.txt hali bor - destroy bajaring" "app.txt ҳали бор - destroy бажаринг")"
        else ok "$(pick "app.txt oʻchirilgan (destroy)" "app.txt ўчирилган (destroy)")"; rc=0; fi
      else
        case "$(vm_state "$VMID")" in
          no)  ok "$(pick "VM $VMID oʻchirilgan (destroy)" "VM $VMID ўчирилган (destroy)")"; rc=0 ;;
          yes) bad "$(pick "VM $VMID hali bor - destroy bajaring" "VM $VMID ҳали бор - destroy бажаринг")" ;;
          *)   bad "$(pick "Proxmox API ga yetib boʻlmadi" "Proxmox API га етиб бўлмади")" ;;
        esac
      fi ;;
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
    --target) TARGET="$2"; shift ;;
    --lang) LAB_LANG="$2"; shift ;;
    --version) say "$LAB_VERSION"; exit 0 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) bad "noma'lum argument: $1"; exit 2 ;;
  esac
  shift
done
[[ "$TARGET" == "proxmox" || "$TARGET" == "local" ]] || { bad "--target proxmox|local bo'lishi kerak"; exit 2; }
[[ "$LAB_LANG" == "latn" || "$LAB_LANG" == "cyrl" ]] || { bad "--lang latn|cyrl bo'lishi kerak"; exit 2; }

case "$ACTION" in
  setup) do_setup ;;
  task) task_text "$ARG" ;;
  hint) hint_text "$ARG" ;;
  check)
    if [[ "$TARGET" == "proxmox" ]]; then need_env || exit 1; fi
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="T1 T2 T3 T4 T5"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup T | --task ID | --hint ID | --check ID|all [--target proxmox|local] [--lang latn|cyrl]"; exit 2 ;;
esac
