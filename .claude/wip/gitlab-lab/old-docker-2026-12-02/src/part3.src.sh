#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · GitLab · 3-qism — runner va pipeline (G)
#  Foydalanish / Usage:
#    ./gitlab-part3-lab.sh --setup G          muhitni tayyorlash (registry, sir). Avval 1-qism (A1–A3) bajarilgan boʻlsin
#    ./gitlab-part3-lab.sh --list             topshiriqlar
#    ./gitlab-part3-lab.sh --task G1          topshiriq matni
#    ./gitlab-part3-lab.sh --hint G1          maslahat
#    ./gitlab-part3-lab.sh --check [G1|G|all]
#    ./gitlab-part3-lab.sh --clean            lab obyektlarini oʻchirish (GitLab ning oʻzi va volume lari qoladi)
#    ./gitlab-part3-lab.sh --kirill ...       kirill yozuvida
#  Tekshiruv GitLab API orqali: skript birinchi marta GitLab konteyneri ichida (gitlab-rails runner)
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
    G1) t $'Runner: compose ga qoʻshish va roʻyxatdan oʻtkazish\n`~/gitlab-lab/stand/compose.yaml` ga ikkinchi servis qoʻshing: `gitlab-runner` (`gitlab/gitlab-runner:alpine-v19.5.2` — versiya aniq, `latest` emas), volume lar: `/var/run/docker.sock` va `/etc/gitlab-runner`. `docker compose up -d`. Keyin `fba/hello` uchun project runner yarating (tegi `docker`) va uni konteynerda roʻyxatdan oʻtkazing: executor — `docker`, standart image — `alpine:3.20`. Runner GitLab da «online» boʻlsin. Job konteynerlari GitLab ga ulana olishi kerak (ichki manzil `gitlab:8929`, `clone_url`).' $'Runner: compose га қўшиш ва рўйхатдан ўтказиш\n`~/gitlab-lab/stand/compose.yaml` га иккинчи сервис қўшинг: `gitlab-runner` (`gitlab/gitlab-runner:alpine-v19.5.2` — версия аниқ, `latest` эмас), volume лар: `/var/run/docker.sock` ва `/etc/gitlab-runner`. `docker compose up -d`. Кейин `fba/hello` учун project runner яратинг (теги `docker`) ва уни контейнерда рўйхатдан ўтказинг: executor — `docker`, стандарт image — `alpine:3.20`. Runner GitLab да «online» бўлсин. Job контейнерлари GitLab га уланиши керак (ички манзил `gitlab:8929`, `clone_url`).' ;;
    G2) t $'Birinchi haqiqiy pipeline\n`hello` ga `.gitlab-ci.yml` qoʻshing: stage lar `build`, `test`, `deploy`. `build` — `dist/` ga ilovani yigʻadi va artifact qiladi; `test` — `pytest`; `deploy` — hozircha `echo`. `main` dagi pipeline «passed» boʻlsin.' $'Биринчи ҳақиқий pipeline\n`hello` га `.gitlab-ci.yml` қўшинг: stage лар `build`, `test`, `deploy`. `build` — `dist/` га иловани йиғади ва artifact қилади; `test` — `pytest`; `deploy` — ҳозирча `echo`. `main` даги pipeline «passed» бўлсин.' ;;
    G3) t $'Maxfiy oʻzgaruvchi\n`~/gitlab-lab/app_token.txt` dagi qiymatni loyihaga `APP_TOKEN` CI/CD variable qilib qoʻshing: masked va protected. Pipeline dagi bir job tokenning oʻzini emas, uning sha256 summasini chiqarsin. Job logida token ochiq koʻrinmasin.' $'Махфий ўзгарувчи\n`~/gitlab-lab/app_token.txt` даги қийматни лойиҳага `APP_TOKEN` CI/CD variable қилиб қўшинг: masked ва protected. Pipeline даги бир job токеннинг ўзини эмас, унинг sha256 суммасини чиқарсин. Job логида token очиқ кўринмасин.' ;;
    G4) t $'★ Merge request pipeline\nYangi branch da oʻzgarish qiling va MR oching. MR uchun pipeline ishlasin va «passed» boʻlsin, unda `deploy` boʻlmasin. MR ochiq turganda branch ga yana push qiling: yangi MR pipeline boʻlsin, alohida branch pipeline esa yaratilmasin (dublikat yoʻq). `main` va teg pipeline lari avvalgidek ishlayversin.' $'★ Merge request pipeline\nЯнги branch да ўзгариш қилинг ва MR очинг. MR учун pipeline ишласин ва «passed» бўлсин, унда `deploy` бўлмасин. MR очиқ турганда branch га яна push қилинг: янги MR pipeline бўлсин, алоҳида branch pipeline эса яратилмасин (дубликат йўқ). `main` ва тег pipeline лари аввалгидек ишлайверсин.' ;;
    G5) t $'★ Cache\n`test` job dagi `pip install` har safar internetdan yuklamasin: pip cache ni GitLab cache ga saqlang (kaliti `requirements.txt` dan). `main` pipeline ini qayta ishga tushiring — job logida «Successfully extracted cache» chiqishi kerak.' $'★ Cache\n`test` job даги `pip install` ҳар сафар интернетдан юкламасин: pip cache ни GitLab cache га сақланг (калити `requirements.txt` дан). `main` pipeline ини қайта ишга туширинг — job логида «Successfully extracted cache» чиқиши керак.' ;;
    G6) t $'★ Image ni registry ga push qilish\n`--setup G` registry ni `127.0.0.1:5056` da ishga tushirgan. Pipeline `hello` image ini yigʻib push qilsin: `main` da — `127.0.0.1:5056/hello:$CI_COMMIT_SHORT_SHA`, `vX.Y.Z` teg da — `127.0.0.1:5056/hello:X.Y.Z` («v» siz). `v1.0.0` tegini yarating va push qiling.' $'★ Image ни registry га push қилиш\n`--setup G` registry ни `127.0.0.1:5056` да ишга туширган. Pipeline `hello` image ини йиғиб push қилсин: `main` да — `127.0.0.1:5056/hello:$CI_COMMIT_SHORT_SHA`, `vX.Y.Z` тег да — `127.0.0.1:5056/hello:X.Y.Z` («в» сиз). `v1.0.0` тегини яратинг ва push қилинг.' ;;
    G7) t $'★ Qoʻlda production deploy\n`deploy-prod` job: faqat `vX.Y.Z` teg pipeline ida, faqat qoʻlda (tugma bosilmaguncha pipeline tugallanmasin), `environment: production`. U `hello-prod` konteynerini `127.0.0.1:5056/hello:X.Y.Z` dan `8930→8000` port bilan ishga tushiradi. `v1.0.0` uchun deploy qiling.' $'★ Қўлда production deploy\n`deploy-prod` job: фақат `vX.Y.Z` тег pipeline ида, фақат қўлда (тугма босилмагунча pipeline тугалланмасин), `environment: production`. У `hello-prod` контейнерини `127.0.0.1:5056/hello:X.Y.Z` дан `8930→8000` порт билан ишга туширади. `v1.0.0` учун deploy қилинг.' ;;
    G8) t $'★ Tungi pipeline\n`main` uchun pipeline schedule yarating: har kuni 02:00, vaqt zonasi `Asia/Tashkent`. Schedule pipeline ida faqat `nightly` job (masalan, `pip list --outdated`) va testlar ishlasin — deploy va image push emas. Schedule ni «Play» bilan bir marta ishga tushiring, pipeline «passed» boʻlsin.' $'★ Тунги pipeline\n`main` учун pipeline schedule яратинг: ҳар куни 02:00, вақт зонаси `Asia/Tashkent`. Schedule pipeline ида фақат `nightly` job (масалан, `pip list --outdated`) ва тестлар ишласин — deploy ва image push эмас. Schedule ни «Play» билан бир марта ишга туширинг, pipeline «passed» бўлсин.' ;;
  esac
}
task_hint() {
  case "$1" in
    G1) t $'Compose: `gitlab-runner:` → `image: gitlab/gitlab-runner:alpine-v19.5.2`, `restart: unless-stopped`, `volumes: [/var/run/docker.sock:/var/run/docker.sock, runner-config:/etc/gitlab-runner]`, pastda `volumes: {runner-config: {}}`. Loyiha → Settings → CI/CD → Runners → New project runner → Tags: `docker` → token `glrt-…`. Keyin: `docker exec -it <runner> gitlab-runner register --url http://gitlab:8929 --clone-url http://gitlab:8929 --token glrt-… --executor docker --docker-image alpine:3.20 --docker-network-mode <compose_tarmogʻi>`. Tarmoq nomi: `docker network ls` (odatda `stand_default`). `url` — runner konteyneridan GitLab ga yoʻl, `clone_url` va `network_mode` — job konteynerlari uchun.' $'Compose: `gitlab-runner:` → `image: gitlab/gitlab-runner:alpine-v19.5.2`, `restart: unless-stopped`, `volumes: [/var/run/docker.sock:/var/run/docker.sock, runner-config:/etc/gitlab-runner]`, пастда `volumes: {runner-config: {}}`. Лойиҳа → Settings → CI/CD → Runners → New project runner → Tags: `docker` → token `glrt-…`. Кейин: `docker exec -it <runner> gitlab-runner register --url http://gitlab:8929 --clone-url http://gitlab:8929 --token glrt-… --executor docker --docker-image alpine:3.20 --docker-network-mode <compose_tarmogʻi>`. Тармоқ номи: `docker network ls` (одатда `stand_default`). `url` — runner контейнеридан GitLab га йўл, `clone_url` ва `network_mode` — job контейнерлари учун.' ;;
    G2) t $'`default: {image: python:3.12-slim, tags: [docker]}`. `build`: `mkdir -p dist && cp -r app dist/` + `artifacts: {paths: [dist/], expire_in: 1 week}`. `test`: `pip install -r requirements.txt && pytest -q`. Push qiling va Build → Pipelines da kuzating. Job «pending» da qolsa — tag yoki runner (G1).' $'`default: {image: python:3.12-slim, tags: [docker]}`. `build`: `mkdir -p dist && cp -r app dist/` + `artifacts: {paths: [dist/], expire_in: 1 week}`. `test`: `pip install -r requirements.txt && pytest -q`. Push қилинг ва Build → Pipelines да кузатинг. Job «pending» да қолса — tag ёки runner (G1).' ;;
    G3) t $'Settings → CI/CD → Variables → Add variable: Key `APP_TOKEN`, Visibility «Masked», «Protect variable» ✓. Job da: `echo -n "$APP_TOKEN" | sha256sum`. Protected variable faqat protected branch/teg pipeline larida koʻrinadi — `main` protected (standart). Tekshirish: `cat ~/gitlab-lab/app_token.txt | sha256sum` bilan solishtiring.' $'Settings → CI/CD → Variables → Адд variable: Key `APP_TOKEN`, Visibility «Masked», «Protected variable» ✓. Job да: `echo -n "$APP_TOKEN" | sha256sum`. Protected variable фақат protected branch/teg pipeline ларида кўринади — `main` protected (стандарт). Текшириш: `cat ~/gitlab-lab/app_token.txt | sha256sum` билан солиштиринг.' ;;
    G4) t $'2-qism C8 (simulyator): `workflow: rules:` — `$CI_PIPELINE_SOURCE == "merge_request_event"` → pipeline boʻladi; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → boʻladi; `$CI_COMMIT_TAG` → boʻladi. `deploy` ga: `rules: [{if: \'$CI_COMMIT_BRANCH == "main"\'}]`. MR ni avval oching, keyin branch ga yana push qiling.' $'2-қисм C8 (симулятор): `workflow: rules:` — `$CI_PIPELINE_SOURCE == "merge_request_event"` → pipeline бўлади; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → бўлади; `$CI_COMMIT_TAG` → бўлади. `deploy` га: `rules: [{if: \'$CI_COMMIT_BRANCH == "main"\'}]`. MR ни аввал очинг, кейин branch га яна push қилинг.' ;;
    G5) t $'`variables: {PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"}` va `cache: {key: {files: [requirements.txt]}, paths: [.cache/pip]}`. Cache faqat projekt papkasi ichidagi yoʻlni saqlay oladi. Birinchi pipeline cache ni yaratadi («Created cache»), ikkinchisi oladi — Build → Pipelines → Run pipeline (main).' $'`variables: {PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"}` ва `cache: {key: {files: [requirements.txt]}, paths: [.cache/pip]}`. Cache фақат лойиҳа папкаси ичидаги йўлни сақлай олади. Биринчи pipeline cache ни яратади («Created cache»), иккинчиси олади — Build → Pipelines → Run pipeline (main).' ;;
    G6) t $'Job konteyneri host docker iga `docker.sock` orqali ulanadi: runner ning `config.toml` ida `[runners.docker]` → `volumes = ["/cache", "/var/run/docker.sock:/var/run/docker.sock"]` (`docker exec <runner> vi …` yoki register da `--docker-volumes`), keyin `docker restart <runner>`. Job: `image: docker:27-cli`, `docker build -t 127.0.0.1:5056/hello:$TAG . && docker push …`. Teg uchun: `TAG=${CI_COMMIT_TAG#v}`. `127.0.0.1` dagi registry ga docker HTTPS siz ruxsat beradi. Teg: `git tag v1.0.0 && git push origin v1.0.0`.' $'Job контейнери host docker ига `docker.sock` орқали уланади: runner нинг `config.toml` ида `[runners.docker]` → `volumes = ["/cache", "/var/run/docker.sock:/var/run/docker.sock"]` (`docker exec <runner> vi …` ёки register да `--docker-volumes`), кейин `docker restart <runner>`. Job: `image: docker:27-cli`, `docker build -t 127.0.0.1:5056/hello:$TAG . && docker push …`. Тег учун: `TAG=${CI_COMMIT_TAG#v}`. `127.0.0.1` даги registry га docker HTTPS сиз рухсат беради. Тег: `git tag v1.0.0 && git push origin v1.0.0`.' ;;
    G7) t $'`rules: [{if: \'$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/\', when: manual}]` — rules ichidagi `when: manual` da `allow_failure` standarti false. `environment: {name: production, url: http://<VM IP>:8930}`, `needs: [build-image]`. Script: `docker rm -f hello-prod || true` va `docker run -d --name hello-prod -p 127.0.0.1:8930:8000 127.0.0.1:5056/hello:${CI_COMMIT_TAG#v}`. Teg pipeline ida ▶ tugmasini bosing. Teg ni qayta yaratish: `git tag -d v1.0.0; git push origin :v1.0.0`.' $'`rules: [{if: \'$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/\', when: manual}]` — rules ичидаги `when: manual` да `allow_failure` стандарти false. `environment: {name: production, url: http://<VM IP>:8930}`, `needs: [build-image]`. Script: `docker rm -f hello-prod || true` ва `docker run -d --name hello-prod -p 127.0.0.1:8930:8000 127.0.0.1:5056/hello:${CI_COMMIT_TAG#v}`. Тег pipeline ида ▶ тугмасини босинг. Тег ни қайта яратиш: `git tag -d v1.0.0; git push origin :v1.0.0`.' ;;
    G8) t $'Build → Pipeline schedules → New schedule: Interval `0 2 * * *`, Cron timezone `Asia/Tashkent`, Target branch `main`. `nightly`: `rules: [{if: \'$CI_PIPELINE_SOURCE == "schedule"\'}]`; `deploy` va `build-image` ga birinchi qoida: `- if: \'$CI_PIPELINE_SOURCE == "schedule"\'` + `when: never`. Schedule qatoridagi ▶ (Play) tugmasi pipeline ni darhol ishga tushiradi.' $'Build → Pipeline schedules → New schedule: Interval Pattern `0 2 * * *`, Cron timezone `Asia/Tashkent`, Target branch `main`. `nightly`: `rules: [{if: \'$CI_PIPELINE_SOURCE == "schedule"\'}]`; `deploy` ва `build-image` га биринчи қоида: `- if: \'$CI_PIPELINE_SOURCE == "schedule"\'` + `when: never`. Schedule қаторидаги ▶ (Play) тугмаси pipeline ни дарҳол ишга туширади.' ;;
  esac
}

