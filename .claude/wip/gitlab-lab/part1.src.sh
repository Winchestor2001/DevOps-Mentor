#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · GitLab · 1-qism — oʻrnatish va boshqaruv (A)
#  Foydalanish / Usage:
#    ./gitlab-part1-lab.sh --setup A          muhitni tayyorlash (~/gitlab-lab/stand, ~/gitlab-lab/hello)
#    ./gitlab-part1-lab.sh --list             topshiriqlar
#    ./gitlab-part1-lab.sh --task A1          topshiriq matni
#    ./gitlab-part1-lab.sh --hint A1          maslahat
#    ./gitlab-part1-lab.sh --check [A1|A|all]
#    ./gitlab-part1-lab.sh --clean            lab obyektlarini oʻchirish (GitLab ning oʻzi va volume lari qoladi)
#    ./gitlab-part1-lab.sh --kirill ...       kirill yozuvida
#  Tekshiruv GitLab API orqali: skript birinchi marta GitLab konteyneri ichida (gitlab-rails runner)
#  oʻziga faqat oʻqish uchun admin token yaratadi va uni ~/gitlab-lab/.lab1/ da saqlaydi.
#  A2 (Omnibus paket, Dars 2) — akademiya VM ida bajariladi va --check A2 shu VM ning ichida ishga tushadi (Docker kerak emas).
# =====================================================================
# shellcheck disable=SC2088,SC2016  # "~" in messages is text; $VARS in single quotes are GitLab syntax
set -uo pipefail

LAB_VERSION="2.0 (2026-11-18)"
LAB_ID="fba-gitlab1"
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

