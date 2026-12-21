#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 6-dars lab — roles, templates, handlers, Vault, Terraform → inventory (A6–A11)
#  Foydalanish:
#    ./ansible-part2-lab.sh --setup A               muhit: ~/ansible-lab (ansible.cfg, .vault_pass)
#    ./ansible-part2-lab.sh --task A6               topshiriq matni
#    ./ansible-part2-lab.sh --hint A6               maslahat
#    ./ansible-part2-lab.sh --check A6
#    ./ansible-part2-lab.sh --check all
#    ./ansible-part2-lab.sh --lang latn|cyrl        topshiriq va maslahat tili (standart: latn)
#  Host — Terraform VM (IP inventory.ini da, 5-dars). A11: inventory ni Terraform yozadi (~/iac-lab/t2).
#  .vault_pass — lab yaratadi, gitga qo'shilmaydi.
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/ansible-lab"
INV="$LAB_DIR/inventory.ini"
VAULT_PASS="$LAB_DIR/.vault_pass"
LAB_LANG="${LAB_LANG:-latn}"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_DIM=""; C_B=""; C_0=""
fi
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

an() { ( cd "$LAB_DIR" && ANSIBLE_CONFIG="$LAB_DIR/ansible.cfg" "$@" ); }
inv_ok() { [[ -f "$INV" ]] && grep -q '^\[web\]' "$INV" && ! grep -q 'CHANGE_ME' "$INV"; }
inv_host() { awk '/^\[web\]/{f=1;next} /^\[/{f=0} f && NF {print $1; exit}' "$INV"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "IaC · 6-dars lab — muhit"
  if ! command -v ansible >/dev/null 2>&1; then bad "ansible topilmadi (Ubuntu: sudo apt install -y ansible; Rocky: sudo dnf install -y ansible-core; macOS: brew install ansible)"; return 1; fi
  if ! command -v ansible-vault >/dev/null 2>&1; then bad "ansible-vault topilmadi (ansible bilan birga keladi)"; return 1; fi
  mkdir -p "$LAB_DIR/group_vars/web"
  cat > "$LAB_DIR/ansible.cfg" <<EOF
[defaults]
inventory = inventory.ini
retry_files_enabled = False
host_key_checking = False
vault_password_file = $VAULT_PASS
EOF
  if [[ ! -f "$VAULT_PASS" ]]; then
    ( umask 077; openssl rand -hex 24 > "$VAULT_PASS" )
    ok "Vault paroli yaratildi: $VAULT_PASS (gitga qoʻshmang)"
  else
    ok "Vault paroli bor"
  fi
  if inv_ok; then ok "inventory.ini tayyor"; else warn "$(pick "inventory.ini da hali CHANGE_ME — VM IP sini yozing (5-dars)" "inventory.ini да ҳали CHANGE_ME — VM IP сини ёзинг (5-дарс)")"; fi
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    A6) say "$(pick "A6 — roles/webapp/: tasks/main.yml, templates/app.conf.j2, handlers/main.yml (+ defaults/main.yml: app_name: fido)." \
                    "A6 — roles/webapp/: tasks/main.yml, templates/app.conf.j2, handlers/main.yml (+ defaults/main.yml: app_name: fido).")" ;;
    A7) say "$(pick "A7 — Shablon serverda /tmp/fido-app.conf ga yozilsin: app=fido, host=<inventory nomi>." \
                    "A7 — Шаблон серверда /tmp/fido-app.conf га ёзилсин: app=fido, host=<inventory номи>.")" ;;
    A8) say "$(pick "A8 — Handler ishga tushsin: serverda /tmp/fido-handler.log bo'lsin (konfiguratsiya oʻzgarganda notify), matni: handler ran." \
                    "A8 — Handler ишга тушсин: серверда /tmp/fido-handler.log бўлсин (конфигурация ўзгарганда notify), матни: handler ran.")" ;;
    A9) say "$(pick "A9 — site.yml da webapp roli chaqirilgan, playbook xatosiz o'tadi." \
                    "A9 — site.yml да webapp роли чақирилган, playbook хатосиз ўтади.")" ;;
    A10) say "$(pick "A10 — group_vars/web/vault.yml shifrlangan: vault_app_secret bor, .vault_pass bilan ochiladi." \
                     "A10 — group_vars/web/vault.yml шифрланган: vault_app_secret бор, .vault_pass билан очилади.")" ;;
    A11) say "$(pick "A11 — Terraform (~/iac-lab/t2) inventory ni oʻzi yozsin: inventory.tftpl + templatefile + local_file → ~/iac-lab/t2/inventory.ini (web va db IP lari); apply, soʻng ansible -i shu fayl web -m ping." \
                     "A11 — Terraform (~/iac-lab/t2) inventory ни ўзи ёзсин: inventory.tftpl + templatefile + local_file → ~/iac-lab/t2/inventory.ini (web ва db IP лари); apply, сўнг ansible -i шу файл web -m ping.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    A6) say "mkdir -p roles/webapp/{tasks,templates,handlers,defaults}  (yoki: ansible-galaxy role init webapp)" ;;
    A7) say "templates/app.conf.j2: app={{ app_name }} / host={{ inventory_hostname }}; tasks: ansible.builtin.template (src, dest)" ;;
    A8) say "tasks: template ... notify: yozuv yangilandi;  handlers/main.yml: - name: yozuv yangilandi  ansible.builtin.copy (dest /tmp/fido-handler.log)" ;;
    A9) say "site.yml: - hosts: web / become: true / roles: [webapp]   →  ansible-playbook site.yml" ;;
    A10) say "plain fayl yozing (vault_app_secret: ...), so'ng: ansible-vault encrypt group_vars/web/vault.yml" ;;
    A11) say 'inventory.tftpl: [web] academy1 ansible_host=${web_ip} ansible_user=ubuntu ... ; main.tf: resource "local_file" "inventory" { filename = "${path.module}/inventory.ini" content = templatefile("${path.module}/inventory.tftpl", { web_ip = ..., db_ip = ... }) }' ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out h
  head1 "$id"
  if [[ "$id" != A11 ]] && ! inv_ok; then bad "$(pick "inventory.ini to'ldirilmagan (CHANGE_ME)" "inventory.ini тўлдирилмаган (CHANGE_ME)")"; return 1; fi
  case "$id" in
    A6)
      if [[ -f "$LAB_DIR/roles/webapp/tasks/main.yml" && -f "$LAB_DIR/roles/webapp/templates/app.conf.j2" && -f "$LAB_DIR/roles/webapp/handlers/main.yml" ]]; then
        ok "$(pick "roles/webapp: tasks, templates, handlers bor" "roles/webapp: tasks, templates, handlers бор")"; rc=0
      else bad "$(pick "roles/webapp da tasks/main.yml, templates/app.conf.j2 yoki handlers/main.yml yoq" "roles/webapp да tasks/main.yml, templates/app.conf.j2 ёки handlers/main.yml йўқ")"; fi ;;
    A7)
      h="$(inv_host)"
      out="$(an ansible web -o -m command -a 'cat /tmp/fido-app.conf' 2>&1)"
      if grep -q 'app=fido' <<<"$out" && grep -q "host=$h" <<<"$out"; then ok "$(pick "/tmp/fido-app.conf: app=fido, host=$h" "/tmp/fido-app.conf: app=fido, host=$h")"; rc=0
      else bad "$(pick "/tmp/fido-app.conf yoq yoki mazmuni notoʻgʻri (app=fido, host=$h kerak)" "/tmp/fido-app.conf йўқ ёки мазмуни нотўғри (app=fido, host=$h керак)")"; fi ;;
    A8)
      out="$(an ansible web -o -m command -a 'cat /tmp/fido-handler.log' 2>&1)"
      if grep -q 'handler ran' <<<"$out"; then ok "$(pick "handler ishga tushgan (/tmp/fido-handler.log)" "handler ишга тушган (/tmp/fido-handler.log)")"; rc=0
      else bad "$(pick "/tmp/fido-handler.log yoq — notify va handler ni tekshiring" "/tmp/fido-handler.log йўқ — notify ва handler ни текширинг")"; fi ;;
    A9)
      if [[ ! -f "$LAB_DIR/site.yml" ]] || ! grep -q 'webapp' "$LAB_DIR/site.yml"; then bad "$(pick "site.yml da webapp roli yoq" "site.yml да webapp роли йўқ")"; return 1; fi
      out="$(an ansible-playbook site.yml 2>&1)"
      if grep -q 'failed=0' <<<"$out" && grep -q 'unreachable=0' <<<"$out" && ! grep -q 'ERROR' <<<"$out"; then ok "$(pick "playbook xatosiz oʻtdi" "playbook хатосиз ўтди")"; rc=0
      else bad "$(pick "playbook xato berdi" "playbook хато берди")"; fi ;;
    A10)
      if [[ ! -f "$LAB_DIR/group_vars/web/vault.yml" ]]; then bad "$(pick "group_vars/web/vault.yml yoq" "group_vars/web/vault.yml йўқ")"; return 1; fi
      if ! head -1 "$LAB_DIR/group_vars/web/vault.yml" | grep -q '^\$ANSIBLE_VAULT'; then bad "$(pick "vault.yml shifrlanmagan (\$ANSIBLE_VAULT yoq)" "vault.yml шифрланмаган (\$ANSIBLE_VAULT йўқ)")"; return 1; fi
      out="$(an ansible-vault view group_vars/web/vault.yml 2>&1)"
      if grep -q 'vault_app_secret:' <<<"$out"; then ok "$(pick "vault.yml shifrlangan, vault_app_secret bor" "vault.yml шифрланган, vault_app_secret бор")"; rc=0
      else bad "$(pick "vault_app_secret topilmadi yoki ochilmadi" "vault_app_secret топилмади ёки очилмади")"; fi ;;
    A11)
      local td="$HOME/iac-lab/t2" gi="$HOME/iac-lab/t2/inventory.ini" miss=""
      grep -Eqs 'templatefile[[:space:]]*\(' "$td"/*.tf || miss+=" templatefile()"
      ls "$td"/*.tftpl >/dev/null 2>&1 || miss+=" *.tftpl"
      grep -Eqs 'resource[[:space:]]+"local_file"' "$td"/*.tf || miss+=" local_file"
      if [[ ! -f "$gi" ]]; then miss+=" inventory.ini(apply)"
      else
        grep -q '^\[web\]' "$gi" || miss+=" [web]"
        grep -Eq 'ansible_host=[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' "$gi" || miss+=" ansible_host=IP"
        ! grep -q 'CHANGE_ME' "$gi" || miss+=" CHANGE_ME"
      fi
      if [[ -n "$miss" ]]; then bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"
      else
        out="$( cd "$LAB_DIR" && ANSIBLE_CONFIG="$LAB_DIR/ansible.cfg" ansible -i "$gi" web -o -m ping 2>&1 )"
        if grep -q 'pong' <<<"$out"; then ok "$(pick "Terraform yozgan inventory ishlaydi (ping: pong)" "Terraform ёзган inventory ишлайди (ping: pong)")"; rc=0
        else bad "$(pick "inventory bor, lekin ping ishlamadi (kalit/IP?)" "inventory бор, лекин ping ишламади (калит/IP?)")"; fi
      fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-A}"; shift ;;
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
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="A6 A7 A8 A9 A10 A11"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: oʻtdi=$passed, oʻtmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar oʻtmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi oʻtdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup A | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
