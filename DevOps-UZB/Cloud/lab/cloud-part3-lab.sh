#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 3-dars lab — VPC (V1–V5)
#  Foydalanish:
#    ./cloud-part3-lab.sh --setup V                 muhitni tekshirish (LocalStack + ~/cloud-lab)
#    ./cloud-part3-lab.sh --task V1                 topshiriq matni
#    ./cloud-part3-lab.sh --hint V1                 maslahat
#    ./cloud-part3-lab.sh --check V1 [--target local|aws]
#    ./cloud-part3-lab.sh --check all [--target local|aws]
#    ./cloud-part3-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  Avval 1-dars labini ishga tushiring: u LocalStack konteyneri va ~/cloud-lab/aws ni yaratadi.
#  NAT gateway haqiqiy AWS da soatlik to'lanadi — lab tugagach o'chiring.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
LAB_DIR="$HOME/cloud-lab"
AWS_HOME="$LAB_DIR/aws"
LS_NAME="cloudlab-ls"
LS_URL="http://127.0.0.1:4566"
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
# AWS CLI "None" qaytarsa — bo'sh qiymat
nz() { [[ "$1" == "None" ]] && printf '' || printf '%s' "$1"; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Cloud · 3-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if [[ "$TARGET" == "local" ]]; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$LS_NAME"; then
      bad "LocalStack ishlamayapti — avval 1-dars labini ishga tushiring: ./cloud-part1-lab.sh --setup C"
      return 1
    fi
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
  fi
  mkdir -p "$LAB_DIR"
  ok "~/cloud-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    V1) say "$(pick "V1 — VPC \`lab-vpc\` — CIDR \`10.0.0.0/16\`." \
                    "V1 — VPC \`lab-vpc\` — CIDR \`10.0.0.0/16\`.")" ;;
    V2) say "$(pick "V2 — Subnetlar: \`lab-public\` (\`10.0.1.0/24\`) va \`lab-private\` (\`10.0.2.0/24\`) — turli AZ larda." \
                    "V2 — Subnetлар: \`lab-public\` (\`10.0.1.0/24\`) ва \`lab-private\` (\`10.0.2.0/24\`) — турли AZ ларда.")" ;;
    V3) say "$(pick "V3 — IGW \`lab-igw\` VPC ga ulansin; \`lab-public-rt\` da \`0.0.0.0/0 → igw\`, subnet \`lab-public\` ga bogʻlansin." \
                    "V3 — IGW \`lab-igw\` VPC га улансин; \`lab-public-rt\` да \`0.0.0.0/0 → igw\`, subnet \`lab-public\` га боғлансин.")" ;;
    V4) say "$(pick "V4 — NAT gateway \`lab-nat\` \`lab-public\` subnetda (EIP bilan). Eslatma: haqiqiy AWS da soatlik to'lanadi." \
                    "V4 — NAT gateway \`lab-nat\` \`lab-public\` subnetда (EIP билан). Эслатма: ҳақиқий AWS да соатлик тўланади.")" ;;
    V5) say "$(pick "V5 — \`lab-private-rt\` da \`0.0.0.0/0 → nat\`, subnet \`lab-private\` ga bogʻlansin." \
                    "V5 — \`lab-private-rt\` да \`0.0.0.0/0 → nat\`, subnet \`lab-private\` га боғлансин.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    V1) say "aws ec2 create-vpc --cidr-block 10.0.0.0/16 --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=lab-vpc}]'" ;;
    V2) say "aws ec2 create-subnet --vpc-id <VPC> --cidr-block 10.0.1.0/24 --availability-zone eu-central-1a (tegni Name=lab-public)" ;;
    V3) say "create-internet-gateway → attach-internet-gateway --vpc-id → create-route-table → create-route --gateway-id igw-… → associate-route-table --subnet-id" ;;
    V4) say "aws ec2 allocate-address --domain vpc; keyin aws ec2 create-nat-gateway --subnet-id <lab-public> --allocation-id <EIP>" ;;
    V5) say "aws ec2 create-route --route-table-id <RT> --destination-cidr-block 0.0.0.0/0 --nat-gateway-id <NAT>" ;;
  esac
}

# ---------------------------------------------------------------- checks
vpc_id() { nz "$(awsl ec2 describe-vpcs --filters Name=tag:Name,Values=lab-vpc --query 'Vpcs[0].VpcId' --output text 2>/dev/null)"; }
subnet_id() { # $1 = vpc, $2 = teg nomi
  nz "$(awsl ec2 describe-subnets --filters "Name=vpc-id,Values=$1" "Name=tag:Name,Values=$2" --query 'Subnets[0].SubnetId' --output text 2>/dev/null)"
}
rt_query() { # $1 = vpc, $2 = rt teg, $3 = JMESPath
  nz "$(awsl ec2 describe-route-tables --filters "Name=vpc-id,Values=$1" "Name=tag:Name,Values=$2" --query "RouteTables[0]$3" --output text 2>/dev/null | tr '\t\n' '  ' | sed 's/ *$//')"
}

check_one() {
  local id="$1" rc=1 vpc
  head1 "$id"
  case "$id" in
    V1)
      local cidr; cidr="$(nz "$(awsl ec2 describe-vpcs --filters Name=tag:Name,Values=lab-vpc --query 'Vpcs[0].CidrBlock' --output text 2>/dev/null)")"
      if [[ "$cidr" == "10.0.0.0/16" ]]; then ok "$(pick "lab-vpc: 10.0.0.0/16" "lab-vpc: 10.0.0.0/16")"; rc=0
      else bad "$(pick "lab-vpc yo'q yoki CIDR noto'g'ri (${cidr:-yoq})" "lab-vpc йўқ ёки CIDR нотўғри (${cidr:-йўқ})")"; fi ;;
    V2)
      vpc="$(vpc_id)"
      if [[ -z "$vpc" ]]; then bad "$(pick "lab-vpc yo'q" "lab-vpc йўқ")"; return 1; fi
      local pub pri pubc pric puba pria
      pub="$(subnet_id "$vpc" lab-public)"; pri="$(subnet_id "$vpc" lab-private)"
      if [[ -z "$pub" || -z "$pri" ]]; then bad "$(pick "lab-public yoki lab-private subnet topilmadi" "lab-public ёки lab-private subnet топилмади")"; return 1; fi
      pubc="$(awsl ec2 describe-subnets --subnet-ids "$pub" --query 'Subnets[0].CidrBlock' --output text 2>/dev/null)"
      pric="$(awsl ec2 describe-subnets --subnet-ids "$pri" --query 'Subnets[0].CidrBlock' --output text 2>/dev/null)"
      puba="$(awsl ec2 describe-subnets --subnet-ids "$pub" --query 'Subnets[0].AvailabilityZone' --output text 2>/dev/null)"
      pria="$(awsl ec2 describe-subnets --subnet-ids "$pri" --query 'Subnets[0].AvailabilityZone' --output text 2>/dev/null)"
      if [[ "$pubc" == "10.0.1.0/24" && "$pric" == "10.0.2.0/24" && "$puba" != "$pria" ]]; then
        ok "$(pick "public 10.0.1.0/24 ($puba), private 10.0.2.0/24 ($pria)" "public 10.0.1.0/24 ($puba), private 10.0.2.0/24 ($pria)")"; rc=0
      else bad "$(pick "subnetlar noto'g'ri: public=$pubc/$puba, private=$pric/$pria" "subnetлар нотўғри: public=$pubc/$puba, private=$pric/$pria")"; fi ;;
    V3)
      vpc="$(vpc_id)"
      if [[ -z "$vpc" ]]; then bad "$(pick "lab-vpc yo'q" "lab-vpc йўқ")"; return 1; fi
      local igw gw pub assoc
      igw="$(nz "$(awsl ec2 describe-internet-gateways --filters "Name=attachment.vpc-id,Values=$vpc" "Name=tag:Name,Values=lab-igw" --query 'InternetGateways[0].InternetGatewayId' --output text 2>/dev/null)")"
      gw="$(rt_query "$vpc" lab-public-rt '.Routes[?DestinationCidrBlock==`0.0.0.0/0`].GatewayId | [0]')"
      pub="$(subnet_id "$vpc" lab-public)"
      assoc="$(rt_query "$vpc" lab-public-rt '.Associations[].SubnetId' )"
      if [[ -z "$igw" ]]; then bad "$(pick "lab-igw VPC ga ulanmagan" "lab-igw VPC га уланмаган")"
      elif [[ "$gw" != "$igw" ]]; then bad "$(pick "lab-public-rt da 0.0.0.0/0 → igw yo'q (gw: ${gw:-yoq})" "lab-public-rt да 0.0.0.0/0 → igw йўқ (gw: ${gw:-йўқ})")"
      elif [[ -z "$pub" || " $assoc " != *" $pub "* ]]; then bad "$(pick "lab-public-rt lab-public subnetga bog'lanmagan" "lab-public-rt lab-public subnetга боғланмаган")"
      else ok "$(pick "IGW ulangan, lab-public-rt → igw, lab-public bog'langan" "IGW уланган, lab-public-rt → igw, lab-public боғланган")"; rc=0; fi ;;
    V4)
      vpc="$(vpc_id)"
      if [[ -z "$vpc" ]]; then bad "$(pick "lab-vpc yo'q" "lab-vpc йўқ")"; return 1; fi
      local pub nsub
      pub="$(subnet_id "$vpc" lab-public)"
      nsub="$(nz "$(awsl ec2 describe-nat-gateways --filter "Name=vpc-id,Values=$vpc" "Name=state,Values=available,pending" --query 'NatGateways[0].SubnetId' --output text 2>/dev/null)")"
      if [[ -n "$nsub" && "$nsub" == "$pub" ]]; then ok "$(pick "lab-public subnetda NAT gateway bor" "lab-public subnetда NAT gateway бор")"; rc=0
      else bad "$(pick "NAT gateway lab-public da topilmadi (subnet: ${nsub:-yoq})" "NAT gateway lab-public да топилмади (subnet: ${nsub:-йўқ})")"; fi ;;
    V5)
      vpc="$(vpc_id)"
      if [[ -z "$vpc" ]]; then bad "$(pick "lab-vpc yo'q" "lab-vpc йўқ")"; return 1; fi
      local priv nat assoc
      priv="$(subnet_id "$vpc" lab-private)"
      nat="$(rt_query "$vpc" lab-private-rt '.Routes[?DestinationCidrBlock==`0.0.0.0/0`].NatGatewayId | [0]')"
      assoc="$(rt_query "$vpc" lab-private-rt '.Associations[].SubnetId')"
      if [[ "$nat" != nat-* ]]; then bad "$(pick "lab-private-rt da 0.0.0.0/0 → nat yo'q" "lab-private-rt да 0.0.0.0/0 → nat йўқ")"
      elif [[ -z "$priv" || " $assoc " != *" $priv "* ]]; then bad "$(pick "lab-private-rt lab-private subnetga bog'lanmagan" "lab-private-rt lab-private subnetга боғланмаган")"
      else ok "$(pick "lab-private-rt → nat, lab-private bog'langan" "lab-private-rt → nat, lab-private боғланган")"; rc=0; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-V}"; shift ;;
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
[[ "$TARGET" == "local" || "$TARGET" == "aws" ]] || { bad "--target local|aws bo'lishi kerak"; exit 2; }
[[ "$LAB_LANG" == "latn" || "$LAB_LANG" == "cyrl" ]] || { bad "--lang latn|cyrl bo'lishi kerak"; exit 2; }
lab_env

case "$ACTION" in
  setup) do_setup ;;
  task) task_text "$ARG" ;;
  hint) hint_text "$ARG" ;;
  check)
    failed=0; passed=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="V1 V2 V3 V4 V5"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup V | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
