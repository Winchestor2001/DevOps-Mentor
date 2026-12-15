import re, sys
OLD2 = open("old/part2.src.sh", encoding="utf-8").read()
OLD1 = open("old/part1.src.sh", encoding="utf-8").read()

def between(s, a, b):
    i = s.index(a); j = s.index(b, i)
    return s[i:j]

def ansi(s):
    return "$'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "\\n") + "'"

# ------------------------------------------------------------------ matnlar
T = {}   # id -> (task_lat, task_cyr, hint_lat, hint_cyr)
T["A1"] = (
"Compose stend: GitLab\n`~/gitlab-lab/stand/compose.yaml` yozing va ishga tushiring. Bitta servis: `gitlab` (`gitlab/gitlab-ce:19.5.3-ce.0` — versiya aniq, `latest` emas). `external_url 'http://localhost:8929'`, SSH porti 2222, portlar faqat `127.0.0.1` da (`8929→8929`, `2222→22`), uchta volume (`/etc/gitlab`, `/var/log/gitlab`, `/var/opt/gitlab`), `shm_size: 256m`, xotirani tejash sozlamalari. GitLab `healthy` boʻlsin.",
"Compose стенд: GitLab\n`~/gitlab-lab/stand/compose.yaml` ёзинг ва ишга туширинг. Битта сервис: `gitlab` (`gitlab/gitlab-ce:19.5.3-ce.0` — версия аниқ, `latest` эмас). `external_url 'http://localhost:8929'`, SSH порти 2222, портлар фақат `127.0.0.1` да (`8929→8929`, `2222→22`), учта volume (`/etc/gitlab`, `/var/log/gitlab`, `/var/opt/gitlab`), `shm_size: 256m`, хотирани тежаш созламалари. GitLab `healthy` бўлсин.",
"Dars 1 slaydidagi compose. `GITLAB_OMNIBUS_CONFIG: |` ichida: `external_url 'http://localhost:8929'`, `gitlab_rails['gitlab_shell_ssh_port'] = 2222`, `puma['worker_processes'] = 0`, `sidekiq['concurrency'] = 10`, `prometheus_monitoring['enable'] = false`. Port `8929:8929` — chunki external_url dagi port GitLab ichida ham tinglanadi. `docker compose up -d`, keyin `docker ps` da `(healthy)` ni kuting (3–5 daqiqa). Parol: `docker exec <gitlab> cat /etc/gitlab/initial_root_password`.",
"Дарс 1 слайдидаги compose. `GITLAB_OMNIBUS_CONFIG: |` ичида: `external_url 'http://localhost:8929'`, `gitlab_rails['gitlab_shell_ssh_port'] = 2222`, `puma['worker_processes'] = 0`, `sidekiq['concurrency'] = 10`, `prometheus_monitoring['enable'] = false`. Порт `8929:8929` — чунки external_url даги порт GitLab ичида ҳам тингланади. `docker compose up -d`, кейин `docker ps` да `(healthy)` ни кутинг (3–5 дақиқа). Парол: `docker exec <gitlab> cat /etc/gitlab/initial_root_password`.")
T["A2"] = (
"gitlab.rb: vaqt zonasi\nGitLab konteyneri ichidagi `/etc/gitlab/gitlab.rb` fayliga `gitlab_rails['time_zone'] = 'Asia/Tashkent'` qatorini qoʻshing (izoh belgisiz) va `gitlab-ctl reconfigure` bajaring. Sozlama `/etc/gitlab` volume ida qoladi.",
"gitlab.rb: вақт зонаси\nGitLab контейнери ичидаги `/etc/gitlab/gitlab.rb` файлига `gitlab_rails['time_zone'] = 'Asia/Tashkent'` қаторини қўшинг (изоҳ белгисиз) ва `gitlab-ctl reconfigure` бажаринг. Созлама `/etc/gitlab` volume ида қолади.",
"`docker exec -it <gitlab> bash`, soʻng `echo \"gitlab_rails['time_zone'] = 'Asia/Tashkent'\" >> /etc/gitlab/gitlab.rb` va `gitlab-ctl reconfigure` (1–2 daqiqa). `gitlab.rb` dagi oʻzgarish faqat `reconfigure` dan keyin kuchga kiradi. Tekshirish: `grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml`.",
"`docker exec -it <gitlab> bash`, сўнг `echo \"gitlab_rails['time_zone'] = 'Asia/Tashkent'\" >> /etc/gitlab/gitlab.rb` ва `gitlab-ctl reconfigure` (1–2 дақиқа). `gitlab.rb` даги ўзгариш фақат `reconfigure` дан кейин кучга киради. Текшириш: `grep time_zone /var/opt/gitlab/gitlab-rails/etc/gitlab.yml`.")
T["A3"] = (
"Guruh va loyiha\nGitLab ga `root` bilan kiring. `fba` guruhini va unda `hello` loyihasini yarating (ikkalasi ham private, loyiha boʻsh — README siz). `~/gitlab-lab/hello` repo sini unga push qiling: `main` branch, butun tarix bilan.",
"Гуруҳ ва лойиҳа\nGitLab га `root` билан киринг. `fba` гуруҳини ва унда `hello` лойиҳасини яратинг (иккаласи ҳам private, лойиҳа бўш — README сиз). `~/gitlab-lab/hello` репо сини унга push қилинг: `main` branch, бутун тарих билан.",
"UI: Groups → New group → `fba`; keyin New project → Create blank project, «Initialize repository with a README» belgisini olib tashlang. `cd ~/gitlab-lab/hello && git remote add origin http://localhost:8929/fba/hello.git && git push -u origin main`. Parol oʻrniga personal access token (`write_repository`) ishlatish mumkin.",
"UI: Groups → New group → `fba`; кейин New project → Create blank project, «Initialize repository with a README» белгисини олиб ташланг. `cd ~/gitlab-lab/hello && git remote add origin http://localhost:8929/fba/hello.git && git push -u origin main`. Парол ўрнига personal access token (`write_repository`) ишлатиш мумкин.")
T["A4"] = (
"Zaxira nusxa\n`hello` loyihasi yaratilgandan KEYIN `gitlab-backup create` bilan zaxira oling va `gitlab-secrets.json` ni konteynerdan `~/gitlab-lab/backup/` ga nusxalang. Zaxira fayli konteynerdagi `/var/opt/gitlab/backups/` da (volume da) qoladi.",
"Заҳира нусха\n`hello` лойиҳаси яратилгандан КЕЙИН `gitlab-backup create` билан заҳира олинг ва `gitlab-secrets.json` ни контейнердан `~/gitlab-lab/backup/` га нусхаланг. Заҳира файли контейнердаги `/var/opt/gitlab/backups/` да (volume да) қолади.",
"`docker exec -t <gitlab> gitlab-backup create` → `/var/opt/gitlab/backups/<vaqt>_gitlab_backup.tar`. Sirlar zaxiraga KIRMAYDI: `mkdir -p ~/gitlab-lab/backup && docker cp <gitlab>:/etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/`. Sirlarsiz tiklangan GitLab da shifrlangan maʼlumotlar (tokenlar, 2FA) oʻqilmaydi.",
"`docker exec -t <gitlab> gitlab-backup create` → `/var/opt/gitlab/backups/<вақт>_gitlab_backup.tar`. Сирлар заҳирага КИРМАЙДИ: `mkdir -p ~/gitlab-lab/backup && docker cp <gitlab>:/etc/gitlab/gitlab-secrets.json ~/gitlab-lab/backup/`. Сирларсиз тикланган GitLab да шифрланган маълумотлар (токенлар, 2FA) ўқилмайди.")
T["A5"] = (
"★ Zaxiradan tiklash\nAvval `fba` guruhida boʻsh `after-backup` loyihasini yarating, keyin `fba/hello` ni oʻchiring. Soʻng A4 dagi zaxiradan tiklang. Natija: `fba/hello` oʻz tarixi va oldingi `id` si bilan qaytgan, `after-backup` esa yoʻq (u zaxiradan keyin yaratilgan edi).",
"★ Заҳирадан тиклаш\nАввал `fba` гуруҳида бўш `after-backup` лойиҳасини яратинг, кейин `fba/hello` ни ўчиринг. Сўнг A4 даги заҳирадан тикланг. Натижа: `fba/hello` ўз тарихи ва олдинги `id` си билан қайтган, `after-backup` эса йўқ (у заҳирадан кейин яратилган эди).",
"Tiklashdan oldin `puma` va `sidekiq` ni toʻxtating: `docker exec <gitlab> gitlab-ctl stop puma` va `… stop sidekiq`. Soʻng `docker exec -it <gitlab> gitlab-backup restore BACKUP=<vaqt>_<sana>_<versiya>` (fayl nomidagi `_gitlab_backup.tar` siz) va savolga `yes`. Oxirida `gitlab-ctl reconfigure` va `gitlab-ctl restart`.",
"Тиклашдан олдин `puma` ва `sidekiq` ни тўхтатинг: `docker exec <gitlab> gitlab-ctl stop puma` ва `… stop sidekiq`. Сўнг `docker exec -it <gitlab> gitlab-backup restore BACKUP=<вақт>_<сана>_<версия>` (файл номидаги `_gitlab_backup.tar` сиз) ва саволга `yes`. Охирида `gitlab-ctl reconfigure` ва `gitlab-ctl restart`.")
T["A6"] = (
"★ Qaysi oʻrnatish usuli?\n`~/gitlab-lab/a6/stsenariylar.md` — beshta kompaniya. Har biri uchun GitLab ni qanday ishlatish kerak: `saas`, `omnibus`, `docker`, `hybrid`, `ha`. Javob: `~/gitlab-lab/javoblar1.txt` → `A6: a=… b=… c=… d=… e=…`.",
"★ Қайси ўрнатиш усули?\n`~/gitlab-lab/a6/stsenariylar.md` — бешта компания. Ҳар бири учун GitLab ни қандай ишлатиш керак: `saas`, `omnibus`, `docker`, `hybrid`, `ha`. Жавоб: `~/gitlab-lab/javoblar1.txt` → `A6: a=… b=… c=… d=… e=…`.",
"Bitta server — `omnibus` (1 000–2 000 foydalanuvchigacha, zaxira bilan); 3 000+ va toʻxtash qabul qilinmaydi — `ha`; Kubernetes jamoasi bor boʻlsa — `hybrid`; ops jamoasi yoʻq va kod bulutda boʻlishi mumkin — `saas`; oʻrganish — `docker`.",
"Битта сервер — `omnibus` (1 000–2 000 фойдаланувчигача, заҳира билан); 3 000+ ва тўхташ қабул қилинмайди — `ha`; Kubernetes жамоаси бор бўлса — `hybrid`; ops жамоаси йўқ ва код булутда бўлиши мумкин — `saas`; ўрганиш — `docker`.")

