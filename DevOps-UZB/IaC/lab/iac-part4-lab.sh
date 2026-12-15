#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 4-dars lab — modullar, muhitlar, workspaces, CI (T16–T20)
#  Foydalanish:
#    ./iac-part4-lab.sh --setup T                   muhit: ~/iac-lab/t4, provider.tf, variables.tf, terraform.tfvars
#    ./iac-part4-lab.sh --task T16                  topshiriq matni
#    ./iac-part4-lab.sh --hint T16                  maslahat
#    ./iac-part4-lab.sh --check T16                 bitta topshiriqni tekshirish
#    ./iac-part4-lab.sh --check all                 hammasini tekshirish
#    ./iac-part4-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Faqat Proxmox. Qiymatlar ~/.fba-iac.env dan (namuna: .env.example). State — local (backend yozilmaydi).
#  Tartib: T16 → T17 → T18 (prod yaratib, default ga qaytish) → T19 apply (default da) → T20.
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/iac-lab/t4"
ENV_FILE="${FBA_IAC_ENV:-$HOME/.fba-iac.env}"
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
VM_DEV=$((BASE + 6)); VM_STAGE=$((BASE + 7))
SSH_PUB="${PVE_SSH_PUBKEY_FILE:-$HOME/.ssh/id_ed25519.pub}"

# ---------------------------------------------------------------- Proxmox API
pve_code() {
  curl -sk -m 20 -o /dev/null -w '%{http_code}' \
    -H "Authorization: PVEAPIToken=${PROXMOX_VE_API_TOKEN:-}" \
    "${PROXMOX_VE_ENDPOINT%/}/api2/json/$1" 2>/dev/null
}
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

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "IaC · 4-dars lab — muhit"
  command -v terraform >/dev/null 2>&1 || { bad "terraform topilmadi"; return 1; }
  command -v curl >/dev/null 2>&1 || { bad "curl topilmadi"; return 1; }
  need_env || return 1
  [[ "$(pve_code version)" == 200 ]] && ok "Proxmox API: OK" || { bad "$(pick "Proxmox API javob bermayapti" "Proxmox API жавоб бермаяпти")"; return 1; }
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
  cat > "$LAB_DIR/variables.tf" <<'EOF'
variable "node" {
  type = string
}

variable "pool" {
  type = string
}

variable "template_id" {
  type = number
}

variable "vmid_base" {
  type = number
}
EOF
  cat > "$LAB_DIR/terraform.tfvars" <<EOF
