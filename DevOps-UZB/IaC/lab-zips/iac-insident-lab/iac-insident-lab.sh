#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · IaC · Insident lab (Dars 8) — birgalikda insident (INC1–INC8)
#  Foydalanish:
#    ./iac-insident-lab.sh --list                         insidentlar ro‘yxati va holati
#    ./iac-insident-lab.sh --setup INC1                   «buzilgan» holatni yaratadi (idempotent)
#    ./iac-insident-lab.sh --task INC1                    signal (alert) va boshlang‘ich qadam
#    ./iac-insident-lab.sh --hint INC1 [2]                maslahat: 1 — yo‘nalish, 2 — aniq buyruq
#    ./iac-insident-lab.sh --check INC1                   tekshirish (✓/✗)
#    ./iac-insident-lab.sh --reset INC1                   o‘chirib, boshidan buzilgan holatga qaytaradi
#    ./iac-insident-lab.sh --clean [INC1|all]             muhitni o‘chiradi (jarayonlar bilan)
#    ./iac-insident-lab.sh --target local                 (standart) Proxmox siz: local_file / terraform_data
#    ./iac-insident-lab.sh --lang latn|cyrl               matn tili (standart: latn)
#  INC1–INC4 bazaviy, INC5–INC8 ★ murakkab. ID o‘rniga all — hammasi.
#  Kerak: terraform, python3, git, curl; INC4/INC8 uchun ansible; INC8 uchun nginx.
#    Ubuntu 24.04: sudo apt install -y python3 git curl nginx ansible   (terraform — HashiCorp repo)
#    Rocky Linux 9: sudo dnf install -y python3 git curl nginx ansible-core
#  Muhit: ~/iac-lab/inc/INC<N> (FBA_INC_DIR bilan o‘zgartiriladi). ⚠ Faqat lab muhitida.
# =====================================================================
set -uo pipefail

LAB_VERSION="1.0 (2026-12-21)"
BASE="${FBA_INC_DIR:-$HOME/iac-lab/inc}"
TARGET="local"
LAB_LANG="${LAB_LANG:-${FBA_YOZUV:-latn}}"
SRV_PORT="${FBA_INC_PORT:-8765}"      # INC1: state serveri (GitLab http backend o‘rnida)
WEB_PORT="${FBA_INC_WEB_PORT:-8088}"  # INC8: nginx
ALL_IDS="INC1 INC2 INC3 INC4 INC5 INC6 INC7 INC8"

if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_B=""; C_0=""
fi
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }
pick() { if [[ "$LAB_LANG" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

export TF_IN_AUTOMATION=1 TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$BASE/.plugin-cache}"
export ANSIBLE_LOCALHOST_WARNING=False ANSIBLE_INVENTORY_UNPARSED_WARNING=False ANSIBLE_NOCOLOR=1 ANSIBLE_NOCOWS=1

D() { printf '%s/%s' "$BASE" "$1"; }                       # D INC1 -> ish papkasi
tf() { local d="$1"; shift; terraform -chdir="$d" "$@"; }  # tf <dir> <args>
tfq() { local d="$1"; shift; terraform -chdir="$d" "$@" -input=false -no-color; }
need() { local c miss=0; for c in "$@"; do command -v "$c" >/dev/null 2>&1 || { bad "$c $(pick "topilmadi" "топилмади")"; miss=1; }; done; return $miss; }
q() {   # jimgina bajaradi; xato bo‘lsa chiqishni ko‘rsatadi
  local out
  if ! out="$("$@" 2>&1)"; then bad "$(pick "buyruq xato" "буйруқ хато"): $*"; printf '%s\n' "$out" | tail -15; return 1; fi
}

# ---------------------------------------------------------------- matnlar
title_of() {
  case "$1" in
    INC1) pick "apply o‘rtada uzildi: state lock" "apply ўртада узилди: state lock" ;;
    INC2) pick "VM qo‘lda o‘zgartirildi: drift" "VM қўлда ўзгартирилди: drift" ;;
    INC3) pick "resurs nomi o‘zgardi: destroy + create" "ресурс номи ўзгарди: destroy + create" ;;
    INC4) pick "playbook har safar changed (idempotentlik)" "playbook ҳар сафар changed (идемпотентлик)" ;;
    INC5) pick "tfstate yo‘qoldi: tiklash va import" "tfstate йўқолди: тиклаш ва import" ;;
    INC6) pick "parol output va state da ochiq" "парол output ва state да очиқ" ;;
    INC7) pick "lock fayl o‘chdi: provider versiyasi siljidi" "lock файл ўчди: provider версияси силжиди" ;;
    INC8) pick "nginx konfigi buzildi, sayt yiqildi" "nginx конфиги бузилди, сайт йиқилди" ;;
  esac
}
level_of() { case "$1" in INC[5-8]) printf '★' ;; *) printf ' ' ;; esac; }

