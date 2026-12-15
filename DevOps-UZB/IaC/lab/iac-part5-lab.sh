#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 7-dars yakuniy lab — Terraform + GitLab state + Ansible (F1–F4)
#  Foydalanish:
#    ./iac-part5-lab.sh --setup F                   muhit: ~/iac-lab/final (provider.tf, variables.tf, tfvars, ansible.cfg)
#    ./iac-part5-lab.sh --task F1                   topshiriq matni
#    ./iac-part5-lab.sh --hint F1                   maslahat
#    ./iac-part5-lab.sh --check F1                  bitta topshiriqni tekshirish
#    ./iac-part5-lab.sh --check all                 hammasini tekshirish
#    ./iac-part5-lab.sh --lang latn|cyrl            topshiriq va maslahat tili (standart: latn)
#  Zanjir: Terraform 2 VM (state — GitLab) → inventory.ini (templatefile) → Ansible nginx roli → tekshiruv → destroy.
#  Qiymatlar ~/.fba-iac.env dan (PROXMOX_VE_*, PVE_*, GITLAB_*, TF_HTTP_*). Tartib: F1 → F2 → F3 → F4 (destroy eng oxirida).
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/iac-lab/final"
ENV_FILE="${FBA_IAC_ENV:-$HOME/.fba-iac.env}"
SSH_PUB="${PVE_SSH_PUBKEY_FILE:-$HOME/.ssh/id_ed25519.pub}"
STATE_NAME="final"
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
VM1=$((BASE + 20)); VM2=$((BASE + 21))
GL_STATE_URL="${GITLAB_URL:-http://<GitLab IP>}/api/v4/projects/${GITLAB_PROJECT_ID:-<ID>}/terraform/state/$STATE_NAME"

