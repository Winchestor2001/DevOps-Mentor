#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 2-dars lab — EC2 (E1–E5)
#  Foydalanish:
#    ./cloud-part2-lab.sh --setup E                 muhitni tayyorlash (LocalStack + ~/cloud-lab)
#    ./cloud-part2-lab.sh --task E1                 topshiriq matni
#    ./cloud-part2-lab.sh --hint E1                 maslahat
#    ./cloud-part2-lab.sh --check E1 [--target local|aws]
#    ./cloud-part2-lab.sh --check all [--target local|aws]
#    ./cloud-part2-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  Avval 1-dars labini ishga tushiring: u LocalStack konteyneri va ~/cloud-lab/aws ni yaratadi.
#  Lab o'z AWS konfiguratsiyasini ~/cloud-lab/aws/ da saqlaydi — ~/.aws ga tegmaydi.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-25)"
LAB_DIR="$HOME/cloud-lab"
AWS_HOME="$LAB_DIR/aws"
LS_NAME="cloudlab-ls"
LS_URL="http://127.0.0.1:4566"
REGION="eu-central-1"
TARGET="local"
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

# ---------------------------------------------------------------- AWS wrapper
lab_env() {
  export AWS_CONFIG_FILE="$AWS_HOME/config"
  export AWS_SHARED_CREDENTIALS_FILE="$AWS_HOME/credentials"
  if [[ "$TARGET" == "local" ]]; then
    export AWS_PROFILE=fba-lab
    export AWS_ENDPOINT_URL="$LS_URL"
  else
    unset AWS_ENDPOINT_URL
    export AWS_CONFIG_FILE="$HOME/.aws/config"
    export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/credentials"
    unset AWS_PROFILE
  fi
}
awsl() { lab_env; aws "$@"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Cloud · 2-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if [[ "$TARGET" == "local" ]]; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$LS_NAME"; then
      bad "LocalStack ishlamayapti — avval 1-dars labini ishga tushiring: ./cloud-part1-lab.sh --setup C"
      return 1
    fi
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
  fi
  mkdir -p "$LAB_DIR/keys" "$LAB_DIR/e4"
  # E4 uchun user data skripti (lab ichida; sir yo'q)
  cat > "$LAB_DIR/e4/boot.sh" <<'EOF'
#!/bin/bash
echo "salom" > /home/ec2-user/salom.txt
EOF
  ok "~/cloud-lab/keys va ~/cloud-lab/e4 tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    E1) say "$(pick "E1 — Key pair \`lab-key\` yarating. Private key ni \`~/cloud-lab/keys/lab-key.pem\` ga saqlang." \
                    "E1 — Key pair \`lab-key\` яратинг. Private key ни \`~/cloud-lab/keys/lab-key.pem\` га сақланг.")" ;;
    E2) say "$(pick "E2 — Security Group \`lab-sg\`: port 22 faqat \`203.0.113.10/32\` dan ochiq (\`0.0.0.0/0\` emas)." \
                    "E2 — Security Group \`lab-sg\`: port 22 фақат \`203.0.113.10/32\` дан очиқ (\`0.0.0.0/0\` эмас).")" ;;
    E3) say "$(pick "E3 — \`lab-web\` nomli instance ishga tushiring (key: \`lab-key\`, tur: \`t3.micro\`)." \
                    "E3 — \`lab-web\` номли instance ишга туширинг (key: \`lab-key\`, тур: \`t3.micro\`).")" ;;
    E4) say "$(pick "E4 — \`lab-boot\` nomli instance yarating, unga \`~/cloud-lab/e4/boot.sh\` ni user data sifatida bering." \
                    "E4 — \`lab-boot\` номли instance яратинг, унга \`~/cloud-lab/e4/boot.sh\` ни user data сифатида беринг.")" ;;
    E5) say "$(pick "E5 — 1 GiB EBS volume \`lab-data\` yarating va \`lab-web\` ga \`/dev/sdf\` sifatida ulang (bir AZ da)." \
                    "E5 — 1 GiB EBS volume \`lab-data\` яратинг ва \`lab-web\` га \`/dev/sdf\` сифатида уланг (бир AZ да).")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    E1) say "aws ec2 create-key-pair --key-name lab-key --query KeyMaterial --output text > ~/cloud-lab/keys/lab-key.pem" ;;
    E2) say "$(pick "aws ec2 create-security-group --group-name lab-sg --description lab; keyin aws ec2 authorize-security-group-ingress --group-name lab-sg --protocol tcp --port 22 --cidr 203.0.113.10/32" \
                    "aws ec2 create-security-group --group-name lab-sg --description lab; кейин aws ec2 authorize-security-group-ingress --group-name lab-sg --protocol tcp --port 22 --cidr 203.0.113.10/32")" ;;
    E3) say "$(pick "aws ec2 run-instances --image-id <AMI> --instance-type t3.micro --key-name lab-key --security-group-ids <SG> --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lab-web}]'  (AMI: aws ec2 describe-images --owners amazon)" \
                    "aws ec2 run-instances --image-id <AMI> --instance-type t3.micro --key-name lab-key --security-group-ids <SG> --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=lab-web}]'  (AMI: aws ec2 describe-images --owners amazon)")" ;;
    E4) say "aws ec2 run-instances ... --user-data file://\$HOME/cloud-lab/e4/boot.sh  (tegni Name=lab-boot)" ;;
    E5) say "aws ec2 create-volume --availability-zone eu-central-1a --size 1 --tag-specifications ...; keyin aws ec2 attach-volume --volume-id <VOL> --instance-id <ID> --device /dev/sdf" ;;
  esac
}

# ---------------------------------------------------------------- checks
inst_id() { # $1 = teg nomi → ishlab turgan (yoki pending) instance ID
  awsl ec2 describe-instances --filters "Name=tag:Name,Values=$1" "Name=instance-state-name,Values=pending,running" \
    --query 'Reservations[].Instances[].InstanceId' --output text 2>/dev/null | awk '{print $1}'
}

check_one() {
  local id="$1" rc=1
  head1 "$id"
  case "$id" in
    E1)
      local kp
      kp="$(awsl ec2 describe-key-pairs --key-names lab-key --query 'KeyPairs[0].KeyName' --output text 2>/dev/null)"
      if [[ "$kp" == "lab-key" && -s "$LAB_DIR/keys/lab-key.pem" ]]; then ok "$(pick "key pair lab-key va .pem fayl bor" "key pair lab-key ва .pem файл бор")"; rc=0
      else bad "$(pick "key pair yo'q yoki ~/cloud-lab/keys/lab-key.pem bo'sh" "key pair йўқ ёки ~/cloud-lab/keys/lab-key.pem бўш")"; fi ;;
    E2)
      local cidrs
      cidrs="$(awsl ec2 describe-security-groups --filters Name=group-name,Values=lab-sg \
        --query 'SecurityGroups[0].IpPermissions[?ToPort==`22`].IpRanges[].CidrIp' --output text 2>/dev/null)"
      [[ "$cidrs" == "None" ]] && cidrs=""
      if [[ "$cidrs" == "203.0.113.10/32" ]]; then ok "$(pick "lab-sg: port 22 faqat 203.0.113.10/32 dan" "lab-sg: port 22 фақат 203.0.113.10/32 дан")"; rc=0
      elif [[ -z "$cidrs" ]]; then bad "$(pick "lab-sg yo'q yoki port 22 qoidasi yo'q" "lab-sg йўқ ёки port 22 қоидаси йўқ")"
      else bad "$(pick "port 22 manbalari: '$cidrs' (kutilgan: 203.0.113.10/32)" "port 22 манбалари: '$cidrs' (кутилган: 203.0.113.10/32)")"; fi ;;
    E3)
      local key
      key="$(awsl ec2 describe-instances --filters "Name=tag:Name,Values=lab-web" "Name=instance-state-name,Values=pending,running" \
        --query 'Reservations[].Instances[].KeyName' --output text 2>/dev/null | awk '{print $1}')"
      if [[ "$key" == "lab-key" ]]; then ok "$(pick "lab-web ishlayapti, key: lab-key" "lab-web ишлаяпти, key: lab-key")"; rc=0
      else bad "$(pick "lab-web topilmadi yoki key 'lab-key' emas" "lab-web топилмади ёки key 'lab-key' эмас")"; fi ;;
    E4)
      local iid ud
      iid="$(inst_id lab-boot)"
      if [[ -z "$iid" ]]; then bad "$(pick "lab-boot topilmadi" "lab-boot топилмади")"
      else
        ud="$(awsl ec2 describe-instance-attribute --instance-id "$iid" --attribute userData --query UserData.Value --output text 2>/dev/null)"
        if [[ -n "$ud" && "$ud" != "None" ]]; then ok "$(pick "lab-boot da user data bor" "lab-boot да user data бор")"; rc=0
        else bad "$(pick "lab-boot da user data yo'q" "lab-boot да user data йўқ")"; fi
      fi ;;
    E5)
      local vol att web
      vol="$(awsl ec2 describe-volumes --filters Name=tag:Name,Values=lab-data \
        --query 'Volumes[0].[Size,Attachments[0].InstanceId,Attachments[0].Device]' --output text 2>/dev/null)"
      web="$(inst_id lab-web)"
      att="$(awk '{print $2}' <<<"$vol")"; local dev size; size="$(awk '{print $1}' <<<"$vol")"; dev="$(awk '{print $3}' <<<"$vol")"
      if [[ -z "$vol" || "$size" != "1" ]]; then bad "$(pick "lab-data (1 GiB) topilmadi" "lab-data (1 GiB) топилмади")"
      elif [[ -n "$web" && "$att" == "$web" && "$dev" == "/dev/sdf" ]]; then ok "$(pick "lab-data lab-web ga /dev/sdf da ulangan" "lab-data lab-web га /dev/sdf да уланган")"; rc=0
      else bad "$(pick "lab-data ulanmagan yoki noto'g'ri instance/device (kutilgan: lab-web, /dev/sdf)" "lab-data уланмаган ёки нотўғри instance/device (кутилган: lab-web, /dev/sdf)")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-E}"; shift ;;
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
[[ "$TARGET" == "local" || "$TARGET" == "aws" ]] || { bad "--target local|aws bo'lishi kerak"; exit 2; }
[[ "$LAB_LANG" == "latn" || "$LAB_LANG" == "cyrl" ]] || { bad "--lang latn|cyrl bo'lishi kerak"; exit 2; }
lab_env

case "$ACTION" in
  setup) do_setup ;;
  task) task_text "$ARG" ;;
  hint) hint_text "$ARG" ;;
  check)
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="E1 E2 E3 E4 E5"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup E | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