ids = list(T)
task_lines = "".join(f"    {i}) t {ansi(T[i][0])} {ansi(T[i][1])} ;;\n" for i in ids)
hint_lines = "".join(f"    {i}) t {ansi(T[i][2])} {ansi(T[i][3])} ;;\n" for i in ids)

# ------------------------------------------------------------------ eski bo'laklar
pre_start = OLD2.index("# shellcheck disable")
pre_end = OLD2.index("TASKS=(")
preamble = OLD2[pre_start:pre_end]
preamble = preamble.replace('LAB_VERSION="1.0 (2026-11-05)"', 'LAB_VERSION="2.0 (2026-11-18)"').replace('LAB_ID="fba-gitlab2"', 'LAB_ID="fba-gitlab1"')

helpers = between(OLD2, "# ================================================================ helpers", "# ================================================================ CHECKS")
helpers = helpers.replace('ST="$GL/.lab2"', 'ST="$GL/.lab1"')
helpers = helpers.replace('REG="127.0.0.1:5056"\n', 'ANS="$GL/javoblar1.txt"\n')
helpers = helpers.replace("(G1: compose up, ishga tushishi 3–5 daqiqa)", "(A1: compose up, ishga tushishi 3–5 daqiqa)")
helpers = helpers.replace("(G1: compose up, ишга тушиши 3–5 дақиқа)", "(A1: compose up, ишга тушиши 3–5 дақиқа)")
helpers = helpers.replace("loyihasi topilmadi (G2)", "loyihasi topilmadi (A3)").replace("лойиҳаси топилмади (G2)", "лойиҳаси топилмади (A3)")
helpers = helpers.replace("avval $PROG --setup G", "avval $PROG --setup A").replace("аввал $PROG --setup G", "аввал $PROG --setup A")
helpers = helpers.replace("gitlab-раилс", "gitlab-rails")
# runner / pipeline yordamchilari part1 da kerak emas
helpers = re.sub(r"^rn_ctr\(\).*\n", "", helpers, flags=re.M)
helpers = re.sub(r"^# pipelines PARAMS.*?\n^last_ok_main\(\).*?\n", "", helpers, flags=re.M | re.S)
helpers = re.sub(r"^trace\(\).*\n", "", helpers, flags=re.M)
helpers = re.sub(r"^pls\(\).*\n|^pl_jobs\(\).*\n", "", helpers, flags=re.M)
helpers += '''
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
gx() { docker exec "$(gl_ctr)" "$@"; }   # gitlab konteyneri ichida buyruq
'''
helpers = helpers.replace('GL_IMG_RE=', 'GL_IMG_RE=') 

