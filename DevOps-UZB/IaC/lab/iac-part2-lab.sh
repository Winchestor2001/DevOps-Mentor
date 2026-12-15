#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 2-dars lab — variables, outputs, data, locals, for_each / count (T6–T10)
#  Foydalanish:
#    ./iac-part2-lab.sh --setup T                   muhit: ~/iac-lab/t2 + provider.tf + terraform.tfvars
#    ./iac-part2-lab.sh --task T6                   topshiriq matni
#    ./iac-part2-lab.sh --hint T6                   maslahat
#    ./iac-part2-lab.sh --check T6 [--target proxmox|local]
#    ./iac-part2-lab.sh --check all [--target proxmox|local]
#    ./iac-part2-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Qiymatlar ~/.fba-iac.env dan (namuna: .env.example). Proxmox rejimida ~/.ssh/id_ed25519.pub kerak.
#  T10 dan keyin VM larni oʻchirmang — Ansible darslarida (5–6) ular kerak boʻladi.
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/iac-lab/t2"
ENV_FILE="${FBA_IAC_ENV:-$HOME/.fba-iac.env}"
SSH_PUB="${PVE_SSH_PUBKEY_FILE:-$HOME/.ssh/id_ed25519.pub}"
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
BASE="${PVE_VMID_BASE:-0}"
VM_WEB=$((BASE + 1)); VM_DB=$((BASE + 2))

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
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
  }
}

# endpoint, token va TLS sozlamasi env dan olinadi (PROXMOX_VE_*)
provider "proxmox" {}
EOF
  fi
}

write_tfvars() {
  if [[ "$TARGET" == "local" ]]; then
    printf 'ssh-ed25519 AAAA-lab-dummy-key\n' > "$LAB_DIR/key.pub"
    cat > "$LAB_DIR/terraform.tfvars" <<EOF
vmid_base    = 100
ssh_key_file = "$LAB_DIR/key.pub"
EOF
  else
    cat > "$LAB_DIR/terraform.tfvars" <<EOF
node         = "$PVE_NODE"
pool         = "$PVE_POOL"
template_id  = $PVE_TEMPLATE_ID
vmid_base    = $PVE_VMID_BASE
ssh_key_file = "$SSH_PUB"
EOF
  fi
}