signal_text() {
  case "$1" in
    INC1) say "$(pick "CI dagi \`terraform apply\` 47 daqiqa oldin uzildi. Endi har bir pipeline «state lock» da qotib qolmoqda." \
                      "CI даги \`terraform apply\` 47 дақиқа олдин узилди. Энди ҳар бир pipeline «state lock» да қотиб қолмоқда.")" ;;
    INC2) say "$(pick "Monitoring: web VM RAM 4096 ko‘rsatyapti, kodda esa 2048. \`plan\` kutilmagan diff chiqaryapti." \
                      "Мониторинг: web VM RAM 4096 кўрсатяпти, кодда эса 2048. \`plan\` кутилмаган diff чиқаряпти.")" ;;
    INC3) say "$(pick "Code review dan keyin db resursi \`db\` dan \`database\` ga qayta nomlandi. \`plan\` esa db VM ni o‘chirib, qaytadan yaratmoqchi." \
                      "Code review дан кейин db ресурси \`db\` дан \`database\` га қайта номланди. \`plan\` эса db VM ни ўчириб, қайтадан яратмоқчи.")" ;;
    INC4) say "$(pick "Playbook har ishga tushganda \`changed\` deydi — hech narsa o‘zgarmagan bo‘lsa ham. Hisobotda haqiqiy o‘zgarishni ko‘rib bo‘lmaydi." \
                      "Playbook ҳар ишга тушганда \`changed\` дейди — ҳеч нарса ўзгармаган бўлса ҳам. Ҳисоботда ҳақиқий ўзгаришни кўриб бўлмайди.")" ;;
    INC5) say "$(pick "Kimdir lab VM dagi \`terraform.tfstate\` ni o‘chirib yubordi. \`plan\` 3 ta resursni ham yangidan yaratmoqchi." \
                      "Кимдир лаб VM даги \`terraform.tfstate\` ни ўчириб юборди. \`plan\` 3 та ресурсни ҳам янгидан яратмоқчи.")" ;;
    INC6) say "$(pick "Security audit: \`terraform plan\` loglari va \`terraform output\` da DB paroli ochiq ko‘rinadi. CI loglarini hamma ko‘radi." \
                      "Security audit: \`terraform plan\` логлари ва \`terraform output\` да DB пароли очиқ кўринади. CI логларини ҳамма кўради.")" ;;
    INC7) say "$(pick "CI da \`terraform init\` o‘tdi, lekin \`validate\` qizil — kecha hammasi ishlagan edi. Hech kim providerni yangilamagan deydi." \
                      "CI да \`terraform init\` ўтди, лекин \`validate\` қизил — кеча ҳаммаси ишлаган эди. Ҳеч ким providerни янгиламаган дейди.")" ;;
    INC8) say "$(pick "Yangi konfig deploy bo‘lmayapti: playbook xato bilan to‘xtaydi. Parolni tuzatib qayta ishga tushirgach — sayt yiqildi (\`curl localhost:$WEB_PORT\` — Connection refused)." \
                      "Янги конфиг deploy бўлмаяпти: playbook хато билан тўхтайди. Паролни тузатиб қайта ишга туширгач — сайт йиқилди (\`curl localhost:$WEB_PORT\` — Connection refused).")" ;;
  esac
}
first_step() {
  local d; d="$(D "$1")"
  case "$1" in
    INC1) say "  cd $d && terraform plan" ;;
    INC2) say "  cd $d && terraform plan   # keyin: terraform plan -refresh-only" ;;
    INC3) say "  cd $d && terraform plan" ;;
    INC4) say "  cd $d && ansible-playbook site.yml   # ikki marta ishga tushiring" ;;
    INC5) say "  cd $d && ls -a && terraform plan" ;;
    INC6) say "  cd $d && terraform plan && terraform output" ;;
    INC7) say "  cd $d && git log --stat --oneline && terraform init && terraform validate" ;;
    INC8) say "  cd $d && curl -sS localhost:$WEB_PORT ; ansible-playbook site.yml   # Vault xatosini tuzatib, qayta ishga tushiring; keyin curl" ;;
  esac
}
hint_text() {
  local n="${2:-1}"
  case "$1:$n" in
    INC1:1) say "$(pick "Xatodagi \`ID=...\` — lock ning ID si. Lock kimniki va qachondan? \`curl -s http://127.0.0.1:$SRV_PORT/lock\` (GitLab da: Operate → Terraform states). Egasi hali ishlayaptimi, yoki jarayon o‘lganmi?" \
                        "Хатодаги \`ID=...\` — lock нинг ID си. Lock кимники ва қачондан? \`curl -s http://127.0.0.1:$SRV_PORT/lock\` (GitLab да: Operate → Terraform states). Эгаси ҳали ишлаяптими, ёки жараён ўлганми?")" ;;
    INC1:2) say "terraform force-unlock <ID>      # $(pick "ID — xatodagi \`ID=\` qiymati; «yes» deb tasdiqlang. Keyin: terraform apply" "ID — хатодаги \`ID=\` қиймати; «yes» деб тасдиқланг. Кейин: terraform apply")"
            say "  ⚠ $(pick "force-unlock faqat lock egasi o‘lganiga ishonch hosil qilgach, lab muhitida." "force-unlock фақат lock эгаси ўлганига ишонч ҳосил қилгач, лаб муҳитида.")" ;;
    INC2:1) say "$(pick "\`plan -refresh-only\` Terraform nimani «tashqarida o‘zgargan» deb ko‘rayotganini ko‘rsatadi. Qaror: qaytarasizmi (kod haq) yoki kodga qabul qilasizmi (qo‘lda o‘zgarish to‘g‘ri)?" \
                        "\`plan -refresh-only\` Terraform нимани «ташқарида ўзгарган» деб кўраётганини кўрсатади. Қарор: қайтарасизми (код ҳақ) ёки кодга қабул қиласизми (қўлда ўзгариш тўғри)?")" ;;
    INC2:2) say "$(pick "Qaytarish: \`terraform apply\`. Qabul qilish: vm-web.txt dagi qiymatni main.tf ga ko‘chiring → \`terraform apply\` → \`terraform plan\` (No changes)." \
                        "Қайтариш: \`terraform apply\`. Қабул қилиш: vm-web.txt даги қийматни main.tf га кўчиринг → \`terraform apply\` → \`terraform plan\` (No changes).")"
            say "$(pick "Eslatma: bu labda provider o‘zgargan faylni «yo‘qolgan» deb ko‘radi; Proxmox VM da bu \`~ memory = 2048 -> 4096\` ko‘rinishida bo‘ladi." \
                        "Эслатма: бу лабда provider ўзгарган файлни «йўқолган» деб кўради; Proxmox VM да бу \`~ memory = 2048 -> 4096\` кўринишида бўлади.")" ;;
    INC3:1) say "$(pick "Terraform nom o‘zgarishini «eskisini o‘chir + yangisini yarat» deb tushunadi. Uni state da eski → yangi nomga ko‘chirish kerak: kodda \`moved\` bloki yoki \`terraform state mv\`." \
                        "Terraform ном ўзгаришини «эскисини ўчир + янгисини ярат» деб тушунади. Уни state да эски → янги номга кўчириш керак: кодда \`moved\` блоки ёки \`terraform state mv\`.")" ;;
    INC3:2) say 'moved { from = local_file.db   to = local_file.database }     # yoki: terraform state mv local_file.db local_file.database'
            say "$(pick "Keyin database resursiga himoya qo‘shing: \`lifecycle { prevent_destroy = true }\`." "Кейин database ресурсига ҳимоя қўшинг: \`lifecycle { prevent_destroy = true }\`.")" ;;
    INC4:1) say "$(pick "Har task uchun so‘rang: bu holatni tavsiflaydimi (modul) yoki buyruq bajaradimi? Buyruq kerak bo‘lsa — qachon «o‘zgardi» deyilishini o‘zingiz belgilang." \
                        "Ҳар task учун сўранг: бу ҳолатни тавсифлайдими (модул) ёки буйруқ бажарадими? Буйруқ керак бўлса — қачон «ўзгарди» дейилишини ўзингиз белгиланг.")" ;;
    INC4:2) say "$(pick "mkdir → \`file: state=directory\`; cp → \`copy:\`; echo > fayl → \`copy: content=\` yoki command ga \`creates:\`; cat → \`changed_when: false\`." \
                        "mkdir → \`file: state=directory\`; cp → \`copy:\`; echo > файл → \`copy: content=\` ёки command га \`creates:\`; cat → \`changed_when: false\`.")" ;;
    INC5:1) say "$(pick "\`terraform.tfstate.backup\` — oxirgi apply dan oldingi holat. Undan nima tiklanadi, nima yetishmaydi? Yetishmaganini \`import\` bilan qaytaring (id lar ids.txt da)." \
                        "\`terraform.tfstate.backup\` — охирги apply дан олдинги ҳолат. Ундан нима тикланади, нима етишмайди? Етишмаганини \`import\` билан қайтаринг (id лар ids.txt да).")" ;;
    INC5:2) say 'cp terraform.tfstate.backup terraform.tfstate ; terraform plan   # nima yetishmaydi?'
            say 'import { to = terraform_data.cache  id = "<ids.txt dagi id>" }     # keyin: terraform apply' ;;
    INC6:1) say "$(pick "Ikki alohida masala: (1) CLI chiqishida yashirish — \`sensitive\`; (2) state faylda baribir ochiq — \`grep\` bilan tekshiring. Parol allaqachon oqqan deb hisoblang." \
                        "Икки алоҳида масала: (1) CLI чиқишида яшириш — \`sensitive\`; (2) state файлда барибир очиқ — \`grep\` билан текширинг. Парол аллақачон оққан деб ҳисобланг.")" ;;
    INC6:2) say "$(pick "variable va output ga \`sensitive = true\`; parolni main.tf dan olib, terraform.tfvars ga YANGI qiymat bilan; apply; .gitignore ga *.tfstate* va *.tfvars; eski parol \`terraform.tfstate.backup\` da ham qoladi!" \
                        "variable ва output га \`sensitive = true\`; паролни main.tf дан олиб, terraform.tfvars га ЯНГИ қиймат билан; apply; .gitignore га *.tfstate* ва *.tfvars; эски парол \`terraform.tfstate.backup\` да ҳам қолади!")" ;;
    INC7:1) say "$(pick "\`terraform providers\` va \`git log -p\` — kecha bilan bugun orasida nima o‘zgardi? Provider versiyasini nima belgilaydi, va u qayerda saqlanadi?" \
                        "\`terraform providers\` ва \`git log -p\` — кеча билан бугун орасида нима ўзгарди? Provider версиясини нима белгилайди, ва у қаерда сақланади?")" ;;
    INC7:2) say 'versions.tf: version = "~> 3.4"   +   git show HEAD~1:.terraform.lock.hcl   (yoki: terraform init -upgrade dan keyin 3.x ni tekshiring)'
            say "$(pick ".gitignore dan lock faylni olib tashlang, \`git add .terraform.lock.hcl versions.tf\`." ".gitignore дан lock файлни олиб ташланг, \`git add .terraform.lock.hcl versions.tf\`.")" ;;
    INC8:1) say "$(pick "Ikki muammo ketma-ket: (1) Vault paroli; (2) shablondagi xato. \`nginx -t\` konfigni qo‘llashdan OLDIN tekshiradi — buni playbook ga qanday joylash mumkin?" \
                        "Икки муаммо кетма-кет: (1) Vault пароли; (2) шаблондаги хато. \`nginx -t\` конфигни қўллашдан ОЛДИН текширади — буни playbook га қандай жойлаш мумкин?")" ;;
    INC8:2) say "$(pick ".vault_pass ichida demo parol: lab-vault-demo. template task: \`validate: nginx -t -p {{ lab_dir }} -e {{ lab_dir }}/logs/error.log -c %s\`. Sinash: \`ansible-playbook site.yml --check --diff\`." \
                        ".vault_pass ичида демо парол: lab-vault-demo. template task: \`validate: nginx -t -p {{ lab_dir }} -e {{ lab_dir }}/logs/error.log -c %s\`. Синаш: \`ansible-playbook site.yml --check --diff\`.")" ;;
    *) say "$(pick "Noma'lum insident/bosqich: $1 $n" "Номаълум инцидент/босқич: $1 $n")"; return 1 ;;
  esac
}
task_text() {
  local id="$1"
  local lv=""; [[ "$id" == INC[5-8] ]] && lv=" ★"
  head1 "$id$lv — $(title_of "$id")"
  say "$(pick "Signal:" "Сигнал:")"; signal_text "$id"
  say "$(pick "Birinchi qadam:" "Биринчи қадам:")"; first_step "$id"
  say "$(pick "Maslahat: --hint $id   |   Tekshirish: --check $id" "Маслаҳат: --hint $id   |   Текшириш: --check $id")"
}

# ---------------------------------------------------------------- umumiy fixture yordamchilari
stop_pid() {   # stop_pid <pidfile> <kutilgan buyruq qismi>: faqat shu lab jarayonini to‘xtatadi, tugashini kutadi
  local f="$1" want="$2" pid i; [[ -f "$f" ]] || return 0
  pid="$(cat "$f" 2>/dev/null)"; [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  ps -p "$pid" -o command= 2>/dev/null | grep -q "$want" || return 0
  kill "$pid" 2>/dev/null
  for i in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$pid" 2>/dev/null || break; sleep 0.3; done
}
rm_dir() {   # ish papkasini jarayonlari bilan olib tashlaydi
  local id="$1" d; d="$(D "$id")"
  case "$id" in
    INC1) stop_pid "$d/server/pid" stateserver.py ;;
    INC8) stop_pid "$d/nginx.pid" nginx ;;
  esac
  rm -rf "$d"
}
fresh() { rm_dir "$1"; mkdir -p "$(D "$1")" "$TF_PLUGIN_CACHE_DIR"; }
tf_provider_local() { cat <<'EOF'
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
  }
}
EOF
}
done_msg() {
  local id="$1"
  ok "$id $(pick "tayyor (buzilgan holat): " "тайёр (бузилган ҳолат): ")$(D "$id")"
  head1 "$(pick "Signal" "Сигнал")"; signal_text "$id"
  say "$(pick "Birinchi qadam:" "Биринчи қадам:")"; first_step "$id"
}

# ---------------------------------------------------------------- INC1: state lock (mock GitLab http backend)
write_stateserver() { cat > "$1" <<'PYEOF'
#!/usr/bin/env python3
# Lab uchun kichik «GitLab state» serveri: Terraform http backend (state + LOCK/UNLOCK).
import json, os, sys, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
D, PORT = sys.argv[1], int(sys.argv[2])
S, L, E = (os.path.join(D, n) for n in ("state.json", "lock.json", "events.log"))
mu = threading.Lock()
def log(m):
    with open(E, "a") as f: f.write(m + "\n")
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _send(self, code, body=b""):
        self.send_response(code); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def _body(self):
        n = int(self.headers.get("Content-Length") or 0); return self.rfile.read(n) if n else b""
    def do_GET(self):
        if self.path.startswith("/state") and os.path.exists(S): self._send(200, open(S, "rb").read())
        elif self.path.startswith("/lock") and os.path.exists(L): self._send(200, open(L, "rb").read())   # «UI»: lock kimniki
        else: self._send(404)
    def do_POST(self):
        if self.path.startswith("/state"):
            with open(S, "wb") as f: f.write(self._body())
            self._send(200)
        else: self._send(404)
    def do_DELETE(self):
        if os.path.exists(S): os.remove(S)
        self._send(200)
    def do_LOCK(self):
        b = self._body()
        with mu:
            if os.path.exists(L):
                self._send(423, open(L, "rb").read()); log("LOCK-DENIED")
            else:
                open(L, "wb").write(b); self._send(200); log("LOCK " + json.loads(b or b"{}").get("ID", "?"))
    def do_UNLOCK(self):
        b = self._body()
        with mu:
            if not os.path.exists(L): self._send(200); return
            cur = json.loads(open(L, "rb").read() or b"{}").get("ID")
            req = json.loads(b or b"{}").get("ID")
            if req and req != cur: self._send(409, open(L, "rb").read()); log("UNLOCK-MISMATCH " + str(req)); return
            os.remove(L); self._send(200)
            info = json.loads(b or b"{}")
            log(("UNLOCK " if info.get("Operation") else "FORCE-UNLOCK ") + str(cur))   # force-unlock faqat ID yuboradi
ThreadingHTTPServer(("127.0.0.1", PORT), H).serve_forever()
PYEOF
}
srv_up() { curl -s -m 2 -o /dev/null "http://127.0.0.1:$SRV_PORT/state"; }
srv_start() {
  local d="$1"
  srv_up && return 0
  nohup python3 "$d/server/stateserver.py" "$d/server" "$SRV_PORT" >"$d/server/server.log" 2>&1 &
  echo $! > "$d/server/pid"
  local i; for i in 1 2 3 4 5 6 7 8 9 10; do srv_up && return 0; sleep 0.3; done
  bad "$(pick "state serveri ishga tushmadi (port $SRV_PORT band?)" "state сервери ишга тушмади (port $SRV_PORT банд?)")"; return 1
}
setup_INC1() {
  local d; d="$(D INC1)"; need terraform python3 curl || return 1
  srv_up && [[ ! -f "$d/server/pid" ]] && { bad "$(pick "port $SRV_PORT band (boshqa jarayon)" "port $SRV_PORT банд (бошқа жараён)")"; return 1; }
  fresh INC1; mkdir -p "$d/server"; write_stateserver "$d/server/stateserver.py"
  srv_start "$d" || return 1
  { tf_provider_local; cat <<EOF

terraform {
  backend "http" {
    address        = "http://127.0.0.1:$SRV_PORT/state"
    lock_address   = "http://127.0.0.1:$SRV_PORT/lock"
    unlock_address = "http://127.0.0.1:$SRV_PORT/lock"
  }
}

resource "local_file" "release" {
  filename = "\${path.module}/release.txt"
  content  = "release=1.4.0\n"
}
EOF
  } > "$d/main.tf"
  q tfq "$d" init || return 1
  q tfq "$d" apply -auto-approve || return 1
  # «uzilgan apply» qoldirgan yetim lock; kod esa yangi relizga o‘zgartirilgan
  sed -i.bak 's/release=1.4.0/release=1.5.0/' "$d/main.tf" && rm -f "$d/main.tf.bak"
  local ver id; ver="$(terraform version | sed -n '1s/^Terraform v//p')"
  id="$(python3 -c 'import uuid;print(uuid.uuid4())')"
  python3 - "$id" "$ver" > "$d/server/lock.planted" <<'PY'
import json, sys, datetime
t = (datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=47)).strftime("%Y-%m-%dT%H:%M:%S.000000Z")
print(json.dumps({"ID": sys.argv[1], "Operation": "OperationTypeApply", "Info": "", "Who": "gitlab-runner@ci-02", "Version": sys.argv[2], "Created": t, "Path": ""}))
PY
  q curl -s -m 5 -X LOCK --data @"$d/server/lock.planted" "http://127.0.0.1:$SRV_PORT/lock" || return 1
  : > "$d/server/events.log"   # talaba harakatlari uchun toza jurnal
  done_msg INC1
}
check_INC1() {
  local d rc=1 miss=""; d="$(D INC1)"
  [[ -f "$d/main.tf" ]] || { bad "$(pick "avval --setup INC1" "аввал --setup INC1")"; return 1; }
  srv_start "$d" || return 1
  [[ -f "$d/server/lock.json" ]] && miss+=" $(pick "lock hali turibdi" "lock ҳали турибди")"
  grep -q '^FORCE-UNLOCK ' "$d/server/events.log" 2>/dev/null || miss+=" $(pick "force-unlock bajarilmagan" "force-unlock бажарилмаган")"
  tf "$d" state list 2>/dev/null | grep -q '^local_file\.release$' || miss+=" state(local_file.release)"
  tfq "$d" plan -detailed-exitcode >/dev/null 2>&1; [[ $? -eq 0 ]] || miss+=" $(pick "plan toza emas (apply qiling)" "plan тоза эмас (apply қилинг)")"
  grep -q 'release=1.5.0' "$d/release.txt" 2>/dev/null || miss+=" release.txt"
  if [[ -z "$miss" ]]; then ok "$(pick "lock olindi, apply tugadi, plan toza" "lock олинди, apply тугади, plan тоза")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC2: drift
setup_INC2() {
  local d; d="$(D INC2)"; need terraform || return 1
  fresh INC2
  { tf_provider_local; cat <<'EOF'

resource "local_file" "web" {
  filename = "${path.module}/vm-web.txt"
  content  = "name=web\nram=2048\nowner=iac\n"
}

resource "local_file" "db" {
  filename = "${path.module}/vm-db.txt"
  content  = "name=db\nram=4096\nowner=iac\n"
}
EOF
  } > "$d/main.tf"
  q tfq "$d" init || return 1
  q tfq "$d" apply -auto-approve || return 1
  printf 'name=web\nram=4096\nowner=ali-manual\n' > "$d/vm-web.txt"    # kimdir «qo‘lda» o‘zgartirdi
  done_msg INC2
}
check_INC2() {
  local d rc=1 miss="" how=""; d="$(D INC2)"
  [[ -f "$d/main.tf" ]] || { bad "$(pick "avval --setup INC2" "аввал --setup INC2")"; return 1; }
  tfq "$d" plan -detailed-exitcode >/dev/null 2>&1; [[ $? -eq 0 ]] || miss+=" $(pick "plan toza emas" "plan тоза эмас")"
  tf "$d" state list 2>/dev/null | grep -q '^local_file\.web$' || miss+=" state(local_file.web)"
  grep -q 'owner=iac' "$d/vm-db.txt" 2>/dev/null || miss+=" vm-db.txt"
  if grep -q 'ram=2048' "$d/vm-web.txt" 2>/dev/null; then how="$(pick "qo‘lda o‘zgarish qaytarildi (kod haq)" "қўлда ўзгариш қайтарилди (код ҳақ)")"
  elif grep -q 'ram=4096' "$d/main.tf" 2>/dev/null && grep -q 'ram=4096' "$d/vm-web.txt" 2>/dev/null; then how="$(pick "o‘zgarish kodga qabul qilindi" "ўзгариш кодга қабул қилинди")"
  else miss+=" $(pick "kod va vm-web.txt mos emas" "код ва vm-web.txt мос эмас")"; fi
  if [[ -z "$miss" ]]; then ok "plan toza — $how"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC3: rename
setup_INC3() {
  local d; d="$(D INC3)"; need terraform || return 1
  fresh INC3
  { tf_provider_local; cat <<'EOF'

resource "local_file" "web" {
  filename = "${path.module}/vm-web.txt"
  content  = "name=web\nram=2048\n"
}

resource "local_file" "db" {
  filename = "${path.module}/vm-db.txt"
  content  = "name=db\nram=8192\n"
}
EOF
  } > "$d/main.tf"
  q tfq "$d" init || return 1
  q tfq "$d" apply -auto-approve || return 1
  sed -i.bak 's/resource "local_file" "db"/resource "local_file" "database"/' "$d/main.tf" && rm -f "$d/main.tf.bak"   # «refaktoring»
  done_msg INC3
}
check_INC3() {
  local d rc=1 miss=""; d="$(D INC3)"
  [[ -f "$d/main.tf" ]] || { bad "$(pick "avval --setup INC3" "аввал --setup INC3")"; return 1; }
  local sl; sl="$(tf "$d" state list 2>/dev/null)"
  grep -q '^local_file\.database$' <<<"$sl" || miss+=" state(local_file.database)"
  grep -q '^local_file\.db$' <<<"$sl" && miss+=" state(local_file.db $(pick "hali bor" "ҳали бор"))"
  tfq "$d" plan -detailed-exitcode >/dev/null 2>&1; [[ $? -eq 0 ]] || miss+=" $(pick "plan toza emas" "plan тоза эмас")"
  grep -v '^[[:space:]]*#' "$d/main.tf" | grep -Eq 'prevent_destroy[[:space:]]*=[[:space:]]*true' || miss+=" prevent_destroy"
  grep -q 'ram=8192' "$d/vm-db.txt" 2>/dev/null || miss+=" vm-db.txt"
  if [[ -z "$miss" ]]; then ok "$(pick "nom state da ko‘chirildi, plan toza, prevent_destroy bor" "ном state да кўчирилди, plan тоза, prevent_destroy бор")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC4: idempotentlik (Ansible)
setup_INC4() {
  local d; d="$(D INC4)"; need ansible-playbook || return 1
  fresh INC4; mkdir -p "$d/files"
  printf 'listen=8088\nworkers=2\n' > "$d/files/app.conf"
  printf 'localhost ansible_connection=local ansible_python_interpreter="{{ ansible_playbook_python }}"\n' > "$d/inventory.ini"
  printf '[defaults]\ninventory = inventory.ini\nretry_files_enabled = False\n' > "$d/ansible.cfg"
  cat > "$d/site.yml" <<'EOF'
- name: Deploy app (har ishga tushganda changed!)
  hosts: all
  gather_facts: false
  vars:
    out_dir: "{{ playbook_dir }}/out"
  tasks:
    - name: Papka yaratish
      ansible.builtin.command: mkdir -p {{ out_dir }}

    - name: Konfigni nusxalash
      ansible.builtin.shell: cp {{ playbook_dir }}/files/app.conf {{ out_dir }}/app.conf

    - name: Versiya faylini yozish
      ansible.builtin.shell: echo "release=1.4.0" > {{ out_dir }}/VERSION

    - name: Versiyani o‘qish
      ansible.builtin.command: cat {{ out_dir }}/VERSION
      register: ver
EOF
  done_msg INC4
}
ap_changed() { # ap_changed <dir> -> changed= qiymati; failed/unreachable > 0 bo‘lsa bo‘sh
  local recap; recap="$( ( cd "$1" && ansible-playbook site.yml 2>&1 ) | grep -E 'changed=[0-9]+' | tail -1)"
  [[ "$recap" =~ failed=0 && "$recap" =~ unreachable=0 ]] || return 0
  sed -n 's/.*changed=\([0-9]*\).*/\1/p' <<<"$recap"
}
check_INC4() {
  local d rc=1 miss="" c1 c2; d="$(D INC4)"
  [[ -f "$d/site.yml" ]] || { bad "$(pick "avval --setup INC4" "аввал --setup INC4")"; return 1; }
  c1="$(ap_changed "$d")"; c2="$(ap_changed "$d")"
  [[ -n "$c2" ]] || miss+=" $(pick "playbook xato bilan tugadi (ansible-playbook site.yml)" "playbook хато билан тугади (ansible-playbook site.yml)")"
  [[ -n "$c2" && "$c2" != 0 ]] && miss+=" $(pick "2-ishga tushirishda changed=$c2 (kerak: 0)" "2-ишга туширишда changed=$c2 (керак: 0)")"
  cmp -s "$d/files/app.conf" "$d/out/app.conf" 2>/dev/null || miss+=" out/app.conf"
  grep -q '^release=1.4.0$' "$d/out/VERSION" 2>/dev/null || miss+=" out/VERSION"
  if [[ -z "$miss" ]]; then ok "$(pick "ikkinchi ishga tushirish: changed=0, natija fayllari joyida" "иккинчи ишга тушириш: changed=0, натижа файллари жойида")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC5 ★: tfstate yo‘qoldi
setup_INC5() {
  local d; d="$(D INC5)"; need terraform python3 || return 1
  fresh INC5
  cat > "$d/main.tf" <<'EOF'
resource "terraform_data" "web" {
  input = { name = "iac-web", vmid = 101 }
}

resource "terraform_data" "db" {
  input = { name = "iac-db", vmid = 102 }
}
EOF
  q tfq "$d" init || return 1
  q tfq "$d" apply -auto-approve || return 1
  cat >> "$d/main.tf" <<'EOF'

resource "terraform_data" "cache" {
  input = { name = "iac-cache", vmid = 103 }
}
EOF
  q tfq "$d" apply -auto-approve || return 1      # shundan keyin .tfstate.backup = web+db holati
  : > "$d/ids.txt"
  local r id
  for r in web db cache; do
    id="$(tf "$d" state show -no-color "terraform_data.$r" | awk '$1=="id"{gsub(/"/,"",$3);print $3}')"
    printf '%s=%s\n' "$r" "$id" >> "$d/ids.txt"
  done
  rm -f "$d/terraform.tfstate"                     # «kimdir o‘chirib yubordi»
  [[ -f "$d/terraform.tfstate.backup" ]] || { bad "terraform.tfstate.backup $(pick "yo‘q" "йўқ")"; return 1; }
  done_msg INC5
}
check_INC5() {
  local d rc=1 miss="" r want got; d="$(D INC5)"
  [[ -f "$d/ids.txt" ]] || { bad "$(pick "avval --setup INC5" "аввал --setup INC5")"; return 1; }
  for r in web db cache; do
    want="$(sed -n "s/^$r=//p" "$d/ids.txt")"
    got="$(tf "$d" state show -no-color "terraform_data.$r" 2>/dev/null | awk '$1=="id"{gsub(/"/,"",$3);print $3}')"
    if [[ -z "$got" ]]; then miss+=" state($r)"
    elif [[ "$got" != "$want" ]]; then miss+=" $(pick "$r: id boshqa — qayta yaratilgan, import emas" "$r: id бошқа — қайта яратилган, import эмас")"; fi
  done
  tfq "$d" plan -detailed-exitcode >/dev/null 2>&1; [[ $? -eq 0 ]] || miss+=" $(pick "plan toza emas" "plan тоза эмас")"
  if [[ -z "$miss" ]]; then ok "$(pick "3 ta resurs state da, id lar asl (ids.txt), plan toza" "3 та ресурс state да, id лар асл (ids.txt), plan тоза")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC6 ★: parol oqishi
OLD_PW="DemoPass-2024-OLD"
setup_INC6() {
  local d; d="$(D INC6)"; need terraform || return 1
  fresh INC6
  cat > "$d/main.tf" <<EOF
variable "db_password" {
  type    = string
  default = "$OLD_PW"
}

resource "terraform_data" "db" {
  input = {
    name     = "iac-db"
    password = var.db_password
  }
}

output "db_password" {
  value = var.db_password
}
EOF
  q tfq "$d" init || return 1
  q tfq "$d" apply -auto-approve || return 1
  done_msg INC6
}
check_INC6() {
  local d rc=1 miss="" out; d="$(D INC6)"
  [[ -f "$d/main.tf" ]] || { bad "$(pick "avval --setup INC6" "аввал --setup INC6")"; return 1; }
  grep -q "$OLD_PW" "$d/main.tf" "$d"/*.tfvars 2>/dev/null && miss+=" $(pick "eski parol kodda" "эски парол кодда")"
  grep -q "$OLD_PW" "$d"/terraform.tfstate* 2>/dev/null && miss+=" $(pick "eski parol state/backup da" "эски парол state/backup да")"
  out="$(tf "$d" output -no-color 2>&1)"; grep -q '<sensitive>' <<<"$out" || miss+=" $(pick "output sensitive emas" "output sensitive эмас")"
  tfq "$d" plan -detailed-exitcode >/dev/null 2>&1; [[ $? -eq 0 ]] || miss+=" $(pick "plan toza emas (parol berilganmi?)" "plan тоза эмас (парол берилганми?)")"
  grep -v '^[[:space:]]*#' "$d/.gitignore" 2>/dev/null | grep -Eq 'tfstate' || miss+=" .gitignore(tfstate)"
  grep -v '^[[:space:]]*#' "$d/.gitignore" 2>/dev/null | grep -Eq 'tfvars' || miss+=" .gitignore(tfvars)"
  if [[ -z "$miss" ]]; then ok "$(pick "sensitive, parol rotatsiya qilingan, state/backup toza, .gitignore bor" "sensitive, парол ротация қилинган, state/backup тоза, .gitignore бор")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC7 ★: lock fayl va provider versiyasi
setup_INC7() {
  local d g; d="$(D INC7)"; need terraform git || return 1
  fresh INC7; g=(git -C "$d" -c user.name="Lab Teacher" -c user.email="teacher@lab.local" -c init.defaultBranch=main -c commit.gpgsign=false)
  git -C "$d" -c init.defaultBranch=main init -q || return 1
  printf '.terraform/\n*.tfstate*\n' > "$d/.gitignore"
  cat > "$d/versions.tf" <<'EOF'
terraform {
  required_providers {
    tls = {
      source  = "hashicorp/tls"
      version = "~> 3.4"
    }
  }
}
EOF
  cat > "$d/main.tf" <<'EOF'
resource "tls_private_key" "web" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "web" {
  key_algorithm         = tls_private_key.web.algorithm
  private_key_pem       = tls_private_key.web.private_key_pem
  validity_period_hours = 24
  allowed_uses          = ["server_auth"]

  subject {
    common_name = "web.lab.local"
  }
}
EOF
  q tfq "$d" init || return 1
  "${g[@]}" add -A && "${g[@]}" commit -q -m "tls sertifikat (provider ~> 3.4, lock fayl bilan)" || return 1
  # «tozalash» commiti: lock fayl o‘chirildi, versiya cheklovi olib tashlandi, lock .gitignore ga tushdi
  rm -rf "$d/.terraform" "$d/.terraform.lock.hcl"
  cat > "$d/versions.tf" <<'EOF'
terraform {
  required_providers {
    tls = {
      source = "hashicorp/tls"
    }
  }
}
EOF
  printf '.terraform/\n*.tfstate*\n.terraform.lock.hcl\n' > "$d/.gitignore"
  "${g[@]}" add -A && "${g[@]}" commit -q -m "cleanup: lock fayl va versiya cheklovi olib tashlandi" || return 1
  done_msg INC7
}
check_INC7() {
  local d rc=1 miss="" ver; d="$(D INC7)"
  [[ -d "$d/.git" ]] || { bad "$(pick "avval --setup INC7" "аввал --setup INC7")"; return 1; }
  grep -Eq 'version[[:space:]]*=[[:space:]]*"~>' "$d/versions.tf" || miss+=" versions.tf(~>)"
  [[ -f "$d/.terraform.lock.hcl" ]] || miss+=" .terraform.lock.hcl"
  git -C "$d" ls-files --error-unmatch .terraform.lock.hcl >/dev/null 2>&1 || miss+=" $(pick "lock fayl Git da emas (.gitignore? git add)" "lock файл Git да эмас (.gitignore? git add)")"
  ver="$(sed -n '/hashicorp\/tls/,/hashes/s/^ *version *= *"\([0-9.]*\)".*/\1/p' "$d/.terraform.lock.hcl" 2>/dev/null | head -1)"
  [[ "$ver" == 3.* ]] || miss+=" $(pick "provider versiyasi 3.x emas ($ver)" "provider версияси 3.x эмас ($ver)")"
  q tfq "$d" init >/dev/null 2>&1 || miss+=" terraform init"
  tf "$d" validate -no-color >/dev/null 2>&1 || miss+=" terraform validate"
  if [[ -z "$miss" ]]; then ok "$(pick "provider $ver, lock fayl Git da, init/validate o‘tdi" "provider $ver, lock файл Git да, init/validate ўтди")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- INC8 ★: nginx + Ansible + Vault
NGX() { nginx -p "$1" -e "$1/logs/error.log" "${@:2}"; }
setup_INC8() {
  local d; d="$(D INC8)"; need ansible-playbook ansible-vault nginx curl || {
    say "  Ubuntu 24.04: sudo apt install -y nginx ansible   |   Rocky 9: sudo dnf install -y nginx ansible-core"; return 1; }
  if command -v getenforce >/dev/null 2>&1 && [[ "$(getenforce 2>/dev/null)" == Enforcing ]]; then
    warn "SELinux Enforcing: $(pick "foydalanuvchi nginx ni \$HOME dagi fayllarni o‘qiy olmasligi mumkin. Lab uchun: sudo setenforce 0 (keyin: sudo setenforce 1)" "фойдаланувчи nginx ни \$HOME даги файлларни ўқий олмаслиги мумкин. Лаб учун: sudo setenforce 0 (кейин: sudo setenforce 1)")"
  fi
  fresh INC8; mkdir -p "$d/templates" "$d/www" "$d/logs" "$d/tmp"
  printf 'localhost ansible_connection=local ansible_python_interpreter="{{ ansible_playbook_python }}"\n' > "$d/inventory.ini"
  printf '[defaults]\ninventory = inventory.ini\nvault_password_file = .vault_pass\nretry_files_enabled = False\n' > "$d/ansible.cfg"
  printf 'lab-vault-dmeo\n' > "$d/.vault_pass"                       # xato (typo) parol
  chmod 600 "$d/.vault_pass"
  printf 'lab-vault-demo\n' > "$d/.vault_pass.real"
  printf 'site_name: "Fido-Biznes Academy"\n' > "$d/secrets.yml"
  q ansible-vault encrypt --vault-password-file "$d/.vault_pass.real" "$d/secrets.yml" || return 1
  rm -f "$d/.vault_pass.real"
  cat > "$d/templates/nginx.conf.j2" <<'EOF'
worker_processes 1;
pid {{ lab_dir }}/nginx.pid;
events { worker_connections 64; }
http {
  access_log {{ lab_dir }}/logs/access.log;
  client_body_temp_path {{ lab_dir }}/tmp/body;
  proxy_temp_path       {{ lab_dir }}/tmp/proxy;
  fastcgi_temp_path     {{ lab_dir }}/tmp/fastcgi;
  uwsgi_temp_path       {{ lab_dir }}/tmp/uwsgi;
  scgi_temp_path        {{ lab_dir }}/tmp/scgi;
  server {
    listen {{ web_port }};
    root   {{ lab_dir }}/www;
    index  index.html
  }
}
EOF
  cat > "$d/site.yml" <<'EOF'
- name: Sayt deploy (nginx konfig shabloni)
  hosts: all
  gather_facts: false
  vars_files:
    - secrets.yml
  vars:
    lab_dir: "{{ playbook_dir }}"
    web_port: __PORT__
  tasks:
    - name: nginx konfigini yozish
      ansible.builtin.template:
        src: nginx.conf.j2
        dest: "{{ lab_dir }}/nginx.conf"
      notify: restart nginx

    - name: sayt sahifasi
      ansible.builtin.copy:
        content: "<h1>{{ site_name }}</h1>\n"
        dest: "{{ lab_dir }}/www/index.html"

  handlers:
    - name: restart nginx
      ansible.builtin.shell: |
        [ -f {{ lab_dir }}/nginx.pid ] && kill "$(cat {{ lab_dir }}/nginx.pid)"; sleep 1
        nginx -p {{ lab_dir }} -e {{ lab_dir }}/logs/error.log -c {{ lab_dir }}/nginx.conf
EOF
  sed -i.bak "s/__PORT__/$WEB_PORT/" "$d/site.yml" && rm -f "$d/site.yml.bak"
  # sayt hozir ISHLAYAPTI (to‘g‘ri konfig bilan); buzuq shablon keyingi deploy da sayt ni yiqitadi
  sed -e "s#{{ lab_dir }}#$d#g" -e "s#{{ web_port }}#$WEB_PORT#" -e 's/index.html$/index.html;/' "$d/templates/nginx.conf.j2" > "$d/nginx.conf"
  printf '<h1>Fido-Biznes Academy</h1>\n' > "$d/www/index.html"
  nginx -p "$d" -e "$d/logs/error.log" -c "$d/nginx.conf" 2>"$d/logs/start.err" || { bad "nginx $(pick "ishga tushmadi" "ишга тушмади"): $(tail -2 "$d/logs/start.err")"; return 1; }
  done_msg INC8
}
check_INC8() {
  local d rc=1 miss="" body; d="$(D INC8)"
  [[ -f "$d/site.yml" ]] || { bad "$(pick "avval --setup INC8" "аввал --setup INC8")"; return 1; }
  ansible-vault view "$d/secrets.yml" --vault-password-file "$d/.vault_pass" >/dev/null 2>&1 || miss+=" $(pick "Vault parol (.vault_pass) noto‘g‘ri" "Vault парол (.vault_pass) нотўғри")"
  grep -v '^[[:space:]]*#' "$d/site.yml" | grep -Eq 'validate:.*nginx.*-t.*%s' || miss+=" site.yml(validate: nginx -t … %s)"
  ( cd "$d" && ansible-playbook site.yml >/dev/null 2>&1 ) || miss+=" $(pick "ansible-playbook site.yml xato bilan tugadi" "ansible-playbook site.yml хато билан тугади")"
  body="$(curl -s -m 3 "http://127.0.0.1:$WEB_PORT/" 2>/dev/null)"
  grep -q 'Fido-Biznes' <<<"$body" || miss+=" $(pick "sayt javob bermayapti (:$WEB_PORT)" "сайт жавоб бермаяпти (:$WEB_PORT)")"
  ( cd "$d" && ansible-playbook site.yml --check --diff >/dev/null 2>&1 ) || miss+=" --check --diff"
  if [[ -z "$miss" ]]; then ok "$(pick "Vault ochiladi, validate: bor, sayt ishlayapti, --check --diff o‘tdi" "Vault очилади, validate: бор, сайт ишлаяпти, --check --diff ўтди")"; rc=0
  else bad "$(pick "yetishmayapti:$miss" "етишмаяпти:$miss")"; fi
  return $rc
}

# ---------------------------------------------------------------- ro‘yxat / main
valid_id() { [[ " $ALL_IDS " == *" $1 "* ]]; }
do_list() {
  head1 "$(pick "IaC · Insident lab" "IaC · Инцидент лаб") (--target $TARGET)"
  local i st
  for i in $ALL_IDS; do
    [[ -d "$(D "$i")" ]] && st="$(pick "tayyor" "тайёр")" || st="—"
    printf '  %s %s %s  [%s]\n' "$i" "$(level_of "$i")" "$(title_of "$i")" "$st"
  done
}
expand_ids() { [[ "$1" == all ]] && echo "$ALL_IDS" || echo "$1"; }

ACTION=""; ARG=""; ARG2=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) ACTION=list ;;
    --setup) ACTION=setup; ARG="${2:-all}"; shift ;;
    --reset) ACTION=reset; ARG="${2:-all}"; shift ;;
    --clean) ACTION=clean; ARG="${2:-all}"; [[ "$ARG" == --* ]] && ARG=all || shift ;;
    --task) ACTION=task; ARG="${2:-}"; shift ;;
    --hint) ACTION=hint; ARG="${2:-}"; if [[ "${3:-}" =~ ^[12]$ ]]; then ARG2="$3"; shift; fi; shift ;;
    --check) ACTION=check; ARG="${2:-all}"; [[ "$ARG" == --* || -z "$ARG" ]] && ARG=all || shift ;;
    --target) TARGET="${2:-}"; shift ;;
    --lang) LAB_LANG="${2:-}"; shift ;;
    --version) say "$LAB_VERSION"; exit 0 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) bad "noma'lum argument: $1"; exit 2 ;;
  esac
  shift
done
[[ "$TARGET" == "local" || "$TARGET" == "proxmox" ]] || { bad "--target local|proxmox bo'lishi kerak"; exit 2; }
[[ "$LAB_LANG" == "latn" || "$LAB_LANG" == "cyrl" ]] || { bad "--lang latn|cyrl bo'lishi kerak"; exit 2; }
[[ "$TARGET" == "proxmox" ]] && warn "$(pick "Insident lab Proxmox siz ishlaydi (local_file / terraform_data); --target proxmox ham xuddi shunday." "Инцидент лаб Proxmox сиз ишлайди (local_file / terraform_data); --target proxmox ҳам худди шундай.")"

case "$ACTION" in
  list) do_list ;;
  setup)
    [[ "$ARG" == all ]] || valid_id "$ARG" || { bad "$(pick "noma'lum ID: $ARG (INC1–INC8)" "номаълум ID: $ARG (INC1–INC8)")"; exit 2; }
    head1 "IaC · $(pick "Insident lab — muhit" "Инцидент лаб — муҳит")"
    rc=0; for i in $(expand_ids "$ARG"); do "setup_$i" || rc=1; done; exit $rc ;;
  reset)
    valid_id "$ARG" || [[ "$ARG" == all ]] || { bad "$(pick "noma'lum ID: $ARG" "номаълум ID: $ARG")"; exit 2; }
    rc=0; for i in $(expand_ids "$ARG"); do rm_dir "$i"; "setup_$i" || rc=1; done; exit $rc ;;
  clean)
    valid_id "$ARG" || [[ "$ARG" == all ]] || { bad "$(pick "noma'lum ID: $ARG" "номаълум ID: $ARG")"; exit 2; }
    for i in $(expand_ids "$ARG"); do rm_dir "$i"; ok "$i $(pick "o‘chirildi" "ўчирилди")"; done ;;
  task) valid_id "$ARG" || { bad "$(pick "ID kerak: INC1–INC8" "ID керак: INC1–INC8")"; exit 2; }; task_text "$ARG" ;;
  hint) valid_id "$ARG" || { bad "$(pick "ID kerak: INC1–INC8" "ID керак: INC1–INC8")"; exit 2; }; hint_text "$ARG" "${ARG2:-1}" ;;
  check)
    [[ "$ARG" == all ]] || valid_id "$ARG" || { bad "$(pick "noma'lum ID: $ARG" "номаълум ID: $ARG")"; exit 2; }
    failed=0; passed=0
    for i in $(expand_ids "$ARG"); do
      head1 "$i"
      if "check_$i"; then passed=$((passed+1)); else failed=$((failed+1)); fi
    done
    say
    say "$(pick "Natija: o'tdi=$passed, o'tmadi=$failed (--target $TARGET)" "Натижа: ўтди=$passed, ўтмади=$failed (--target $TARGET)")"
    if [[ $failed -gt 0 ]]; then bad "$(pick "Ba'zi tekshiruvlar o'tmadi" "Баъзи текширувлар ўтмади")"; exit 1; fi
    ok "$(pick "Hammasi o'tdi" "Ҳаммаси ўтди")"; exit 0 ;;
  *) say "Foydalanish: $0 --list | --setup ID|all | --task ID | --hint ID [2] | --check ID|all | --reset ID|all | --clean [ID|all]  [--target local] [--lang latn|cyrl]"; exit 2 ;;
esac
