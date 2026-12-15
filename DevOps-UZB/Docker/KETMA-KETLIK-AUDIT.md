# Docker moduli — ketma-ketlik auditi (2026-11-10)

> **Holat (2026-11-24): yopildi.** `tools/ketma_ketlik.py` latn va cyrl PDF lar uchun `✓ Ketma-ketlik buzilmagan`. HTML manbalar (`slaydlar/Docker/`) tekshirildi: GitHub Actions yo'q, `Dars 27/28` havolalari yo'q. Quyidagi jadvallar tarixiy yozuv; bajarilgan tuzatishlar PDF larda aks etgan.

**Savol:** biror buyruq yoki tushuncha oʻzi oʻrgatiladigan darsdan *oldin* ishlatilganmi (slaydda, lab maslahatida, tipik xatoda, uy vazifasida, shpargalkada)?

**Tekshiruv:** `python3 tools/ketma_ketlik.py tools/maps/docker.tsv DevOps-UZB/Docker/latn/docker_dars*_latn.pdf`
Natija: latn — **32 ta**, cyrl — **36 ta** oldinga sakrash. Asosiy muammo **Dars 1** da (19 ta), keyin Dars 2–4 da.
Dars 6, 7, 8 — toza. Dars 9 da faqat havola xatosi va bitta notoʻgʻri joylashgan slayd bor.

> Manba fayllar (slayd generatori) diskda topilmadi — faqat PDF bor. Shuning uchun quyida **nimani oʻzgartirish kerakligi** yozilgan. Tuzatilgan deck larni yigʻgandan keyin yuqoridagi skriptni qayta ishga tushiring: `✓ Ketma-ketlik buzilmagan` chiqishi kerak.

---

## 0. Asosiy qaror: qaysi mavzu qaysi darsda «uyi» bor

| Mavzu | Hozir qayerda oʻrgatiladi | Qaror — yagona «uy» |
|---|---|---|
| `run`, `ps`, `ps -a`, `rm`, `images`, `-d`, `--name`, `--rm`, `-it`, `--hostname` | Dars 1 (qisman), Dars 2 | **Dars 1** (`rm` va `--hostname` ni s11 ga qoʻshish) |
| `exec`, `logs`, `inspect`, `stop/kill`, `create`, `stats`, `prune` | Dars 1 da ishlatiladi, Dars 2 da oʻrgatiladi | **Dars 2** |
| `-p HOST:KONT` (oddiy), `-e` (oddiy) | Dars 2, Dars 5 | **Dars 2** — oddiy shakl; **Dars 5** — chuqurlashtirish (`127.0.0.1:`, `--env-file`, ustunlik) |
| Restart policy | Dars 2 s11 **va** Dars 5 s5 — ikki marta toʻliq jadval | **Dars 2** (jadval). Dars 5 s5 → qisqa «eslatma» + faqat yangi qism: `on-failure:N`, backoff, `RestartCount` |
| `--memory`, `--cpus`, `--pids-limit`, `stats` bilan limit | Dars 1 s5, Dars 2 s7, Dars 5 s6 | **Dars 5**. Dars 1 va 2 dan olib tashlanadi |
| Dockerfile instruksiyalari, `docker build` | Dars 2 s5, Dars 3 s5–s8 da koʻrinadi | **Dars 4**. Dars 3 dagi `history`/`inspect` chiqishini *oʻqish* — mumkin (KOʻPRIK sifatida belgilangan), lekin yozish — yoʻq |
| Registry, login, teg | Dars 3, Dars 9 s9–s10 | **Dars 3** — asos. Dars 9 — faqat yangi qism (retention, immutable, semver) + «Dars 3 dan eslatma» |
| Semver | Dars 4 uy vazifasida talab qilinadi | **Dars 9** |
| CI/CD pipeline | Docker Dars 9 s13 (GitHub Actions) | **GitLab moduli**. Docker da — faqat qoʻlda `release.sh` |

---

## 1. Dars 1 — Konteynerlarga kirish (eng koʻp muammo)

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s3 | Docker oʻrnatilishidan (s9) oldin `docker run -d --name web nginx`, `docker exec web ps` | Demo ni s12 ga koʻchiring yoki s3 da faqat chizma + host `ps` chiqishi qoldiring. `exec` oʻrniga: `docker run --rm alpine ps` |
| s5 | `--memory 64m --cpus 0.5`, `docker stats` — Dars 5 mavzusi | cgroups ni Linux · Dars 11 dagi tanish vosita bilan koʻrsating: `systemd-cgls`, `systemctl show -p MemoryMax nginx`, `cat /sys/fs/cgroup/.../memory.max`. Flaglar — «Dars 5 da» deb bitta qator |
| s12 | `docker exec k6 ps`, `docker inspect -f '{{.State.Pid}}'` — Dars 2 | Host PID — `pgrep -f "sleep infinity"` (Linux · Dars 6). Ichki koʻrinish — `docker run --rm -it alpine sh` ichida `ps`, `hostname` |
| s13 | Tipik xato «Limitsiz konteyner → `--memory 512m --cpus 1`» | Olib tashlang, Dars 5 tipik xatolariga oʻtkazing. Oʻrniga: «`docker` buyrugʻi Podman boʻlib chiqdi» yoki «`newgrp` siz yangi terminal» |
| s14 | «Hub limiti: `docker login`» | «Hub limiti — Docker · Dars 3 da» |
| s15 K5 | `docker container prune` — Dars 2 | `docker rm old-1 old-2 old-3` (`rm` ni s11 ga qoʻshing) |
| s16 K6 | `docker inspect -f '{{.State.Pid}}'` | `pgrep` / `ps -ef --forest` bilan host PID |
| s16 K7 | `--memory 64m --cpus 0.5`, `docker stats` | Almashtiring: «konteyner ichida va hostda `uname -r` — bir xilmi? → K7:» (yadro umumiy ekanini isbotlaydi) |
| s16 K8 | `docker create` — Dars 2 | Almashtiring: «`alpine` ichida `id` — kim? → K8:» (konteyner root i) |
| s16 K9 | `--hostname` | s11 da `--hostname` ni bitta qator bilan oʻrgating — keyin K9 qoladi |
| s17 | Uy vazifasi: `--memory 128m`, `memory.max` ni isbotlash | `--memory` siz: `/proc/PID/cgroup` orqali konteyner cgroup yoʻlini topish, `lsns` bilan solishtirish |
| s18 | Shpargalkada «LIMITLAR» bloki, `exec`, `inspect`, `create`, `stats`, `container prune` | Shpargalka = faqat shu darsda oʻtilganlar. LIMITLAR blokini Dars 5 shpargalkasiga |