chk_g2 = between(OLD2, "chk_G2() {", "chk_G3() {")
chk_g2 = chk_g2.replace("chk_G2", "chk_A3").replace("G2_BASE", "A3_BASE")

# ------------------------------------------------------------------ tekshiruvlar
CHECKS = r'''# ================================================================ CHECKS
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
if not re.search(r"external_url\s+[\x27\"]http://localhost:8929/?[\x27\"]", oc): out.append("EXT_URL")
if not re.search(r"gitlab_shell_ssh_port\x27?\]\s*=\s*2222", oc): out.append("SSH_PORT")
ps = {(p.get("host_ip"), str(p.get("published")), p.get("target")) for p in g.get("ports") or []}
if ("127.0.0.1", "8929", 8929) not in ps: out.append("P8929")
if ("127.0.0.1", "2222", 22) not in ps: out.append("P2222")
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
      EXT_URL) why "GITLAB_OMNIBUS_CONFIG: external_url 'http://localhost:8929'" ;;
      SSH_PORT) why "GITLAB_OMNIBUS_CONFIG: gitlab_rails['gitlab_shell_ssh_port'] = 2222" ;;
      P8929) why "$(t "port 127.0.0.1:8929 → 8929 (external_url porti bilan bir xil)" "порт 127.0.0.1:8929 → 8929 (external_url порти билан бир хил)")" ;;
      P2222) why "$(t "port 127.0.0.1:2222 → 22 (SSH)" "порт 127.0.0.1:2222 → 22 (SSH)")" ;;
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
  need_setup || return
  dok || return
  [[ -n "$(gl_ctr)" ]] || { why "$(t "gitlab konteyneri ishlamayapti (A1)" "gitlab контейнери ишламаяпти (A1)")"; return; }
  gx grep -qE "^[[:space:]]*gitlab_rails\['time_zone'\][[:space:]]*=[[:space:]]*['\"]Asia/Tashkent['\"]" /etc/gitlab/gitlab.rb 2>/dev/null \
    || { why "$(t "/etc/gitlab/gitlab.rb da faol (izohsiz) qator yoʻq: gitlab_rails['time_zone'] = 'Asia/Tashkent'" "/etc/gitlab/gitlab.rb да фаол (изоҳсиз) қатор йўқ: gitlab_rails['time_zone'] = 'Asia/Tashkent'")"; return; }
  gx grep -qE "^[[:space:]]*time_zone:[[:space:]]*['\"]?Asia/Tashkent" /var/opt/gitlab/gitlab-rails/etc/gitlab.yml 2>/dev/null \
    || why "$(t "gitlab.rb oʻzgargan, lekin kuchga kirmagan — gitlab-ctl reconfigure bajaring" "gitlab.rb ўзгарган, лекин кучга кирмаган — gitlab-ctl reconfigure бажаринг")"
}

''' + chk_g2 + r'''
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
  [[ $ok -eq 1 ]] || why "$(t "/var/opt/gitlab/backups/ da hello loyihasi yaratilgandan keyingi zaxira yoʻq — docker exec -t <gitlab> gitlab-backup create" "/var/opt/gitlab/backups/ да hello лойиҳаси яратилгандан кейинги заҳира йўқ — docker exec -t <gitlab> gitlab-backup create")"
  if [[ ! -s "$sec" ]] || ! python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$sec" 2>/dev/null; then
    why "$(t "~/gitlab-lab/backup/gitlab-secrets.json yoʻq yoki JSON emas (docker cp <gitlab>:/etc/gitlab/gitlab-secrets.json …)" "~/gitlab-lab/backup/gitlab-secrets.json йўқ ёки JSON эмас (docker cp <gitlab>:/etc/gitlab/gitlab-secrets.json …)")"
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

'''

