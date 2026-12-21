# Progress
## Active
### Qolgan modullarga sxemalar (inline SVG, uz+ru) — in progress
- Goal: ~43 sxema, 3 PR: (1) Linux 8 + Git 6; (2) Docker 8 + GitLab 7; (3) IaC 6 + Cloud 8. Har PR: check_ru_ids, teg balansi, kirill, rasm, reviewer, PR, merge, Pages ✓
- Steps: [x] PR1 Linux+Git ✓ / [~] PR2 Docker+GitLab (PR kutilmoqda) / [ ] PR3 IaC+Cloud
- Next: PR2 merge → ACCORDION vazifasi (.lab + .files → <details>, default yopiq, 9 modul uz+ru; hash-link ochsin; glossary toggle) → PR3 IaC+Cloud sxemalari
- Accordion plan tasdiqlandi: sahifa: site/*/index.html; site.css summary; site.js hash handler + glossary toggle
- Files: site/<modul>/index.html (+ru)
- Notes: keep-latin.js ni QAYTA GENERATSIYA QILMANG; o‘zbekcha so‘z lotinda qolsa qo‘lda olib tashlang; faqat shu/oldingi bo‘lim terminlari

## Done
- 2026-12-21 Monitoring (10) + DevSecOps (8) sxemalari — inline SVG uz+ru; keep-latin.js dan 18 o‘zbekcha so‘z olib tashlandi (kirill rejimi); reviewer ✓ (blokersiz). Real brauzer/mobil sinalmagan (PR #4)
- 2026-12-21 Kubernetes sxemalari — 14 inline SVG (har bo‘limga 1–2, uz+ru), .fig CSS, site.js SKIP ga svg (glossary tooltip SVG ni buzardi), kirill rejimida .lat; reviewer: 1 ta tartib nuqsoni tuzatildi. Real brauzer/mobil/dark sinalmagan; boshqa modullar (Monitoring, DevSecOps, qolganlari) hali yo‘q (uncommitted)
- 2026-12-21 IaC · Insident lab (Bo‘lim 08, INC1–INC8) — iac-insident-lab.sh (--setup/--check/--reset/--list/--clean/--target local) + zip (15.0 KB), iac.tsv Dars 8, sayt uz+ru bo‘lim 08, KURS-REJASI; yechimlar ~/iac_insident_answers.md (repodan tashqarida). Hamma INC macOS da sinalgan; INC8 Ubuntu 24.04 + Rocky 9 (Docker). Proxmox, haqiqiy GitLab, Rocky+SELinux, real mobil/dark sinalmagan (uncommitted)
- 2026-12-21 GitLab · Dars 9 (pipeline sifati) — deck latn+cyrl+ru (20 slayd), lab G15–G17 (gitlab-part5-lab.sh) + zip, map, ROADMAP (Dars 37)/KURS-REJASI, sayt 9-bo‘lim; reviewer topilmalari tuzatildi (runner fba/mono uchun, merge talabi). Haqiqiy GitLab da sinalmagan (uncommitted)
- 2026-12-21 GitLab · Dars 8 (GitHub Actions + Jenkins) — deck latn+cyrl+ru (22 slayd), lab G12–G14 (gitlab-part4-lab.sh) + zip, map, ROADMAP/KURS-REJASI, sayt 8-bo‘lim; reviewer topilmalari tuzatildi (curl -g, sayt data-n, token huquqi, birinchi Jenkins build). Haqiqiy GitHub/Jenkins da sinalmagan (uncommitted)
- 2026-12-20 GitLab · Dars 7 (deploy strategiyalari: blue-green, canary) — deck latn+cyrl+ru (23 slayd), lab G9–G11 + zip + prod-setup.sh, map, ROADMAP/KURS-REJASI, sayt Fayllar bloki; reviewer toʻgʻrilandi (rollback/promote versiya bilan). Real GitLab da sinalmagan; nginx — Networking · Dars 4 ga forward ref (qaror kerak); G11 protected-tag qismi Dars 6 bilan takror; saytda Dars 7 bobi yoʻq (uncommitted)
- 2026-12-20 Linux + Kirish RU deck — 11 dars + disklar + devops_intro: uz HTML PDF dan qayta tiklandi (slaydlar/Linux, slaydlar/devops_intro.html) + *_ru.html → DevOps-UZB/Linux/ru/*.pdf, devops_intro_ru.pdf; mavjud latn/cyrl PDF tegilmagan (uncommitted)
- 2026-12-19 Sayt: katta ekran masshtabi — site.css oxirida @media min-width 1600/1920/2560/3200 → html{zoom:1.15/1.3/1.6/2}; headless Chrome 375/834/1920/2560 ✓; sticky sidebar skroll holati, Firefox <126 va haqiqiy TV da sinalmagan (uncommitted)
- 2026-12-18 RU PDF deck — 62/62 deck (Git, Docker, GitLab, Cloud, IaC, Kubernetes, Monitoring, DevSecOps) `slaydlar/<M>/*_ru.html` → `DevOps-UZB/<M>/ru/*_ru.pdf`; Linux/Kirish — HTML manba yoʻq, qilinmadi (commit: oxirgi RU deck commit)
- 2026-12-18 Monitoring/DevSecOps yakuni — checker ✓ latn+cyrl (ikkala modul), reviewer (2c48482), sayt uz+ru tayyor, kirish «Eslatma» yangilangan; origin/main bilan sinxron
- 2026-12-18 Lab zip lar (GitLab/IaC/Kubernetes, 23 ta) + sayt/deck tuzatishlari + Cloud Dars 8 — hammasi push qilingan (4dbb546)
- 2026-12-18 Sayt: chap menyuda «Fayllar» bandi (site.js/site.css, #fayllar bo‘lsa avtomatik) + Monitoring/DevSecOps (uz+ru) ga umumiy #fayllar bloki — headless Chrome ✓, check_ru_ids ✓ (uncommitted)
- 2026-12-18 Sayt/deck tuzatishlari + RU sayt (10 modul + ru/ bosh sahifa) — check_ru_ids ✓, reviewer: blokerlar yo‘q; push qilinmagan (7ec1385)
- 2026-12-15 Sayt: kirill varianti — brauzerda lotin⇄kirill (assets/yozuv.js + keep-latin.js, header tugmasi, localStorage `fba:yozuv`), 8 modul + glossary; reviewer 3 medium tuzatildi; Lotin flash tuzatildi (head da `yz-wait` + css visibility, 1.5 s fallback); «конвейер» imlosi tuzatildi, uncommitted (1448e91; flash tuzatmasi uncommitted)
- 2026-12-15 Sayt: termin tooltip — assets/glossary.js (4+49 atama, `from` bo'lim filtri), site.js 2b blok, css; reviewer 6 medium tuzatildi; haqiqiy brauzerda touch/klaviatura sinalmagan (97ecc46)
- 2026-12-15 Git moduli o'quv sayti namunasi (site/) — 10 bo'lim, lotin; reviewer: 2 medium tuzatildi; UX review: headless Chrome vizual tekshiruv, 2 nuqson tuzatildi (kartochka raqami, ʻ glif) (97ecc46)
- 2026-12-11 IaC decklari qisqartirildi — 7 deck 11–16 → 9/8/7/7/7/7/6 slayd (latn+cyrl PDF qayta yigʻildi), lab/*.sh va div.task oʻzgarmadi (T20/F2 hint dagi slayd raqamidan tashqari); overflow yoʻq, checker ✓ latn+cyrl, reviewer tuzatildi (uncommitted)
- 2026-12-10 IaC moduli faqat Proxmox — 7 deck latn+cyrl, iac-part1–5 + ansible-part1/2 (A11) lablari, iac.tsv, KURS-REJASI, .env.example; checker ✓ latn+cyrl, AWS grep 0, reviewer tuzatildi; mock API ga qarshi sinalgan, HAQIQIY Proxmox/GitLab da sinalmagan: ipv4_addresses[1][0], legacy import diff, clone/API huquqlari (uncommitted)
- 2026-12-02 GitLab Dars 3–6 Dockersiz — GitLab Omnibus VM + runner VM (apt, shell) + prod VM (Package Registry → SSH + systemd); 4 deck latn+cyrl, 3 lab qayta yozildi, ROADMAP/xarita yangilandi; checker ✓, reviewer tuzatildi. Haqiqiy VM da sinalmagan: package versiya formati (0.0.0-<sha>), runner yo'llari (uncommitted)

## Notes (Kubernetes, arxiv)
- Klaster: kind-fido. Qoldiq: ns nginx-gateway (NGF v2.8.1), Gateway API CRD v1.7.0, ClusterRole/CRD lar yo'q. Tozalash: `kubectl delete namespace nginx-gateway` + `kubectl delete -f <gateway-api standard-install>`.
- 6-dars: ingress-nginx retired (2026-03) → Gateway API + NGINX Gateway Fabric v2.8.1 (foydalanuvchi tanlovi). Envoy Gateway v1.10.0 experimental CRD konflikti tufayli rad etildi.
- Helm v4.3.2; ArgoCD v3.6.1 manifest; metrics-server yo'q (HPA faqat manifest tekshiriladi).
- Lab tekshiruvlari "toza holatda ✗" bo'lishi shart — har bir lab shu sinovdan o'tdi.
- Talabalar tomonidan qadamma-qadam o'tish sinalmagan (referens manifestlar bilan sinalgan).
- Shaxsiy qaror: cert-manager lab da sinalmaydi (tasdiqlandi). Lab ommaviy GitHub repo ga (ArgoCD) va quay/ghcr image lariga bog'liq.