# ================================================================ helpers
GL="$HOME/gitlab-lab"
SD="$GL/stand"
ST="$GL/.lab3"
URL="http://127.0.0.1:8929"
REG="127.0.0.1:5056"
PRJ="fba/hello"
PRJE="fba%2Fhello"
RN_IMG_RE='^gitlab/gitlab-runner:(alpine-|ubuntu-)?v[0-9]+\.[0-9]+\.[0-9]+$'

st_get() { [[ -f "$ST/state" ]] && sed -n "s/^$1=//p" "$ST/state" | tail -1; return 0; }
st_set() { mkdir -p "$ST"; chmod 700 "$ST"; touch "$ST/state"; chmod 600 "$ST/state"; sed -i "/^$1=/d" "$ST/state"; printf '%s=%s\n' "$1" "$2" >> "$ST/state"; }
pyd() { python3 -I -c "import json,sys
d=json.loads(sys.argv[1])
$2" "$1" 2>/dev/null; }
q() { python3 -I -c "import json,sys; d=json.loads(sys.argv[1]); print($2)" "$1" 2>/dev/null; }

dok() {
  command -v docker >/dev/null || { why "$(t "docker oʻrnatilmagan" "docker ўрнатилмаган")"; return 1; }
  docker info >/dev/null 2>&1 || { why "$(t "docker info ishlamadi — dockerd ishlamayapti yoki siz docker guruhida emassiz" "docker info ишламади — dockerd ишламаяпти ёки сиз docker гуруҳида эмассиз")"; return 1; }
}
need_setup() { [[ -f "$ST/state" ]] || { why "$(t "muhit yoʻq — avval $PROG --setup G" "муҳит йўқ — аввал $PROG --setup G")"; return 1; }; }
gl_ctr() { docker ps -q --filter "label=com.docker.compose.service=gitlab" | head -1; }
rn_ctr() { docker ps -q --filter "label=com.docker.compose.service=gitlab-runner" | head -1; }
gl_up() { [[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$URL/users/sign_in")" == 200 ]]; }

TOKEN=""
api() {  # api PATH → JSON (GET)
  curl -s -m 15 -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4$1"
}
need_api() {
  dok || return 1
  gl_up || { why "$(t "GitLab $URL da javob bermayapti (1-qism A1: compose up, ishga tushishi 3–5 daqiqa)" "GitLab $URL да жавоб бермаяпти (1-қисм A1: compose up, ишга тушиши 3–5 дақиқа)")"; return 1; }
  TOKEN="$(cat "$ST/token" 2>/dev/null)"
  if [[ -n "$TOKEN" && "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4/user")" == 200 ]]; then return 0; fi
  local c tok
  c="$(gl_ctr)"; [[ -n "$c" ]] || { why "$(t "gitlab konteyneri topilmadi (compose servis nomi — gitlab)" "gitlab контейнери топилмади (compose сервис номи — gitlab)")"; return 1; }
  say "  ${C_DIM}$(t "tekshiruv tokeni yaratilmoqda (bir marta, ~30 soniya)…" "текширув токени яратилмоқда (бир марта, ~30 сония)…")${C_0}" >&2
  tok="fbalab-$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  docker exec "$c" gitlab-rails runner "t=User.find_by_username('root').personal_access_tokens.create!(scopes: ['read_api','read_repository'], name: 'fba-lab-check', expires_at: 60.days.from_now); t.set_token('$tok'); t.save!" >/dev/null 2>&1 \
    || { why "$(t "tekshiruv tokenini yaratib boʻlmadi (gitlab-rails runner) — GitLab toʻliq ishga tushganini kuting" "текширув токенини яратиб бўлмади (gitlab-rails runner) — GitLab тўлиқ ишга тушганини кутинг")"; return 1; }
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
chk_runner_svc() {
  local f="$SD/compose.yaml" j err
  [[ -f "$f" ]] || f="$SD/docker-compose.yml"
  [[ -f "$f" ]] || { why "$(t "~/gitlab-lab/stand/compose.yaml yoʻq (1-qism, A1)" "~/gitlab-lab/stand/compose.yaml йўқ (1-қисм, A1)")"; return; }
  j="$(docker compose -f "$f" config --format json 2>/dev/null)" || { err="$(docker compose -f "$f" config 2>&1 | tail -1)"; why "$(t "docker compose config xato:" "docker compose config хато:") $err"; return; }
  RI="$RN_IMG_RE" pyd "$j" '
import os, re
s = d.get("services", {}); r = s.get("gitlab-runner", {})
out = []
if not r: out.append("NO_RUNNER")
else:
    if not re.match(os.environ["RI"], r.get("image", "")): out.append("RN_IMG:" + r.get("image", "—"))
    rv = {(v.get("source"), v.get("target")) for v in r.get("volumes") or []}
    if ("/var/run/docker.sock", "/var/run/docker.sock") not in rv: out.append("SOCK")
    if "/etc/gitlab-runner" not in {v.get("target") for v in r.get("volumes") or []}: out.append("RCONF")
print(" ".join(out))' > "$ST/g1" 2>/dev/null
  # shellcheck disable=SC2013
  for e in $(cat "$ST/g1"); do
    case "$e" in
      NO_RUNNER) why "$(t "compose da servis «gitlab-runner» yoʻq" "compose да сервис «gitlab-runner» йўқ")" ;;
      RN_IMG:*) why "$(t "runner image aniq versiya bilan (gitlab/gitlab-runner:alpine-v19.5.2), hozir: ${e#RN_IMG:}" "runner image аниқ версия билан (gitlab/gitlab-runner:alpine-v19.5.2), ҳозир: ${e#RN_IMG:}")" ;;
      SOCK) why "$(t "runner ga /var/run/docker.sock ulanmagan (docker executor job konteynerlarini shu orqali yaratadi)" "runner га /var/run/docker.sock уланмаган (docker executor job контейнерларини шу орқали яратади)")" ;;
      RCONF) why "$(t "runner konfiguratsiyasi (/etc/gitlab-runner) volume da emas — qayta yaratilsa roʻyxatdan oʻtish yoʻqoladi" "runner конфигурацияси (/etc/gitlab-runner) volume да эмас — қайта яратилса рўйхатдан ўтиш йўқолади")" ;;
    esac
  done
}

