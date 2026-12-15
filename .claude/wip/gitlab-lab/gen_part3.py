import re, sys
S = open("old/part2.src.sh", encoding="utf-8").read()

def lit(old, new, must=True):
    global S
    if must and old not in S:
        sys.exit(f"NO MATCH: {old[:80]!r}")
    S = S.replace(old, new)

def rx(pat, rep, flags=re.M | re.S, must=True):
    global S
    S2, n = re.subn(pat, lambda m: rep, S, flags=flags)
    if must and n == 0:
        sys.exit(f"NO RX MATCH: {pat[:80]}")
    S = S2

# ---- 0) header
i = S.index("# shellcheck disable")
S = '''#!/usr/bin/env bash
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
''' + S[i:]

# ---- 1) G1/G2 ni olib tashlash (task + hint), chk_G1/chk_G2, write_app, g()
rx(r"^    G1\) t .*?\n", "")
rx(r"^    G2\) t .*?\n", "")
rx(r"^chk_G1\(\) \{\n.*?^\}\n\n", "")
rx(r"^chk_G2\(\) \{\n.*?^\}\n\n", "")
rx(r'^g\(\) \{ git -C "\$APP".*?\n', "", flags=re.M)
rx(r"^write_app\(\) \{\n.*?^\}\n", "")

# ---- 2) yangi G3 (=> G1) matnlari
NEW_TASK = (
"    G3) t $'Runner: compose ga qoʻshish va roʻyxatdan oʻtkazish\\n`~/gitlab-lab/stand/compose.yaml` ga ikkinchi servis qoʻshing: `gitlab-runner` (`gitlab/gitlab-runner:alpine-v19.5.2` — versiya aniq, `latest` emas), volume lar: `/var/run/docker.sock` va `/etc/gitlab-runner`. `docker compose up -d`. Keyin `fba/hello` uchun project runner yarating (tegi `docker`) va uni konteynerda roʻyxatdan oʻtkazing: executor — `docker`, standart image — `alpine:3.20`. Runner GitLab da «online» boʻlsin. Job konteynerlari GitLab ga ulana olishi kerak (`localhost` job ichida — job ning oʻzi!).' "
  "$'Runner: compose га қўшиш ва рўйхатдан ўтказиш\\n`~/gitlab-lab/stand/compose.yaml` га иккинчи сервис қўшинг: `gitlab-runner` (`gitlab/gitlab-runner:alpine-v19.5.2` — версия аниқ, `latest` эмас), volume лар: `/var/run/docker.sock` ва `/etc/gitlab-runner`. `docker compose up -d`. Кейин `fba/hello` учун project runner яратинг (теги `docker`) ва уни контейнерда рўйхатдан ўтказинг: executor — `docker`, стандарт image — `alpine:3.20`. Runner GitLab да «online» бўлсин. Job контейнерлари GitLab га уланиши керак (`localhost` job ичида — job нинг ўзи!).' ;;\n"
)
NEW_HINT_PREFIX_L = "Compose: `gitlab-runner:` → `image: gitlab/gitlab-runner:alpine-v19.5.2`, `restart: unless-stopped`, `volumes: [/var/run/docker.sock:/var/run/docker.sock, runner-config:/etc/gitlab-runner]`, pastda `volumes: {runner-config: {}}`. "
NEW_HINT_PREFIX_C = "Compose: `gitlab-runner:` → `image: gitlab/gitlab-runner:alpine-v19.5.2`, `restart: unless-stopped`, `volumes: [/var/run/docker.sock:/var/run/docker.sock, runner-config:/etc/gitlab-runner]`, пастда `volumes: {runner-config: {}}`. "
lines = S.split("\n")
idx = [k for k, l in enumerate(lines) if l.startswith("    G3) t ")]
assert len(idx) == 2, idx
lines[idx[0]] = NEW_TASK.rstrip("\n")
h = lines[idx[1]]
h = h.replace("    G3) t $'", "    G3) t $'" + NEW_HINT_PREFIX_L.replace("'", "\\'"), 1)
h = h.replace("' $'Лойиҳа →", "' $'" + NEW_HINT_PREFIX_C.replace("'", "\\'") + "Лойиҳа →", 1)
lines[idx[1]] = h
S = "\n".join(lines)

# ---- 3) chk_G3 ga compose tekshiruvi
lit("chk_G3() {\n  need_setup || return\n  need_proj || return\n",
'''chk_runner_svc() {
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

chk_G3() {
  need_setup || return
  need_proj || return
  chk_runner_svc
  [[ ${#REASONS[@]} -eq 0 ]] || return
''')

# ---- 4) boshqa joylardagi eski havolalar (renumber dan OLDIN)
lit("(G1: compose up, ishga tushishi 3–5 daqiqa)", "(1-qism A1: compose up, ishga tushishi 3–5 daqiqa)")
lit("(G1: compose up, ишга тушиши 3–5 дақиқа)", "(1-қисм A1: compose up, ишга тушиши 3–5 дақиқа)")
lit("loyihasi topilmadi (G2)", "loyihasi topilmadi (1-qism A3)")
lit("лойиҳаси топилмади (G2)", "лойиҳаси топилмади (1-қисм A3)")
lit("1-qism C8:", "2-qism C8 (simulyator):")
lit("1-қисм C8:", "2-қисм C8 (симулятор):", must=False)

