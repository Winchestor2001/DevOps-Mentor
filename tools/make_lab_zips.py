#!/usr/bin/env python3
"""Dars uchun lab zip: README.md + lab skript(lar) + check.sh.
Skriptlar DevOps-UZB/<Modul>/lab/ dan nusxalanadi (ularga tegilmaydi).
Chiqish: DevOps-UZB/<Modul>/lab-zips/<modul>-dars<N>-lab.zip. Ishlatish: python3 tools/make_lab_zips.py"""
import os, shutil, zipfile, stat
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def rng(p, a, b): return [f"{p}{i}" for i in range(a, b + 1)]

# (modul, papka, dars, sarlavha, [(skript, setup_arg, tasklar, check_arg)], tayyorgarlik, izoh)
L = []
def add(*a): L.append(a)
G = "Git"; D = "Docker"; GL = "GitLab"; LX = "Linux"
add(G, "Git", 1, "Birinchi qadamlar", [("git-part1-lab.sh", "G", rng("G", 1, 10), "G")], "Linux/macOS terminal, o‘rnatilgan Git (G1 shuni tekshiradi).", "")
add(G, "Git", 2, "Ichki tuzilish", [("git-part1-lab.sh", "I", rng("I", 1, 10), "I")], "Git (1-darsdagi sozlamalar).", "")
add(G, "Git", 3, "Tarix", [("git-part2-lab.sh", "H", rng("H", 1, 10), "H")], "Git. Tarix hamma talabada bir xil — SHA larni qo‘shningiz bilan solishtirish mumkin.", "")
add(G, "Git", 4, "Bekor qilish va branchlar", [("git-part2-lab.sh", "R", rng("R", 1, 10), "R")], "Git.", "Har topshiriq — alohida repo. Buzib qo‘ysangiz, `--setup R` hammasini qayta yaratadi (avval `reflog` bilan o‘zingiz tiklab ko‘ring).")
add(G, "Git", 5, "Birlashtirish", [("git-part3-lab.sh", "M", rng("M", 1, 10), "M")], "Git; `rebase -i` uchun muharrir sozlangan bo‘lsin.", "")
add(G, "Git", 6, "Remote", [("git-part3-lab.sh", "P", rng("P", 1, 10), "P")], "Git. Internet shart emas: «server» — lokal bare repo.", "Hamkasbni (Bob) siz «uyg‘otasiz»: `--bob P4|P6|P7|P8` — qachon ekani topshiriq matnida yozilgan.")
dk = "Docker Engine + Compose v2 (`docker compose version`), `docker` guruhiga kiritilgan foydalanuvchi."
for n, (s, a, ids) in enumerate([("docker-part1-lab.sh", "K", rng("K", 1, 10)), ("docker-part1-lab.sh", "B", rng("B", 1, 10)),
        ("docker-part2-lab.sh", "I", rng("I", 1, 10)), ("docker-part2-lab.sh", "D", rng("D", 1, 10)),
        ("docker-part3-lab.sh", "V", rng("V", 1, 10)), ("docker-part3-lab.sh", "N", rng("N", 1, 10)),
        ("docker-part4-lab.sh", "C", rng("C", 1, 10)), ("docker-part5-lab.sh", "T", rng("T", 1, 10)),
        ("docker-part6-lab.sh", "P", rng("P", 1, 10))], 1):
    add(D, "Docker", n, ["Kirish", "Asoslar", "Image va registry", "Dockerfile", "Konteyner va volume", "Tarmoq", "Compose", "Debugging", "Optimizatsiya va production"][n-1],
        [(s, a, ids, a)], dk, "")