# ------------------------------------------------------------------ setup
write_app = between(OLD2, "g() { git -C", "setup_G() {")
g_a6 = between(OLD1, "g_c10() {", "setup_C() {")
g_a6 = g_a6.replace("g_c10", "g_a6").replace('"$CI/c10/stsenariylar.md"', '"$GL/a6/stsenariylar.md"')
g_a6 = g_a6.replace("# C10 ·", "# A6 ·").replace("C10: a=", "A6: a=").replace("C10_{k}", "A6_{k}")
assert "C10" not in g_a6, "g_a6 da C10 qoldi"

SETUP = r'''setup_A() {
  dok >/dev/null 2>&1 || { bad "$(t "docker ishlamayapti yoki siz docker guruhida emassiz" "docker ишламаяпти ёки сиз docker гуруҳида эмассиз")"; exit 1; }
  command -v git >/dev/null || { bad "$(t "git oʻrnatilmagan" "git ўрнатилмаган")"; exit 1; }
  command -v python3 >/dev/null || { bad "$(t "python3 oʻrnatilmagan" "python3 ўрнатилмаган")"; exit 1; }
  command -v curl >/dev/null || { bad "$(t "curl oʻrnatilmagan" "curl ўрнатилмаган")"; exit 1; }
  mkdir -p "$GL" "$SD" "$ST" "$GL/a6"; chmod 700 "$ST"; touch "$ST/state"
  local mem
  mem="$(docker info -f '{{.MemTotal}}' 2>/dev/null)"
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

'''