## 2. Dars 2 — Docker asoslari

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s5 | `COPY app/ /app`, `RUN apk add python3` — Dockerfile sintaksisi (Dars 4) | Qatlam chizmasida buyruq emas, mazmun yozing: «ilova fayllari · 2 MB», «python3 paketi · 40 MB», «alpine:3.20 asos» |
| s7 | Flaglar jadvalida `--memory 256m` | Olib tashlang. `--restart` qoladi (s11 da oʻrgatiladi) |
| s14 | Setup chiqishida `docker pull nginx …` | Mayda: skript chiqishi. Matnni «nginx yuklanmoqda …» ga oʻzgartirsa boʻladi |
| s17 | Uy vazifasi: `--memory 128m` | Olib tashlang (restart + reboot qismi qoladi) |
| s18 | Shpargalkada `--memory` | Olib tashlang |

## 3. Dars 3 — Image lar va registry

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s5 | `docker build --platform …` va «(Dars 27)» | «Build — Docker · Dars 4, multi-platform — Docker · Dars 9» |
| s6–s8 | `RUN`, `COPY`, `ENTRYPOINT`, `WORKDIR` — `history`/`inspect` chiqishida | Qoldirish mumkin: bu chiqishni *oʻqish*, slayd «KOʻPRIK → DARS 4» bilan belgilangan. Lab da Dockerfile yozdirilmasin (hozir yozdirilmaydi ✓) |
| s12 | «CI da login — Dars 27 va 29» | «Docker · Dars 9 va GitLab · Dars 4» |
| s14 | Tipik xato: `docker build --platform linux/amd64 .` | Yechimni «`--platform` bilan build — Docker · Dars 4/9» deb yozing yoki bu xatoni Dars 4 ga oʻtkazing |

## 4. Dars 4 — Dockerfile

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s6, s14 | `docker build --secret` | Matn sifatida qoldirish mumkin, lekin havola: «Docker · Dars 9» (hozir «Dars 27») |
| s12 | «Compose `depends_on` … (Dars 25)» | «Docker · Dars 7» |
| s18 | Uy vazifasi: «semver tag bilan push (Dars 3)» — semver Dars 3 da yoʻq, Dars 9 da | «aniq versiya tegi bilan push (`1.0`), `latest` emas (Dars 3)» |

## 5. Dars 5 — Konteynerlar va volume

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s4 | «Compose secrets (Dars 25)» | «Docker · Dars 7» |
| s5 | Restart policy jadvali — Dars 2 s11 ning takrori | Sarlavha: «Dars 2 dan eslatma + yangi»: faqat `on-failure:N`, backoff, `RestartCount`, `flaky` demo |
| s13 | «kernel faqat raqamni solishtiradi (**Linux · Dars 6**)» — UID/huquqlar **Linux · Dars 5** da | «Linux · Dars 5» |

## 6–8. Dars 6, 7, 8 — toza ✓
Har bir yangi buyruq oʻz darsida tushuntirilgan, eski buyruqlar «Docker · Dars N» havolasi bilan ishlatiladi. Dars 8 — takrorlash darsi sifatida toʻgʻri qurilgan (eski buyruqlar — yangi vaziyatda).

## 9. Dars 9 — Optimizatsiya va production

| Slayd | Muammo | Tuzatish |
|---|---|---|
| s9 | «registry:3 … 127.0.0.1:5050 (**Dars 4**)» — registry Dars 3 da | «Docker · Dars 3» |
| s9 | Registry jadvali va login — Dars 3 ning takrori | «Dars 3 dan eslatma» deb qisqartiring; yangi qism — retention, immutable teglar |
| s13 | GitHub Actions CI shabloni — CI/CD nazariyasi undan **keyin** (GitLab · Dars 1) keladi, va kursda GitHub Actions umuman yoʻq | Slaydni `release.sh` ga almashtiring: `git describe` → `docker build --build-arg` → `trivy` → `docker tag` × 4 → `docker push --all-tags`. Oxirida: «Shu skript GitLab CI ga aylanadi — GitLab · Dars 4» |

---

## Umumiy: havola raqamlari aralash
Slaydlarda ikki xil raqamlash bor: modul ichidagi («Dars 5», «Docker · Dars 6») va roadmap umumiy raqami («Dars 25», «Dars 27», «Dars 29–32»). Talaba PDF da faqat «Docker · Dars 1…9» ni koʻradi, shuning uchun «Dars 27» uni chalgʻitadi.
**Qoida:** slaydda doim `<Modul> · Dars N` (modul ichidagi raqam). Roadmap raqamlari — faqat `ROADMAP.md` da.
Shu xato GitLab deck larida ham bor: `gitlab_dars02` va `gitlab_dars04` da «Dars 28» → «Docker · yakuniy loyiha».