do_setup() {
  head1 "IaC · 2-dars lab — muhit ($TARGET)"
  command -v terraform >/dev/null 2>&1 || { bad "terraform topilmadi"; return 1; }
  if [[ "$TARGET" == "proxmox" ]]; then
    command -v curl >/dev/null 2>&1 || { bad "curl topilmadi"; return 1; }
    need_env || return 1
    [[ "$(pve_code version)" == 200 ]] && ok "Proxmox API: OK" || { bad "$(pick "Proxmox API javob bermayapti" "Proxmox API жавоб бермаяпти")"; return 1; }
    [[ -f "$SSH_PUB" ]] && ok "ssh public key: $SSH_PUB" \
      || { bad "$(pick "$SSH_PUB yoq — ssh-keygen -t ed25519 bilan yarating" "$SSH_PUB йўқ — ssh-keygen -t ed25519 билан яратинг")"; return 1; }
  fi
  mkdir -p "$LAB_DIR"
  write_provider
  write_tfvars
  ok "provider.tf, terraform.tfvars $(pick "yozildi" "ёзилди") ($TARGET): $LAB_DIR"
  say "  $(pick "Keyingi: variable bloklarini yozing (T6)" "Кейинги: variable блокларини ёзинг (T6)")"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    T6) if [[ "$TARGET" == "local" ]]; then
          say "$(pick "T6 — \`variable\` bloklari: vmid_base (number), ssh_key_file (string). Qiymatlar terraform.tfvars da tayyor." \
                      "T6 — \`variable\` блоклари: vmid_base (number), ssh_key_file (string). Қийматлар terraform.tfvars да тайёр.")"
        else
          say "$(pick "T6 — \`variable\` bloklari: node, pool, template_id, vmid_base, ssh_key_file. Qiymatlar terraform.tfvars da tayyor; resursda var.* ishlating." \
                      "T6 — \`variable\` блоклари: node, pool, template_id, vmid_base, ssh_key_file. Қийматлар terraform.tfvars да тайёр; ресурсда var.* ишлатинг.")"
        fi ;;
    T7) say "$(pick "T7 — \`data \"local_file\" \"ssh_key\"\` (filename = var.ssh_key_file) va \`locals\` da vms = { web = 1, db = 2 }." \
                    "T7 — \`data \"local_file\" \"ssh_key\"\` (filename = var.ssh_key_file) ва \`locals\` да vms = { web = 1, db = 2 }.")" ;;
    T8) if [[ "$TARGET" == "local" ]]; then
          say "$(pick "T8 — \`local_file\` \"vm\" ni \`for_each = local.vms\` bilan yozing: filename = \"\${path.module}/vm-\${each.key}.txt\"." \
                      "T8 — \`local_file\` \"vm\" ни \`for_each = local.vms\` билан ёзинг: filename = \"\${path.module}/vm-\${each.key}.txt\".")"
        else
          say "$(pick "T8 — VM resource \"vm\" ni \`for_each = local.vms\` bilan yozing: vm_id = var.vmid_base + each.value, ssh kalit (initialization), agent yoqilgan." \
                      "T8 — VM resource \"vm\" ни \`for_each = local.vms\` билан ёзинг: vm_id = var.vmid_base + each.value, ssh калит (initialization), agent ёқилган.")"
        fi ;;
    T9) say "$(pick "T9 — \`count = 2\` bilan \`local_file\` \"note\": note-\${count.index}.txt." \
                    "T9 — \`count = 2\` билан \`local_file\` \"note\": note-\${count.index}.txt.")" ;;
    T10) if [[ "$TARGET" == "local" ]]; then
          say "$(pick "T10 — \`output \"first_file\"\` (note[0] yoʻli) yozing va \`apply\` bajaring." \
                      "T10 — \`output \"first_file\"\` (note[0] йўли) ёзинг ва \`apply\` бажаринг.")"
        else
          say "$(pick "T10 — \`output \"web_ip\"\` (web VM ning IP si) yozing va \`apply\` bajaring: ikki VM (${VM_WEB}, ${VM_DB}) yaratilsin." \
                      "T10 — \`output \"web_ip\"\` (web VM нинг IP си) ёзинг ва \`apply\` бажаринг: икки VM (${VM_WEB}, ${VM_DB}) яратилсин.")"
        fi ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    T6) say 'variable "node" { type = string }   (number: template_id, vmid_base)' ;;
    T7) say 'data.local_file.ssh_key.content   |   locals { vms = { web = 1, db = 2 } }' ;;
    T8) say 'for_each = local.vms ; name = "iac-${each.key}" ; vm_id = var.vmid_base + each.value ; keys = [trimspace(data.local_file.ssh_key.content)]' ;;
    T9) say 'resource "local_file" "note" { count = 2  filename = "${path.module}/note-${count.index}.txt"  content = "n" }' ;;
    T10) if [[ "$TARGET" == "local" ]]; then say 'value = local_file.note[0].filename'
         else say 'value = proxmox_virtual_environment_vm.vm["web"].ipv4_addresses[1][0]   (agent { enabled = true } kerak)'; fi ;;
  esac
}

# ---------------------------------------------------------------- checks
tf_all() { cat "$LAB_DIR"/*.tf 2>/dev/null; }
has() { grep -Eqs "$1" "$LAB_DIR"/*.tf; }
state_has() { local o; o="$(terraform -chdir="$LAB_DIR" state list 2>/dev/null)"; grep -Eq "$1" <<<"$o"; }

check_one() {
  local id="$1" rc=1 v miss=""
  head1 "$id"
  if [[ ! -f "$LAB_DIR/provider.tf" ]]; then bad "$(pick "avval --setup T" "аввал --setup T")"; return 1; fi
  case "$id" in
    T6)
      local vars="vmid_base ssh_key_file"; [[ "$TARGET" == "proxmox" ]] && vars="node pool template_id vmid_base ssh_key_file"
      for v in $vars; do has "variable[[:space:]]+\"$v\"" || miss+=" $v"; done
      if [[ "$TARGET" == "proxmox" ]]; then
        for v in node pool template_id vmid_base; do has "var\.$v" || miss+=" var.$v"; done
      fi
      if [[ -z "$miss" ]]; then ok "$(pick "variable bloklari bor, var.* ishlatilgan" "variable блоклари бор, var.* ишлатилган")"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T7)
      has 'data[[:space:]]+"local_file"[[:space:]]+"ssh_key"' || miss+=" data.local_file.ssh_key"
      has 'locals[[:space:]]*\{' || miss+=" locals"
      has 'web[[:space:]]*=[[:space:]]*1' && has 'db[[:space:]]*=[[:space:]]*2' || miss+=" vms={web=1,db=2}"
      if [[ -z "$miss" ]]; then ok "data local_file + locals vms"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T8)
      has 'for_each[[:space:]]*=[[:space:]]*local\.vms' || miss+=" for_each=local.vms"
      has 'each\.key' || miss+=" each.key"
      if [[ "$TARGET" == "proxmox" ]]; then
        has 'resource[[:space:]]+"proxmox_virtual_environment_vm"[[:space:]]+"vm"' || miss+=" resource vm"
        has 'vmid_base[[:space:]]*\+[[:space:]]*each\.value' || miss+=" vm_id=vmid_base+each.value"
        has 'initialization' || miss+=" initialization"
        has 'enabled[[:space:]]*=[[:space:]]*true' || miss+=" agent.enabled=true"
      else
        has 'resource[[:space:]]+"local_file"[[:space:]]+"vm"' || miss+=" local_file.vm"
      fi
      if [[ -z "$miss" ]]; then ok "for_each local.vms"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T9)
      has 'resource[[:space:]]+"local_file"[[:space:]]+"note"' || miss+=" local_file.note"
      has 'count[[:space:]]*=[[:space:]]*2' || miss+=" count=2"
      has 'count\.index' || miss+=" count.index"
      if [[ -z "$miss" ]]; then ok "count = 2, count.index"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    T10)
      state_has '^local_file\.note\[1\]$' || miss+=" local_file.note[1]"
      if [[ "$TARGET" == "local" ]]; then
        state_has '^local_file\.vm\["web"\]$' || miss+=" local_file.vm[web]"
        [[ -n "$(terraform -chdir="$LAB_DIR" output -raw first_file 2>/dev/null)" ]] || miss+=" output first_file"
      else
        state_has '^proxmox_virtual_environment_vm\.vm\["web"\]$' || miss+=" vm[web]"
        state_has '^proxmox_virtual_environment_vm\.vm\["db"\]$' || miss+=" vm[db]"
        local ip; ip="$(terraform -chdir="$LAB_DIR" output -raw web_ip 2>/dev/null)"
        [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || miss+=" output web_ip"
        [[ "$(vm_state "$VM_WEB")" == yes && "$(vm_state "$VM_DB")" == yes ]] || miss+=" Proxmox VM $VM_WEB/$VM_DB"
      fi
      if [[ -z "$miss" ]]; then ok "$(pick "apply bajarilgan, output bor" "apply бажарилган, output бор")"; rc=0
      else bad "$(pick "yetishmayapti (apply/output):$miss" "етишмаяпти (apply/output):$miss")"; fi ;;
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
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="T6 T7 T8 T9 T10"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup T | --task ID | --hint ID | --check ID|all [--target proxmox|local] [--lang latn|cyrl]"; exit 2 ;;
esac