# ------------------------------------------------------------------ runner/main
tail = OLD2[OLD2.index("# ================================================================ RUNNER"):]
tail = re.sub(r"^do_clean\(\) \{\n.*?^\}\n", "", tail, flags=re.M | re.S) if "do_clean() {" in tail else tail
tail = tail.replace("(G1–G10)", "(A1–A6)")
tail = tail.replace('do_setup() { case "${1:-}" in G|g) setup_G ;; *) bad "--setup G"; exit 2 ;; esac; }',
                    'do_setup() { case "${1:-}" in A|a) setup_A ;; *) bad "--setup A"; exit 2 ;; esac; }')
tail = tail.replace("ALL|G) ids_", "ALL|A) ids_")
tail = tail.replace("2-qism", "1-qism").replace("2-қисм", "1-қисм")
tail = tail.replace("GitLab CI/CD · 1-qism", "GitLab · 1-qism").replace("GitLab CI/CD · 1-қисм", "GitLab · 1-қисм")
tail = tail.replace("--setup G ", "--setup A ").replace("--task G3", "--task A1").replace("--hint G3", "--hint A1").replace("--check G3", "--check A1").replace("--check G|all", "--check A|all")
tail = tail.replace("(~/gitlab-lab/stand, ~/gitlab-lab/hello, registry $REG)", "(~/gitlab-lab/stand, ~/gitlab-lab/hello, ~/gitlab-lab/a6)")
tail = tail.replace("(~/gitlab-lab/stand, ~/gitlab-lab/hello, registry $REG)", "(~/gitlab-lab/stand, ~/gitlab-lab/hello, ~/gitlab-lab/a6)")
tail = re.sub(r'say "\$\{C_DIM\}G1–G3 — .*?\n',
  'say "${C_DIM}A1–A2 — $(t "stend va gitlab.rb (GitLab · Dars 1–2)" "стенд ва gitlab.rb (GitLab · Дарс 1–2)"); A3–A6 — $(t "boshqaruv, zaxira, oʻrnatish usuli (GitLab · Dars 3)" "бошқарув, заҳира, ўрнатиш усули (GitLab · Дарс 3)"); ★ — $(t "murakkab" "мураккаб")${C_0}"\n', tail, count=1, flags=re.S)

HEAD = '''#!/usr/bin/env bash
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
#  Dockersiz (Omnibus paket) oʻrnatish — Linux VM da qoʻlda, slaydlar boʻyicha: bu lab uni tekshirmaydi.
# =====================================================================
'''
OUT = (HEAD + preamble + "TASKS=(A1 A2 A3 A4 A5 A6)\ntask_text() {\n  case \"$1\" in\n" + task_lines + "  esac\n}\ntask_hint() {\n  case \"$1\" in\n" + hint_lines + "  esac\n}\n\n"
       + helpers + CHECKS + "# ================================================================ SETUP\n" + write_app + g_a6 + SETUP + tail)
# TASKS: preamble dan keyin ikki marta aniqlanmasin
open("newlab/part1.src.sh", "w", encoding="utf-8").write(OUT)
print("part1 OK", len(OUT.split("\n")))
