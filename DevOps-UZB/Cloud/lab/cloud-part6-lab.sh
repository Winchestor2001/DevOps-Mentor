#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 6-dars lab — DynamoDB, Secrets Manager, CloudWatch, RDS (D1–D6)
#  Foydalanish:
#    ./cloud-part6-lab.sh --setup D                 muhitni tekshirish (LocalStack + ~/cloud-lab)
#    ./cloud-part6-lab.sh --task D1                 topshiriq matni
#    ./cloud-part6-lab.sh --hint D1                 maslahat
#    ./cloud-part6-lab.sh --check D1 [--target local|aws]
#    ./cloud-part6-lab.sh --check all [--target local|aws]
#    ./cloud-part6-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  D1–D4 — local va aws da tekshiriladi.
#  D5–D6 (RDS, CloudWatch alarm) — faqat --target aws da (LocalStack bepulida yo'q).
#  DIQQAT: RDS yaratish 10–15 daqiqa va pul oladi. Lab tugagach lab-db ni o'chiring:
#    aws rds delete-db-instance --db-instance-identifier lab-db --skip-final-snapshot --delete-automated-backups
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
# AWS CLI "None" qaytarsa — bo'sh qiymat; tab/yangi qator → bo'shliq
nz() { [[ "$1" == "None" ]] && printf '' || printf '%s' "$1" | tr '\t\n' '  ' | sed 's/ *$//'; }

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Cloud · 6-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if [[ "$TARGET" == "local" ]]; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$LS_NAME"; then
      bad "LocalStack ishlamayapti — avval 1-dars labini ishga tushiring: ./cloud-part1-lab.sh --setup C"
      return 1
    fi
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
    warn "D5–D6 (RDS, CloudWatch alarm) LocalStack bepulida yo'q — faqat --target aws da tekshiriladi"
  else
    warn "DIQQAT: haqiqiy AWS — RDS pul oladi va 10–15 daqiqa kutiladi"
  fi
  mkdir -p "$LAB_DIR"
  ok "~/cloud-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    D1) say "$(pick "D1 — DynamoDB table \`lab-orders\`: kalit \`id\` (S), billing PAY_PER_REQUEST." \
                    "D1 — DynamoDB table \`lab-orders\`: калит \`id\` (S), billing PAY_PER_REQUEST.")" ;;
    D2) say "$(pick "D2 — \`lab-orders\` ga \`id=o1\`, \`total=9\` elementini yozing." \
                    "D2 — \`lab-orders\` га \`id=o1\`, \`total=9\` элементини ёзинг.")" ;;
    D3) say "$(pick "D3 — Secret \`lab/db\`: JSON da \`username\` va \`password\` kalitlari bilan." \
                    "D3 — Secret \`lab/db\`: JSON да \`username\` ва \`password\` калитлари билан.")" ;;
    D4) say "$(pick "D4 — Log group \`/lab/app\`: retention 7 kun." \
                    "D4 — Log group \`/lab/app\`: retention 7 кун.")" ;;
    D5) say "$(pick "D5 — (faqat --target aws) RDS PostgreSQL \`lab-db\`: db.t3.micro, public emas." \
                    "D5 — (фақат --target aws) RDS PostgreSQL \`lab-db\`: db.t3.micro, public эмас.")" ;;
    D6) say "$(pick "D6 — (faqat --target aws) \`lab-db\` CPU uchun alarm \`lab-db-cpu\`, chegara 80." \
                    "D6 — (фақат --target aws) \`lab-db\` CPU учун alarm \`lab-db-cpu\`, чегара 80.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    D1) say "aws dynamodb create-table --table-name lab-orders --attribute-definitions AttributeName=id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST" ;;
    D2) say "aws dynamodb put-item --table-name lab-orders --item '{\"id\":{\"S\":\"o1\"},\"total\":{\"N\":\"9\"}}'" ;;
    D3) say "aws secretsmanager create-secret --name lab/db --secret-string '{\"username\":\"app\",\"password\":\"…\"}'" ;;
    D4) say "aws logs create-log-group --log-group-name /lab/app; keyin aws logs put-retention-policy --retention-in-days 7" ;;
    D5) say "$(pick "aws rds create-db-instance --db-instance-identifier lab-db --db-instance-class db.t3.micro --engine postgres --allocated-storage 20 --master-username labadmin --manage-master-user-password --no-publicly-accessible" \
                    "aws rds create-db-instance --db-instance-identifier lab-db --db-instance-class db.t3.micro --engine postgres --allocated-storage 20 --master-username labadmin --manage-master-user-password --no-publicly-accessible")" ;;
    D6) say "aws cloudwatch put-metric-alarm --alarm-name lab-db-cpu --namespace AWS/RDS --metric-name CPUUtilization --dimensions Name=DBInstanceIdentifier,Value=lab-db --statistic Average --period 300 --threshold 80 --comparison-operator GreaterThanThreshold --evaluation-periods 1" ;;
  esac
}

# ---------------------------------------------------------------- checks
only_aws() { # $1 = topshiriq ID; local da o'tkazib yuboriladi
  if [[ "$TARGET" != "aws" ]]; then warn "$(pick "$1 faqat --target aws da tekshiriladi (LocalStack bepulida yo'q) — o'tkazib yuborildi" "$1 фақат --target aws да текширилади (LocalStack бепулида йўқ) — ўтказиб юборилди")"; return 2; fi
  return 0
}

check_one() {
  local id="$1" rc=1
  head1 "$id"
  case "$id" in
    D1)
      local st
      st="$(nz "$(awsl dynamodb describe-table --table-name lab-orders \
        --query '[Table.TableStatus,Table.KeySchema[0].AttributeName,Table.BillingModeSummary.BillingMode]' --output text 2>/dev/null)")"
      if [[ "$st" == "ACTIVE id PAY_PER_REQUEST" ]]; then ok "$(pick "lab-orders: ACTIVE, kalit id, PAY_PER_REQUEST" "lab-orders: ACTIVE, калит id, PAY_PER_REQUEST")"; rc=0
      else bad "$(pick "lab-orders noto'g'ri yoki yo'q (${st:-yoq})" "lab-orders нотўғри ёки йўқ (${st:-йўқ})")"; fi ;;
    D2)
      local tot
      tot="$(nz "$(awsl dynamodb get-item --table-name lab-orders --key '{"id":{"S":"o1"}}' --query 'Item.total.N' --output text 2>/dev/null)")"
      if [[ "$tot" == "9" ]]; then ok "$(pick "o1 elementi: total = 9" "o1 элементи: total = 9")"; rc=0
      else bad "$(pick "o1 elementi topilmadi yoki total ≠ 9 (${tot:-yoq})" "o1 элементи топилмади ёки total ≠ 9 (${tot:-йўқ})")"; fi ;;
    D3)
      local sec
      sec="$(nz "$(awsl secretsmanager get-secret-value --secret-id lab/db --query SecretString --output text 2>/dev/null)")"
      if [[ "$sec" == *'"username"'* && "$sec" == *'"password"'* ]]; then ok "$(pick "lab/db: username va password kalitlari bor" "lab/db: username ва password калитлари бор")"; rc=0
      else bad "$(pick "lab/db secret yo'q yoki username/password kaliti yo'q" "lab/db secret йўқ ёки username/password калити йўқ")"; fi ;;
    D4)
      local ret
      ret="$(nz "$(awsl logs describe-log-groups --log-group-name-prefix /lab/app \
        --query "logGroups[?logGroupName=='/lab/app'].retentionInDays | [0]" --output text 2>/dev/null)")"
      if [[ "$ret" == "7" ]]; then ok "$(pick "/lab/app: retention 7 kun" "/lab/app: retention 7 кун")"; rc=0
      else bad "$(pick "/lab/app log group yo'q yoki retention 7 emas (${ret:-yoq})" "/lab/app log group йўқ ёки retention 7 эмас (${ret:-йўқ})")"; fi ;;
    D5)
      only_aws D5 || return $?
      local db
      db="$(nz "$(awsl rds describe-db-instances --db-instance-identifier lab-db \
        --query 'DBInstances[0].[Engine,DBInstanceClass,PubliclyAccessible,DBInstanceStatus]' --output text 2>/dev/null)")"
      if [[ "$db" == postgres\ db.t3.micro\ False\ * ]]; then ok "$(pick "lab-db: postgres, db.t3.micro, public emas ($db)" "lab-db: postgres, db.t3.micro, public эмас ($db)")"; rc=0
      else bad "$(pick "lab-db noto'g'ri yoki yo'q (${db:-yoq})" "lab-db нотўғри ёки йўқ (${db:-йўқ})")"; fi ;;
    D6)
      only_aws D6 || return $?
      local al
      al="$(nz "$(awsl cloudwatch describe-alarms --alarm-names lab-db-cpu \
        --query 'MetricAlarms[0].[MetricName,Threshold]' --output text 2>/dev/null)")"
      if [[ "$al" == "CPUUtilization 80"* ]]; then ok "$(pick "lab-db-cpu: CPUUtilization > 80" "lab-db-cpu: CPUUtilization > 80")"; rc=0
      else bad "$(pick "lab-db-cpu alarm yo'q yoki noto'g'ri (${al:-yoq})" "lab-db-cpu alarm йўқ ёки нотўғри (${al:-йўқ})")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-D}"; shift ;;
    --task) ACTION=task; ARG="$2"; shift ;;
    --hint) ACTION=hint; ARG="$2"; shift ;;
    --check) ACTION=check; ARG="${2:-all}"; [[ "$ARG" == --* || -z "$ARG" ]] && ARG=all || shift ;;
    --target) TARGET="$2"; shift ;;
    --lang) LAB_LANG="$2"; shift ;;
    --version) say "$LAB_VERSION"; exit 0 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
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
    failed=0; passed=0; skipped=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="D1 D2 D3 D4 D5 D6"
    for id in $ids; do
      check_one "$id"; rc=$?
      case $rc in
        0) passed=$((passed+1)) ;;
        2) skipped=$((skipped+1)) ;;
        *) failed=$((failed+1)) ;;
      esac
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed, o'tkazib yuborildi=$skipped (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed, ўтказиб юборилди=$skipped (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    if [[ $skipped -gt 0 ]]; then warn "$(pick "Qolganlari o'tdi, lekin $skipped ta tekshiruv bu muhitda sinalmadi" "Қолганлари ўтди, лекин $skipped та текширув бу муҳитда синалмади")"; exit 0; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup D | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