# ---- 5) setup / clean
rx(r"^setup_G\(\) \{\n.*?^\}\n", '''setup_G() {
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
  [[ -f "$GL/app_token.txt" ]] || { printf 'fba_%s\\n' "$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \\n')" | tr -d '\\n' > "$GL/app_token.txt"; chmod 600 "$GL/app_token.txt"; }
  if [[ "$(docker inspect -f '{{.State.Running}}' gl-reg 2>/dev/null)" != true ]]; then
    docker rm -fv gl-reg >/dev/null 2>&1
    docker run -d --name gl-reg --restart unless-stopped -p "$REG:5000" --label fba=gitlab3 registry:3 >/dev/null 2>&1 \\
      || { bad "$(t "registry:3 ishga tushmadi (docker pull registry:3)" "registry:3 ишга тушмади (docker pull registry:3)")"; exit 1; }
  fi
  head1 "$(t "GitLab · 3-qism — muhit tayyor" "GitLab · 3-қисм — муҳит тайёр")"
  ok "$(t "GitLab stendi va fba/hello — tayyor (1-qism)" "GitLab стенди ва fba/hello — тайёр (1-қисм)")"
  ok "~/gitlab-lab/app_token.txt — $(t "G3 uchun sir" "G3 учун сир")"
  ok "$(t "registry: gl-reg → $REG" "registry: gl-reg → $REG")"
  say "$(t "Keyingi qadam:" "Кейинги қадам:") ${C_B}$PROG --task G1${C_0}"
}
''')
rx(r"^do_clean\(\) \{\n.*?^\}\n", '''do_clean() {
  docker rm -fv gl-reg hello-prod >/dev/null 2>&1
  rm -rf "$ST" "$GL/app_token.txt"
  ok "$(t "3-qism: gl-reg, hello-prod, app_token.txt oʻchirildi. GitLab stendi va hello repo si (1-qism) qoldi — stend: docker compose down -v" "3-қисм: gl-reg, hello-prod, app_token.txt ўчирилди. GitLab стенди ва hello репо си (1-қисм) қолди — стенд: docker compose down -v")"
}
''')

# ---- 6) nomlar
lit("gitlab-part2-lab.sh", "gitlab-part3-lab.sh", must=False)
lit('LAB_ID="fba-gitlab2"', 'LAB_ID="fba-gitlab3"')
lit('ST="$GL/.lab2"', 'ST="$GL/.lab3"')
lit('--label fba=gitlab2', '--label fba=gitlab3', must=False)
lit('Fido-Biznes Academy · GitLab CI/CD · 2-qism lab', 'Fido-Biznes Academy · GitLab · 3-qism lab')
lit('Топшириқлар — GitLab CI/CD · 2-қисм', 'Топшириқлар — GitLab · 3-қисм')
lit('Topshiriqlar — GitLab CI/CD · 2-qism', 'Topshiriqlar — GitLab · 3-qism')
lit("2-qism obyektlarini oʻchirish", "3-qism obyektlarini oʻchirish")
lit("2-қисм объектларини ўчириш", "3-қисм объектларини ўчириш")
lit("muhitni tayyorlash (~/gitlab-lab/stand, ~/gitlab-lab/hello, registry $REG)", "muhitni tayyorlash (registry $REG, sir)")
lit("муҳитни тайёрлаш (~/gitlab-lab/stand, ~/gitlab-lab/hello, registry $REG)", "муҳитни тайёрлаш (registry $REG, сир)")

# ---- 7) renumber G3..G10 -> G1..G8
lit("TASKS=(G1 G2 G3 G4 G5 G6 G7 G8 G9 G10)", "TASKS=(G3 G4 G5 G6 G7 G8 G9 G10)")
def ren(m):
    n = int(m.group(2))
    return m.group(1) + str(n - 2) if n >= 3 else m.group(0)
S = re.sub(r"((?<![A-Za-z0-9])G)(\d+)\b", ren, S)
S = re.sub(r"(chk_G)(\d+)\b", ren, S)
S = re.sub(r"(\$ST/g)(\d+)\b", ren, S)
# g1 yaratildi (chk_runner_svc) — to'qnashuvni tekshirish
print("ST/g files:", sorted(set(re.findall(r"\$ST/(g\d+)", S))))

# ---- 8) ro'yxat izohi, die_bad_id, messages
S = re.sub(r'say "\$\{C_DIM\}G1–G1 — .*?\n',
  'say "${C_DIM}G1–G2 — $(t "runner va birinchi pipeline (GitLab · Dars 4)" "runner ва биринчи pipeline (GitLab · Дарс 4)"); G3–G5 — $(t "variable, MR, cache (GitLab · Dars 5)" "variable, MR, cache (GitLab · Дарс 5)"); G6–G8 — $(t "registry, deploy, schedule (GitLab · Dars 6)" "registry, deploy, schedule (GitLab · Дарс 6)"); ★ — $(t "murakkab" "мураккаб")${C_0}"\n', S, count=1, flags=re.S)
lit("--task G3", "--task G1", must=False)
lit("G3 uchun sir", "G3 uchun sir", must=False)

# ---- 9) kirill transliteratsiya xatolari
for a, b in (("гл-рег", "gl-reg"), ("gitlab-раилс", "gitlab-rails"), ("$((мем /", "$((mem /"),
             ("-u оригин main", "-u origin main"), ("(Роскй", "(Rocky")):
    S = S.replace(a, b)

for bad in ("G9", "G10", "G2_BASE", "write_app", "31-dars", "32-dars", "2-qism"):
    if bad in S:
        print("QOLDI:", bad, [i+1 for i,l in enumerate(S.split('\n')) if bad in l][:8])
open("newlab/part3.src.sh", "w", encoding="utf-8").write(S)
print("part3 OK", len(S.split("\n")))
