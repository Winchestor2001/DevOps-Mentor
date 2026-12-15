#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · GitLab · 3-qism — runner va pipeline (G)
#  Foydalanish / Usage:
#    ./gitlab-part3-lab.sh --setup G          muhitni tayyorlash (sir). GitLab VM da; avval 1-qism (A3) bajarilgan boʻlsin
#    ./gitlab-part3-lab.sh --list             topshiriqlar
#    ./gitlab-part3-lab.sh --task G1          topshiriq matni
#    ./gitlab-part3-lab.sh --hint G1          maslahat
#    ./gitlab-part3-lab.sh --check [G1|G|all]
#    ./gitlab-part3-lab.sh --clean            lab obyektlarini oʻchirish (GitLab ning oʻzi va hello repo si qoladi)
#    ./gitlab-part3-lab.sh --kirill ...       kirill yozuvida
#  Skript GitLab VM da ishga tushadi. Tekshiruv GitLab API orqali: skript birinchi marta (sudo gitlab-rails runner)
#  oʻziga faqat oʻqish uchun admin token yaratadi va uni ~/gitlab-lab/.lab3/ da saqlaydi.
# =====================================================================
# shellcheck disable=SC2088,SC2016  # "~" in messages is text; $VARS in single quotes are GitLab syntax
set -uo pipefail