add(GL, "GitLab", 1, "GitLab stendi", [("gitlab-part1-lab.sh", "A", ["A1"], "A1")], "Docker (Docker moduli) va VM — GitLab uchun kamida 4 GB RAM.", "Skript VM da ishlaydi: `scp` bilan VM ga yuboring, `ssh` orqali kirib shu yerda ishlang.")
add(GL, "GitLab", 2, "Omnibus oʻrnatish (VM)", [("gitlab-part1-lab.sh", "A", ["A2"], "A2")], "VM (Ubuntu/Debian), kamida 4 GB RAM; GitLab Omnibus shu VM da oʻrnatiladi.", "Skript VM ichida ishlaydi: `scp` bilan VM ga yuboring, `ssh` orqali kirib shu yerda ishlang. A2 gitlab.rb dagi vaqt zonasini tekshiradi.")
add(GL, "GitLab", 3, "Boshqaruv, zaxira, oʻrnatish usuli", [("gitlab-part1-lab.sh", "A", rng("A", 3, 6), "A3 A4 A5 A6")], "Ishlayotgan GitLab VM (2-dars stendi).", "Skript GitLab VM ichida ishlaydi. A5 (zaxiradan tiklash) A4 dagi zaxira nusxaga tayanadi — tartib bilan bajaring.")
add(GL, "GitLab", 4, "Runner va birinchi pipeline", [("gitlab-part2-lab.sh", "C", rng("C", 1, 4), "C1 C2 C3 C4"), ("gitlab-part3-lab.sh", "G", ["G1", "G2"], "G1 G2")],
    "2-qism (C) — istalgan VM da, GitLab siz (fayllar ustida); kerak: `python3-yaml` (`sudo apt install -y python3-yaml`). 3-qism (G) — haqiqiy GitLab VM da; avval 1-dars stendi tayyor bo‘lsin.", "G1–G2 uchun GitLab VM da `gitlab-part1-lab.sh --check A3` o‘tishi kerak (hello repo tayyor).")
add(GL, "GitLab", 5, "rules, needs, variable, MR, cache", [("gitlab-part2-lab.sh", "C", rng("C", 5, 9), "C5 C6 C7 C8 C9"), ("gitlab-part3-lab.sh", "G", rng("G", 3, 5), "G3 G4 G5")],
    "C5–C9 — istalgan VM da (GitLab siz, fayllar ustida); kerak: `python3-yaml` (`sudo apt install -y python3-yaml`). G3–G5 — haqiqiy GitLab VM va roʻyxatdan oʻtgan runner da (4-dars stendi).", "G3–G5 uchun 4-darsdagi runner (G1) va birinchi pipeline (G2) ishlab turishi kerak.")
add(GL, "GitLab", 6, "Package Registry, SSH deploy, schedule", [("gitlab-part3-lab.sh", "G", rng("G", 6, 8), "G6 G7 G8")],
    "GitLab VM, runner (4-dars) va production VM (SSH orqali deploy).", "G6–G8 4–5-darslardagi stendga tayanadi: runner va ishlaydigan pipeline kerak.")

add(GL, "GitLab", 7, "Deploy strategiyalari: blue-green, canary", [("gitlab-part3-lab.sh", "G", rng("G", 9, 11), "G9 G10 G11")],
    "GitLab VM, runner (4-dars) va production VM — Dars 6 holati: G6–G8 oʻtgan (`./gitlab-part3-lab.sh --check G7`), `v1.0.0` chiqarilgan.",
    "Avval prod VM da `sudo bash prod-setup.sh` (zipdagi fayl; oldin oʻqing): nginx, `hello@.service`, `sudoers`. Birinchi reliz (v1.1.0) gacha `:8000` javob bermaydi — bu normal. G9–G11 ketma-ket: v1.1.0 (blue-green) → v1.2.0 (canary) → v1.2.1 (buzuq) → v1.2.2.")

add(GL, "GitLab", 8, "GitHub Actions va Jenkins", [("gitlab-part4-lab.sh", "G", rng("G", 12, 14), "G12 G13 G14")],
    "GitHub akkaunti (ommaviy repo), prod VM (Dars 7 holati: ikki slot) va Docker bor VM (Jenkins). Skript Jenkins VM da ishlaydi, internet kerak (GitHub API).",
    "Avval `./gitlab-part4-lab.sh --setup G`, keyin `~/.fba-lab/cicd.env` ni toʻldiring (GitHub token, prod manzili, Jenkins login/API token). G12 → G13 → G14: v1.3.0 (Actions) → 1.4.0 (Jenkins).")

