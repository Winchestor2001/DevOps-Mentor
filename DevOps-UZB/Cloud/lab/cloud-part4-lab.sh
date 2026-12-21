#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 4-dars lab — S3 va snapshot (B1–B5)
#  Foydalanish:
#    ./cloud-part4-lab.sh --setup B                 muhitni tekshirish (LocalStack + ~/cloud-lab)
#    ./cloud-part4-lab.sh --task B1                 topshiriq matni
#    ./cloud-part4-lab.sh --hint B1                 maslahat
#    ./cloud-part4-lab.sh --check B1 [--target local|aws]
#    ./cloud-part4-lab.sh --check all [--target local|aws]
#    ./cloud-part4-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  B5 uchun avval 2-dars E5 (lab-data volume) bajarilgan bo'lishi kerak.
#  AWS Backup LocalStack da yo'q — labga kiritilmagan (darsda tushuncha sifatida).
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
  head1 "Cloud · 4-dars lab — muhit ($TARGET)"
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
    B1) say "$(pick "B1 — Bucket \`lab-reports-<HISOB_ID>\` yarating (nomi yagona boʻlsin)." \
                    "B1 — Bucket \`lab-reports-<HISOB_ID>\` яратинг (номи ягона бўлсин).")" ;;
    B2) say "$(pick "B2 — Shu bucket da versioning yoqilgan (\`Enabled\`)." \
                    "B2 — Шу bucket да versioning ёқилган (\`Enabled\`).")" ;;
    B3) say "$(pick "B3 — \`tmp/\` prefiksli obyektlar 7 kundan keyin oʻchsin (lifecycle, \`Enabled\`)." \
                    "B3 — \`tmp/\` префиксли объектлар 7 кундан кейин ўчсин (lifecycle, \`Enabled\`).")" ;;
    B4) say "$(pick "B4 — Bucket policy: HTTPS boʻlmagan so'rovlar \`Deny\` bo'lsin (\`aws:SecureTransport\`)." \
                    "B4 — Bucket policy: HTTPS бўлмаган сўровлар \`Deny\` бўлсин (\`aws:SecureTransport\`).")" ;;
    B5) say "$(pick "B5 — \`lab-data\` (2-dars E5) volume ning snapshot i \`lab-snap\` nomi bilan." \
                    "B5 — \`lab-data\` (2-дарс E5) volume нинг snapshot и \`lab-snap\` номи билан.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    B1) say "aws s3 mb s3://lab-reports-<HISOB_ID>   (HISOB_ID: aws sts get-caller-identity --query Account --output text)" ;;
    B2) say "aws s3api put-bucket-versioning --bucket <BUCKET> --versioning-configuration Status=Enabled" ;;
    B3) say "$(pick "aws s3api put-bucket-lifecycle-configuration --bucket <BUCKET> --lifecycle-configuration '{\"Rules\":[{\"ID\":\"tmp-expire\",\"Status\":\"Enabled\",\"Filter\":{\"Prefix\":\"tmp/\"},\"Expiration\":{\"Days\":7}}]}'" \
                    "aws s3api put-bucket-lifecycle-configuration --bucket <BUCKET> --lifecycle-configuration '{\"Rules\":[{\"ID\":\"tmp-expire\",\"Status\":\"Enabled\",\"Filter\":{\"Prefix\":\"tmp/\"},\"Expiration\":{\"Days\":7}}]}'")" ;;
    B4) say "$(pick "Policy faylda: Effect Deny, Principal *, Condition Bool aws:SecureTransport false; keyin put-bucket-policy --policy file://…" \
                    "Policy файлда: Effect Deny, Principal *, Condition Bool aws:SecureTransport false; кейин put-bucket-policy --policy file://…")" ;;
    B5) say "aws ec2 create-snapshot --volume-id <lab-data ID> --tag-specifications 'ResourceType=snapshot,Tags=[{Key=Name,Value=lab-snap}]'" ;;
  esac
}

# ---------------------------------------------------------------- checks
bucket_name() { # lab-reports-* bucket nomi
  awsl s3api list-buckets --query 'Buckets[].Name' --output text 2>/dev/null | tr '\t' '\n' | grep '^lab-reports-' | head -1
}

check_one() {
  local id="$1" rc=1 b
  head1 "$id"
  case "$id" in
    B1)
      b="$(bucket_name)"
      if [[ -n "$b" ]]; then ok "$(pick "bucket: $b" "bucket: $b")"; rc=0
      else bad "$(pick "lab-reports-* nomli bucket topilmadi" "lab-reports-* номли bucket топилмади")"; fi ;;
    B2)
      b="$(bucket_name)"
      if [[ -z "$b" ]]; then bad "$(pick "avval B1: bucket yo'q" "аввал B1: bucket йўқ")"; return 1; fi
      local st; st="$(nz "$(awsl s3api get-bucket-versioning --bucket "$b" --query Status --output text 2>/dev/null)")"
      if [[ "$st" == "Enabled" ]]; then ok "$(pick "versioning: Enabled" "versioning: Enabled")"; rc=0
      else bad "$(pick "versioning yoqilmagan (${st:-yoq})" "versioning ёқилмаган (${st:-йўқ})")"; fi ;;
    B3)
      b="$(bucket_name)"
      if [[ -z "$b" ]]; then bad "$(pick "avval B1: bucket yo'q" "аввал B1: bucket йўқ")"; return 1; fi
      local days; days="$(nz "$(awsl s3api get-bucket-lifecycle-configuration --bucket "$b" \
        --query "Rules[?Filter.Prefix=='tmp/' && Status=='Enabled'].Expiration.Days | [0]" --output text 2>/dev/null)")"
      if [[ "$days" == "7" ]]; then ok "$(pick "tmp/ → 7 kun, Enabled" "tmp/ → 7 кун, Enabled")"; rc=0
      else bad "$(pick "tmp/ uchun 7 kunlik lifecycle qoidasi yo'q (${days:-yoq})" "tmp/ учун 7 кунлик lifecycle қоидаси йўқ (${days:-йўқ})")"; fi ;;
    B4)
      b="$(bucket_name)"
      if [[ -z "$b" ]]; then bad "$(pick "avval B1: bucket yo'q" "аввал B1: bucket йўқ")"; return 1; fi
      local pol; pol="$(nz "$(awsl s3api get-bucket-policy --bucket "$b" --query Policy --output text 2>/dev/null)")"
      if [[ "$pol" == *SecureTransport* && "$pol" == *Deny* ]]; then ok "$(pick "policy: HTTPS bo'lmagan so'rovlar Deny" "policy: HTTPS бўлмаган сўровлар Deny")"; rc=0
      else bad "$(pick "SecureTransport Deny qoidasi topilmadi" "SecureTransport Deny қоидаси топилмади")"; fi ;;
    B5)
      local vol snap
      vol="$(nz "$(awsl ec2 describe-volumes --filters Name=tag:Name,Values=lab-data --query 'Volumes[0].VolumeId' --output text 2>/dev/null)")"
      if [[ -z "$vol" ]]; then bad "$(pick "lab-data volume topilmadi (avval 2-dars E5)" "lab-data volume топилмади (аввал 2-дарс E5)")"; return 1; fi
      snap="$(nz "$(awsl ec2 describe-snapshots --filters Name=tag:Name,Values=lab-snap "Name=volume-id,Values=$vol" \
        --query 'Snapshots[0].SnapshotId' --output text 2>/dev/null)")"
      if [[ -n "$snap" ]]; then ok "$(pick "lab-snap: $snap (volume $vol)" "lab-snap: $snap (volume $vol)")"; rc=0
      else bad "$(pick "lab-snap nomli snapshot topilmadi" "lab-snap номли snapshot топилмади")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-B}"; shift ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="B1 B2 B3 B4 B5"
    for id in $ids; do
      if check_one "$id"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --setup B | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