chk_G1() {
  need_setup || return
  need_proj || return
  chk_runner_svc
  [[ ${#REASONS[@]} -eq 0 ]] || return
  local r id n c
  r="$(api "/projects/$PID/runners?type=project_type")"
  n="$(q "$r" 'len(d) if isinstance(d, list) else 0')"
  [[ "${n:-0}" -ge 1 ]] || { why "$(t "$PRJ da project runner yoʻq (Settings → CI/CD → Runners → New project runner)" "$PRJ да project runner йўқ (Settings → CI/CD → Runners → New project runner)")"; return; }
  id="$(q "$r" '[x["id"] for x in d if x.get("status") == "online"][0] if any(x.get("status") == "online" for x in d) else ""')"
  [[ -n "$id" ]] || { why "$(t "runner online emas — gitlab-runner register qilinmagan yoki GitLab ga ulana olmayapti (docker logs gitlab-runner)" "runner online эмас — gitlab-runner register қилинмаган ёки GitLab га улана олмаяпти (docker logs gitlab-runner)")"; return; }
  [[ "$(q "$(api "/runners/$id")" '"docker" in d.get("tag_list", [])')" == True ]] || why "$(t "runner da «docker» tegi yoʻq" "runner да «docker» теги йўқ")"
  c="$(rn_ctr)"
  if [[ -n "$c" ]]; then
    docker exec "$c" cat /etc/gitlab-runner/config.toml 2>/dev/null | grep -q 'executor = "docker"' || why "$(t "config.toml: executor = \"docker\" emas" "config.toml: executor = \"docker\" эмас")"
  fi
}

chk_G2() {
  need_setup || return
  need_proj || return
  local pl j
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

reg_tags() { curl -s -m 5 "http://$REG/v2/hello/tags/list" 2>/dev/null | q "$(cat)" '" ".join(d.get("tags") or [])'; }
chk_G6() {
  need_setup || return
  need_proj || return
  local tags s
  curl -s -m 3 -o /dev/null "http://$REG/v2/" || { why "$(t "registry $REG javob bermayapti — docker start gl-reg (yoki --setup G)" "registry $REG жавоб бермаяпти — docker start gl-reg (ёки --setup G)")"; return; }
  tags=" $(reg_tags) "
  s="$(main_sha)"; s="${s:0:8}"
  [[ "$tags" == *" $s "* ]] || why "$(t "registry da hello:$s (main ning CI_COMMIT_SHORT_SHA si) yoʻq" "registry да hello:$s (main нинг CI_COMMIT_SHORT_SHA си) йўқ")"
  [[ "$tags" == *" 1.0.0 "* ]] || why "$(t "registry da hello:1.0.0 yoʻq — v1.0.0 teg pipeline i image ni 1.0.0 bilan push qilsin" "registry да hello:1.0.0 йўқ — v1.0.0 тег pipeline и image ни 1.0.0 билан push қилсин")"
  [[ "$tags" == *" v1.0.0 "* ]] && why "$(t "hello:v1.0.0 — teg «v» siz boʻlsin (\${CI_COMMIT_TAG#v})" "hello:v1.0.0 — тег «в» сиз бўлсин (\${CI_COMMIT_TAG#v})")"
  [[ -n "$(q "$(api "/projects/$PID/repository/tags/v1.0.0")" 'd.get("name","")')" ]] || why "$(t "GitLab da v1.0.0 tegi yoʻq" "GitLab да v1.0.0 теги йўқ")"
}

chk_G7() {
  need_setup || return
  need_proj || return
  local e dep job
  e="$(q "$(api "/projects/$PID/environments?name=production")" 'd[0]["id"] if d else ""')"
  [[ -n "$e" ]] || { why "$(t "production environment yoʻq (environment: production)" "production environment йўқ (environment: production)")"; return; }
  dep="$(api "/projects/$PID/deployments?environment=production&order_by=id&sort=desc&per_page=1")"
  [[ "$(q "$dep" 'd[0]["status"] if d else ""')" == success ]] || { why "$(t "production ga muvaffaqiyatli deploy yoʻq" "production га муваффақиятли deploy йўқ")"; return; }
  [[ "$(q "$dep" 'd[0]["ref"]')" == v1.0.0 ]] || why "$(t "oxirgi production deploy v1.0.0 tegidan emas" "охирги production deploy v1.0.0 тегидан эмас")"
  job="$(q "$dep" 'd[0]["deployable"]["id"]')"
  [[ "$(q "$(api "/projects/$PID/jobs/$job")" 'd.get("allow_failure")')" == False ]] || why "$(t "prod deploy job — allow_failure: false boʻlsin (bosilmaguncha pipeline «passed» boʻlmasin)" "prod deploy job — allow_failure: false бўлсин (босилмагунча pipeline «passed» бўлмасин)")"
  [[ "$(gql_manual "$job")" == True ]] || why "$(t "prod deploy job qoʻlda emas (when: manual)" "prod deploy job қўлда эмас (when: manual)")"
  [[ "$(docker inspect -f '{{.Config.Image}}' hello-prod 2>/dev/null)" == "$REG/hello:1.0.0" ]] || why "$(t "hello-prod konteyneri $REG/hello:1.0.0 dan emas" "hello-prod контейнери $REG/hello:1.0.0 дан эмас")"
  [[ "$(curl -s -m 4 http://127.0.0.1:8930/health)" == ok* ]] || why "$(t "127.0.0.1:8930/health javob bermayapti" "127.0.0.1:8930/health жавоб бермаяпти")"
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
print(("" if "nightly" in n else "NO_NIGHTLY ") + ("DEPLOY" if any(x["stage"] == "deploy" for x in d) else ""))' > "$ST/g8"
  grep -q NO_NIGHTLY "$ST/g8" && why "$(t "schedule pipeline ida nightly job yoʻq" "schedule pipeline ида nightly job йўқ")"
  grep -q DEPLOY "$ST/g8" && why "$(t "schedule pipeline ida deploy job bor — tungi pipeline deploy qilmasin" "schedule pipeline ида deploy job бор — тунги pipeline deploy қилмасин")"
}

# ================================================================ SETUP
setup_G() {
  dok >/dev/null 2>&1 || { bad "$(t "docker ishlamayapti yoki siz docker guruhida emassiz" "docker ишламаяпти ёки сиз docker гуруҳида эмассиз")"; exit 1; }
  command -v python3 >/dev/null || { bad "$(t "python3 oʻrnatilmagan" "python3 ўрнатилмаган")"; exit 1; }
  command -v curl >/dev/null || { bad "$(t "curl oʻrnatilmagan" "curl ўрнатилмаган")"; exit 1; }
  mkdir -p "$GL" "$ST"; chmod 700 "$ST"; touch "$ST/state"
  REASONS=()
  if ! need_proj; then
    bad "$(t "GitLab stendi va fba/hello loyihasi kerak — avval 1-qism lab (A1–A3)" "GitLab стенди ва fba/hello лойиҳаси керак — аввал 1-қисм lab (A1–A3)")"
    local r; for r in "${REASONS[@]}"; do say "      ${C_DIM}→${C_0} $r"; done
    exit 1
  fi
  [[ -f "$GL/app_token.txt" ]] || { printf 'fba_%s\n' "$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" | tr -d '\n' > "$GL/app_token.txt"; chmod 600 "$GL/app_token.txt"; }
  if [[ "$(docker inspect -f '{{.State.Running}}' gl-reg 2>/dev/null)" != true ]]; then
    docker rm -fv gl-reg >/dev/null 2>&1
    docker run -d --name gl-reg --restart unless-stopped -p "$REG:5000" --label fba=gitlab3 registry:3 >/dev/null 2>&1 \
      || { bad "$(t "registry:3 ishga tushmadi (docker pull registry:3)" "registry:3 ишга тушмади (docker pull registry:3)")"; exit 1; }
  fi
  head1 "$(t "GitLab · 3-qism — muhit tayyor" "GitLab · 3-қисм — муҳит тайёр")"
  ok "$(t "GitLab stendi va fba/hello — tayyor (1-qism)" "GitLab стенди ва fba/hello — тайёр (1-қисм)")"
  ok "~/gitlab-lab/app_token.txt — $(t "G1 uchun sir" "G1 учун сир")"
  ok "$(t "registry: gl-reg → $REG" "registry: gl-reg → $REG")"
  say "$(t "Keyingi qadam:" "Кейинги қадам:") ${C_B}$PROG --task G1${C_0}"
}

do_clean() {
  docker rm -fv gl-reg hello-prod >/dev/null 2>&1
  rm -rf "$ST" "$GL/app_token.txt"
  ok "$(t "3-qism: gl-reg, hello-prod, app_token.txt oʻchirildi. GitLab stendi va hello repo si (1-qism) qoldi — stend: docker compose down -v" "3-қисм: gl-reg, hello-prod, app_token.txt ўчирилди. GitLab стенди ва hello репо си (1-қисм) қолди — стенд: docker compose down -v")"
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
  say "${C_DIM}G1–G2 — $(t "runner va birinchi pipeline (GitLab · Dars 4)" "runner ва биринчи pipeline (GitLab · Дарс 4)"); G3–G5 — $(t "variable, MR, cache (GitLab · Dars 5)" "variable, MR, cache (GitLab · Дарс 5)"); G6–G8 — $(t "registry, deploy, schedule (GitLab · Dars 6)" "registry, deploy, schedule (GitLab · Дарс 6)"); ★ — $(t "murakkab" "мураккаб")${C_0}"
}
usage() {
  cat <<EOF
${C_B}Fido-Biznes Academy · GitLab · 3-qism lab${C_0}  v$LAB_VERSION

  $PROG --setup G           $(t "muhitni tayyorlash (registry $REG, sir)" "муҳитни тайёрлаш (registry $REG, сир)")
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
