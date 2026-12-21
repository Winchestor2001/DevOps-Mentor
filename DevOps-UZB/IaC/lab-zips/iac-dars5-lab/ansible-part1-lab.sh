#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · 5-dars lab — Ansible asoslari (A1–A5)
#  Foydalanish:
#    ./ansible-part1-lab.sh --setup A               muhit: ~/ansible-lab (ansible.cfg, inventory.ini shablon)
#    ./ansible-part1-lab.sh --task A1               topshiriq matni
#    ./ansible-part1-lab.sh --hint A1               maslahat
#    ./ansible-part1-lab.sh --check A1
#    ./ansible-part1-lab.sh --check all
#    ./ansible-part1-lab.sh --lang latn|cyrl        topshiriq va maslahat tili (standart: latn)
#  Host: IaC 2-darsda Terraform yaratgan Proxmox VM (web). IP: terraform -chdir=~/iac-lab/t2 output -raw web_ip
#  VM ma'lumoti ~/ansible-lab/inventory.ini ga yoziladi:
#    [web]
#    academy1 ansible_host=<IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
#  Kalit faqat sizning mashinangizda (~/.ssh) — kodga yoki faylga parol yozilmaydi.
# =====================================================================
set -uo pipefail

LAB_VERSION="2.0 (2026-12-10)"
LAB_DIR="$HOME/ansible-lab"
INV="$LAB_DIR/inventory.ini"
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

