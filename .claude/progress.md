# Progress
## Active
### Monitoring moduli (8 dars) + DevSecOps (7 dars) — in progress
- Goal: har modul: xarita → 8 deck (latn+cyrl PDF) → lab/*.sh (--check) → har dars uchun loyiha zip (compose + README + check.sh, Docker/projects/ namunasi) → modulga 1 insident zip (buzilgan stack, 5–10 fix topshiriq, --check) → ketma-ketlik ✓ → sayt → reviewer. Foydalanuvchi tasdiqladi (2026-12-17); tartib: Monitoring avval, so'ng DevSecOps
- Manba: izidevops.com (ochiq, rus tili) — FAQAT mavzular xaritasi/tushunchalar; matn ko'chirilmaydi (litsenziya noma'lum). observability-deep sahifalarida matn yo'q (amaliyot login ortida), basics 6 + k8s-observability da kod bor. Vault 13 dars → DevSecOps Dars 2. Skrap: scratchpad/izi/{urls.txt,outline.txt,txt/}
- Qarorlar: har dars = bitta zip (Dars 1 yengil); insident = zip; lab skriptlar oddiy bash (K8s lab formatida, --setup/--task/--hint/--check/--lang); K8s da o'tilgan (probe=K8s·8, logs/exec=K8s·2, Helm=K8s·10) qayta o'rgatilmaydi, faqat «eslatma»; Dars 7 = Q (A darslar unga tayanmaydi)
- Skrap TAYYOR (2026-12-17): 400 sahifa, scratchpad/izi/all/*.html (35 MB) + text/*.txt (matn + KOD BLOKLARI, 5 MB); xato 0. Boy matn: observability-basics, k8s-observability, vault-intro, k8s-security, cicd-advanced, linux-security, k8s-hardening YO'Q (stub). *-deep, vault, kafka, k8s-hardening = stub (~2 KB, amaliyot login ortida)
- Dars 1 holati: DevOps-UZB/Monitoring/projects/1-shop-logs/ (app, Dockerfile, compose, load.sh) + lab/monitoring-part1-lab.sh (M1–M5) — Docker da sinaldi: toza ✗, yechim 5/5 ✓, noto'g'ri javob ✗. TAYYOR (2026-12-17): README, 1-shop-logs.zip (build-zips.sh), slaydlar/Monitoring/monitoring_dars01.html (14 slayd, latn+cyrl PDF), checker ✓ latn+cyrl
- Steps: [x] tools/maps/monitoring.tsv / [x] Dars 1 deck+lab+zip / [x] Dars 2 (deck 14 slayd, lab P1–P6 Docker da sinaldi: toza ✗ / yechim 6/6 ✓, 2-prometheus-stack.zip, checker ✓) / [x] Dars 3 (deck 14 slayd, lab Q1–Q6 Docker da sinaldi: toza ✗ / yechim 6/6 ✓, 3-promql.zip (loadgen servisi bor), checker ✓) / [x] Dars 4 (deck 14 slayd, lab G1–G6 Docker da sinaldi: toza ✗ / yechim 6/6 ✓ / buzilgan G6 ✗, 4-grafana.zip, checker ✓) / [x] Dars 5 (deck 15 slayd, lab A1–A6 Docker da sinaldi: toza ✗ / yechim 6/6 ✓, 5-alertmanager.zip + webhook sink, checker ✓) / [ ] Dars 6 / [ ] Dars 7 (Q) / [ ] Dars 8 / [ ] insident zip / [ ] checker latn+cyrl / [ ] ROADMAP+KURS-REJASI / [ ] sayt / [ ] reviewer / [ ] DevSecOps (alohida sikl)
- Next: Dars 6 (Loglar: Loki + Alloy, LogQL, strukturali log; ELK umumiy; zip 6-loki). Foydalanuvchi qoidasi: HAR DARS TUGAGACH COMMIT, PUSH FAQAT OXIRIDA (origin Winchestor2001/DevOps-Mentor main)
- Files: tools/maps/monitoring.tsv, slaydlar/Monitoring/, DevOps-UZB/Monitoring/{lab,projects,latn,cyrl}
- Notes: demo ilova bitta bo'ladi (barcha zip larda bir xil `shop-api`), stack har zipda faqat shu darsgacha o'tilgan servislar bilan
### Sayt: qolgan modullar (Kirish→Linux→Docker→GitLab→Cloud→IaC→Kubernetes) — paused (Monitoring/DevSecOps materiali kutilmoqda)
- Goal: har modul uchun site/<modul>/index.html (bitta to'liq sahifa, dars raqamisiz, lotin) — foydalanuvchi qarori: tartib shu, avtomatik o'tish (modullar orasida to'xtamaydi, oxirida 1 qator hisobot), push faqat origin=Winchestor2001/DevOps-Mentor main
- Sikl (har modul): 1 inventar (slayd+lab matn → atama/buyruq ro'yxati) 2 yozish (parts/ scratchpad → cat → site/<modul>/index.html; glossary.js ga `from` bilan atamalar) 3 qamrov tekshiruvi (har buyruq/flag/atama sahifada) 4 ketma-ketlik tekshiruvi (tools/maps/<modul>.tsv, 0 buzilish) 5 UI/UX headless Chrome 6 reviewer (high/med tuzatish) 7 commit+push, Actions yashil, site/index.html kartasi faol
- Manba: HTML — slaydlar/{Docker,GitLab,Cloud,IaC,Kubernetes}/*.html; faqat PDF — Linux (DevOps-UZB/Linux/latn, pdftotext), Kirish (DevOps-UZB/devops_intro_latn.pdf); lablar DevOps-UZB/<Modul>/lab/*.sh (OBFUSKATSIYA — decode qilma, ID ni slayddan ol)
- Namuna: site/git/index.html (+ scratchpad parts/ cat build.sh), CSS/JS: site/assets/{site.css,site.js,glossary.js}; tooltip atamalar glossary.js da (`from`=bo'lim raqami); typografiya: ‘ ’ ishlat, ʻ ʼ EMAS (Plex glifi keng)
- Steps: [x] Kirish / [x] Linux / [x] Docker / [x] GitLab / [x] Cloud / [x] IaC / [x] Kubernetes
- Next: modul sayti tayyor (Kirish…Kubernetes). Qoldi: Monitoring/DevSecOps (KURS-REJASI da bor, materiali chiqqach shu sikl), kirill; site/kirish/index.html:96 «Eslatma» shunga mos qoldi
- Files: site/<modul>/index.html, site/index.html, site/assets/glossary.js
- Notes: TODO oxirida: site/kirish/index.html:96 dagi «Eslatma» (Monitoring/DevSecOps keyin qo‘shiladi) ni olib tashlash/yangilash; Monitoring/DevSecOps hali yo'q (KURS-REJASI), ular chiqqach shu siklda; kirill keyin
## Done
- 2026-12-15 Sayt: kirill varianti — brauzerda lotin⇄kirill (assets/yozuv.js + keep-latin.js, header tugmasi, localStorage `fba:yozuv`), 8 modul + glossary; reviewer 3 medium tuzatildi; Lotin flash tuzatildi (head da `yz-wait` + css visibility, 1.5 s fallback); «конвейер» imlosi tuzatildi, uncommitted (1448e91; flash tuzatmasi uncommitted)
- 2026-12-15 Sayt: termin tooltip — assets/glossary.js (4+49 atama, `from` bo'lim filtri), site.js 2b blok, css; reviewer 6 medium tuzatildi; haqiqiy brauzerda touch/klaviatura sinalmagan (97ecc46)
- 2026-12-15 Git moduli o'quv sayti namunasi (site/) — 10 bo'lim, lotin; reviewer: 2 medium tuzatildi; UX review: headless Chrome vizual tekshiruv, 2 nuqson tuzatildi (kartochka raqami, ʻ glif) (97ecc46)
- 2026-12-11 IaC decklari qisqartirildi — 7 deck 11–16 → 9/8/7/7/7/7/6 slayd (latn+cyrl PDF qayta yigʻildi), lab/*.sh va div.task oʻzgarmadi (T20/F2 hint dagi slayd raqamidan tashqari); overflow yoʻq, checker ✓ latn+cyrl, reviewer tuzatildi (uncommitted)
- 2026-12-10 IaC moduli faqat Proxmox — 7 deck latn+cyrl, iac-part1–5 + ansible-part1/2 (A11) lablari, iac.tsv, KURS-REJASI, .env.example; checker ✓ latn+cyrl, AWS grep 0, reviewer tuzatildi; mock API ga qarshi sinalgan, HAQIQIY Proxmox/GitLab da sinalmagan: ipv4_addresses[1][0], legacy import diff, clone/API huquqlari (uncommitted)
- 2026-12-02 GitLab Dars 3–6 Dockersiz — GitLab Omnibus VM + runner VM (apt, shell) + prod VM (Package Registry → SSH + systemd); 4 deck latn+cyrl, 3 lab qayta yozildi, ROADMAP/xarita yangilandi; checker ✓, reviewer tuzatildi. Haqiqiy VM da sinalmagan: package versiya formati (0.0.0-<sha>), runner yo'llari (uncommitted)
- 2026-11-30 GitLab lab Proxmox VM ga ko'chirildi — Dars 1 (VM-A, Docker, <VM IP>), Dars 2 Dockersiz (VM-B, Omnibus, A2 VM ichida), Dars 3/4/6 URL va clone_url; part1 A1 + part3 G1/G7 matn, lab re-obfuskatsiya; checker ✓ latn+cyrl; reviewer 2 marta, tuzatildi. Haqiqiy VM/Docker da sinalmagan (uncommitted)
- 2026-11-26 Kubernetes moduli (11 dars + yakuniy lab) — 11 slayd-deck (latn+cyrl PDF, ketma-ketlik ✓), 9 lab (K1–K60 + F1–F4), klasterda har bir lab --check all ✓ va toza holatda ✗ sinaldi; ROADMAP 3-blok yangilandi (uncommitted)
- 2026-11-26 Cloud (AWS) moduli 1–7 — slayd + lab + LocalStack tekshiruvi (uncommitted). Lokal sinalmagan: C4, D5–D6, F4 (aws), L4–L5 (aws). Docker yakuni va Git 1–6 ham shu ro'yxatda (uncommitted).
- 2026-11-24 Kicker↔sarlavha ustma-ustligi tuzatildi (theme.css: `.slide:has(>.kicker)` padding-top 38px, h2 margin 0) — GitLab + Docker PDF qayta yigʻildi, checker ✓ (uncommitted)
- 2026-11-24 GitLab slayd tuzatmalari — uzCyrl regex raqam ichidagi harflarni tutmaydi (_theme/deck.js), 9.2px→9.5px (6 deck), 12 PDF qayta yigʻildi, checker ✓ (uncommitted)
- 2026-11-19 GitLab slaydlar UX review (6 deck latn+cyrl) — overflow yoʻq, checker ✓; topilmalar tuzatish tasdiq kutadi (fayl oʻzgarmadi)
- 2026-11-19 GitLab moduli qayta qurildi (6 deck latn+cyrl, 3 lab, xarita, ROADMAP/KURS-REJASI) — checker toza (uncommitted)
- 2026-11-18 Docker moduli yopildi (Dars 9, Dars 28 audit, 2 amaliy loyiha) — git repo emas, commit yo'q (uncommitted)
- 2026-11-13 Docker Dars 9 HTML + Dars 4 scratch eslatmasi — latn+cyrl PDF, checker ✓ (uncommitted)

## Notes (Kubernetes, arxiv)
- Klaster: kind-fido. Qoldiq: ns nginx-gateway (NGF v2.8.1), Gateway API CRD v1.7.0, ClusterRole/CRD lar yo'q. Tozalash: `kubectl delete namespace nginx-gateway` + `kubectl delete -f <gateway-api standard-install>`.
- 6-dars: ingress-nginx retired (2026-03) → Gateway API + NGINX Gateway Fabric v2.8.1 (foydalanuvchi tanlovi). Envoy Gateway v1.10.0 experimental CRD konflikti tufayli rad etildi.
- Helm v4.3.2; ArgoCD v3.6.1 manifest; metrics-server yo'q (HPA faqat manifest tekshiriladi).
- Lab tekshiruvlari "toza holatda ✗" bo'lishi shart — har bir lab shu sinovdan o'tdi.
- Talabalar tomonidan qadamma-qadam o'tish sinalmagan (referens manifestlar bilan sinalgan).
- Shaxsiy qaror: cert-manager lab da sinalmaydi (tasdiqlandi). Lab ommaviy GitHub repo ga (ArgoCD) va quay/ghcr image lariga bog'liq.