node        = "$PVE_NODE"
pool        = "$PVE_POOL"
template_id = $PVE_TEMPLATE_ID
vmid_base   = $PVE_VMID_BASE
EOF
  ok "provider.tf, variables.tf, terraform.tfvars $(pick "yozildi" "ёзилди"): $LAB_DIR"
  say "  VM: dev=$VM_DEV, stage=$VM_STAGE"
  say "  $(pick "Keyingi: modules/vm ni yozing (T16)" "Кейинги: modules/vm ни ёзинг (T16)")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    T16) say "$(pick "T16 — modules/vm/ ichida: variables.tf (name, vm_id, node, pool, template_id), outputs.tf (vm_id) va main.tf (VM resource \"this\", clone, required_providers: bpg/proxmox)." \
                     "T16 — modules/vm/ ичида: variables.tf (name, vm_id, node, pool, template_id), outputs.tf (vm_id) ва main.tf (VM resource \"this\", clone, required_providers: bpg/proxmox).")" ;;
    T17) say "$(pick "T17 — Ildiz main.tf da ikki modul chaqiruvi: dev (vm_id=${VM_DEV}) va stage (vm_id=${VM_STAGE}); source = \"./modules/vm\"; init bajarilgan." \
                     "T17 — Илдиз main.tf да икки модул чақируви: dev (vm_id=${VM_DEV}) ва stage (vm_id=${VM_STAGE}); source = \"./modules/vm\"; init бажарилган.")" ;;
    T18) say "$(pick "T18 — \`prod\` workspace yarating, \`workspace show\` da koʻring, soʻng \`default\` ga qayting." \
                     "T18 — \`prod\` workspace яратинг, \`workspace show\` да кўринг, сўнг \`default\` га қайтинг.")" ;;
    T19) say "$(pick "T19 — \`default\` workspace da \`apply\`: dev va stage VM lari yaratilsin." \
                     "T19 — \`default\` workspace да \`apply\`: dev ва stage VM лари яратилсин.")" ;;
    T20) say "$(pick "T20 — ~/iac-lab/t4/.gitlab-ci.yml: validate va plan bosqichlari, \`terraform fmt -check\`; token kodda yoʻq; \`terraform validate\` oʻtadi." \
                     "T20 — ~/iac-lab/t4/.gitlab-ci.yml: validate ва plan босқичлари, \`terraform fmt -check\`; token кодда йўқ; \`terraform validate\` ўтади.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T16) say 'modules/vm/main.tf: terraform { required_providers { proxmox = { source = "bpg/proxmox" } } }  +  resource "proxmox_virtual_environment_vm" "this" { ... }   (provider blok yozilmaydi)' ;;
    T17) say 'module "dev" { source = "./modules/vm"  name = "iac-dev"  vm_id = var.vmid_base + 6  node = var.node  pool = var.pool  template_id = var.template_id }   → terraform init' ;;
    T18) say "terraform workspace new prod ; terraform workspace show ; terraform workspace select default" ;;
    T19) say "terraform workspace select default && terraform apply" ;;
    T20) say 'stages: [validate, plan, apply] ; script: - terraform fmt -check ; - terraform init -backend=false ; - terraform validate   (token: CI/CD variable $PROXMOX_VE_API_TOKEN)' ;;
  esac
}

# ---------------------------------------------------------------- checks
has_in() { local f="$1"; shift; grep -Eqs "$1" "$f"; }
has() { grep -Eqs "$1" "$LAB_DIR"/*.tf; }
state_has() { local o; o="$(terraform -chdir="$LAB_DIR" state list 2>/dev/null)"; grep -Eq "$1" <<<"$o"; }

check_one() {
  local id="$1" rc=1 miss="" v m="$LAB_DIR/modules/vm"
  head1 "$id"
  [[ -f "$LAB_DIR/provider.tf" ]] || { bad "$(pick "avval --setup T" "аввал --setup T")"; return 1; }
  case "$id" in
    T16)
      for v in main variables outputs; do [[ -f "$m/$v.tf" ]] || miss+=" $v.tf"; done
      if [[ -z "$miss" ]]; then
        for v in name vm_id node pool template_id; do has_in "$m/variables.tf" "variable[[:space:]]+\"$v\"" || miss+=" variable.$v"; done
        has_in "$m/outputs.tf" 'output[[:space:]]+"vm_id"' || miss+=" output.vm_id"
        has_in "$m/main.tf" 'resource[[:space:]]+"proxmox_virtual_environment_vm"[[:space:]]+"this"' || miss+=" resource.this"
        has_in "$m/main.tf" 'source[[:space:]]*=[[:space:]]*"bpg/proxmox"' || miss+=" required_providers(bpg/proxmox)"
        has_in "$m/main.tf" '^[[:space:]]*provider[[:space:]]+"' && miss+=" provider-blok(modulda-yozilmaydi)"
      fi
      if [[ -z "$miss" ]]; then ok "modules/vm: variables, outputs, main, required_providers"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T17)
      has 'module[[:space:]]+"dev"' || miss+=" module.dev"
      has 'module[[:space:]]+"stage"' || miss+=" module.stage"
      has 'source[[:space:]]*=[[:space:]]*"\./modules/vm"' || miss+=" source=./modules/vm"
      has "vm_id[[:space:]]*=[[:space:]]*(var\.vmid_base[[:space:]]*\+[[:space:]]*6|$VM_DEV)([^0-9]|\$)" || miss+=" dev.vm_id"
      has "vm_id[[:space:]]*=[[:space:]]*(var\.vmid_base[[:space:]]*\+[[:space:]]*7|$VM_STAGE)([^0-9]|\$)" || miss+=" stage.vm_id"
      [[ -d "$LAB_DIR/.terraform/modules" ]] || miss+=" init"
      if [[ -z "$miss" ]]; then ok "$(pick "module dev + stage, init bajarilgan" "module dev + stage, init бажарилган")"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T18)
      local ws; ws="$(terraform -chdir="$LAB_DIR" workspace list -no-color 2>/dev/null)"
      if grep -Eq '^[ *]*prod$' <<<"$ws"; then ok "$(pick "prod workspace bor" "prod workspace бор")"; rc=0
      else bad "$(pick "prod workspace yoq" "prod workspace йўқ")"; fi ;;
    T19)
      local cur; cur="$(terraform -chdir="$LAB_DIR" workspace show -no-color 2>/dev/null)"
      [[ "$cur" == "default" ]] || miss+=" workspace=$cur(default-kerak)"
      state_has '^module\.dev\.proxmox_virtual_environment_vm\.this$' || miss+=" module.dev state"
      state_has '^module\.stage\.proxmox_virtual_environment_vm\.this$' || miss+=" module.stage state"
      [[ "$(vm_state "$VM_DEV")" == yes ]] || miss+=" VM$VM_DEV"
      [[ "$(vm_state "$VM_STAGE")" == yes ]] || miss+=" VM$VM_STAGE"
      if [[ -z "$miss" ]]; then ok "$(pick "dev ($VM_DEV) va stage ($VM_STAGE) VM lari Proxmox da" "dev ($VM_DEV) ва stage ($VM_STAGE) VM лари Proxmox да")"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T20)
      local ci="$LAB_DIR/.gitlab-ci.yml"
      if [[ ! -f "$ci" ]]; then bad "$(pick ".gitlab-ci.yml yoq" ".gitlab-ci.yml йўқ")"; return 1; fi
      has_in "$ci" '^[[:space:]]*validate:' || miss+=" job.validate"
      has_in "$ci" '^[[:space:]]*plan:' || miss+=" job.plan"
      has_in "$ci" 'terraform[[:space:]]+fmt[[:space:]]+-check' || miss+=" fmt-check"
      has_in "$ci" 'terraform[[:space:]]+validate' || miss+=" validate-cmd"
      has_in "$ci" '[A-Za-z0-9_.-]+@[A-Za-z0-9]+![A-Za-z0-9_-]+=' && miss+=" token-kodda(!)"
      if [[ -n "$miss" ]]; then bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"
      elif ! terraform -chdir="$LAB_DIR" validate -no-color >/dev/null 2>&1; then
        bad "$(pick "terraform validate oʻtmadi (terraform init bajarilganmi?)" "terraform validate ўтмади (terraform init бажарилганми?)")"
      else ok "$(pick ".gitlab-ci.yml: validate+plan, token yoʻq; terraform validate OK" ".gitlab-ci.yml: validate+plan, token йўқ; terraform validate OK")"; rc=0; fi ;;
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
    need_env || exit 1
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="T16 T17 T18 T19 T20"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup T | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