# ---------------------------------------------------------------- ansible wrapper
an() { ( cd "$LAB_DIR" && ANSIBLE_CONFIG="$LAB_DIR/ansible.cfg" "$@" ); }
inv_ok() { [[ -f "$INV" ]] && grep -q '^\[web\]' "$INV" && ! grep -q 'CHANGE_ME' "$INV"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "IaC · 5-dars lab — muhit"
  if ! command -v ansible >/dev/null 2>&1; then bad "ansible topilmadi (Ubuntu: sudo apt install -y ansible; Rocky: sudo dnf install -y ansible-core; macOS: brew install ansible)"; return 1; fi
  mkdir -p "$LAB_DIR"
  if [[ ! -f "$LAB_DIR/ansible.cfg" ]]; then
    cat > "$LAB_DIR/ansible.cfg" <<EOF
[defaults]
inventory = inventory.ini
retry_files_enabled = False
# Lab uchun: server kalitini birinchi ulanishda avtomatik qabul qilish (ishlab chiqarishda yoqilgan qolsin)
host_key_checking = False
EOF
  fi
  if [[ ! -f "$INV" ]]; then
    cat > "$INV" <<'EOF'
[web]
academy1 ansible_host=CHANGE_ME ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
EOF
    warn "$(pick "inventory.ini shablon yaratildi — ansible_host ga VM ning IP sini yozing: $INV" "inventory.ini шаблон яратилди — ansible_host га VM нинг IP сини ёзинг: $INV")"
  fi
  local ip=""
  command -v terraform >/dev/null 2>&1 && ip="$(terraform -chdir="$HOME/iac-lab/t2" output -raw web_ip 2>/dev/null || true)"
  if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    say "  $(pick "Terraform (Dars 2) web VM IP si:" "Terraform (Дарс 2) web VM IP си:") $ip"
  else
    say "  $(pick "VM IP si: ~/iac-lab/t2 da  terraform output web_ip  (Dars 2 VM i yoʻq boʻlsa — avval Dars 2 apply)" "VM IP си: ~/iac-lab/t2 да  terraform output web_ip  (Дарс 2 VM и йўқ бўлса — аввал Дарс 2 apply)")"
  fi
  if inv_ok; then ok "inventory.ini tayyor"; else warn "$(pick "inventory.ini da hali CHANGE_ME bor" "inventory.ini да ҳали CHANGE_ME бор")"; fi
  ok "ansible: $(ansible --version | head -1)"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    A1) say "$(pick "A1 — inventory.ini da [web] guruhi bor (host — Terraform VM ning IP si), VM ulanadi: \`ansible web -m ping\`." \
                    "A1 — inventory.ini да [web] гуруҳи бор (host — Terraform VM нинг IP си), VM уланади: \`ansible web -m ping\`.")" ;;
    A2) say "$(pick "A2 — Ad-hoc bilan serverda /tmp/fido-a2.txt yaratilsin, matni: salom." \
                    "A2 — Ad-hoc билан серверда /tmp/fido-a2.txt яратилсин, матни: salom.")" ;;
    A3) say "$(pick "A3 — site.yml playbook: /tmp/fido-a3 katalogi file module bilan yaratilsin." \
                    "A3 — site.yml playbook: /tmp/fido-a3 каталоги file module билан яратилсин.")" ;;
    A4) say "$(pick "A4 — site.yml ni ikki marta ishga tushiring: ikkinchisida changed=0." \
                    "A4 — site.yml ни икки марта ишга туширинг: иккинчисида changed=0.")" ;;
    A5) say "$(pick "A5 — site.yml ga copy module qo'shing: /tmp/fido-a5.txt, matni hello-ansible." \
                    "A5 — site.yml га copy module қўшинг: /tmp/fido-a5.txt, матни hello-ansible.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    A1) say "terraform -chdir=~/iac-lab/t2 output -raw web_ip ; ansible web -m ping  →  academy1 | SUCCESS ... \"pong\"" ;;
    A2) say "ansible web -b -m copy -a \"content=salom dest=/tmp/fido-a2.txt\"" ;;
    A3) say "site.yml: - hosts: web / tasks: - ansible.builtin.file: path: /tmp/fido-a3, state: directory" ;;
    A4) say "ansible-playbook site.yml  (birinchi marta changed=1, ikkinchi marta changed=0)" ;;
    A5) say "tasks ichiga: - ansible.builtin.copy: dest: /tmp/fido-a5.txt  content: hello-ansible" ;;
  esac
}

# ---------------------------------------------------------------- checks
check_one() {
  local id="$1" rc=1 out
  head1 "$id"
  if ! inv_ok; then bad "$(pick "inventory.ini to'ldirilmagan (CHANGE_ME) — serverni yozing" "inventory.ini тўлдирилмаган (CHANGE_ME) — серверни ёзинг")"; return 1; fi
  case "$id" in
    A1)
      out="$(an ansible web -o -m ping 2>&1)"
      if grep -q 'pong' <<<"$out"; then ok "$(pick "server ulanadi (ping: pong)" "сервер уланади (ping: pong)")"; rc=0
      else bad "$(pick "ping ishlamadi — inventory yoki kalit/foydalanuvchini tekshiring" "ping ишламади — inventory ёки калит/фойдаланувчини текширинг")"; fi ;;
    A2)
      out="$(an ansible web -o -m command -a 'cat /tmp/fido-a2.txt' 2>&1)"
      if grep -q 'salom' <<<"$out"; then ok "$(pick "/tmp/fido-a2.txt: salom" "/tmp/fido-a2.txt: salom")"; rc=0
      else bad "$(pick "/tmp/fido-a2.txt yoq yoki matn 'salom' emas" "/tmp/fido-a2.txt йўқ ёки матн 'salom' эмас")"; fi ;;
    A3)
      if [[ -f "$LAB_DIR/site.yml" ]] && grep -q '/tmp/fido-a3' "$LAB_DIR/site.yml" && grep -q 'state: directory' "$LAB_DIR/site.yml"; then
        out="$(an ansible web -o -m stat -a 'path=/tmp/fido-a3' 2>&1)"
        if grep -q '"isdir": true' <<<"$out" || grep -q 'isdir.*true' <<<"$out"; then ok "$(pick "site.yml bor, /tmp/fido-a3 katalog" "site.yml бор, /tmp/fido-a3 каталог")"; rc=0
        else bad "$(pick "site.yml bor, lekin /tmp/fido-a3 katalog emas — playbook ni ishga tushiring" "site.yml бор, лекин /tmp/fido-a3 каталог эмас — playbook ни ишга туширинг")"; fi
      else bad "$(pick "site.yml yoq yoki file module (state: directory) topilmadi" "site.yml йўқ ёки file module (state: directory) топилмади")"; fi ;;
    A4)
      if [[ ! -f "$LAB_DIR/site.yml" ]]; then bad "$(pick "site.yml yoq" "site.yml йўқ")"; return 1; fi
      out="$(an ansible-playbook site.yml 2>&1)"
      if grep -q 'changed=0' <<<"$(grep -E 'ok=.*changed=' <<<"$out")" && grep -q 'failed=0' <<<"$out"; then
        ok "$(pick "playbook: changed=0 (idempotent)" "playbook: changed=0 (idempotent)")"; rc=0
      else bad "$(pick "changed=0 emas — playbook qayta ishga tushirilganda o'zgarish bor yoki xato bor (avval bir marta ishga tushiring)" "changed=0 эмас — playbook қайта ишга туширилганда ўзгариш бор ёки хато бор (аввал бир марта ишга туширинг)")"; fi ;;
    A5)
      if [[ ! -f "$LAB_DIR/site.yml" ]] || ! grep -q 'ansible.builtin.copy' "$LAB_DIR/site.yml"; then bad "$(pick "site.yml da ansible.builtin.copy yoq" "site.yml да ansible.builtin.copy йўқ")"; return 1; fi
      out="$(an ansible web -o -m command -a 'cat /tmp/fido-a5.txt' 2>&1)"
      if grep -q 'hello-ansible' <<<"$out"; then ok "$(pick "/tmp/fido-a5.txt: hello-ansible" "/tmp/fido-a5.txt: hello-ansible")"; rc=0
      else bad "$(pick "/tmp/fido-a5.txt yoq yoki matn hello-ansible emas — playbook ni ishga tushiring" "/tmp/fido-a5.txt йўқ ёки матн hello-ansible эмас — playbook ни ишга туширинг")"; fi ;;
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
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="A1 A2 A3 A4 A5"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed" "Натижа: ўтди=$passed, ўтмади=$failed")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup A | --task ID | --hint ID | --check ID|all [--lang latn|cyrl]"; exit 2 ;;
esac