TASKS=(A1 A2 A3 A4 A5 A6)
task_text() {
  case "$1" in
    A1) t $'Compose stend: GitLab\n`~/gitlab-lab/stand/compose.yaml` yozing va ishga tushiring. Bitta servis: `gitlab` (`gitlab/gitlab-ce:19.5.3-ce.0` — versiya aniq, `latest` emas). `external_url \'http://<VM IP>:8929\'` (VM manzilingiz), SSH porti 2222, portlar `8929→8929`, `2222→22` (VM ning IP sida, `127.0.0.1:` siz), uchta volume (`/etc/gitlab`, `/var/log/gitlab`, `/var/opt/gitlab`), `shm_size: 256m`, xotirani tejash sozlamalari. GitLab `healthy` boʻlsin.' $'Compose стенд: GitLab\n`~/gitlab-lab/stand/compose.yaml` ёзинг ва ишга туширинг. Битта сервис: `gitlab` (`gitlab/gitlab-ce:19.5.3-ce.0` — версия аниқ, `latest` эмас). `external_url \'http://<VM IP>:8929\'` (VM манзилингиз), SSH порти 2222, портлар `8929→8929`, `2222→22` (VM нинг IP сида, `127.0.0.1:` сиз), учта volume (`/etc/gitlab`, `/var/log/gitlab`, `/var/opt/gitlab`), `shm_size: 256m`, хотирани тежаш созламалари. GitLab `healthy` бўлсин.' ;;
    A2) t $'gitlab.rb: vaqt zonasi\nVM ga Omnibus paketni oʻrnating (`EXTERNAL_URL` — VM manzili). `/etc/gitlab/gitlab.rb` fayliga `gitlab_rails[\'time_zone\'] = \'Asia/Tashkent\'` qatorini qoʻshing (izoh belgisiz) va `sudo gitlab-ctl reconfigure` bajaring. Tekshiruv VM ning oʻzida ishga tushadi.' $'gitlab.rb: вақт зонаси\nVM га Omnibus пакетни ўрнатинг (`EXTERNAL_URL` — VM манзили). `/etc/gitlab/gitlab.rb` файлига `gitlab_rails[\'time_zone\'] = \'Asia/Tashkent\'` қаторини қўшинг (изоҳ белгисиз) ва `sudo gitlab-ctl reconfigure` бажаринг. Текширув VM нинг ўзида ишга тушади.' ;;
    A3) t $'Guruh va loyiha\nGitLab ga `root` bilan kiring. `fba` guruhini va unda `hello` loyihasini yarating (ikkalasi ham private, loyiha boʻsh — README siz). `~/gitlab-lab/hello` repo sini unga push qiling: `main` branch, butun tarix bilan.' $'Гуруҳ ва лойиҳа\nGitLab га `root` билан киринг. `fba` гуруҳини ва унда `hello` лойиҳасини яратинг (иккаласи ҳам private, лойиҳа бўш — README сиз). `~/gitlab-lab/hello` репо сини унга push қилинг: `main` branch, бутун тарих билан.' ;;
    A4) t $'Zaxira nusxa\n`hello` loyihasi yaratilgandan KEYIN `gitlab-backup create` bilan zaxira oling va `gitlab-secrets.json` ni `~/gitlab-lab/backup/` ga nusxalang. Zaxira fayli serverdagi `/var/opt/gitlab/backups/` da qoladi.' $'Заҳира нусха\n`hello` лойиҳаси яратилгандан КЕЙИН `gitlab-backup create` билан заҳира олинг ва `gitlab-secrets.json` ни `~/gitlab-lab/backup/` га нусхаланг. Заҳира файли сервердаги `/var/opt/gitlab/backups/` да қолади.' ;;
    A5) t $'★ Zaxiradan tiklash\nAvval `fba` guruhida boʻsh `after-backup` loyihasini yarating, keyin `fba/hello` ni oʻchiring. Soʻng A4 dagi zaxiradan tiklang. Natija: `fba/hello` oʻz tarixi va oldingi `id` si bilan qaytgan, `after-backup` esa yoʻq (u zaxiradan keyin yaratilgan edi).' $'★ Заҳирадан тиклаш\nАввал `fba` гуруҳида бўш `after-backup` лойиҳасини яратинг, кейин `fba/hello` ни ўчиринг. Сўнг A4 даги заҳирадан тикланг. Натижа: `fba/hello` ўз тарихи ва олдинги `id` си билан қайтган, `after-backup` эса йўқ (у заҳирадан кейин яратилган эди).' ;;
    A6) t $'★ Qaysi oʻrnatish usuli?\n`~/gitlab-lab/a6/stsenariylar.md` — beshta kompaniya. Har biri uchun GitLab ni qanday ishlatish kerak: `saas`, `omnibus`, `docker`, `hybrid`, `ha`. Javob: `~/gitlab-lab/javoblar1.txt` → `A6: a=… b=… c=… d=… e=…`.' $'★ Қайси ўрнатиш усули?\n`~/gitlab-lab/a6/stsenariylar.md` — бешта компания. Ҳар бири учун GitLab ни қандай ишлатиш керак: `saas`, `omnibus`, `docker`, `hybrid`, `ha`. Жавоб: `~/gitlab-lab/javoblar1.txt` → `A6: a=… b=… c=… d=… e=…`.' ;;
  esac
}
task_hint() {
  case "$1" in
    A1) t $'Dars 1 slaydidagi compose. `GITLAB_OMNIBUS_CONFIG: |` ichida: `external_url \'http://<VM IP>:8929\'` (VM manzilingiz), `gitlab_rails[\'gitlab_shell_ssh_port\'] = 2222`, `puma[\'worker_processes\'] = 0`, `sidekiq[\'concurrency\'] = 10`, `prometheus_monitoring[\'enable\'] = false`. Port `8929:8929` — chunki external_url dagi port GitLab ichida ham tinglanadi. `docker compose up -d`, keyin `docker ps` da `(healthy)` ni kuting (3–5 daqiqa). Parol: `docker exec <gitlab> cat /etc/gitlab/initial_root_password`.' $'Дарс 1 слайдидаги compose. `GITLAB_OMNIBUS_CONFIG: |` ичида: `external_url \'http://<VM IP>:8929\'` (VM манзилингиз), `gitlab_rails[\'gitlab_shell_ssh_port\'] = 2222`, `puma[\'worker_processes\'] = 0`, `sidekiq[\'concurrency\'] = 10`, `prometheus_monitoring[\'enable\'] = false`. Порт `8929:8929` — чунки external_url даги порт GitLab ичида ҳам тингланади. `docker compose up -d`, кейин `docker ps` да `(healthy)` ни кутинг (3–5 дақиқа). Парол: `docker exec <gitlab> cat /etc/gitlab/initial_root_password`.' ;;
    A2) t $'VM da: `sudo EXTERNAL_URL="http://<VM IP>" apt install -y gitlab-ce=19.5.3-ce.0` (avval repo skripti — 03-slayd). Soʻng `echo "gitlab_rails[\'time_zone\'] = \'Asia/Tashkent\'" | sudo tee -a /etc/gitlab/gitlab.rb` va `sudo gitlab-ctl reconfigure` (1–2 daqiqa). `sudo echo … >> fayl` ishlamaydi. Tekshirish: `sudo grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml`. Skriptni VM ga yuborish: `scp gitlab-part1-lab.sh <login>@<VM IP>:`.' $'VM да: `sudo EXTERNAL_URL="http://<VM IP>" apt install -y gitlab-ce=19.5.3-ce.0` (аввал repo скрипти — 03-слайд). Сўнг `echo "gitlab_rails[\'time_zone\'] = \'Asia/Tashkent\'" | sudo tee -a /etc/gitlab/gitlab.rb` ва `sudo gitlab-ctl reconfigure` (1–2 дақиқа). `sudo echo … >> файл` ишламайди. Текшириш: `sudo grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml`. Скриптни VM га юбориш: `scp gitlab-part1-lab.sh <login>@<VM IP>:`.' ;;
    A3) t $'UI: Groups → New group → `fba`; keyin New project → Create blank project, «Initialize repository with a README» belgisini olib tashlang. `cd ~/gitlab-lab/hello && git remote add origin http://<VM IP>/fba/hello.git && git push -u origin main`. Parol oʻrniga personal access token (`write_repository`) ishlatish mumkin.' $'UI: Groups → New group → `fba`; кейин New project → Create blank project, «Initialize repository with a README» белгисини олиб ташланг. `cd ~/gitlab-lab/hello && git remote add origin http://<VM IP>/fba/hello.git && git push -u origin main`. Парол ўрнига personal access token (`write_repository`) ишлатиш мумкин.' ;;
    A4) t $'`sudo gitlab-backup create` → `/var/opt/gitlab/backups/<vaqt>_gitlab_backup.tar`. Sirlar zaxiraga KIRMAYDI: `mkdir -p ~/gitlab-lab/backup && sudo cp /etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/ && sudo chown $USER: ~/gitlab-lab/backup/gitlab-secrets.json`. Sirlarsiz tiklangan GitLab da shifrlangan maʼlumotlar (tokenlar, 2FA) oʻqilmaydi.' $'`sudo gitlab-backup create` → `/var/opt/gitlab/backups/<вақт>_gitlab_backup.tar`. Сирлар заҳирага КИРМАЙДИ: `mkdir -p ~/gitlab-lab/backup && sudo cp /etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/ && sudo chown $USER: ~/gitlab-lab/backup/gitlab-secrets.json`. Сирларсиз тикланган GitLab да шифрланган маълумотлар (токенлар, 2FA) ўқилмайди.' ;;
    A5) t $'Tiklashdan oldin `puma` va `sidekiq` ni toʻxtating: `sudo gitlab-ctl stop puma` va `… stop sidekiq`. Soʻng `sudo gitlab-backup restore BACKUP=<vaqt>_<sana>_<versiya>` (fayl nomidagi `_gitlab_backup.tar` siz) va savolga `yes`. Oxirida `sudo gitlab-ctl reconfigure` va `sudo gitlab-ctl restart`.' $'Тиклашдан олдин `puma` ва `sidekiq` ни тўхтатинг: `sudo gitlab-ctl stop puma` ва `… stop sidekiq`. Сўнг `sudo gitlab-backup restore BACKUP=<вақт>_<сана>_<версия>` (файл номидаги `_gitlab_backup.tar` сиз) ва саволга `yes`. Охирида `sudo gitlab-ctl reconfigure` ва `sudo gitlab-ctl restart`.' ;;
    A6) t $'Bitta server — `omnibus` (1 000–2 000 foydalanuvchigacha, zaxira bilan); 3 000+ va toʻxtash qabul qilinmaydi — `ha`; Kubernetes jamoasi bor boʻlsa — `hybrid`; ops jamoasi yoʻq va kod bulutda boʻlishi mumkin — `saas`; oʻrganish — `docker`.' $'Битта сервер — `omnibus` (1 000–2 000 фойдаланувчигача, заҳира билан); 3 000+ ва тўхташ қабул қилинмайди — `ha`; Kubernetes жамоаси бор бўлса — `hybrid`; ops жамоаси йўқ ва код булутда бўлиши мумкин — `saas`; ўрганиш — `docker`.' ;;
  esac
}

