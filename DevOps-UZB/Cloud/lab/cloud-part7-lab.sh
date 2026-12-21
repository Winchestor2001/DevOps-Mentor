#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 7-dars lab — SQS, SNS, Lambda (F1–F4)
#  Foydalanish:
#    ./cloud-part7-lab.sh --setup F                 muhitni tekshirish (LocalStack + ~/cloud-lab)
#    ./cloud-part7-lab.sh --task F1                 topshiriq matni
#    ./cloud-part7-lab.sh --hint F1                 maslahat
#    ./cloud-part7-lab.sh --check F1 [--target local|aws]
#    ./cloud-part7-lab.sh --check all [--target local|aws]
#    ./cloud-part7-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  F1–F3 (SQS, SNS) — local va aws da tekshiriladi.
#  F4 (Lambda) — faqat --target aws da (LocalStack da Lambda funksiyasi ishga tushmaydi).
#  ECS va EKS — labga kiritilmagan (LocalStack bepulida yo'q; darsda tanishtirish).
#  Lab tugagach lab-* resurslarni o'chiring (Lambda, SQS, SNS, role).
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
  head1 "Cloud · 7-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if [[ "$TARGET" == "local" ]]; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$LS_NAME"; then
      bad "LocalStack ishlamayapti — avval 1-dars labini ishga tushiring: ./cloud-part1-lab.sh --setup C"
      return 1
    fi
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
    warn "F4 (Lambda) LocalStack da ishga tushmaydi — faqat --target aws da tekshiriladi"
  fi
  mkdir -p "$LAB_DIR"
  ok "~/cloud-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    F1) say "$(pick "F1 — SQS queue \`lab-jobs\` yarating." \
                    "F1 — SQS queue \`lab-jobs\` яратинг.")" ;;
    F2) say "$(pick "F2 — SNS topic \`lab-alerts\` yarating va uni \`lab-jobs\` navbatiga obuna qiling (protocol sqs)." \
                    "F2 — SNS topic \`lab-alerts\` яратинг ва уни \`lab-jobs\` навбатига обуна қилинг (protocol sqs).")" ;;
    F3) say "$(pick "F3 — \`lab-alerts\` ga xabar yuboring: \`lab-jobs\` da kamida 1 ta xabar paydo bo'lsin." \
                    "F3 — \`lab-alerts\` га хабар юборинг: \`lab-jobs\` да камида 1 та хабар пайдо бўлсин.")" ;;
    F4) say "$(pick "F4 — (faqat --target aws) Lambda \`lab-fn\` (python3.12) yarating; execution role bilan." \
                    "F4 — (фақат --target aws) Lambda \`lab-fn\` (python3.12) яратинг; execution role билан.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    F1) say "aws sqs create-queue --queue-name lab-jobs" ;;
    F2) say "aws sns create-topic --name lab-alerts; keyin aws sns subscribe --topic-arn <ARN> --protocol sqs --notification-endpoint <lab-jobs ARN>" ;;
    F3) say "aws sns publish --topic-arn <lab-alerts ARN> --message \"test\"   (keyin: aws sqs get-queue-attributes ... ApproximateNumberOfMessages)" ;;
    F4) say "$(pick "Avval role yarating (lambda.amazonaws.com trust); keyin aws lambda create-function --function-name lab-fn --runtime python3.12 --role <ROLE_ARN> --handler h.handler --zip-file fileb://h.zip" \
                    "Аввал role яратинг (lambda.amazonaws.com trust); кейин aws lambda create-function --function-name lab-fn --runtime python3.12 --role <ROLE_ARN> --handler h.handler --zip-file fileb://h.zip")" ;;
  esac
}

# ---------------------------------------------------------------- checks
queue_url() { nz "$(awsl sqs get-queue-url --queue-name lab-jobs --query QueueUrl --output text 2>/dev/null)"; }
topic_arn() { nz "$(awsl sns list-topics --query "Topics[?ends_with(TopicArn,':lab-alerts')].TopicArn | [0]" --output text 2>/dev/null)"; }

check_one() {
  local id="$1" rc=1
  head1 "$id"
  case "$id" in
    F1)
      local q; q="$(queue_url)"
      if [[ -n "$q" ]]; then ok "$(pick "queue lab-jobs bor" "queue lab-jobs бор")"; rc=0
      else bad "$(pick "lab-jobs queue topilmadi" "lab-jobs queue топилмади")"; fi ;;
    F2)
      local t q sub
      t="$(topic_arn)"; q="$(queue_url)"
      if [[ -z "$t" ]]; then bad "$(pick "lab-alerts topic topilmadi" "lab-alerts topic топилмади")"; return 1; fi
      if [[ -z "$q" ]]; then bad "$(pick "avval F1: lab-jobs yo'q" "аввал F1: lab-jobs йўқ")"; return 1; fi
      local qarn; qarn="$(nz "$(awsl sqs get-queue-attributes --queue-url "$q" --attribute-names QueueArn --query Attributes.QueueArn --output text 2>/dev/null)")"
      sub="$(nz "$(awsl sns list-subscriptions-by-topic --topic-arn "$t" --query "Subscriptions[?Protocol=='sqs' && Endpoint=='$qarn'].SubscriptionArn | [0]" --output text 2>/dev/null)")"
      if [[ -n "$sub" ]]; then ok "$(pick "lab-alerts → lab-jobs obuna bor" "lab-alerts → lab-jobs обуна бор")"; rc=0
      else bad "$(pick "lab-alerts topic lab-jobs ga obuna emas" "lab-alerts topic lab-jobs га обуна эмас")"; fi ;;
    F3)
      local q n
      q="$(queue_url)"
      if [[ -z "$q" ]]; then bad "$(pick "avval F1: lab-jobs yo'q" "аввал F1: lab-jobs йўқ")"; return 1; fi
      n="$(nz "$(awsl sqs get-queue-attributes --queue-url "$q" --attribute-names ApproximateNumberOfMessages --query Attributes.ApproximateNumberOfMessages --output text 2>/dev/null)")"
      if [[ "${n:-0}" -ge 1 ]] 2>/dev/null; then ok "$(pick "lab-jobs da xabar bor (taxminan: $n)" "lab-jobs да хабар бор (тахминан: $n)")"; rc=0
      else bad "$(pick "lab-jobs bo'sh — SNS dan xabar yetib kelmadi" "lab-jobs бўш — SNS дан хабар етиб келмади")"; fi ;;
    F4)
      if [[ "$TARGET" != "aws" ]]; then warn "$(pick "F4 faqat --target aws da tekshiriladi (LocalStack da Lambda ishga tushmaydi) — o'tkazib yuborildi" "F4 фақат --target aws да текширилади (LocalStack да Lambda ишга тушмайди) — ўтказиб юборилди")"; return 2; fi
      local rt
      rt="$(nz "$(awsl lambda get-function-configuration --function-name lab-fn --query '[Runtime,State]' --output text 2>/dev/null)")"
      if [[ "$rt" == "python3.12 Active" ]]; then ok "$(pick "lab-fn: python3.12, Active" "lab-fn: python3.12, Active")"; rc=0
      else bad "$(pick "lab-fn topilmadi yoki runtime/holat noto'g'ri (${rt:-yoq})" "lab-fn топилмади ёки runtime/ҳолат нотўғри (${rt:-йўқ})")"; fi ;;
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
    failed=0; passed=0; skipped=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="F1 F2 F3 F4"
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
  *) say "Foydalanish: $0 --setup F | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