add(GL, "GitLab", 9, "Pipeline sifati: hisobotlar, monorepo, child pipeline", [("gitlab-part5-lab.sh", "H", rng("G", 15, 17), "G15 G16 G17")],
    "GitLab VM, runner (4-dars), fba/hello (Dars 7 holati: v1.2.2 gacha chiqarilgan, prod VM da ikki slot) va yangi fba/mono. Avval 3-qismda `./gitlab-part3-lab.sh --check G1` (tekshiruv tokeni yaratiladi).",
    "`--setup H` mono-stand (api/ va web/) papkasini tayyorlaydi; fba/mono loyihasini GitLab da oʻzingiz yaratasiz. G15 va G17 — fba/hello da, G16 — fba/mono da. Teglar: v1.5.0, v1.5.1.")

IAC = "Terraform (`terraform version`), Proxmox qiymatlari `~/.fba-iac.env` da (zipdagi `.env.example` dan nusxa: `cp .env.example ~/.fba-iac.env && chmod 600 ~/.fba-iac.env`)."
IAC_L = "Dars 1–2 da Proxmox siz mashq ham bor: `--target local` (local_file resursi) — `./check.sh --target local` hammasiga uzatiladi."
add("IaC", "IaC", 1, "Terraform asoslari", [("iac-part1-lab.sh", "T", rng("T", 1, 5), "all")], IAC, IAC_L + " Tartib: T1–T4 → apply holati → T5 destroy (T1–T4 destroy dan keyin oʻtmaydi).")
add("IaC", "IaC", 2, "variables, outputs, data, locals, for_each / count", [("iac-part2-lab.sh", "T", rng("T", 6, 10), "all")], IAC, IAC_L)
add("IaC", "IaC", 3, "state: remote (GitLab), import, drift", [("iac-part3-lab.sh", "T", rng("T", 11, 15), "all")], IAC + " GitLab state uchun `GITLAB_*` va `TF_HTTP_*` qiymatlari ham shu faylda.", "Skript legacy VM ni qoʻlda yaratilgan holda tayyorlaydi (import uchun). GitLab (GitLab · Dars 2–3) ishlab turishi kerak.")
add("IaC", "IaC", 4, "modullar, muhitlar, workspaces, CI", [("iac-part4-lab.sh", "T", rng("T", 16, 20), "all")], IAC, "Faqat Proxmox. State — local (backend yozilmaydi; T20 da `init -backend=false`).")
add("IaC", "IaC", 5, "Ansible asoslari", [("ansible-part1-lab.sh", "A", rng("A", 1, 5), "all")], "Ansible (`ansible --version`); host — 2-darsda Terraform yaratgan Proxmox VM (web), SSH kaliti `~/.ssh` da.", "VM maʼlumoti `~/ansible-lab/inventory.ini` ga yoziladi. Host IP: `terraform -chdir=~/iac-lab/t2 output -raw web_ip`.")
add("IaC", "IaC", 6, "roles, templates, handlers, Vault, Terraform → inventory", [("ansible-part2-lab.sh", "A", rng("A", 6, 11), "all")], "Ansible, Terraform; 5-dars muhiti (`~/ansible-lab`) va Proxmox VM.", "Vault paroli `~/ansible-lab/.vault_pass` da — gitga qoʻshmang.")
add("IaC", "IaC", 7, "yakuniy lab: Terraform + GitLab state + Ansible", [("iac-part5-lab.sh", "F", rng("F", 1, 4), "all")], IAC + " Ansible ham kerak.", "Zanjir: Terraform 2 VM (state — GitLab) → inventory.ini → Ansible nginx roli → tekshiruv → destroy. Tartib: F1 → F2 → F3 → F4 (destroy eng oxirida).")

add("IaC", "IaC", "insident", "birgalikda insident (INC1–INC8)", [("iac-insident-lab.sh", "INC1", rng("INC", 1, 8), "INC1 INC2 INC3 INC4 INC5 INC6 INC7 INC8")],
    "Terraform, Git, curl, python3; INC4 va INC8 uchun Ansible, INC8 uchun nginx (Ubuntu 24.04: `sudo apt install -y nginx ansible`; Rocky Linux 9: `sudo dnf install -y nginx ansible-core`). Proxmox shart emas: insidentlar `local_file` / `terraform_data` bilan lokal ishlaydi.",
    "O‘qituvchi bilan birga: signal → tergov → tuzatish → `--check`. Har insident ≤ 15 daqiqa. `--setup INC<N>` buzilgan holatni yaratadi, `--reset INC<N>` boshiga qaytaradi. ⚠ `force-unlock`, `state mv`, `destroy` faqat lab muhitida. INC1 8765-portda kichik state serveri ishga tushiradi, INC8 — 8088-portda nginx (`--clean` ularni toʻxtatadi).")