# ================================================================ helpers
GL="$HOME/gitlab-lab"
SD="$GL/stand"
APP="$GL/hello"
ST="$GL/.lab1"
URL="http://127.0.0.1"   # A3–A5: Omnibus GitLab VM da (nginx, port 80)
ANS="$GL/javoblar1.txt"
PRJ="fba/hello"
PRJE="fba%2Fhello"
GL_IMG_RE='^gitlab/gitlab-ce:[0-9]+\.[0-9]+\.[0-9]+-ce\.0$'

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
need_setup() { [[ -f "$ST/state" ]] || { why "$(t "muhit yoʻq — avval $PROG --setup A" "муҳит йўқ — аввал $PROG --setup A")"; return 1; }; }
gl_ctr() { docker ps -q --filter "label=com.docker.compose.service=gitlab" | head -1; }
gl_up() { [[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$URL/users/sign_in")" == 200 ]]; }

TOKEN=""
api() {  # api PATH → JSON (GET)
  curl -s -m 15 -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4$1"
}
need_api() {
  [[ -d /opt/gitlab ]] || { why "$(t "A3–A5 GitLab VM da tekshiriladi: Omnibus paket topilmadi (/opt/gitlab yoʻq). Skriptni GitLab VM ga yuboring (scp), oʻsha yerda ishga tushiring" "A3–A5 GitLab VM да текширилади: Omnibus пакет топилмади (/opt/gitlab йўқ). Скриптни GitLab VM га юборинг (scp), ўша ерда ишга туширинг")"; return 1; }
  gl_up || { why "$(t "GitLab $URL da javob bermayapti (sudo gitlab-ctl status; reconfigure dan keyin 1–2 daqiqa kuting)" "GitLab $URL да жавоб бермаяпти (sudo gitlab-ctl status; reconfigure дан кейин 1–2 дақиқа кутинг)")"; return 1; }
  TOKEN="$(cat "$ST/token" 2>/dev/null)"
  if [[ -n "$TOKEN" && "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4/user")" == 200 ]]; then return 0; fi
  local tok
  rt true 2>/dev/null || { why "$(t "sudo ishlamadi — sudo huquqli foydalanuvchi bilan ishga tushiring" "sudo ишламади — sudo ҳуқуқли фойдаланувчи билан ишга туширинг")"; return 1; }
  say "  ${C_DIM}$(t "tekshiruv tokeni yaratilmoqda (bir marta, ~30 soniya)…" "текширув токени яратилмоқда (бир марта, ~30 сония)…")${C_0}" >&2
  tok="fbalab-$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  rt gitlab-rails runner "t=User.find_by_username('root').personal_access_tokens.create!(scopes: ['read_api','read_repository'], name: 'fba-lab-check', expires_at: 60.days.from_now); t.set_token('$tok'); t.save!" >/dev/null 2>&1 \
    || { why "$(t "tekshiruv tokenini yaratib boʻlmadi (gitlab-rails runner) — GitLab toʻliq ishga tushganini kuting" "текширув токенини яратиб бўлмади (gitlab-rails runner) — GitLab тўлиқ ишга тушганини кутинг")"; return 1; }
  mkdir -p "$ST"; printf '%s' "$tok" > "$ST/token"; chmod 600 "$ST/token"; TOKEN="$tok"
}
PID=""
need_proj() {
  need_api || return 1
  PID="$(q "$(api "/projects/$PRJE")" 'd.get("id","")')"
  [[ -n "$PID" ]] || { why "$(t "$PRJ loyihasi topilmadi (A3)" "$PRJ лойиҳаси топилмади (A3)")"; return 1; }
}
main_sha() { q "$(api "/projects/$PID/repository/branches/main")" 'd["commit"]["id"]'; }


trim() { local s="$1"; s="${s#"${s%%[![:space:]]*}"}"; s="${s%"${s##*[![:space:]]}"}"; printf '%s' "$s"; }
answer_f() {
  local line
  [[ -f "$ANS" ]] || { printf ''; return; }
  line="$(grep -E "^[[:space:]]*$1[[:space:]]*:" "$ANS" | head -1 || true)"
  trim "${line#*:}"
}
need_answer() {
  ANSWER="$(answer_f "$1")"
  if [[ ! -f "$ANS" ]]; then why "$(t "~/gitlab-lab/javoblar1.txt topilmadi — avval --setup A" "~/gitlab-lab/javoblar1.txt топилмади — аввал --setup A")"; return 1; fi
  if [[ -z "$ANSWER" ]]; then why "$(t "javoblar1.txt dagi «$1:» qatori boʻsh" "javoblar1.txt даги «$1:» қатори бўш")"; return 1; fi
  return 0
}
gx() { rt "$@"; }   # GitLab VM da root huquqi bilan buyruq (A3–A5)
rt() { if [[ $EUID -eq 0 ]]; then "$@"; else sudo "$@"; fi; }   # VM da root huquqi bilan (A2)
# ================================================================ CHECKS
chk_A1() {
  need_setup || return
  dok || return
  local f="$SD/compose.yaml" j err
  [[ -f "$f" ]] || f="$SD/docker-compose.yml"
  [[ -f "$f" ]] || { why "$(t "~/gitlab-lab/stand/compose.yaml yoʻq" "~/gitlab-lab/stand/compose.yaml йўқ")"; return; }
  j="$(docker compose -f "$f" config --format json 2>/dev/null)" || { err="$(docker compose -f "$f" config 2>&1 | tail -1)"; why "$(t "docker compose config xato:" "docker compose config хато:") $err"; return; }
  GI="$GL_IMG_RE" pyd "$j" '
import os, re
s = d.get("services", {}); g = s.get("gitlab", {})
out = []
if not g: out.append("NO_GITLAB")
if not re.match(os.environ["GI"], g.get("image", "")): out.append("GL_IMG:" + g.get("image", "—"))
oc = (g.get("environment") or {}).get("GITLAB_OMNIBUS_CONFIG", "") or ""
m = re.search(r"external_url\s+[\x27\"]http://([^\x27\"/:]+):8929/?[\x27\"]", oc)
if not m: out.append("EXT_URL")
elif m.group(1) in ("localhost", "127.0.0.1"): out.append("EXT_LOCAL")
if not re.search(r"gitlab_shell_ssh_port\x27?\]\s*=\s*2222", oc): out.append("SSH_PORT")
pl = g.get("ports") or []
ps = {(str(p.get("published")), p.get("target")) for p in pl}
if ("8929", 8929) not in ps: out.append("P8929")
if ("2222", 22) not in ps: out.append("P2222")
if any(p.get("host_ip") in ("127.0.0.1", "::1") for p in pl): out.append("P_LOCAL")
tg = {v.get("target") for v in g.get("volumes") or []}
for x in ("/etc/gitlab", "/var/log/gitlab", "/var/opt/gitlab"):
    if x not in tg: out.append("VOL:" + x)
if int(g.get("shm_size") or 0) < 256 * 1024 * 1024: out.append("SHM")
print(" ".join(out))' > "$ST/a1" 2>/dev/null
  # shellcheck disable=SC2013
  for e in $(cat "$ST/a1"); do
    case "$e" in
      NO_GITLAB) why "$(t "servis «gitlab» yoʻq" "сервис «gitlab» йўқ")" ;;
      GL_IMG:*) why "$(t "gitlab image aniq versiya bilan boʻlsin (gitlab/gitlab-ce:19.5.3-ce.0), hozir: ${e#GL_IMG:}" "gitlab image аниқ версия билан бўлсин (gitlab/gitlab-ce:19.5.3-ce.0), ҳозир: ${e#GL_IMG:}")" ;;
      EXT_URL) why "GITLAB_OMNIBUS_CONFIG: external_url 'http://<VM IP>:8929'" ;;
      EXT_LOCAL) why "$(t "external_url da localhost emas, VM ning IP si boʻlsin (brauzer boshqa kompyuterda)" "external_url да localhost эмас, VM нинг IP си бўлсин (браузер бошқа компьютерда)")" ;;
      P_LOCAL) why "$(t "port 127.0.0.1 ga bogʻlangan — VM IP siga ochilsin: \"8929:8929\", \"2222:22\"" "порт 127.0.0.1 га боғланган — VM IP сига очилсин: \"8929:8929\", \"2222:22\"")" ;;
      SSH_PORT) why "GITLAB_OMNIBUS_CONFIG: gitlab_rails['gitlab_shell_ssh_port'] = 2222" ;;
      P8929) why "$(t "port 8929 → 8929 (external_url porti bilan bir xil)" "порт 8929 → 8929 (external_url порти билан бир хил)")" ;;
      P2222) why "$(t "port 2222 → 22 (SSH)" "порт 2222 → 22 (SSH)")" ;;
      VOL:*) why "$(t "volume yoʻq: ${e#VOL:}" "volume йўқ: ${e#VOL:}")" ;;
      SHM) why "$(t "shm_size: 256m (Prometheus/Puma uchun /dev/shm)" "shm_size: 256m (Prometheus/Puma учун /dev/shm)")" ;;
    esac
  done
  [[ ${#REASONS[@]} -eq 0 ]] || return
  [[ -n "$(gl_ctr)" ]] || { why "$(t "gitlab konteyneri ishlamayapti — docker compose up -d" "gitlab контейнери ишламаяпти — docker compose up -d")"; return; }
  [[ "$(docker inspect -f '{{.State.Health.Status}}' "$(gl_ctr)" 2>/dev/null)" == healthy ]] || { why "$(t "gitlab konteyneri hali healthy emas (docker ps; birinchi ishga tushish 3–5 daqiqa)" "gitlab контейнери ҳали healthy эмас (docker ps; биринчи ишга тушиш 3–5 дақиқа)")"; return; }
  gl_up || why "$(t "$URL/users/sign_in ochilmayapti" "$URL/users/sign_in очилмаяпти")"
}

chk_A2() {
  # A2 — Dars 2: Omnibus paket VM da (Docker yoʻq); skript VM ning oʻzida ishga tushadi
  local gr=/etc/gitlab/gitlab.rb gy=/var/opt/gitlab/gitlab-rails/etc/gitlab.yml
  if [[ ! -d /opt/gitlab ]]; then
    why "$(t "A2 VM da tekshiriladi: Omnibus paket topilmadi (/opt/gitlab yoʻq). Skriptni VM ga yuboring (scp), VM da ishga tushiring" "A2 VM да текширилади: Omnibus пакет топилмади (/opt/gitlab йўқ). Скриптни VM га юборинг (scp), VM да ишга туширинг")"
    return
  fi
  rt true 2>/dev/null || { why "$(t "sudo ishlamadi — sudo huquqli foydalanuvchi bilan ishga tushiring" "sudo ишламади — sudo ҳуқуқли фойдаланувчи билан ишга туширинг")"; return; }
  rt grep -qE "^[[:space:]]*gitlab_rails\['time_zone'\][[:space:]]*=[[:space:]]*['\"]Asia/Tashkent['\"]" "$gr" 2>/dev/null \
    || { why "$(t "$gr da faol (izohsiz) qator yoʻq: gitlab_rails['time_zone'] = 'Asia/Tashkent'" "$gr да фаол (изоҳсиз) қатор йўқ: gitlab_rails['time_zone'] = 'Asia/Tashkent'")"; return; }
  rt grep -qE "^[[:space:]]*time_zone:[[:space:]]*['\"]?Asia/Tashkent" "$gy" 2>/dev/null \
    || why "$(t "gitlab.rb oʻzgargan, lekin kuchga kirmagan — sudo gitlab-ctl reconfigure bajaring" "gitlab.rb ўзгарган, лекин кучга кирмаган — sudo gitlab-ctl reconfigure бажаринг")"
}

chk_A3() {
  need_setup || return
  need_proj || return
  local p loc rem
  command -v git >/dev/null || { why "$(t "git oʻrnatilmagan" "git ўрнатилмаган")"; return; }
  p="$(api "/projects/$PID")"
  [[ "$(q "$p" 'd["namespace"]["kind"]')" == group ]] || why "$(t "fba — guruh (group) boʻlsin, foydalanuvchi emas" "fba — гуруҳ (group) бўлсин, фойдаланувчи эмас")"
  [[ "$(q "$p" 'd["visibility"]')" == private ]] || why "$(t "loyiha private boʻlsin" "лойиҳа private бўлсин")"
  [[ "$(q "$p" 'd["default_branch"]')" == main ]] || why "$(t "standart branch — main" "стандарт branch — main")"
  loc="$(git -C "$APP" rev-parse -q --verify "$(st_get A3_BASE)^{commit}" 2>/dev/null)"
  rem="$(main_sha)"
  [[ -n "$rem" ]] || { why "$(t "GitLab da main branch yoʻq — git push -u origin main" "GitLab да main branch йўқ — git push -u origin main")"; return; }
  [[ -n "$loc" ]] && git -C "$APP" merge-base --is-ancestor "$(st_get A3_BASE)" "$rem" 2>/dev/null \
    || why "$(t "GitLab dagi main ~/gitlab-lab/hello tarixini oʻz ichiga olmaydi — oʻsha repo ni push qiling" "GitLab даги main ~/gitlab-lab/hello тарихини ўз ичига олмайди — ўша репо ни push қилинг")"
}


bk_list() { gx sh -c 'ls -1 /var/opt/gitlab/backups/*_gitlab_backup.tar 2>/dev/null' 2>/dev/null | tr -d '\r'; }
bk_epoch() { local b; b="$(basename "$1")"; printf '%s' "${b%%_*}"; }
proj_epoch() { python3 -I -c "import sys,datetime; print(int(datetime.datetime.fromisoformat(sys.argv[1].replace('Z','+00:00')).timestamp()))" "$1" 2>/dev/null; }

chk_A4() {
  need_setup || return
  need_proj || return
  local created ce f ok=0 sec="$GL/backup/gitlab-secrets.json"
  created="$(q "$(api "/projects/$PID")" 'd["created_at"]')"; ce="$(proj_epoch "$created")"
  [[ -n "$ce" ]] || { why "$(t "loyiha yaratilgan vaqtini oʻqib boʻlmadi" "лойиҳа яратилган вақтини ўқиб бўлмади")"; return; }
  while IFS= read -r f; do
    [[ -n "$f" ]] || continue
    if [[ "$(bk_epoch "$f")" -ge "$ce" ]] 2>/dev/null; then ok=1; st_set A4_FILE "$f"; fi
  done <<<"$(bk_list)"
  [[ $ok -eq 1 ]] || why "$(t "/var/opt/gitlab/backups/ da hello loyihasi yaratilgandan keyingi zaxira yoʻq — sudo gitlab-backup create" "/var/opt/gitlab/backups/ да hello лойиҳаси яратилгандан кейинги заҳира йўқ — sudo gitlab-backup create")"
  if [[ ! -s "$sec" ]] || ! python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$sec" 2>/dev/null; then
    why "$(t "~/gitlab-lab/backup/gitlab-secrets.json yoʻq yoki JSON emas (sudo cp /etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/ va sudo chown $USER: …)" "~/gitlab-lab/backup/gitlab-secrets.json йўқ ёки JSON эмас (sudo cp /etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/ va sudo chown $USER: …)")"
  fi
  [[ ${#REASONS[@]} -eq 0 ]] && st_set A4_PID "$PID"
  return 0
}

chk_A5() {
  need_setup || return
  need_proj || return
  local want base rem
  want="$(st_get A4_PID)"
  [[ -n "$want" ]] || { why "$(t "avval A4 ni bajaring va --check A4 oʻtsin (zaxira vaqtidagi loyiha id si saqlanadi)" "аввал A4 ни бажаринг ва --check A4 ўтсин (заҳира вақтидаги лойиҳа id си сақланади)")"; return; }
  [[ "$PID" == "$want" ]] || why "$(t "fba/hello id si $PID — zaxiradagi id $want. Loyiha qaytadan yaratilgan, zaxiradan tiklanmagan" "fba/hello id си $PID — заҳирадаги id $want. Лойиҳа қайтадан яратилган, заҳирадан тикланмаган")"
  base="$(st_get A3_BASE)"; rem="$(main_sha)"
  [[ -n "$rem" && -n "$base" ]] && git -C "$APP" merge-base --is-ancestor "$base" "$rem" 2>/dev/null \
    || why "$(t "tiklangan hello da main tarixi yoʻq" "тикланган hello да main тарихи йўқ")"
  [[ "$(curl -s -m 15 -o /dev/null -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "$URL/api/v4/projects/fba%2Fafter-backup")" == 404 ]] \
    || why "$(t "fba/after-backup hali bor — u zaxiradan keyin yaratilgan, tiklashdan soʻng boʻlmasligi kerak" "fba/after-backup ҳали бор — у заҳирадан кейин яратилган, тиклашдан сўнг бўлмаслиги керак")"
}

chk_A6() {
  need_setup || return
  need_answer A6 || return
  local k v want n=0
  for k in a b c d e; do
    v="$(grep -oiE "(^|[^a-z])${k}[[:space:]]*=[[:space:]]*[a-z-]+" <<<"$ANSWER" | head -1 | sed 's/.*=[[:space:]]*//' | tr '[:upper:]' '[:lower:]')"
    want="$(st_get "A6_$k")"
    [[ "$v" == "$want" ]] || n=$((n + 1))
  done
  [[ $n -eq 0 ]] || why "$(t "A6: $n ta stsenariy notoʻgʻri (format: a=saas b=omnibus …; variantlar: saas, omnibus, docker, hybrid, ha)" "A6: $n та сценарий нотўғри (формат: a=saas b=omnibus …; вариантлар: saas, omnibus, docker, hybrid, ha)")"
}

# ================================================================ SETUP
g() { git -C "$APP" -c user.name="FBA Lab" -c user.email="lab@fba.local" -c init.defaultBranch=main -c commit.gpgsign=false "$@" >/dev/null 2>&1; }
write_app() {
  mkdir -p "$APP/app" "$APP/tests"
  cat > "$APP/app/server.py" <<'EOF'
"""FBA hello — kichik HTTP servis: /, /health, /version."""
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

VERSION = os.environ.get("APP_VERSION", "dev")


def answer(path):
    if path == "/health":
        return 200, "ok"
    if path == "/version":
        return 200, VERSION
    return 200, "Salom, FBA!"


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def do_GET(self):
        code, body = answer(self.path)
        self.send_response(code)
        self.end_headers()
        self.wfile.write((body + "\n").encode())


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8000), H).serve_forever()
EOF
  printf '' > "$APP/app/__init__.py"
  cat > "$APP/tests/test_server.py" <<'EOF'
from app.server import answer


def test_health():
    assert answer("/health") == (200, "ok")


def test_root():
    assert answer("/")[0] == 200
EOF
  printf 'pytest==8.3.3\n' > "$APP/requirements.txt"
  printf '[pytest]\npythonpath = .\n' > "$APP/pytest.ini"
  printf '# FBA hello\n\nKichik Python servis. Testlar: `python3 -m venv .venv && .venv/bin/pip install -r requirements.txt && .venv/bin/pytest -q`.\n' > "$APP/README.md"
  printf '__pycache__/\n.cache/\n.venv/\ndist/\n' > "$APP/.gitignore"
}
g_a6() {
  python3 -I - "$GL/a6/stsenariylar.md" "$ST/state" <<'PY'
import random, sys
S = [
 ("saas", "Startap: 9 dasturchi, alohida DevOps muhandisi yoʻq. Kod bulutda saqlanishiga hech qanday cheklov yoʻq. Server sotib olish va yangilash bilan shugʻullanishni xohlamaydi."),
 ("omnibus", "Bank: 350 dasturchi. Qonun boʻyicha kod va CI loglari faqat oʻz data-markazida. Bitta Linux admin bor, Kubernetes yoʻq. Kunlik zaxira nusxa yetarli, qisqa toʻxtashlar (yangilash vaqtida) maqbul."),
 ("hybrid", "Telekom: 4 500 dasturchi, GitLab toʻxtashi ishni butunlay toʻxtatadi. Kuchli Kubernetes jamoasi bor va yuklama oʻzgaruvchan qismlarni (webservice, sidekiq) avtomatik kengaytirmoqchi."),
 ("docker", "Oʻquv stend: bitta noutbukda GitLab va runner ni oʻrganish, tajriba qilish va keyin hammasini bir buyruq bilan oʻchirib tashlash."),
 ("ha", "Davlat tizimi: 3 500 dasturchi, oʻz data-markazi, toʻxtash qabul qilinmaydi. Kubernetes tajribasi yoʻq, jamoa klassik Linux serverlarni boshqaradi."),
]
r = random.Random(); r.shuffle(S)
with open(sys.argv[1], "w") as o:
    o.write("# A6 · Qaysi oʻrnatish usuli?\n\nHar stsenariy uchun bittasini tanlang: `saas`, `omnibus`, `docker`, `hybrid`, `ha`.\n")
    o.write("(`omnibus` — bitta Linux server, Linux package; `ha` — koʻp serverli HA reference architecture; `hybrid` — Cloud Native Hybrid, Kubernetes + VM; `docker` — bitta konteyner; `saas` — gitlab.com)\n\n")
    for k, (a, t) in zip("abcde", S):
        o.write(f"**{k})** {t}\n\n")
    o.write("Javob: `~/gitlab-lab/javoblar1.txt` → `A6: a=… b=… c=… d=… e=…`\n")
with open(sys.argv[2], "a") as st:
    for k, (a, _) in zip("abcde", S):
        st.write(f"A6_{k}={a}\n")
PY
}

setup_A() {
  command -v git >/dev/null || { bad "$(t "git oʻrnatilmagan" "git ўрнатилмаган")"; exit 1; }
  command -v python3 >/dev/null || { bad "$(t "python3 oʻrnatilmagan" "python3 ўрнатилмаган")"; exit 1; }
  command -v curl >/dev/null || { bad "$(t "curl oʻrnatilmagan" "curl ўрнатилмаган")"; exit 1; }
  mkdir -p "$GL" "$SD" "$ST" "$GL/a6"; chmod 700 "$ST"; touch "$ST/state"
  local mem=""
  command -v docker >/dev/null 2>&1 && mem="$(docker info -f '{{.MemTotal}}' 2>/dev/null)"   # faqat Docker VM (Dars 1)
  if [[ -n "$mem" ]] && (( mem < 6000000000 )); then
    warn "$(t "Docker uchun RAM: $((mem / 1000000000)) GB — GitLab ga kamida 6 GB kerak (tavsiya 8 GB)" "Docker учун RAM: $((mem / 1000000000)) GB — GitLab га камида 6 GB керак (тавсия 8 GB)")"
  fi
  if [[ ! -d "$APP/.git" ]]; then
    rm -rf "$APP"; mkdir -p "$APP"; write_app
    g init; g add -A; g commit -m "feat: hello servis"
    printf '\n## Endpointlar\n- `/health` — ok\n- `/version` — APP_VERSION\n' >> "$APP/README.md"
    g add -A; g commit -m "docs: endpointlar"
  fi
  st_set A3_BASE "$(git -C "$APP" rev-parse HEAD)"
  [[ -f "$SD/README.md" ]] || printf '# GitLab stend\n\nBu yerga compose.yaml yozing (topshiriq: %s --task A1).\n' "$PROG" > "$SD/README.md"
  g_a6
  [[ -f "$ANS" ]] || printf '# GitLab · 1-qism javoblari\n' > "$ANS"
  grep -q "^A6:" "$ANS" 2>/dev/null || printf 'A6:\n' >> "$ANS"
  head1 "$(t "GitLab · 1-qism — muhit tayyor" "GitLab · 1-қисм — муҳит тайёр")"
  ok "~/gitlab-lab/stand — $(t "compose.yaml ni siz yozasiz (A1)" "compose.yaml ни сиз ёзасиз (A1)")"
  ok "~/gitlab-lab/hello — $(t "git repo (2 commit), GitLab ga push qilasiz (A3)" "git репо (2 commit), GitLab га push қиласиз (A3)")"
  ok "~/gitlab-lab/a6, javoblar1.txt — $(t "A6 uchun" "A6 учун")"
  say "$(t "Keyingi qadam:" "Кейинги қадам:") ${C_B}$PROG --task A1${C_0}"
}

do_clean() {
  rm -rf "$ST" "$APP" "$GL/a6" "$GL/backup" "$ANS"
  ok "$(t "1-qism: ~/gitlab-lab/hello, a6, backup, javoblar1.txt oʻchirildi. GitLab stendi (~/gitlab-lab/stand) va uning volume lari qoldi — ularni: docker compose down -v" "1-қисм: ~/gitlab-lab/hello, a6, backup, javoblar1.txt ўчирилди. GitLab стенди (~/gitlab-lab/stand) ва унинг volume лари қолди — уларни: docker compose down -v")"
}

# ================================================================ RUNNER
valid_id() { local x; for x in "${TASKS[@]}"; do [[ "$x" == "$1" ]] && return 0; done; return 1; }
die_bad_id() { bad "$(t "notoʻgʻri topshiriq raqami" "нотўғри топшириқ рақами"): $1 (A1–A6)"; exit 2; }
do_setup() { case "${1:-}" in A|a) setup_A ;; *) bad "--setup A"; exit 2 ;; esac; }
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
    ALL|A) ids_=("${TASKS[@]}") ;;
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
  head1 "$(t "Topshiriqlar — GitLab · 1-qism" "Топшириқлар — GitLab · 1-қисм")"
  local id
  for id in "${TASKS[@]}"; do printf '  %s%-4s%s %s\n' "$C_B" "$id" "$C_0" "$(task_text "$id" | head -1)"; done
  say ""
  say "${C_DIM}A1 — $(t "Docker stendi (GitLab · Dars 1)" "Docker стенди (GitLab · Дарс 1)"); A2 — $(t "VM da Omnibus, VM ichida tekshiriladi (GitLab · Dars 2)" "VM да Omnibus, VM ичида текширилади (GitLab · Дарс 2)"); A3–A6 — $(t "boshqaruv, zaxira, oʻrnatish usuli (GitLab · Dars 3)" "бошқарув, заҳира, ўрнатиш усули (GitLab · Дарс 3)"); ★ — $(t "murakkab" "мураккаб")${C_0}"
}
usage() {
  cat <<EOF
${C_B}Fido-Biznes Academy · GitLab · 1-qism lab${C_0}  v$LAB_VERSION

  $PROG --setup A           $(t "muhitni tayyorlash (~/gitlab-lab/stand, ~/gitlab-lab/hello, ~/gitlab-lab/a6)" "муҳитни тайёрлаш (~/gitlab-lab/stand, ~/gitlab-lab/hello, ~/gitlab-lab/a6)")
  $PROG --clean             $(t "1-qism obyektlarini oʻchirish" "1-қисм объектларини ўчириш")
  $PROG --list              $(t "topshiriqlar roʻyxati" "топшириқлар рўйхати")
  $PROG --task A1           $(t "topshiriq matni" "топшириқ матни")
  $PROG --hint A1           $(t "maslahat" "маслаҳат")
  $PROG --check A1          $(t "bitta topshiriqni tekshirish" "битта топшириқни текшириш")
  $PROG --check A|all       $(t "hammasini tekshirish" "ҳаммасини текшириш")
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
