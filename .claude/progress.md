# Progress
## Active
### RU PDF (deck) — in progress
- Goal: har deck uchun rus nusxa `slaydlar/<M>/<nom>_ru.html` → `DevOps-UZB/<M>/ru/<nom>_ru.pdf` (foydalanuvchi tasdiqladi 2026-12-18; terminlar lotincha qoladi: commit, branch, image…; «Dars»→«Урок», «Bob maqsadi»→«Цель блока»)
- Asbob: `python3 tools/ru_deck.py list <deck.html>` (tarjima kerak birliklar, `id| matn`) → tarjima faylini `id| <ruscha>` qatorlarida yozish → `ru_deck.py apply <deck.html> <fayl.txt>` (teg/code tekshiradi; qiymat boshiga `!` — tekshiruvsiz; `tools/ru_common.json` — umumiy lugʻat, avtomatik oʻrganadi) → `cd slaydlar && node build.mjs <M>/<nom>_ru.html --faqat-ru` (sigʻmasa — matnni qisqartir; shpargalka sarlavhasi uchun CSS bor)
- Steps: [x] Git 1–6 / [x] Docker 1–9 / [ ] GitLab 1–6 / [ ] Cloud 1–8 / [ ] IaC 1–7 / [ ] Kubernetes 1–11 / [ ] Monitoring 1–8 / [ ] DevSecOps 1–7 / [ ] Linux, Kirish (faqat PDF, HTML manba yoʻq — alohida qaror)
- Next: GitLab Dars 1 (har dars tugagach commit; push — oxirida foydalanuvchi aytganda yoki «commit/push» buyrugʻiga koʻra)
- Files: tools/ru_deck.py, tools/ru_common.json, slaydlar/_theme/{deck.js,theme.css}, slaydlar/build.mjs
- Notes: tarjima fayllari scratchpad da (/private/tmp/claude-501/s/138634891149/scratchpad/{g,d}N.txt) — yoʻqolsa *_ru.html dan tiklash mumkin; `list` dagi id lar `apply` bilan mos boʻlishi shart (id xato = tekshiruvdan oʻtmaydigan jim xato — apply ogohlantirishlariga qara)

## Done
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