K8 = "Docker, `kind`, `kubectl`; lokal klaster `kind-fido` (1-dars yaratadi: `kind create cluster --name fido`). Fayllar `~/k8s-lab` papkasida."
kt = [("Klaster va kubectl", 1, 3, "Klaster 1-dars topshiriqlarida yaratiladi — keyingi darslar shu `kind-fido` klasteriga tayanadi."),
      ("Pod va manifest", 4, 8, ""), ("Deployment, rolling update, rollback", 9, 13, ""), ("Services va DNS", 14, 18, ""),
      ("Namespace, ConfigMap, Secret", 19, 23, ""), ("Gateway API, TLS", 24, 31, "Gateway API CRD va NGINX Gateway Fabric klasterga oʻrnatiladi (internet kerak); tozalash — topshiriq matnida."),
      ("PV/PVC, StatefulSet", 32, 36, ""), ("Probes, resources, HPA", 37, 42, "`metrics-server` yoʻq — HPA uchun faqat manifest tekshiriladi."),
      ("DaemonSet, Job, CronJob, RBAC", 43, 48, ""), ("Helm", 49, 53, "`helm` oʻrnatilgan boʻlishi kerak."),
      ("GitOps (ArgoCD), troubleshooting", 54, 60, "ArgoCD ommaviy GitHub repo ga va tashqi image larga bogʻliq (internet kerak).")]
for n, (t, a, b, nt) in enumerate(kt, 1):
    add("Kubernetes", "Kubernetes", n, t, [(f"k8s-part{n}-lab.sh", "K", rng("K", a, b), "all")], K8, nt)
add("Kubernetes", "Kubernetes", "final", "barcha dars tushunchalari bir joyda", [("k8s-final-lab.sh", "K", rng("F", 1, 4), "all")], K8 + " Barcha dars tushunchalari birlashadi.", "Modulni yakunlovchi lab: Deployment + probe + resources, ConfigMap, Service va boshqalar.")


lx = "Linux (Ubuntu/Debian) terminali; ba’zi topshiriqlar `sudo` talab qiladi. Skriptni **o‘z serveringizda/VM da** ishlating, ish kompyuteringizda emas."
for n, (s, a, b, t) in enumerate([("linux-part1-lab.sh", "", "L", "Ilk qadamlar"), ("linux-part1-lab.sh", "", "D", "Fayl tizimi va paketlar"), ("linux-part1-lab.sh", "", "F", "Fayllar va oqimlar"),
        ("linux-part2-lab.sh", "T", "T", "Matn bilan ishlash"), ("linux-part2-lab.sh", "U", "U", "Foydalanuvchilar va huquqlar"), ("linux-part2-lab.sh", "P", "P", "Jarayonlar"), ("linux-part2-lab.sh", "N", "N", "Tarmoq"),
        ("linux-part3-lab.sh", "", "B", "Bash skriptlar"), ("linux-part3-lab.sh", "", "C", "Cron"),
        ("linux-part4-lab.sh", "A", "A", "Arxivlash va zaxira"), ("linux-part4-lab.sh", "S", "S", "systemd"), ("linux-part4-lab.sh", "K", "K", "Disklar, LVM, RAID")], 1):
    add(LX, "Linux", n, t, [(s, a, rng(b, 1, 10), b)], lx, "")

EXTRA = {("GitLab", 7): ["prod-setup.sh"]}   # skriptdan tashqari lab fayllari (lab/ dan nusxalanadi)