# ---------------------------------------------------------------- API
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
gl_code() { curl -s -m 20 -o /dev/null -w '%{http_code}' -u "$TF_HTTP_USERNAME:$TF_HTTP_PASSWORD" "$GL_STATE_URL" 2>/dev/null; }
gl_state() { curl -s -m 20 -u "$TF_HTTP_USERNAME:$TF_HTTP_PASSWORD" "$GL_STATE_URL" 2>/dev/null; }
need_env() {
  local v miss=0
  for v in PROXMOX_VE_ENDPOINT PROXMOX_VE_API_TOKEN PVE_NODE PVE_POOL PVE_TEMPLATE_ID PVE_VMID_BASE \
           GITLAB_URL GITLAB_PROJECT_ID TF_HTTP_USERNAME TF_HTTP_PASSWORD; do
    [[ -n "${!v:-}" ]] || { bad "$v $(pick "berilmagan ($ENV_FILE)" "берилмаган ($ENV_FILE)")"; miss=1; }
  done
  return $miss
}
tfo() { terraform -chdir="$LAB_DIR" output -raw "$1" 2>/dev/null; }
is_ip() { [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; }
an() { ( cd "$LAB_DIR" && ANSIBLE_CONFIG="$LAB_DIR/ansible.cfg" "$@" ); }
has() { grep -Eqs "$1" "$LAB_DIR"/*.tf; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "IaC · yakuniy lab — muhit"
  local c
  for c in terraform curl ansible; do command -v "$c" >/dev/null 2>&1 || { bad "$c topilmadi"; return 1; }; done
  need_env || return 1
  [[ "$(pve_code version)" == 200 ]] && ok "Proxmox API: OK" || { bad "$(pick "Proxmox API javob bermayapti" "Proxmox API жавоб бермаяпти")"; return 1; }
  case "$(gl_code)" in
    200|404) ok "GitLab state API: OK ($STATE_NAME)" ;;
    *) bad "$(pick "GitLab: kirish xato (URL, loyiha ID, token — api scope)" "GitLab: кириш хато (URL, лойиҳа ID, token — api scope)")"; return 1 ;;
  esac
  [[ -f "$SSH_PUB" ]] && ok "ssh public key: $SSH_PUB" || { bad "$SSH_PUB yoq"; return 1; }
  mkdir -p "$LAB_DIR"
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

variable "ssh_key_file" {
  type = string
}
EOF
  cat > "$LAB_DIR/terraform.tfvars" <<EOF
node         = "$PVE_NODE"
pool         = "$PVE_POOL"
template_id  = $PVE_TEMPLATE_ID
vmid_base    = $PVE_VMID_BASE
ssh_key_file = "$SSH_PUB"
EOF
  cat > "$LAB_DIR/ansible.cfg" <<EOF
[defaults]
inventory = inventory.ini
retry_files_enabled = False
host_key_checking = False
EOF
  ok "provider.tf, variables.tf, terraform.tfvars, ansible.cfg $(pick "yozildi" "ёзилди"): $LAB_DIR"
  say "  VM: web1=$VM1, web2=$VM2"
  say "  $(pick "Backend manzili (state \"$STATE_NAME\"):" "Backend манзили (state \"$STATE_NAME\"):") $GL_STATE_URL"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    F1) say "$(pick "F1 — Terraform: ikki VM (web1 vm_id=$VM1, web2 vm_id=$VM2), state — GitLab (backend \"http\", state nomi \"$STATE_NAME\"), output web1_ip va web2_ip. apply bajaring." \
                    "F1 — Terraform: икки VM (web1 vm_id=$VM1, web2 vm_id=$VM2), state — GitLab (backend \"http\", state номи \"$STATE_NAME\"), output web1_ip ва web2_ip. apply бажаринг.")" ;;
    F2) say "$(pick "F2 — Terraform inventory.ini ni oʻzi yozsin (inventory.tftpl + templatefile + local_file): [web] da ikkala VM; ansible web -m ping ikkalasiga oʻtsin." \
                    "F2 — Terraform inventory.ini ни ўзи ёзсин (inventory.tftpl + templatefile + local_file): [web] да иккала VM; ansible web -m ping иккаласига ўтсин.")" ;;
    F3) say "$(pick "F3 — Ansible roli nginx (apt, template index.html.j2 da {{ inventory_hostname }}, handler) va site.yml: ikkala VM da sahifa ochiladi; qayta ishga tushirishda changed=0." \
                    "F3 — Ansible роли nginx (apt, template index.html.j2 да {{ inventory_hostname }}, handler) ва site.yml: иккала VM да саҳифа очилади; қайта ишга туширишда changed=0.")" ;;
    F4) say "$(pick "F4 — Tozalash: \`terraform destroy\` — ikkala VM oʻchirilgan, GitLab dagi state da VM qolmagan." \
                    "F4 — Тозалаш: \`terraform destroy\` — иккала VM ўчирилган, GitLab даги state да VM қолмаган.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    F1) say 'for_each = { web1 = 20, web2 = 21 } ; vm_id = var.vmid_base + each.value ; agent { enabled = true } + initialization (Dars 2) ; backend "http" (Dars 3) ; output "web1_ip" { value = ...vm["web1"].ipv4_addresses[1][0] }' ;;
    F2) say 'inventory.tftpl: [web] / web1 ansible_host=${web1_ip} ansible_user=ubuntu / web2 ansible_host=${web2_ip} ansible_user=ubuntu ; ansible ping: ansible web -m ping' ;;
    F3) say 'roles/nginx/{tasks,templates,handlers}: apt (nginx, state present) → template index.html.j2 → /var/www/html/index.html (notify: restart nginx) → service enabled/started ; site.yml: hosts web, become true, roles [nginx]' ;;
    F4) say "terraform destroy  (state GitLab da qoladi, lekin boʻsh)" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 miss="" ip1 ip2 h out
  head1 "$id"
  [[ -f "$LAB_DIR/provider.tf" ]] || { bad "$(pick "avval --setup F" "аввал --setup F")"; return 1; }
  case "$id" in
    F1)
      has 'backend[[:space:]]+"http"' || miss+=" backend\"http\""
      has "terraform/state/$STATE_NAME" || miss+=" state/$STATE_NAME"
      [[ "$(vm_state "$VM1")" == yes ]] || miss+=" VM$VM1"
      [[ "$(vm_state "$VM2")" == yes ]] || miss+=" VM$VM2"
      ip1="$(tfo web1_ip)"; ip2="$(tfo web2_ip)"
      is_ip "$ip1" || miss+=" output.web1_ip"
      is_ip "$ip2" || miss+=" output.web2_ip"
      [[ "$(gl_state)" == *proxmox_virtual_environment_vm* ]] || miss+=" GitLab-state"
      if [[ -z "$miss" ]]; then ok "$(pick "2 VM Proxmox da, state GitLab da, IP lar: $ip1, $ip2" "2 VM Proxmox да, state GitLab да, IP лар: $ip1, $ip2")"; rc=0
      else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi ;;
    F2)
      has 'templatefile[[:space:]]*\(' || miss+=" templatefile()"
      ls "$LAB_DIR"/*.tftpl >/dev/null 2>&1 || miss+=" *.tftpl"
      ip1="$(tfo web1_ip)"; ip2="$(tfo web2_ip)"
      if [[ ! -f "$LAB_DIR/inventory.ini" ]]; then miss+=" inventory.ini(apply)"
      else
        grep -q '^\[web\]' "$LAB_DIR/inventory.ini" || miss+=" [web]"
        [[ -n "$ip1" ]] && grep -q "ansible_host=$ip1" "$LAB_DIR/inventory.ini" || miss+=" web1_ip"
        [[ -n "$ip2" ]] && grep -q "ansible_host=$ip2" "$LAB_DIR/inventory.ini" || miss+=" web2_ip"
      fi
      if [[ -n "$miss" ]]; then bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"
      else
        out="$(an ansible web -o -m ping 2>&1)"
        if [[ "$(grep -o 'pong' <<<"$out" | wc -l | tr -d ' ')" == 2 ]]; then ok "$(pick "inventory Terraform dan; ikkala VM: pong" "inventory Terraform дан; иккала VM: pong")"; rc=0
        else bad "$(pick "ping ikkala VM ga oʻtmadi (ssh kalit, IP?)" "ping иккала VM га ўтмади (ssh калит, IP?)")"; fi
      fi ;;
    F3)
      [[ -f "$LAB_DIR/roles/nginx/tasks/main.yml" ]] || miss+=" roles/nginx/tasks"
      ls "$LAB_DIR"/roles/nginx/templates/*.j2 >/dev/null 2>&1 || miss+=" templates/*.j2"
      [[ -f "$LAB_DIR/roles/nginx/handlers/main.yml" ]] || miss+=" handlers"
      [[ -f "$LAB_DIR/site.yml" ]] && grep -Eq 'nginx' "$LAB_DIR/site.yml" || miss+=" site.yml(nginx)"
      if [[ -n "$miss" ]]; then bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; return 1; fi
      out="$(an ansible-playbook site.yml 2>&1)"
      local n0; n0="$(grep -E 'ok=.*changed=0 ' <<<"$out" | grep -c 'failed=0')"
      if [[ "$n0" != 2 || "$out" == *"unreachable=1"* ]]; then
        bad "$(pick "playbook: ikkala VM da changed=0 emas (avval bir marta ishga tushiring) yoki xato" "playbook: иккала VM да changed=0 эмас (аввал бир марта ишга туширинг) ёки хато")"; return 1
      fi
      ip1="$(tfo web1_ip)"; ip2="$(tfo web2_ip)"
      local p1 p2
      p1="$(curl -s -m 15 "http://$ip1/" 2>/dev/null)"; p2="$(curl -s -m 15 "http://$ip2/" 2>/dev/null)"
      local h1 h2
      h1="$(awk '/^\[web\]/{f=1;next} /^\[/{f=0} f && NF {print $1}' "$LAB_DIR/inventory.ini" | sed -n 1p)"
      h2="$(awk '/^\[web\]/{f=1;next} /^\[/{f=0} f && NF {print $1}' "$LAB_DIR/inventory.ini" | sed -n 2p)"
      if [[ -n "$h1" && "$p1" == *"$h1"* && -n "$h2" && "$p2" == *"$h2"* ]]; then
        ok "$(pick "nginx ikkala VM da: sahifada $h1 va $h2; changed=0" "nginx иккала VM да: саҳифада $h1 ва $h2; changed=0")"; rc=0
      else bad "$(pick "sahifa ochilmadi yoki inventory nomi ($h1, $h2) sahifada yoq" "саҳифа очилмади ёки inventory номи ($h1, $h2) саҳифада йўқ")"; fi ;;
    F4)
      if [[ "$(gl_code)" != 200 ]]; then bad "$(pick "GitLab da state yoq (F1 bajarilmagan)" "GitLab да state йўқ (F1 бажарилмаган)")"; return 1; fi
      [[ "$(vm_state "$VM1")" == no ]] || miss+=" VM$VM1"
      [[ "$(vm_state "$VM2")" == no ]] || miss+=" VM$VM2"
      [[ "$(gl_state)" != *proxmox_virtual_environment_vm* ]] || miss+=" state-da-VM"
      if [[ -z "$miss" ]]; then ok "$(pick "VM lar oʻchirilgan, state boʻsh" "VM лар ўчирилган, state бўш")"; rc=0
      else bad "$(pick "hali bor:$miss — terraform destroy" "ҳали бор:$miss — terraform destroy")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-F}"; shift ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="F1 F2 F3 F4"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup F | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