LAB_VERSION="1.0 (2026-11-05)"
LAB_ID="fba-gitlab3"
STATE_DIR="$HOME/.fba-lab"
SC="${FBA_YOZUV:-latn}"
ME="$(id -un)"
PROG="./$(basename "$0")"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_ACC=$'\e[38;5;208m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_DIM=""; C_B=""; C_ACC=""; C_0=""
fi
t() { if [[ "$SC" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B$C_ACC" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }
REASONS=()
why() { REASONS+=("$1"); }
CHK_NOTE=""
note() { CHK_NOTE="$1"; }

TASKS=(G1 G2 G3 G4 G5 G6 G7 G8)
task_text() {
  case "$1" in
    G1) t $'Runner: alohida VM da paket va roʻyxatdan oʻtkazish\nRunner VM ga `gitlab-runner` paketini oʻrnating (repo skripti, `git` va `python3-venv` bilan). `fba/hello` uchun project runner yarating (tegi `shell`) va uni runner VM da `sudo gitlab-runner register` bilan roʻyxatdan oʻtkazing: executor — `shell`. Runner GitLab da «online» boʻlsin. `--check G1` — GitLab VM da.' $'Runner: алоҳида VM да пакет ва рўйхатдан ўтказиш\nRunner VM га `gitlab-runner` пакетини ўрнатинг (repo скрипти, `git` ва `python3-venv` билан). `fba/hello` учун project runner яратинг (теги `shell`) ва уни runner VM да `sudo gitlab-runner register` билан рўйхатдан ўтказинг: executor — `shell`. Runner GitLab да «online» бўлсин. `--check G1` — GitLab VM да.' ;;
    G2) t $'Birinchi haqiqiy pipeline\n`hello` ga `.gitlab-ci.yml` qoʻshing: stage lar `build`, `test`, `deploy`. `build` — `dist/` ga ilovani yigʻadi va artifact qiladi; `test` — `pytest` (`.venv` ichida); `deploy` — hozircha `echo`. `main` dagi pipeline «passed» boʻlsin.' $'Биринчи ҳақиқий pipeline\n`hello` га `.gitlab-ci.yml` қўшинг: stage лар `build`, `test`, `deploy`. `build` — `dist/` га иловани йиғади ва artifact қилади; `test` — `pytest` (`.venv` ичида); `deploy` — ҳозирча `echo`. `main` даги pipeline «passed» бўлсин.' ;;
    G3) t $'Maxfiy oʻzgaruvchi\n`~/gitlab-lab/app_token.txt` dagi qiymatni loyihaga `APP_TOKEN` CI/CD variable qilib qoʻshing: masked va protected. Pipeline dagi bir job tokenning oʻzini emas, uning sha256 summasini chiqarsin. Job logida token ochiq koʻrinmasin.' $'Махфий ўзгарувчи\n`~/gitlab-lab/app_token.txt` даги қийматни лойиҳага `APP_TOKEN` CI/CD variable қилиб қўшинг: masked ва protected. Pipeline даги бир job токеннинг ўзини эмас, унинг sha256 суммасини чиқарсин. Job логида token очиқ кўринмасин.' ;;
    G4) t $'★ Merge request pipeline\nYangi branch da oʻzgarish qiling va MR oching. MR uchun pipeline ishlasin va «passed» boʻlsin, unda `deploy` boʻlmasin. MR ochiq turganda branch ga yana push qiling: yangi MR pipeline boʻlsin, alohida branch pipeline esa yaratilmasin (dublikat yoʻq). `main` va teg pipeline lari avvalgidek ishlayversin.' $'★ Merge request pipeline\nЯнги branch да ўзгариш қилинг ва MR очинг. MR учун pipeline ишласин ва «passed» бўлсин, унда `deploy` бўлмасин. MR очиқ турганда branch га яна push қилинг: янги MR pipeline бўлсин, алоҳида branch pipeline эса яратилмасин (дубликат йўқ). `main` ва тег pipeline лари аввалгидек ишлайверсин.' ;;
    G5) t $'★ Cache\n`test` job dagi `pip install` har safar internetdan yuklamasin: pip cache ni GitLab cache ga saqlang (kaliti `requirements.txt` dan). `main` pipeline ini qayta ishga tushiring — job logida «Successfully extracted cache» chiqishi kerak.' $'★ Cache\n`test` job даги `pip install` ҳар сафар интернетдан юкламасин: pip cache ни GitLab cache га сақланг (калити `requirements.txt` дан). `main` pipeline ини қайта ишга туширинг — job логида «Successfully extracted cache» чиқиши керак.' ;;
    G6) t $'★ Paketni Package Registry ga yuklash\nPipeline `hello` ilovasini `hello.tar.gz` qilib yigʻsin va GitLab Package Registry ga yuklasin: paket nomi `hello`; `main` da — versiya `0.0.0-$CI_COMMIT_SHORT_SHA`, `vX.Y.Z` teg da — `X.Y.Z` («v» siz). `v1.0.0` tegini yarating va push qiling.' $'★ Пакетни Package Registry га юклаш\nPipeline `hello` иловасини `hello.tar.gz` қилиб йиғсин ва GitLab Package Registry га юкласин: пакет номи `hello`; `main` да — версия `0.0.0-$CI_COMMIT_SHORT_SHA`, `vX.Y.Z` тег да — `X.Y.Z` («в» сиз). `v1.0.0` тегини яратинг ва push қилинг.' ;;
    G7) t $'★ Qoʻlda production deploy (SSH + systemd)\nProd VM ni tayyorlang (`deploy` va `hello` foydalanuvchilari, `hello.service`, `sudoers`, CI kaliti) va `SSH_PRIVATE_KEY` (File, protected), `SSH_KNOWN_HOSTS`, `PROD_HOST` variable larini kiriting; `v*` teglarni himoyalang (Settings → Repository → Protected tags). `deploy-prod` job: faqat `vX.Y.Z` teg pipeline ida, faqat qoʻlda (tugma bosilmaguncha pipeline tugallanmasin), `environment: production` (`url` — `http://<prod IP>:8000`); paketni registry dan olib prod VM ga qoʻyadi va `hello` xizmatini qayta ishga tushiradi. `v1.0.0` uchun deploy qiling.' $'★ Қўлда production deploy (SSH + systemd)\nProd VM ни тайёрланг (`deploy` ва `hello` фойдаланувчилари, `hello.service`, `sudoers`, CI калити) ва `SSH_PRIVATE_KEY` (File, protected), `SSH_KNOWN_HOSTS`, `PROD_HOST` variable ларини киритинг; `v*` тегларни ҳимоя қилинг (Settings → Repository → Protected tags). `deploy-prod` job: фақат `vX.Y.Z` тег pipeline ида, фақат қўлда (тугма босилмагунча pipeline тугалланмасин), `environment: production` (`url` — `http://<prod IP>:8000`); пакетни registry дан олиб prod VM га қўяди ва `hello` хизматини қайта ишга туширади. `v1.0.0` учун deploy қилинг.' ;;
    G8) t $'★ Tungi pipeline\n`main` uchun pipeline schedule yarating: har kuni 02:00, vaqt zonasi `Asia/Tashkent`. Schedule pipeline ida faqat `nightly` job (masalan, `pip list --outdated`) va testlar ishlasin — paket yuklash va deploy emas. Schedule ni «Play» bilan bir marta ishga tushiring, pipeline «passed» boʻlsin.' $'★ Тунги pipeline\n`main` учун pipeline schedule яратинг: ҳар куни 02:00, вақт зонаси `Asia/Tashkent`. Schedule pipeline ида фақат `nightly` job (масалан, `pip list --outdated`) ва тестлар ишласин — пакет юклаш ва deploy эмас. Schedule ни «Play» билан бир марта ишга туширинг, pipeline «passed» бўлсин.' ;;
  esac
}
task_hint() {
  case "$1" in
    G1) t $'8-slayd: `script.deb.sh` → `apt install gitlab-runner`. Loyiha → Settings → CI/CD → Runners → New project runner → Tags: `shell` → token `glrt-…`. Runner VM da: `sudo gitlab-runner register --non-interactive --url http://<GitLab IP> --token glrt-… --executor shell`. Avval `curl -sI http://<GitLab IP>/users/sign_in` bilan ulanishni tekshiring. Holat: `systemctl status gitlab-runner`.' $'8-слайд: `script.deb.sh` → `apt install gitlab-runner`. Лойиҳа → Settings → CI/CD → Runners → New project runner → Tags: `shell` → token `glrt-…`. Runner VM да: `sudo gitlab-runner register --non-interactive --url http://<GitLab IP> --token glrt-… --executor shell`. Аввал `curl -sI http://<GitLab IP>/users/sign_in` билан уланишни текширинг. Ҳолат: `systemctl status gitlab-runner`.' ;;
    G2) t $'`default: {tags: [shell]}`. `build`: `mkdir -p dist && cp -r app dist/` + `artifacts: {paths: [dist/], expire_in: 1 week}`. `test`: `python3 -m venv .venv`, `.venv/bin/pip install -r requirements.txt`, `.venv/bin/pytest -q`. Push qiling va Build → Pipelines da kuzating. Job «pending» da qolsa — tag yoki runner (G1).' $'`default: {tags: [shell]}`. `build`: `mkdir -p dist && cp -r app dist/` + `artifacts: {paths: [dist/], expire_in: 1 week}`. `test`: `python3 -m venv .venv`, `.venv/bin/pip install -r requirements.txt`, `.venv/bin/pytest -q`. Push қилинг ва Build → Pipelines да кузатинг. Job «pending» да қолса — tag ёки runner (G1).' ;;
    G3) t $'Settings → CI/CD → Variables → Add variable: Key `APP_TOKEN`, Visibility «Masked», «Protect variable» ✓. Job da: `echo -n "$APP_TOKEN" | sha256sum`. Protected variable faqat protected branch/teg pipeline larida koʻrinadi — `main` protected (standart). Tekshirish: `cat ~/gitlab-lab/app_token.txt | sha256sum` bilan solishtiring.' $'Settings → CI/CD → Variables → Адд variable: Key `APP_TOKEN`, Visibility «Masked», «Protected variable» ✓. Job да: `echo -n "$APP_TOKEN" | sha256sum`. Protected variable фақат protected branch/teg pipeline ларида кўринади — `main` protected (стандарт). Текшириш: `cat ~/gitlab-lab/app_token.txt | sha256sum` билан солиштиринг.' ;;
    G4) t $'2-qism C8 (simulyator): `workflow: rules:` — `$CI_PIPELINE_SOURCE == "merge_request_event"` → pipeline boʻladi; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → boʻladi; `$CI_COMMIT_TAG` → boʻladi. `deploy` ga: `rules: [{if: \'$CI_COMMIT_BRANCH == "main"\'}]`. MR ni avval oching, keyin branch ga yana push qiling.' $'2-қисм C8 (симулятор): `workflow: rules:` — `$CI_PIPELINE_SOURCE == "merge_request_event"` → pipeline бўлади; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → бўлади; `$CI_COMMIT_TAG` → бўлади. `deploy` га: `rules: [{if: \'$CI_COMMIT_BRANCH == "main"\'}]`. MR ни аввал очинг, кейин branch га яна push қилинг.' ;;
    G5) t $'`variables: {PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"}` va `cache: {key: {files: [requirements.txt]}, paths: [.cache/pip]}`. Cache faqat projekt papkasi ichidagi yoʻlni saqlay oladi. Birinchi pipeline cache ni yaratadi («Created cache»), ikkinchisi oladi — Build → Pipelines → Run pipeline (main).' $'`variables: {PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"}` ва `cache: {key: {files: [requirements.txt]}, paths: [.cache/pip]}`. Cache фақат лойиҳа папкаси ичидаги йўлни сақлай олади. Биринчи pipeline cache ни яратади («Created cache»), иккинчиси олади — Build → Pipelines → Run pipeline (main).' ;;
    G6) t $'`stages` ga `package` qoʻshing; `tar czf hello.tar.gz -C dist app`; `curl --fail --header "JOB-TOKEN: $CI_JOB_TOKEN" --upload-file hello.tar.gz "$CI_API_V4_URL/projects/$CI_PROJECT_ID/packages/generic/hello/$VERSION/hello.tar.gz"`. `VERSION=${CI_COMMIT_TAG#v}`, teg boʻlmasa `0.0.0-$CI_COMMIT_SHORT_SHA`. Teg: `git tag v1.0.0 && git push origin v1.0.0`. Tekshirish: Deploy → Package registry.' $'`stages` га `package` қўшинг; `tar czf hello.tar.gz -C dist app`; `curl --fail --header "JOB-TOKEN: $CI_JOB_TOKEN" --upload-file hello.tar.gz "$CI_API_V4_URL/projects/$CI_PROJECT_ID/packages/generic/hello/$VERSION/hello.tar.gz"`. `VERSION=${CI_COMMIT_TAG#v}`, тег бўлмаса `0.0.0-$CI_COMMIT_SHORT_SHA`. Тег: `git tag v1.0.0 && git push origin v1.0.0`. Текшириш: Deploy → Package registry.' ;;
    G7) t $'5–8-slaydlar. `rules: [{if: \'$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/\', when: manual}]` — rules ichidagi `when: manual` da `allow_failure` standarti false. `needs: [package]`; `deploy.sh` repo da; eski `deploy` (echo) job ni `deploy-prod` ga aylantiring. Tegni qayta yaratish: `git tag -d v1.0.0; git push origin :v1.0.0`. Prod VM da: `systemctl status hello`, `journalctl -u hello`.' $'5–8-слайдлар. `rules: [{if: \'$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/\', when: manual}]` — rules ичидаги `when: manual` да `allow_failure` стандарти false. `needs: [package]`; `deploy.sh` repo да; эски `deploy` (echo) job ни `deploy-prod` га айлантиринг. Тегни қайта яратиш: `git tag -d v1.0.0; git push origin :v1.0.0`. Prod VM да: `systemctl status hello`, `journalctl -u hello`.' ;;
    G8) t $'Build → Pipeline schedules → New schedule: Interval `0 2 * * *`, Cron timezone `Asia/Tashkent`, Target branch `main`. `nightly`: `rules: [{if: \'$CI_PIPELINE_SOURCE == "schedule"\'}]`; `package`, `deploy` va `deploy-prod` ga birinchi qoida: `- if: \'$CI_PIPELINE_SOURCE == "schedule"\'` + `when: never`. Schedule qatoridagi ▶ (Play) tugmasi pipeline ni darhol ishga tushiradi.' $'Build → Pipeline schedules → New schedule: Interval Pattern `0 2 * * *`, Cron timezone `Asia/Tashkent`, Target branch `main`. `nightly`: `rules: [{if: \'$CI_PIPELINE_SOURCE == "schedule"\'}]`; `package`, `deploy` ва `deploy-prod` га биринчи қоида: `- if: \'$CI_PIPELINE_SOURCE == "schedule"\'` + `when: never`. Schedule қаторидаги ▶ (Play) тугмаси pipeline ни дарҳол ишга туширади.' ;;
  esac
}

