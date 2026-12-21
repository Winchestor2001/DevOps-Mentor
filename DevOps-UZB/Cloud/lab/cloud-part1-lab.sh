#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 1-dars lab — IAM va CLI (C1–C5)
#  Foydalanish:
#    ./cloud-part1-lab.sh --setup C                 muhitni tayyorlash (LocalStack + ~/cloud-lab)
#    ./cloud-part1-lab.sh --task C1                 topshiriq matni
#    ./cloud-part1-lab.sh --hint C1                 maslahat
#    ./cloud-part1-lab.sh --check C1 [--target local|aws]
#    ./cloud-part1-lab.sh --check all [--target local|aws]
#    ./cloud-part1-lab.sh --reset                   ~/cloud-lab ni qayta yaratish (LocalStack holati tozalanadi)
#  --lang latn|cyrl: topshiriq va maslahat matni tili (standart: latn; LAB_LANG env ham ishlaydi)
#  --target local (standart): LocalStack (http://127.0.0.1:4566), haqiqiy hisob kerak emas.
#  --target aws: haqiqiy AWS; sizning standart AWS profilingiz ishlatiladi (faqat C4 shu rejimda tekshiriladi).
#  Lab o'z AWS konfiguratsiyasini ~/cloud-lab/aws/ da saqlaydi — ~/.aws ga tegmaydi.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-25)"
LAB_DIR="$HOME/cloud-lab"
AWS_HOME="$LAB_DIR/aws"
LS_NAME="cloudlab-ls"
LS_URL="http://127.0.0.1:4566"
REGION="eu-central-1"
ANS="$LAB_DIR/javoblar1.txt"
TARGET="local"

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

# ---------------------------------------------------------------- AWS wrapper
# Lab konfiguratsiyasi — alohida fayllarda.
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

# ---------------------------------------------------------------- setup
do_setup() {
  head1 "Cloud · 1-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if ! command -v docker >/dev/null 2>&1; then bad "docker topilmadi"; return 1; fi
  mkdir -p "$AWS_HOME" "$LAB_DIR/c5"
  # Lab profili — LocalStack uchun dummy kalitlar (haqiqiy emas)
  cat > "$AWS_HOME/config" <<EOF
[profile fba-lab]
region = $REGION
output = json
EOF
  cat > "$AWS_HOME/credentials" <<EOF
[fba-lab]
aws_access_key_id = test
aws_secret_access_key = test
EOF
  # C5 uchun policy fayli: Resource ichida "*" bor
  cat > "$LAB_DIR/c5/policy.json" <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": ["s3:GetObject", "s3:ListBucket"],
    "Resource": "*"
  }]
}
EOF
  [[ -f "$ANS" ]] || printf 'C1: \nC2: \nC3: \nC4: \nC5: \n' > "$ANS"
  if [[ "$TARGET" == "local" ]]; then
    if docker ps --format '{{.Names}}' | grep -qx "$LS_NAME"; then
      ok "LocalStack konteyneri ishlayapti"
    else
      docker rm -f "$LS_NAME" >/dev/null 2>&1
      docker run -d --name "$LS_NAME" -p 127.0.0.1:4566:4566 localstack/localstack:3.8 >/dev/null \
        && ok "LocalStack ishga tushirildi" || { bad "LocalStack ishga tushmadi"; return 1; }
    fi
    for _ in $(seq 1 60); do
      curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && break
      sleep 2
    done
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
  fi
  ok "~/cloud-lab tayyor. Javoblar: $ANS"
}

# ---------------------------------------------------------------- tasks
# Matn tili: latn (standart) yoki cyrl. --lang yoki LAB_LANG bilan tanlanadi.
LAB_LANG="${LAB_LANG:-latn}"
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

