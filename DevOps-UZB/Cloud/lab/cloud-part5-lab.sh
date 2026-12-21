#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · Cloud (AWS) · 5-dars lab — ELB, Auto Scaling, Route 53 (L1–L5)
#  Foydalanish:
#    ./cloud-part5-lab.sh --setup L                 muhitni tekshirish (LocalStack + ~/cloud-lab)
#    ./cloud-part5-lab.sh --task L1                 topshiriq matni
#    ./cloud-part5-lab.sh --hint L1                 maslahat
#    ./cloud-part5-lab.sh --check L1 [--target local|aws]
#    ./cloud-part5-lab.sh --check all [--target local|aws]
#    ./cloud-part5-lab.sh --lang latn|cyrl          topshiriq va maslahat tili (standart: latn)
#  L1–L3 (Route 53) — local va aws da tekshiriladi.
#  L4–L5 (ALB, Auto Scaling) — faqat --target aws da (LocalStack bepulida yo'q).
#  --target aws da Route 53 hosted zone haqiqiy AWS da yaratiladi (oylik narx bor) — lab tugagach o'chiring.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-11-26)"
LAB_DIR="$HOME/cloud-lab"
AWS_HOME="$LAB_DIR/aws"
LS_NAME="cloudlab-ls"
LS_URL="http://127.0.0.1:4566"
TARGET="local"
LAB_LANG="${LAB_LANG:-latn}"
ZONE="lab.example.test"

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
  head1 "Cloud · 5-dars lab — muhit ($TARGET)"
  if ! command -v aws >/dev/null 2>&1; then bad "aws CLI topilmadi (macOS: brew install awscli; Linux: saytdagi Cloud 1.8-boʻlim — AWS CLI v2)"; return 1; fi
  if [[ "$TARGET" == "local" ]]; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "$LS_NAME"; then
      bad "LocalStack ishlamayapti — avval 1-dars labini ishga tushiring: ./cloud-part1-lab.sh --setup C"
      return 1
    fi
    curl -sf "$LS_URL/_localstack/health" >/dev/null 2>&1 && ok "LocalStack health: OK" || { bad "LocalStack javob bermayapti ($LS_URL)"; return 1; }
    warn "L4–L5 (ALB, Auto Scaling) LocalStack bepulida yo'q — ular faqat --target aws da tekshiriladi"
  fi
  mkdir -p "$LAB_DIR"
  ok "~/cloud-lab tayyor"
}