# ================================================================ helpers
GL="$HOME/gitlab-lab"
SD="$GL/stand"
ST="$GL/.lab3"
URL="http://127.0.0.1"   # GitLab VM da (Omnibus nginx, port 80)
PRJ="fba/hello"
PRJE="fba%2Fhello"

st_get() { [[ -f "$ST/state" ]] && sed -n "s/^$1=//p" "$ST/state" | tail -1; return 0; }
st_set() { mkdir -p "$ST"; chmod 700 "$ST"; touch "$ST/state"; chmod 600 "$ST/state"; sed -i "/^$1=/d" "$ST/state"; printf '%s=%s\n' "$1" "$2" >> "$ST/state"; }
pyd() { python3 -I -c "import json,sys
d=json.loads(sys.argv[1])
$2" "$1" 2>/dev/null; }
q() { python3 -I -c "import json,sys; d=json.loads(sys.argv[1]); print($2)" "$1" 2>/dev/null; }

rt() { if [[ $EUID -eq 0 ]]; then "$@"; else sudo "$@"; fi; }   # GitLab VM da root huquqi bilan
need_setup() { [[ -f "$ST/state" ]] || { why "$(t "muhit yoʻq — avval $PROG --setup G" "муҳит йўқ — аввал $PROG --setup G")"; return 1; }; }
gl_up() { [[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$URL/users/sign_in")" == 200 ]]; }

TOKEN=""
api() {  # api PATH → JSON (GET)
  curl -s -m 15 -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4$1"
}
need_api() {
  [[ -d /opt/gitlab ]] || { why "$(t "G1–G8 GitLab VM da tekshiriladi: Omnibus paket topilmadi (/opt/gitlab yoʻq). Skriptni GitLab VM ga yuboring (scp), oʻsha yerda ishga tushiring" "G1–G8 GitLab VM да текширилади: Omnibus пакет топилмади (/opt/gitlab йўқ). Скриптни GitLab VM га юборинг (scp), ўша ерда ишга туширинг")"; return 1; }
  gl_up || { why "$(t "GitLab $URL da javob bermayapti (sudo gitlab-ctl status)" "GitLab $URL да жавоб бермаяпти (sudo gitlab-ctl status)")"; return 1; }
  TOKEN="$(cat "$ST/token" 2>/dev/null)"
  if [[ -n "$TOKEN" && "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4/user")" == 200 ]]; then return 0; fi
  local tok
  rt true 2>/dev/null || { why "$(t "sudo ishlamadi — sudo huquqli foydalanuvchi bilan ishga tushiring" "sudo ишламади — sudo ҳуқуқли фойдаланувчи билан ишга туширинг")"; return 1; }
  say "  ${C_DIM}$(t "tekshiruv tokeni yaratilmoqda (bir marta, ~30 soniya)…" "текширув токени яратилмоқда (бир марта, ~30 сония)…")${C_0}" >&2
  tok="fbalab-$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  rt gitlab-rails runner "t=User.find_by_username('root').personal_access_tokens.create!(scopes: ['read_api','read_repository'], name: 'fba-lab-check', expires_at: 60.days.from_now); t.set_token('$tok'); t.save!" >/dev/null 2>&1 \
    || { why "$(t "tekshiruv tokenini yaratib boʻlmadi (sudo gitlab-rails runner) — GitLab toʻliq ishga tushganini kuting" "текширув токенини яратиб бўлмади (sudo gitlab-rails runner) — GitLab тўлиқ ишга тушганини кутинг")"; return 1; }
  mkdir -p "$ST"; printf '%s' "$tok" > "$ST/token"; chmod 600 "$ST/token"; TOKEN="$tok"
}
PID=""
need_proj() {
  need_api || return 1
  PID="$(q "$(api "/projects/$PRJE")" 'd.get("id","")')"
  [[ -n "$PID" ]] || { why "$(t "$PRJ loyihasi topilmadi (1-qism A3)" "$PRJ лойиҳаси топилмади (1-қисм A3)")"; return 1; }
}
main_sha() { q "$(api "/projects/$PID/repository/branches/main")" 'd["commit"]["id"]'; }
# pipelines PARAMS → JSON roʻyxat
pls() { api "/projects/$PID/pipelines?per_page=50&$1"; }
pl_jobs() { api "/projects/$PID/pipelines/$1/jobs?per_page=100&include_retried=false"; }
trace() { curl -s -m 15 -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4/projects/$PID/jobs/$1/trace"; }
last_ok_main() { q "$(pls 'ref=main&status=success&source=push')" 'd[0]["id"] if d else ""'; }

# ================================================================ CHECKS
chk_G1() {
  need_setup || return
  need_proj || return
  local r id n
  r="$(api "/projects/$PID/runners?type=project_type")"
  n="$(q "$r" 'len(d) if isinstance(d, list) else 0')"
  [[ "${n:-0}" -ge 1 ]] || { why "$(t "$PRJ da project runner yoʻq (Settings → CI/CD → Runners → New project runner)" "$PRJ да project runner йўқ (Settings → CI/CD → Runners → New project runner)")"; return; }
  id="$(q "$r" '[x["id"] for x in d if x.get("status") == "online"][0] if any(x.get("status") == "online" for x in d) else ""')"
  [[ -n "$id" ]] || { why "$(t "runner online emas — runner VM da: systemctl status gitlab-runner, sudo journalctl -u gitlab-runner; url va tarmoq: curl -sI http://<GitLab IP>/users/sign_in" "runner online эмас — runner VM да: systemctl status gitlab-runner, sudo journalctl -u gitlab-runner; url ва тармоқ: curl -sI http://<GitLab IP>/users/sign_in")"; return; }
  [[ "$(q "$(api "/runners/$id")" '"shell" in d.get("tag_list", [])')" == True ]] || why "$(t "runner da «shell» tegi yoʻq" "runner да «shell» теги йўқ")"
}

chk_G2() {
  need_setup || return
  need_proj || return
  local pl j ids id tr
  pl="$(last_ok_main)"
  [[ -n "$pl" ]] || { why "$(t "main da muvaffaqiyatli (passed) pipeline yoʻq" "main да муваффақиятли (passed) pipeline йўқ")"; return; }
  j="$(pl_jobs "$pl")"
  pyd "$j" '
st = {x["stage"] for x in d}
out = []
if not {"build", "test", "deploy"} <= st: out.append("STAGES")
if not any(x["stage"] == "build" and any(a.get("file_type") == "archive" for a in x.get("artifacts", [])) for x in d): out.append("ART")
print(" ".join(out))' > "$ST/g2"
  grep -q STAGES "$ST/g2" && why "$(t "oxirgi passed pipeline da build, test, deploy stage lari yoʻq" "охирги passed pipeline да build, test, deploy stage лари йўқ")"
  grep -q ART "$ST/g2" && why "$(t "build job artifact yaratmagan (artifacts: paths: [dist/])" "build job artifact яратмаган (artifacts: paths: [dist/])")"
  ids="$(q "$j" '" ".join(str(x["id"]) for x in d)')"
  for id in $ids; do
    tr="$(trace "$id")"
    grep -q '"shell" executor' <<<"$tr" || { why "$(t "job $id shell executor da ishlamagan (logda: Preparing the \"shell\" executor boʻlishi kerak)" "job $id shell executor да ишламаган (логда: Preparing the \"shell\" executor бўлиши керак)")"; break; }
  done
  note "pipeline #$pl"
}

chk_G3() {
  need_setup || return
  need_proj || return
  local v tok sha pl ids id tr found=0
  tok="$(cat "$GL/app_token.txt" 2>/dev/null)"
  v="$(api "/projects/$PID/variables/APP_TOKEN")"
  [[ "$(q "$v" 'd.get("key","")')" == APP_TOKEN ]] || { why "$(t "CI/CD variable APP_TOKEN yoʻq (Settings → CI/CD → Variables)" "CI/CD variable APP_TOKEN йўқ (Settings → CI/CD → Variables)")"; return; }
  [[ "$(q "$v" 'd.get("value")')" == "$tok" ]] || why "$(t "APP_TOKEN qiymati ~/gitlab-lab/app_token.txt dagidan farq qiladi" "APP_TOKEN қиймати ~/gitlab-lab/app_token.txt дагидан фарқ қилади")"
  [[ "$(q "$v" 'd.get("masked")')" == True ]] || why "$(t "APP_TOKEN — masked emas" "APP_TOKEN — masked эмас")"
  [[ "$(q "$v" 'd.get("protected")')" == True ]] || why "$(t "APP_TOKEN — protected emas" "APP_TOKEN — protected эмас")"
  sha="$(printf '%s' "$tok" | sha256sum | cut -c1-64)"
  pl="$(last_ok_main)"; [[ -n "$pl" ]] || { why "$(t "main da passed pipeline yoʻq" "main да passed pipeline йўқ")"; return; }
  ids="$(q "$(pl_jobs "$pl")" '" ".join(str(x["id"]) for x in d)')"
  for id in $ids; do
    tr="$(trace "$id")"
    if grep -q "$sha" <<<"$tr"; then found=1; fi
    if grep -qF "$tok" <<<"$tr"; then why "$(t "job $id logida token ochiq koʻrinyapti — masked ishlamagan" "job $id логида token очиқ кўриняпти — masked ишламаган")"; fi
  done
  [[ $found -eq 1 ]] || why "$(t "oxirgi main pipeline ida tokenning sha256 summasini chiqaradigan job yoʻq (echo -n \"\$APP_TOKEN\" | sha256sum)" "охирги main pipeline ида токеннинг sha256 суммасини чиқарадиган job йўқ (echo -n \"\$APP_TOKEN\" | sha256sum)")"
}

chk_G4() {
  need_setup || return
  need_proj || return
  local mr src since pl
  mr="$(api "/projects/$PID/merge_requests?state=all&per_page=20")"
  src="$(q "$mr" 'd[0]["source_branch"] if d else ""')"
  [[ -n "$src" ]] || { why "$(t "merge request yoʻq" "merge request йўқ")"; return; }
  since="$(q "$mr" 'd[0]["created_at"]')"
  pl="$(q "$(pls 'source=merge_request_event&status=success')" 'd[0]["id"] if d else ""')"
  [[ -n "$pl" ]] || { why "$(t "muvaffaqiyatli MR pipeline (merge_request_event) yoʻq — workflow:rules / rules" "муваффақиятли MR pipeline (merge_request_event) йўқ — workflow:rules / rules")"; return; }
  [[ "$(q "$(pl_jobs "$pl")" 'any(x["stage"] == "deploy" for x in d)')" == False ]] || why "$(t "MR pipeline da deploy job bor — deploy faqat main da" "MR pipeline да deploy job бор — deploy фақат main да")"
  [[ "$(q "$(pls "ref=$src&source=push")" "sum(1 for x in d if x['created_at'] > '$since')")" == 0 ]] \
    || why "$(t "MR ochilgandan keyin $src ga push branch pipeline ham yaratgan — dublikat (workflow:rules, \$CI_OPEN_MERGE_REQUESTS)" "MR очилгандан кейин $src га push branch pipeline ҳам яратган — дубликат (workflow:rules, \$CI_OPEN_MERGE_REQUESTS)")"
  [[ "$(q "$(api "/projects/$PID/merge_requests/$(q "$mr" 'd[0]["iid"]')/pipelines")" 'len(d)')" -ge 2 ]] \
    || why "$(t "MR da faqat bitta pipeline — MR ochiq turganda branch ga yana push qiling (dublikat yoʻqligini shunda koʻramiz)" "MR да фақат битта pipeline — MR очиқ турганда branch га яна push қилинг (дубликат йўқлигини шунда кўрамиз)")"
}

chk_G5() {
  need_setup || return
  need_proj || return
  local ids id f=0
  ids="$(q "$(pls 'ref=main&status=success')" '" ".join(str(x["id"]) for x in d[:3])')"
  [[ -n "$ids" ]] || { why "$(t "main da passed pipeline yoʻq" "main да passed pipeline йўқ")"; return; }
  for id in $ids; do
    for j in $(q "$(pl_jobs "$id")" '" ".join(str(x["id"]) for x in d)'); do
      trace "$j" | grep -q 'Successfully extracted cache' && f=1
    done
    [[ $f -eq 1 ]] && break
  done
  [[ $f -eq 1 ]] || why "$(t "oxirgi 3 ta main pipeline ning birorta job ida «Successfully extracted cache» yoʻq — cache: key/paths va pipeline ni ikki marta ishga tushiring" "охирги 3 та main pipeline нинг бирорта job ида «Successfully extracted cache» йўқ — cache: key/paths ва pipeline ни икки марта ишга туширинг")"
}

chk_G6() {
  need_setup || return
  need_proj || return
  local pk vers s pid files
  pk="$(api "/projects/$PID/packages?package_type=generic&package_name=hello&per_page=100")"
  vers=" $(q "$pk" '" ".join(x["version"] for x in d if x.get("name") == "hello")') "
  [[ "$vers" != "  " ]] || { why "$(t "Package Registry da «hello» paketi yoʻq (Deploy → Package registry): package job curl --upload-file bilan yuklasin" "Package Registry да «hello» пакети йўқ (Deploy → Package registry): package job curl --upload-file билан юкласин")"; return; }
  s="$(main_sha)"; s="${s:0:8}"
  [[ "$vers" == *" 0.0.0-$s "* ]] || why "$(t "hello 0.0.0-$s (main ning CI_COMMIT_SHORT_SHA si) paketi yoʻq" "hello 0.0.0-$s (main нинг CI_COMMIT_SHORT_SHA си) пакети йўқ")"
  [[ "$vers" == *" 1.0.0 "* ]] || why "$(t "hello 1.0.0 paketi yoʻq — v1.0.0 teg pipeline i paketni 1.0.0 bilan yuklasin" "hello 1.0.0 пакети йўқ — v1.0.0 тег pipeline и пакетни 1.0.0 билан юкласин")"
  [[ "$vers" == *" v1.0.0 "* ]] && why "$(t "hello v1.0.0 — versiya «v» siz boʻlsin (\${CI_COMMIT_TAG#v})" "hello v1.0.0 — версия «в» сиз бўлсин (\${CI_COMMIT_TAG#v})")"
  [[ -n "$(q "$(api "/projects/$PID/repository/tags/v1.0.0")" 'd.get("name","")')" ]] || why "$(t "GitLab da v1.0.0 tegi yoʻq" "GitLab да v1.0.0 теги йўқ")"
  pid="$(q "$pk" '[x["id"] for x in d if x.get("version") == "1.0.0"][0] if any(x.get("version") == "1.0.0" for x in d) else ""')"
  if [[ -n "$pid" ]]; then
    files="$(api "/projects/$PID/packages/$pid/package_files")"
    [[ "$(q "$files" 'any(f.get("file_name") == "hello.tar.gz" for f in d)')" == True ]] || why "$(t "hello 1.0.0 paketida hello.tar.gz fayli yoʻq" "hello 1.0.0 пакетида hello.tar.gz файли йўқ")"
  fi
}

chk_G7() {
  need_setup || return
  need_proj || return
  local e dep job url h v
  e="$(q "$(api "/projects/$PID/environments?name=production")" 'd[0]["id"] if d else ""')"
  [[ -n "$e" ]] || { why "$(t "production environment yoʻq (environment: production)" "production environment йўқ (environment: production)")"; return; }
  dep="$(api "/projects/$PID/deployments?environment=production&order_by=id&sort=desc&per_page=1")"
  [[ "$(q "$dep" 'd[0]["status"] if d else ""')" == success ]] || { why "$(t "production ga muvaffaqiyatli deploy yoʻq" "production га муваффақиятли deploy йўқ")"; return; }
  [[ "$(q "$dep" 'd[0]["ref"]')" == v1.0.0 ]] || why "$(t "oxirgi production deploy v1.0.0 tegidan emas" "охирги production deploy v1.0.0 тегидан эмас")"
  job="$(q "$dep" 'd[0]["deployable"]["id"]')"
  [[ "$(q "$(api "/projects/$PID/jobs/$job")" 'd.get("allow_failure")')" == False ]] || why "$(t "prod deploy job — allow_failure: false boʻlsin (bosilmaguncha pipeline «passed» boʻlmasin)" "prod deploy job — allow_failure: false бўлсин (босилмагунча pipeline «passed» бўлмасин)")"
  [[ "$(gql_manual "$job")" == True ]] || why "$(t "prod deploy job qoʻlda emas (when: manual)" "prod deploy job қўлда эмас (when: manual)")"
  url="$(q "$(api "/projects/$PID/environments/$e")" 'd.get("external_url") or ""')"
  [[ -n "$url" ]] || { why "$(t "production environment da url yoʻq (environment: url: http://<prod IP>:8000)" "production environment да url йўқ (environment: url: http://<prod IP>:8000)")"; return; }
  h="$(curl -s -m 5 "$url/health")"
  [[ "$h" == ok* ]] || why "$(t "$url/health javob bermayapti — prod VM da: systemctl status hello, journalctl -u hello" "$url/health жавоб бермаяпти — prod VM да: systemctl status hello, journalctl -u hello")"
  v="$(curl -s -m 5 "$url/version")"
  [[ "$v" == 1.0.0* ]] || why "$(t "$url/version = «${v:-—}», kutilgan: 1.0.0 (current symlink va hello.env)" "$url/version = «${v:-—}», кутилган: 1.0.0 (current symlink ва hello.env)")"
}
gql_manual() {
  curl -s -m 15 -H "PRIVATE-TOKEN: $TOKEN" -H 'Content-Type: application/json' "$URL/api/graphql" \
    -d "{\"query\":\"{ project(fullPath: \\\"$PRJ\\\") { job(id: \\\"gid://gitlab/Ci::Build/$1\\\") { manualJob } } }\"}" \
    | q "$(cat)" 'd["data"]["project"]["job"]["manualJob"]'
}

chk_G8() {
  need_setup || return
  need_proj || return
  local s pl
  s="$(api "/projects/$PID/pipeline_schedules")"
  [[ "$(q "$s" 'any(x["active"] and x["ref"] in ("main", "refs/heads/main") for x in d)')" == True ]] || { why "$(t "main uchun faol pipeline schedule yoʻq (Build → Pipeline schedules)" "main учун фаол pipeline schedule йўқ (Build → Pipeline schedules)")"; return; }
  [[ "$(q "$s" '[x for x in d if x["active"]][0]["cron_timezone"]')" == Asia/Tashkent ]] || why "$(t "schedule vaqt zonasi — Asia/Tashkent" "schedule вақт зонаси — Asia/Tashkent")"
  pl="$(q "$(pls 'source=schedule&status=success')" 'd[0]["id"] if d else ""')"
  [[ -n "$pl" ]] || { why "$(t "schedule dan ishga tushgan passed pipeline yoʻq (schedule ni «Play» bilan sinang)" "schedule дан ишга тушган passed pipeline йўқ (schedule ни «Play» билан синанг)")"; return; }
  pyd "$(pl_jobs "$pl")" '
n = {x["name"] for x in d}
print(("" if "nightly" in n else "NO_NIGHTLY ") + ("DEPLOY" if (any(x["stage"] == "deploy" for x in d) or "package" in n) else ""))' > "$ST/g8"
  grep -q NO_NIGHTLY "$ST/g8" && why "$(t "schedule pipeline ida nightly job yoʻq" "schedule pipeline ида nightly job йўқ")"
  grep -q DEPLOY "$ST/g8" && why "$(t "schedule pipeline ida package yoki deploy job bor — tungi pipeline paket yuklamasin va deploy qilmasin" "schedule pipeline ида package ёки deploy job бор — тунги pipeline пакет юкламасин ва deploy қилмасин")"
}

# ================================================================ SETUP
setup_G() {
  command -v python3 >/dev/null || { bad "$(t "python3 oʻrnatilmagan" "python3 ўрнатилмаган")"; exit 1; }
  command -v curl >/dev/null || { bad "$(t "curl oʻrnatilmagan" "curl ўрнатилмаган")"; exit 1; }
  mkdir -p "$GL" "$ST"; chmod 700 "$ST"; touch "$ST/state"
  REASONS=()
  if ! need_proj; then
    bad "$(t "GitLab VM va fba/hello loyihasi kerak — avval 1-qism lab (A3)" "GitLab VM ва fba/hello лойиҳаси керак — аввал 1-қисм lab (A3)")"
    local r; for r in "${REASONS[@]}"; do say "      ${C_DIM}→${C_0} $r"; done
    exit 1
  fi
  [[ -f "$GL/app_token.txt" ]] || { printf 'fba_%s\n' "$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" | tr -d '\n' > "$GL/app_token.txt"; chmod 600 "$GL/app_token.txt"; }
  head1 "$(t "GitLab · 3-qism — muhit tayyor" "GitLab · 3-қисм — муҳит тайёр")"
  ok "$(t "GitLab va fba/hello — tayyor (1-qism)" "GitLab ва fba/hello — тайёр (1-қисм)")"
  ok "~/gitlab-lab/app_token.txt — $(t "G3 uchun sir" "G3 учун сир")"
  say "$(t "Keyingi qadam:" "Кейинги қадам:") ${C_B}$PROG --task G1${C_0}"
}

do_clean() {
  rm -rf "$ST" "$GL/app_token.txt"
  ok "$(t "3-qism: app_token.txt va holat fayllari oʻchirildi. GitLab va hello repo si (1-qism) qoldi. Prod VM ni qoʻlda tozalang: sudo systemctl disable --now hello; sudo rm -rf /opt/hello" "3-қисм: app_token.txt ва ҳолат файллари ўчирилди. GitLab ва hello репо си (1-қисм) қолди. Prod VM ни қўлда тозаланг: sudo systemctl disable --now hello; sudo rm -rf /opt/hello")"
}

# ================================================================ RUNNER
valid_id() { local x; for x in "${TASKS[@]}"; do [[ "$x" == "$1" ]] && return 0; done; return 1; }
die_bad_id() { bad "$(t "notoʻgʻri topshiriq raqami" "нотўғри топшириқ рақами"): $1 (G1–G8)"; exit 2; }
do_setup() { case "${1:-}" in G|g) setup_G ;; *) bad "--setup G"; exit 2 ;; esac; }
check_one() {
  local id="$1" title r
  REASONS=(); CHK_NOTE=""
  "chk_$id"
  title="$(task_text "$id" | head -1)"
  if [[ ${#REASONS[@]} -eq 0 ]]; then
    ok "${C_B}$id${C_0}  $title"
    [[ -n "$CHK_NOTE" ]] && say "      ${C_DIM}$CHK_NOTE${C_0}"
    return 0
  fi
  bad "${C_B}$id${C_0}  $title"
  for r in "${REASONS[@]:0:6}"; do say "      ${C_DIM}→${C_0} ${r//$HOME/\~}"; done
  return 1
}
do_check() {
  local sel="${1:-all}" ids_=() id pass=0 total=0 proof
  case "${sel^^}" in
    ALL|G) ids_=("${TASKS[@]}") ;;
    *) valid_id "${sel^^}" || die_bad_id "$sel"; ids_=("${sel^^}") ;;
  esac
  mkdir -p "$ST"
  head1 "$(t "Tekshiruv" "Текширув") · $ME@$(hostname) · $(date '+%F %T')"
  for id in "${ids_[@]}"; do
    total=$((total + 1))
    check_one "$id" && pass=$((pass + 1))
  done
  if [[ ${#ids_[@]} -gt 1 ]]; then
    proof="$(printf '%s|%s|%s|%s|%s' "$ME" "$(hostname)" "$(date +%F)" "$pass/$total" "$LAB_ID" | sha256sum | cut -c1-10)"
    say ""
    say "${C_B}$(t "Natija" "Натижа"): $pass/$total${C_0}   ${C_DIM}$(t "kod" "код"): $proof${C_0}"
    mkdir -p "$STATE_DIR"
    printf '%s %s %s %s/%s %s %s\n' "$(date '+%F %T')" "$ME" "$(hostname)" "$pass" "$total" "$proof" "$LAB_ID" >> "$STATE_DIR/labs.log"
  fi
  [[ $pass -eq $total ]]
}
show_task() { local id="${1^^}"; valid_id "$id" || die_bad_id "$1"; head1 "$id"; task_text "$id"; say ""; say "${C_DIM}$(t "Maslahat:" "Маслаҳат:") $PROG --hint $id   ·   $(t "Tekshirish:" "Текшириш:") $PROG --check $id${C_0}"; }
show_hint() { local id="${1^^}"; valid_id "$id" || die_bad_id "$1"; head1 "$(t "Maslahat" "Маслаҳат") · $id"; task_hint "$id"; say ""; }
list_tasks() {
  head1 "$(t "Topshiriqlar — GitLab · 3-qism" "Топшириқлар — GitLab · 3-қисм")"
  local id
  for id in "${TASKS[@]}"; do printf '  %s%-4s%s %s\n' "$C_B" "$id" "$C_0" "$(task_text "$id" | head -1)"; done
  say ""
  say "${C_DIM}G1–G2 — $(t "runner va birinchi pipeline (GitLab · Dars 4)" "runner ва биринчи pipeline (GitLab · Дарс 4)"); G3–G5 — $(t "variable, MR, cache (GitLab · Dars 5)" "variable, MR, cache (GitLab · Дарс 5)"); G6–G8 — $(t "paket registry, SSH deploy, schedule (GitLab · Dars 6)" "пакет registry, SSH deploy, schedule (GitLab · Дарс 6)"); ★ — $(t "murakkab" "мураккаб")${C_0}"
}
usage() {
  cat <<EOF
${C_B}Fido-Biznes Academy · GitLab · 3-qism lab${C_0}  v$LAB_VERSION

  $PROG --setup G           $(t "muhitni tayyorlash (GitLab VM da; sir)" "муҳитни тайёрлаш (GitLab VM да; сир)")
  $PROG --clean             $(t "3-qism obyektlarini oʻchirish" "3-қисм объектларини ўчириш")
  $PROG --list              $(t "topshiriqlar roʻyxati" "топшириқлар рўйхати")
  $PROG --task G1           $(t "topshiriq matni" "топшириқ матни")
  $PROG --hint G1           $(t "maslahat" "маслаҳат")
  $PROG --check G1          $(t "bitta topshiriqni tekshirish" "битта топшириқни текшириш")
  $PROG --check G|all       $(t "hammasini tekshirish" "ҳаммасини текшириш")
  $PROG --kirill …          $(t "kirill yozuvida (yoki FBA_YOZUV=cyrl)" "кирилл ёзувида (ёки FBA_YOZUV=cyrl)")
EOF
}

ARGS=()
for a in "$@"; do
  case "$a" in
    --kirill|--cyrl|-k) SC=cyrl ;;
    --lotin|--latn) SC=latn ;;
    *) ARGS+=("$a") ;;
  esac
done
set -- "${ARGS[@]+"${ARGS[@]}"}"
case "${1:-}" in
  --setup|setup) do_setup "${2:-}" ;;
  --clean|clean) do_clean ;;
  --list|list) list_tasks ;;
  --task|task) [[ -n "${2:-}" ]] || { usage; exit 2; }; show_task "$2" ;;
  --hint|hint) [[ -n "${2:-}" ]] || { usage; exit 2; }; show_hint "$2" ;;
  --check|check) do_check "${2:-all}" ;;
  ""|-h|--help|help) usage ;;
  *) usage; exit 2 ;;
esac