task_text() {
  case "$1" in
    C1) say "$(pick "C1 — Hisob ulanganmi: \`aws sts get-caller-identity\` natijasidagi Account → javoblar faylida C1:" \
                    "C1 — Ҳисоб уланганми: \`aws sts get-caller-identity\` натижасидаги Account → жавоблар файлида C1:")" ;;
    C2) say "$(pick "C2 — Lab profilining default region i $REGION bo'lsin (\`aws configure get region --profile fba-lab\`)." \
                    "C2 — Лаб профилининг default region и $REGION бўлсин (\`aws configure get region --profile fba-lab\`).")" ;;
    C3) say "$(pick "C3 — IAM user \`lab-ali\` yarating va unga \`ReadOnlyAccess\` policy biriktiring." \
                    "C3 — IAM user \`lab-ali\` яратинг ва унга \`ReadOnlyAccess\` policy бириктиринг.")" ;;
    C4) say "$(pick "C4 — (faqat --target aws) Budjet \`lab-budget\` — oylik \$5 chegara." \
                    "C4 — (фақат --target aws) Бюджет \`lab-budget\` — ойлик \$5 чегара.")" ;;
    C5) say "$(pick "C5 — ~/cloud-lab/c5/policy.json ni o'qing: Resource ichida \"*\" bormi? → javoblar faylida C5: ha yoki yoq" \
                    "C5 — ~/cloud-lab/c5/policy.json ни ўқинг: Resource ичида \"*\" борми? → жавоблар файлида C5: ha ёки yoq")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    C1) say "$(pick "aws sts get-caller-identity --profile fba-lab  (lab muhitida --endpoint-url shart emas, skript o'zi qo'yadi)" \
                    "aws sts get-caller-identity --profile fba-lab  (лаб муҳитида --endpoint-url шарт эмас, скрипт ўзи қўяди)")" ;;
    C2) say "aws configure get region --profile fba-lab" ;;
    C3) say "aws iam create-user --user-name lab-ali; aws iam attach-user-policy --user-name lab-ali --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess" ;;
    C4) say "aws budgets create-budget --account-id <ACCOUNT> --budget file://budget.json   (budget.json: BudgetLimit 5 USD, TimeUnit MONTHLY)" ;;
    C5) say "$(pick "Resource qatorini qarang: aniq ARN lar — yo'q; \"*\" — bor." \
                    "Resource қаторига қаранг: аниқ ARN лар — йўқ; \"*\" — бор.")" ;;
  esac
}

# awsl — lab CLI (local yoki aws)
awsl() { lab_env; aws "$@"; }

# ---------------------------------------------------------------- checks
answer_of() { # $1 = C1..C5  → javoblar faylidan qiymat
  sed -n "s/^$1: *//p" "$ANS" 2>/dev/null | head -1 | tr -d '\r' | sed 's/[[:space:]]*$//'
}

check_one() {
  local id="$1" rc=1
  head1 "$id"
  case "$id" in
    C1)
      local acc want
      acc="$(awsl sts get-caller-identity --query Account --output text 2>/dev/null)"
      want="$(answer_of C1)"
      if [[ -z "$acc" ]]; then bad "sts javob bermadi — setup ni ishga tushiring"
      elif [[ "$want" == "$acc" ]]; then ok "Account = $acc"; rc=0
      else bad "javob '$want', kutilgan '$acc' (javoblar: $ANS)"; fi ;;
    C2)
      local reg
      reg="$(AWS_CONFIG_FILE="$AWS_HOME/config" AWS_SHARED_CREDENTIALS_FILE="$AWS_HOME/credentials" aws configure get region --profile fba-lab 2>/dev/null)"
      if [[ "$reg" == "$REGION" ]]; then ok "region = $REGION"; rc=0
      else bad "region = '${reg:-yoq}', kutilgan $REGION"; fi ;;
    C3)
      if [[ "$TARGET" != "local" ]]; then warn "C3 hozircha faqat --target local da tekshiriladi (o'tkazib yuborildi)"; return 2; fi
      if awsl iam list-attached-user-policies --user-name lab-ali --query 'AttachedPolicies[].PolicyName' --output text 2>/dev/null | grep -q ReadOnlyAccess; then
        ok "lab-ali ga ReadOnlyAccess biriktirilgan"; rc=0
      else bad "lab-ali yo'q yoki ReadOnlyAccess biriktirilmagan"; fi ;;
    C4)
      if [[ "$TARGET" != "aws" ]]; then warn "C4 faqat --target aws da tekshiriladi (LocalStack budjetni qo'llab-quvvatlamaydi) — o'tkazib yuborildi"; return 2; fi
      local acct amt
      acct="$(awsl sts get-caller-identity --query Account --output text 2>/dev/null)"
      amt="$(awsl budgets describe-budget --account-id "$acct" --budget-name lab-budget --query 'Budget.BudgetLimit.Amount' --output text 2>/dev/null)"
      if [[ "$amt" == "5"* ]]; then ok "lab-budget: \$$amt"; rc=0
      else bad "lab-budget topilmadi yoki chegara \$5 emas (${amt:-yoq})"; fi ;;
    C5)
      local want ha
      ha="$(grep -c '"Resource": *"\*"' "$LAB_DIR/c5/policy.json" 2>/dev/null)"
      if [[ "$ha" -ge 1 ]]; then want="ha"; else want="yoq"; fi
      if [[ "$(answer_of C5 | tr 'A-Z' 'a-z')" == "$want" ]]; then ok "javob: $want"; rc=0
      else bad "javob noto'g'ri (kutilgan: $want)"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-C}"; shift ;;
    --task) ACTION=task; ARG="$2"; shift ;;
    --hint) ACTION=hint; ARG="$2"; shift ;;
    --check) ACTION=check; ARG="${2:-all}"; [[ "$ARG" == --* || -z "$ARG" ]] && ARG=all || shift ;;
    --reset) ACTION=reset ;;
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
  reset) rm -rf "$LAB_DIR"; say "~/cloud-lab o'chirildi. --setup C bilan qayta yarating."; ;;
  check)
    failed=0; passed=0; skipped=0
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="C1 C2 C3 C4 C5"
    for id in $ids; do
      check_one "$id"; rc=$?
      case $rc in
        0) passed=$((passed+1)) ;;
        2) skipped=$((skipped+1)) ;;
        *) failed=$((failed+1)) ;;
      esac
    done
    say
    say "Natija: o'tdi=$passed, o'tmadi=$failed, o'tkazib yuborildi=$skipped (--target $TARGET)"
    if [[ $failed -gt 0 ]]; then bad "Ba'zi tekshiruvlar o'tmadi"; exit 1; fi
    if [[ $skipped -gt 0 ]]; then warn "Hammasi o'tdi, lekin $skipped ta tekshiruv bu muhitda sinalmadi"; exit 0; fi
    ok "Hammasi o'tdi"; exit 0 ;;
  *) say "Foydalanish: $0 --setup C | --task ID | --hint ID | --check ID|all [--target local|aws] | --reset"; exit 2 ;;
esac