def readme(mod, folder, n, title, parts, pre, note):
    name = f"{folder.lower()}-final-lab" if n == "final" else f"{folder.lower()}-{n}-lab" if n == "insident" else f"{folder.lower()}-dars{n}-lab"
    sc = [p[0] for p in parts]
    first = parts[0]
    lines = [f"# {mod} · Insident lab — {title}" if n == "insident" else f"# {mod} · Dars {n} — {title}: lab" if n != "final" else f"# {mod} · Yakuniy lab — {title}", "",
             "Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.", "",
             "## Kerak", "", f"- {pre}", "", "## 1. Tayyorlash", "", "```bash",
             f"unzip {name}.zip && cd {name}", "chmod +x *.sh"]
    for s, a, ids, c in parts:
        lines.append(f"./{s} --setup {a}".rstrip() + "      # muhitni yaratadi")
    lines += ["```", "", ("`--setup` buzilgan holatni yaratadi va signalni ekranga chiqaradi. Boshqa insidentga o‘tish — `--setup INC2` va hokazo; buzib qo‘ysangiz — `--reset INC<N>`." if n == "insident" else "`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring."), "",
              "## 2. Topshiriqlar", "", "| Skript | Topshiriqlar |", "|---|---|"]
    for s, a, ids, c in parts:
        lines.append(f"| `{s}` | {ids[0]} … {ids[-1]} |" if len(ids) > 1 else f"| `{s}` | {ids[0]} |")
    lines += ["", "```bash", f"./{first[0]} --list          # barcha topshiriqlar", f"./{first[0]} --task {first[2][0]}     # topshiriq matni",
              f"./{first[0]} --hint {first[2][0]}     # maslahat (avval o‘zingiz urinib ko‘ring)", "```", "",
              "★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.", ""]
    if note: lines += ["## E’tibor", "", note, ""]
    lines += ["## 3. Tekshirish", "", "Bitta topshiriq:", "", "```bash", f"./{first[0]} --check {first[2][0]}", "```", "",
              "Hammasi bir yo‘la:", "", "```bash", "./check.sh", "```", "",
              "Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.", "",
              "## 4. Tozalash", "", "```bash"]
    for s, a, ids, c in parts:
        lines.append(f"./{s} --clean")
    lines += ["```", "", "Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./" + first[0] + " --task " + first[2][0] + "`.", ""]
    return "\n".join(lines), name

def check_sh(parts):
    s = ["#!/usr/bin/env bash", "# Shu darsning barcha topshiriqlarini tekshiradi.", 'cd "$(dirname "$0")" || exit 1', "rc=0"]
    for sc, a, ids, c in parts:
        for t in c.split():
            fwd = ' "$@"' if sc in ("iac-part1-lab.sh", "iac-part2-lab.sh") else ""
            s.append(f'bash ./{sc} --check {t}{fwd} || rc=1')
    s += ['echo; [ $rc -eq 0 ] && echo "Hammasi ✓" || echo "Ba’zi topshiriqlar ✗ — ./<skript> --task ID / --hint ID"', "exit $rc"]
    return "\n".join(s) + "\n"

for mod, folder, n, title, parts, pre, note in L:
    md, name = readme(mod, folder, n, title, parts, pre, note)
    # Git/Docker: --check blok (G|I|...), GitLab: aniq ID
    if mod != GL:
        parts = [(s, a, ids, c) for s, a, ids, c in parts]
    out = os.path.join(R, "DevOps-UZB", mod, "lab-zips"); d = os.path.join(out, name)
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    open(os.path.join(d, "README.md"), "w").write(md)
    for s in {p[0] for p in parts}:
        shutil.copy(os.path.join(R, "DevOps-UZB", mod, "lab", s), d)
        os.chmod(os.path.join(d, s), 0o755)
    for ex in EXTRA.get((mod, n), []):
        shutil.copy(os.path.join(R, "DevOps-UZB", mod, "lab", ex), d); os.chmod(os.path.join(d, ex), 0o755)
    if mod == "IaC" and n != "insident": shutil.copy(os.path.join(R, "DevOps-UZB", mod, "lab", ".env.example"), d)
    cp = os.path.join(d, "check.sh"); open(cp, "w").write(check_sh(parts)); os.chmod(cp, 0o755)
    z = d + ".zip"
    if os.path.exists(z): os.remove(z)
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in sorted(os.listdir(d)):
            i = zipfile.ZipInfo(f"{name}/{f}", (2026, 12, 17, 0, 0, 0)); i.external_attr = (0o755 if f.endswith(".sh") else 0o644) << 16
            i.compress_type = zipfile.ZIP_DEFLATED
            zf.writestr(i, open(os.path.join(d, f), "rb").read())
    print(name + ".zip", os.path.getsize(z))