# ---------------------------------------------------------------- tasks
task_text() {
  case "$1" in
    L1) say "$(pick "L1 — Hosted zone \`lab.example.test\` yarating." \
                    "L1 — Hosted zone \`lab.example.test\` яратинг.")" ;;
    L2) say "$(pick "L2 — \`www.lab.example.test\` — CNAME, TTL 60, qiymat ALB DNS nomi (\`…elb.amazonaws.com\`)." \
                    "L2 — \`www.lab.example.test\` — CNAME, TTL 60, қиймат ALB DNS номи (\`…elb.amazonaws.com\`).")" ;;
    L3) say "$(pick "L3 — \`www.lab.example.test\` uchun HTTP health check: yo'l \`/health\`, port 80." \
                    "L3 — \`www.lab.example.test\` учун HTTP health check: йўл \`/health\`, port 80.")" ;;
    L4) say "$(pick "L4 — (faqat --target aws) Internal ALB \`lab-alb\` — \`lab-public\` va \`lab-private\` subnetlarida." \
                    "L4 — (фақат --target aws) Internal ALB \`lab-alb\` — \`lab-public\` ва \`lab-private\` subnetларида.")" ;;
    L5) say "$(pick "L5 — (faqat --target aws) Auto Scaling \`lab-asg\`: min 1, max 2, target group \`lab-tg\` ga ulangan." \
                    "L5 — (фақат --target aws) Auto Scaling \`lab-asg\`: min 1, max 2, target group \`lab-tg\` га уланган.")" ;;
    *) say "$(pick "Noma'lum topshiriq: $1" "Номаълум топшириқ: $1")"; return 1 ;;
  esac
}
hint_text() {
  case "$1" in
    L1) say "aws route53 create-hosted-zone --name lab.example.test --caller-reference lab-1" ;;
    L2) say "$(pick "change-batch faylida UPSERT, Name www.lab.example.test., Type CNAME, TTL 60, ResourceRecords: ALB DNS (aws da: aws elbv2 describe-load-balancers)" \
                    "change-batch файлида UPSERT, Name www.lab.example.test., Type CNAME, TTL 60, ResourceRecords: ALB DNS (aws да: aws elbv2 describe-load-balancers)")" ;;
    L3) say "aws route53 create-health-check --caller-reference hc-1 --health-check-config Type=HTTP,FullyQualifiedDomainName=www.lab.example.test,Port=80,ResourcePath=/health" ;;
    L4) say "aws elbv2 create-load-balancer --name lab-alb --scheme internal --subnets <lab-public> <lab-private> --security-groups <lab-sg>" ;;
    L5) say "$(pick "Avval launch template (lab-lt), keyin aws autoscaling create-auto-scaling-group --min-size 1 --max-size 2 --target-group-arns <lab-tg ARN>" \
                    "Аввал launch template (lab-lt), кейин aws autoscaling create-auto-scaling-group --min-size 1 --max-size 2 --target-group-arns <lab-tg ARN>")" ;;
  esac
}

# ---------------------------------------------------------------- checks
zone_id() {
  nz "$(awsl route53 list-hosted-zones-by-name --dns-name "$ZONE" --max-items 1 --query 'HostedZones[0].Id' --output text 2>/dev/null | sed 's#/hostedzone/##')"
}
lb_only_aws() { # L4–L5: local da o'tkazib yuboriladi
  if [[ "$TARGET" != "aws" ]]; then warn "$(pick "$1 faqat --target aws da tekshiriladi (LocalStack bepulida ELB/Auto Scaling yo'q) — o'tkazib yuborildi" "$1 фақат --target aws да текширилади (LocalStack бепулида ELB/Auto Scaling йўқ) — ўтказиб юборилди")"; return 2; fi
  return 0
}

check_one() {
  local id="$1" rc=1 z
  head1 "$id"
  case "$id" in
    L1)
      z="$(zone_id)"
      if [[ -n "$z" ]]; then ok "$(pick "hosted zone $ZONE: $z" "hosted zone $ZONE: $z")"; rc=0
      else bad "$(pick "hosted zone $ZONE topilmadi" "hosted zone $ZONE топилмади")"; fi ;;
    L2)
      z="$(zone_id)"
      if [[ -z "$z" ]]; then bad "$(pick "avval L1: hosted zone yo'q" "аввал L1: hosted zone йўқ")"; return 1; fi
      local rec
      rec="$(nz "$(awsl route53 list-resource-record-sets --hosted-zone-id "$z" \
        --query "ResourceRecordSets[?Name=='www.lab.example.test.' && Type=='CNAME'].[TTL,ResourceRecords[0].Value] | [0]" --output text 2>/dev/null | tr '\t' ' ')")"
      if [[ "$rec" == "60 "*".elb.amazonaws.com" ]]; then ok "$(pick "www CNAME → ${rec#60 }, TTL 60" "www CNAME → ${rec#60 }, TTL 60")"; rc=0
      else bad "$(pick "www CNAME (TTL 60, ALB DNS) topilmadi (${rec:-yoq})" "www CNAME (TTL 60, ALB DNS) топилмади (${rec:-йўқ})")"; fi ;;
    L3)
      local hc
      hc="$(nz "$(awsl route53 list-health-checks \
        --query "HealthChecks[?HealthCheckConfig.FullyQualifiedDomainName=='www.lab.example.test' && HealthCheckConfig.ResourcePath=='/health' && HealthCheckConfig.Port==\`80\`].Id | [0]" \
        --output text 2>/dev/null)")"
      if [[ -n "$hc" ]]; then ok "$(pick "health check: www.lab.example.test:80/health" "health check: www.lab.example.test:80/health")"; rc=0
      else bad "$(pick "HTTP health check (www.lab.example.test, /health, 80) topilmadi" "HTTP health check (www.lab.example.test, /health, 80) топилмади")"; fi ;;
    L4)
      lb_only_aws "L4" || return $?
      local lb
      lb="$(nz "$(awsl elbv2 describe-load-balancers --names lab-alb --query 'LoadBalancers[0].[Scheme,length(AvailabilityZones)]' --output text 2>/dev/null | tr '\t' ' ')")"
      if [[ "$lb" == "internal 2" ]]; then ok "$(pick "lab-alb: internal, 2 AZ" "lab-alb: internal, 2 AZ")"; rc=0
      else bad "$(pick "lab-alb internal emas yoki 2 AZ da emas (${lb:-yoq})" "lab-alb internal эмас ёки 2 AZ да эмас (${lb:-йўқ})")"; fi ;;
    L5)
      lb_only_aws "L5" || return $?
      local asg
      asg="$(nz "$(awsl autoscaling describe-auto-scaling-groups --auto-scaling-group-names lab-asg \
        --query 'AutoScalingGroups[0].[MinSize,MaxSize,length(TargetGroupARNs)]' --output text 2>/dev/null | tr '\t' ' ')")"
      if [[ "$asg" == "1 2 1" ]]; then ok "$(pick "lab-asg: min 1, max 2, target group ulangan" "lab-asg: min 1, max 2, target group уланган")"; rc=0
      else bad "$(pick "lab-asg noto'g'ri (min/max/target group: ${asg:-yoq})" "lab-asg нотўғри (min/max/target group: ${asg:-йўқ})")"; fi ;;
    *) bad "noma'lum topshiriq: $id" ;;
  esac
  return $rc
}

# ---------------------------------------------------------------- main
ACTION=""; ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --setup) ACTION=setup; ARG="${2:-L}"; shift ;;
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
    ids="$ARG"; [[ "$ARG" == "all" ]] && ids="L1 L2 L3 L4 L5"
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
  *) say "Foydalanish: $0 --setup L | --task ID | --hint ID | --check ID|all [--target local|aws] [--lang latn|cyrl]"; exit 2 ;;
esac
