# DevOps kursi — Roadmap

**Format:** haftada 1 kun × 4 soat → Dars A (2 soat) → ☕ coffee break (15 daq) → Dars B (2 soat)
**Nisbat:** 30 % nazariya / 70 % amaliyot
**Yoʻllar:** tayyor darslar `DevOps-UZB/` ga, `presantations/` esa `~/my-projects/DevOps-course-afb/presantations/` ga nisbatan.
**Mavjud material:** 37 dars / 19 kun ≈ 4 oy (Bash skriptlar — qoʻshimcha, raqamsiz). Qolgan ~2.3 oy — Monitoring, IaC, Kubernetes (keyin qoʻshiladi).

---

## Tezkor jadval

| Kun | Dars | Fayl | Slayd | Mavzu |
|---|---|---|---|---|
| 1 | 1 | `devops_intro_latn.pdf` | 1–24 | DevOpsʼga kirish |
| 1 | 2 | `Linux/latn/linux_dars01_latn.pdf` | 1–18 | Linux bilan ilk qadamlar |
| 2 | 3 | `Linux/latn/linux_dars02_latn.pdf` | 1–16 | Fayl tizimi va paketlar |
| 2 | 4 | `Linux/latn/linux_dars03_latn.pdf` | 1–14 | Fayllar va oqimlar |
| 3 | 5 | `Linux/latn/linux_dars04_latn.pdf` | 1–18 | Matn bilan ishlash |
| 3 | 6 | `Linux/latn/linux_dars05_latn.pdf` | 1–19 | Foydalanuvchilar va huquqlar |
| 4 | 7 | `Linux/latn/linux_dars06_latn.pdf` | 1–18 | Jarayonlar |
| 4 | 8 | `Linux/latn/linux_dars07_latn.pdf` | 1–20 | Tarmoq |
| — | 8+ | `Linux/latn/linux_dars08_latn.pdf` | 1–19 | Bash skriptlar |
| 5 | 9 | `Linux/latn/linux_dars09_latn.pdf` | 1–17 | Cron |
| 5 | 10 | `Linux/latn/linux_dars10_latn.pdf` | 1–17 | Arxivlash va zaxira |
| 6 | 11 | `Linux/latn/linux_dars11_latn.pdf` | 1–18 | systemd |
| 6 | 12 | `Linux/latn/linux_disklar_latn.pdf` | 1–17 | Disklar, LVM, RAID |
| 7 | 13 | `Git/latn/git_dars01_latn.pdf` | 1–18 | Versiya nazorati va Git |
| 7 | 14 | `Git/latn/git_dars02_latn.pdf` | 1–17 | Git ichida nima bor |
| 8 | 15 | `Git/latn/git_dars03_latn.pdf` | 1–19 | Tarixni oʻqish |
| 8 | 16 | `Git/latn/git_dars04_latn.pdf` | 1–19 | Xatoni bekor qilish |
| 9 | 17 | `Git/latn/git_dars05_latn.pdf` | 1–19 | Branchlarni birlashtirish |
| 9 | 18 | `Git/latn/git_dars06_latn.pdf` | 1–19 | Remote va jamoaviy ish |
| 10 | 19 | `Docker/latn/docker_dars01_latn.pdf` | 1–19 | Konteynerlarga kirish |
| 10 | 20 | `Docker/latn/docker_dars02_latn.pdf` | 1–19 | Docker asoslari |
| 11 | 21 | `Docker/latn/docker_dars03_latn.pdf` | 1–20 | Imageʼlar va registry |
| 11 | 22 | `Docker/latn/docker_dars04_latn.pdf` | 1–20 | Dockerfile |
| 12 | 23 | `Docker/latn/docker_dars05_latn.pdf` | 1–20 | Konteynerlar va volume |
| 12 | 24 | `Docker/latn/docker_dars06_latn.pdf` | 1–20 | Docker networking |
| 13 | 25 | `Docker/latn/docker_dars07_latn.pdf` | 1–20 | Docker Compose |
| 13 | 26 | `Docker/latn/docker_dars08_latn.pdf` | 1–20 | Debugging va troubleshooting |
| 14 | 27 | `Docker/latn/docker_dars09_latn.pdf` | 1–20 | Optimizatsiya va production |
| 14 | 28 | — | — | Docker mini-loyiha |
| 15 | 29 | `GitLab/latn/gitlab_dars01_latn.pdf` | 1–17 | GitLab ni Docker orqali koʻtarish |
| 15 | 30 | `GitLab/latn/gitlab_dars02_latn.pdf` | 1–17 | GitLab ni Dockersiz oʻrnatish (Omnibus) |
| 16 | 31 | `GitLab/latn/gitlab_dars03_latn.pdf` | 1–19 | Boshqaruv: user, token, zaxira, yangilash |
| 16 | 32 | `GitLab/latn/gitlab_dars04_latn.pdf` | 1–21 | CI/CD, Runner, birinchi pipeline |
| 17 | 33 | `GitLab/latn/gitlab_dars05_latn.pdf` | 1–23 | Pipeline: rules, variables, cache |
| 17 | 34 | `GitLab/latn/gitlab_dars06_latn.pdf` | 1–22 | Reliz, paket registry, SSH deploy + loyiha |
| 18 | 35 | `GitLab/latn/gitlab_dars07_latn.pdf` | 1–24 | Deploy strategiyalari: blue-green, canary |
| 18 | 36 | `GitLab/latn/gitlab_dars08_latn.pdf` | 1–22 | GitHub Actions va Jenkins |
| 19 | 37 | `GitLab/latn/gitlab_dars09_latn.pdf` | 1–20 | Pipeline sifati: hisobotlar, monorepo, child pipeline |

---

# 1-BOSQICH · LINUX (1–6 kun)

## 1-kun · Dars 1–2

### Dars 1 — DevOpsʼga kirish
**Fayl:** `devops_intro_latn.pdf`, `devops_intro_cyrl.pdf` · slayd 1–24
**Lab:** `Linux/lab/linux-part1-lab.sh` — E blok

- Keling, tanishamiz — slayd 2
- Qanday ishlaymiz — slayd 3
- Linux dan Kubernetes gacha — 9 ta blok — slayd 4
- Kurs oxirida nima qila olasiz — slayd 5
- Dev va Ops: ikki jamoa, ikki xil maqsad — slayd 6
- Prod qanday buziladi — haqiqiy hikoya — slayd 7
- DevOps — madaniyat + amaliyot + vositalar — slayd 8
- DevOps hayotiy sikli — cheksiz aylana — slayd 9
- Pipeline: commit dan prod gacha — avtomatik — slayd 10
- Infratuzilma — kod sifatida — slayd 11
- Koʻrmagan narsangizni tuzata olmaysiz — slayd 12
- DevOps muhandisi nima qiladi — slayd 13
- DevOps muhandisining bir kuni — slayd 14
- DevOps oilasidagi rollar — slayd 15
- Kursdagi vositalar xaritasi — slayd 16
- DevOps haqida 6 ta notoʻgʻri tasavvur — slayd 17
- Kelishuvlar — muvaffaqiyat uchun — slayd 18

**Amaliyot:** slayd 19–22 — `--setup`, E1–E5 (darsda), E6–E10 ★ (uyda). Shpargalka — slayd 23.

☕ **Coffee break — 15 daqiqa**

### Dars 2 — Linux bilan ilk qadamlar
**Fayl:** `Linux/latn/linux_dars01_latn.pdf`, `Linux/cyrl/linux_dars01_cyrl.pdf` · slayd 1–18
**Lab:** `Linux/lab/linux-part1-lab.sh` — L blok

- UNIX dan Ubuntu 24.04 gacha — 55 yil — slayd 2
- Distributiv = yadro + utilitalar + paket menejeri — slayd 3
- Yadro, shell va terminal — kim nima qiladi — slayd 4
- Buyruq satri sizga nima deyapti — slayd 5
- Server bilan tanishuv — 10 ta buyruq — slayd 6
- Terminalda tez ishlash — sichqonchasiz — slayd 7
- Buyruqni bilmasangiz — yordamni topa olish — slayd 8
- history, !! va oʻz qisqartmalaringiz — slayd 9
- nano — oddiy va tushunarli muharrir — slayd 10
- vim — har bir serverda bor muharrir — slayd 11
- Birinchi kunda hamma qiladigan 6 ta xato — slayd 12

**Amaliyot:** slayd 13–15 — `--setup`, L1–L5 (darsda), L6–L10 ★ (uyda). Uy vazifasi — slayd 16, shpargalka — slayd 17.

---

## 2-kun · Dars 3–4

### Dars 3 — Fayl tizimi va paketlar
**Fayl:** `Linux/latn/linux_dars02_latn.pdf`, `Linux/cyrl/linux_dars02_cyrl.pdf` · slayd 1–16
**Lab:** `Linux/lab/linux-part1-lab.sh` — D blok

- Bitta daraxt — / dan boshlanadi — slayd 2
- Qurilma ham, jarayon ham — fayl koʻrinishida — slayd 3
- Absolyut va nisbiy yoʻl — slayd 4
- ls -l qatori nimani aytadi — slayd 5
- Nuqta bilan boshlangan — yashirin — slayd 6
- Shell buyruqni bajarishdan oldin nimani oʻzgartiradi — slayd 7
- Papka va fayllar yaratish — slayd 8
- Dastur qanday oʻrnatiladi: apt va dnf — slayd 9
- Kundalik paket buyruqlari — slayd 10
- Fayl tizimi va paketlarda 6 ta tipik xato — slayd 11

**Amaliyot:** slayd 12–13 — `--setup`, D1–D5 (darsda), D6–D10 ★ (uyda). Uy vazifasi — slayd 14, shpargalka — slayd 15.

☕ **Coffee break — 15 daqiqa**

### Dars 4 — Fayllar va oqimlar
**Fayl:** `Linux/latn/linux_dars03_latn.pdf`, `Linux/cyrl/linux_dars03_cyrl.pdf` · slayd 1–14
**Lab:** `Linux/lab/linux-part1-lab.sh` — F blok

- Nusxalash va koʻchirish — slayd 2
- Oʻchirish: «korzina» yoʻq — slayd 3
- Fayl ichini koʻrish: cat, less, head, tail — slayd 4
- Fayl nomi ≠ fayl — slayd 5
- Relizlarni almashtirish — real DevOps usuli — slayd 6
- Har bir buyruqning 3 ta oqimi — slayd 7
- | — bir buyruq chiqishi boshqasining kirishi — slayd 8
- Fayllar va oqimlarda 6 ta tipik xato — slayd 9

**Amaliyot:** slayd 10–11 — `--setup`, F1–F5 (darsda), F6–F10 ★ (uyda). Uy vazifasi — slayd 12, shpargalka — slayd 13.

---

## 3-kun · Dars 5–6

### Dars 5 — Matn bilan ishlash
**Fayl:** `Linux/latn/linux_dars04_latn.pdf`, `Linux/cyrl/linux_dars04_cyrl.pdf` · slayd 1–18
**Lab:** `Linux/lab/linux-part2-lab.sh` — T blok

- Log → konveyer → hisobot — slayd 2
- Fayl hajmi, boshi va oʻzgarishlari — slayd 3
- Saralash va sanash — «top-N» klassikasi — slayd 4
- Ustunni kesish va belgilarni almashtirish — slayd 5
- Qator boʻyicha qidirish — slayd 6
- Muntazam ifodalar (regex) — minimal toʻplam — slayd 7
- Fayllarni nomi, yoshi va hajmi boʻyicha topish — slayd 8
- Oqim muharriri: almashtirish va oʻchirish — slayd 9
- Maydonlar bilan ishlash: filtr + hisob-kitob — slayd 10
- Bitta savol — qadamma-qadam javob — slayd 11
- Matn bilan ishlashda 6 ta tipik xato — slayd 12

**Amaliyot:** slayd 13–15 — `--setup T`, T1–T5 (darsda), T6–T10 ★ (uyda). Uy vazifasi — slayd 16, shpargalka — slayd 17.

☕ **Coffee break — 15 daqiqa**

### Dars 6 — Foydalanuvchilar va huquqlar
**Fayl:** `Linux/latn/linux_dars05_latn.pdf`, `Linux/cyrl/linux_dars05_cyrl.pdf` · slayd 1–19
**Lab:** `Linux/lab/linux-part2-lab.sh` — U blok

- Eng kam imtiyoz tamoyili — slayd 2
- Foydalanuvchi qayerda saqlanadi — slayd 3
- useradd, passwd, usermod, userdel — slayd 4
- Guruh — huquqlarni bir necha kishiga berish usuli — slayd 5
- Uch xil kim × uch xil huquq — slayd 6
- Huquqlarni oʻzgartirish: harflar va raqamlar — slayd 7
- Egasini almashtirish va sukut huquqlari — slayd 8
- SUID, SGID va sticky bit — slayd 9
- Root huquqini xavfsiz berish — slayd 10
- Bitta foydalanuvchiga istisno va «qayerda yopiq?» — slayd 11
- Deploy foydalanuvchisi uchun server tayyorlash — slayd 12
- Huquqlarda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup U`, U1–U5 (darsda), U6–U10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

---

## 4-kun · Dars 7–8

### Dars 7 — Jarayonlar
**Fayl:** `Linux/latn/linux_dars06_latn.pdf`, `Linux/cyrl/linux_dars06_cyrl.pdf` · slayd 1–18
**Lab:** `Linux/lab/linux-part2-lab.sh` — P blok

- Jarayon — ishlab turgan dastur — slayd 2
- Jarayonlar roʻyxati — slayd 3
- Har bir jarayonning otasi bor — slayd 4
- Real vaqtda kuzatish — slayd 5
- PID ni topish va jarayon ichiga qarash — slayd 6
- Jarayonga xabar yuborish — slayd 7
- &, Ctrl+Z, jobs, nohup — slayd 8
- Prioritet: kim birinchi CPU oladi — slayd 9
- Qaysi jarayon faylni yoki portni ushlab turibdi — slayd 10
- «Server sekinlashdi» — 5 daqiqalik tekshiruv — slayd 11
- Jarayonlarda 6 ta tipik xato — slayd 12

**Amaliyot:** slayd 13–15 — `--setup P`, P1–P5 (darsda), P6–P10 ★ (uyda). Uy vazifasi — slayd 16, shpargalka — slayd 17.

☕ **Coffee break — 15 daqiqa**

### Dars 8 — Tarmoq
**Fayl:** `Linux/latn/linux_dars07_latn.pdf`, `Linux/cyrl/linux_dars07_cyrl.pdf` · slayd 1–20
**Lab:** `Linux/lab/linux-part2-lab.sh` — N blok

- Paket qanday yoʻl bosadi — slayd 2
- Interfeys va IP manzillar — slayd 3
- ip route — paket qayerga ketadi — slayd 4
- ping, tracepath, mtr — slayd 5
- Nom qanday IP ga aylanadi — slayd 6
- Qaysi portlar ochiq va kim tinglayapti — slayd 7
- HTTP ni terminaldan tekshirish — slayd 8
- netplan (Ubuntu) va nmcli (Rocky) — slayd 9
- ufw (Ubuntu) va firewalld (Rocky) — slayd 10
- Ubuntu: oddiy firewall — slayd 11
- Rocky: zonalar, runtime va permanent — slayd 12
- «Sayt ochilmayapti» — pastdan yuqoriga — slayd 13
- Tarmoqda 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup N`, N1–N5 (darsda), N6–N10 ★ (uyda). Uy vazifasi — slayd 18, shpargalka — slayd 19.

---

## Qoʻshimcha · Bash skriptlar (jadvalda alohida kun ajratilmagan)

### Qoʻshimcha dars 8+ — Bash skriptlar
**Fayl:** `Linux/latn/linux_dars08_latn.pdf`, `Linux/cyrl/linux_dars08_cyrl.pdf` · slayd 1–19
**Lab:** `Linux/lab/linux-part3-lab.sh` — B blok

- Skript — fayl ichiga yozilgan buyruqlar ketma-ketligi — slayd 2
- NAME=value — tenglik atrofida boʻshliq boʻlmaydi — slayd 3
- Skriptga qiymat tashqaridan beriladi — slayd 4
- Har bir buyruq kod qaytaradi: 0 — muvaffaqiyat — slayd 5
- [[ … ]] — fayl, satr va sonlarni tekshirish — slayd 6
- Qaror qabul qilish: if / elif / else va case — slayd 7
- for — roʻyxatdagi har bir element uchun takrorlash — slayd 8
- while — shart rost ekan; read — faylni qatorma-qator — slayd 9
- Funksiya — takrorlanadigan kodga nom berish — slayd 10
- Har bir skript shu qatorlar bilan boshlansin — slayd 11
- Disk monitoring: bugungi hamma mavzu bitta skriptda — slayd 12
- Yangi boshlovchilar eng koʻp qiladigan 6 ta xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup`, B1–B5 (darsda), B6–B10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

---

## 5-kun · Dars 9–10

### Dars 9 — Cron
**Fayl:** `Linux/latn/linux_dars09_latn.pdf`, `Linux/cyrl/linux_dars09_cyrl.pdf` · slayd 1–17
**Lab:** `Linux/lab/linux-part3-lab.sh` — C blok

- cron — har daqiqada jadvalni tekshiradigan demon — slayd 2
- Besh vaqt maydoni + buyruq — slayd 3
- Jadvalni oʻqishni mashq qilamiz — slayd 4
- @ -makroslar: oʻqish oson, xato kam — slayd 5
- crontab -e bilan tahrirlang — faylni qoʻlda emas — slayd 6
- Cron ichida sizning terminal muhitingiz yoʻq — slayd 7
- DevOps da cron nima qiladi — slayd 8
- Vazifa ishlamadi? 4 qadamli tekshiruv — slayd 9
- flock — bitta vazifa, bitta nusxa — slayd 10
- Cron vazifasi «jim» ishlamay qolishining 6 sababi — slayd 11

**Amaliyot:** slayd 12–14 — `--setup`, C1–C5 (darsda), C6–C10 ★ (uyda). Uy vazifasi — slayd 15, shpargalka — slayd 16.

☕ **Coffee break — 15 daqiqa**

### Dars 10 — Arxivlash va zaxira
**Fayl:** `Linux/latn/linux_dars10_latn.pdf`, `Linux/cyrl/linux_dars10_cyrl.pdf` · slayd 1–17
**Lab:** `Linux/lab/linux-part4-lab.sh` — A blok

- Zaxira — tiklab boʻlgandagina zaxira — slayd 2
- Arxiv yaratish, koʻrish, ochish — slayd 3
- gzip, xz, zstd — qaysi biri — slayd 4
- --exclude, bitta fayl, huquqlar — slayd 5
- Har kuni toʻliq emas — faqat oʻzgarganini — slayd 6
- split, zip, SSH orqali oqim — slayd 7
- Faqat farqni koʻchirish — slayd 8
- Zaxira buzilmaganini qanday bilamiz — slayd 9
- Tungi zaxira skripti — hammasi birga — slayd 10
- Zaxirada 6 ta tipik xato — slayd 11

**Amaliyot:** slayd 12–14 — `--setup A`, A1–A5 (darsda), A6–A10 ★ (uyda). Uy vazifasi — slayd 15, shpargalka — slayd 16.

---

## 6-kun · Dars 11–12

### Dars 11 — systemd
**Fayl:** `Linux/latn/linux_dars11_latn.pdf`, `Linux/cyrl/linux_dars11_cyrl.pdf` · slayd 1–18
**Lab:** `Linux/lab/linux-part4-lab.sh` — S blok

- PID 1 — tizimning «dirijyori» — slayd 2
- Servisni boshqarish — slayd 3
- Nima ishlayapti va nima qulagan — slayd 4
- /usr/lib — paketniki, /etc — sizniki — slayd 5
- Ilovani systemd servisiga aylantirish — slayd 6
- Servis qanday ishga tushadi va qachon qayta yonadi — slayd 7
- Kim kimdan keyin ishga tushadi — slayd 8
- Barcha loglar — bitta joyda — slayd 9
- cron oʻrniga — systemd timer — slayd 10
- Servisni qafasga qamash — bir necha qator — slayd 11
- systemd da 6 ta tipik xato — slayd 12

**Amaliyot:** slayd 13–15 — `--setup S`, S1–S5 (darsda), S6–S10 ★ (uyda). Uy vazifasi — slayd 16, shpargalka — slayd 17.

☕ **Coffee break — 15 daqiqa**

### Dars 12 — Disklar, LVM, RAID
**Fayl:** `Linux/latn/linux_disklar_latn.pdf`, `Linux/cyrl/linux_disklar_cyrl.pdf` · slayd 1–17
**Lab:** `Linux/lab/linux-part4-lab.sh` — K blok

- Disk qanday foydalaniladigan papkaga aylanadi — slayd 2
- Bu darsdagi buyruqlar maʼlumotni oʻchiradi — slayd 3
- parted: GPT jadval va boʻlim — slayd 4
- mkfs va mount — slayd 5
- Qayta yuklashdan keyin ham ulanishi uchun — slayd 6
- Disklarni bitta hovuzga birlashtirish — slayd 7
- Yaratish va ishlab turgan holda kattalashtirish — slayd 8
- Disk buzilsa ham ishlashda davom etish — slayd 9
- Dasturiy RAID 1 — yigʻish, buzilish, almashtirish — slayd 10
- Disklarda 6 ta tipik xato — slayd 11

**Amaliyot:** slayd 12–14 — `--setup K`, K1–K5 (darsda), K6–K10 ★ (uyda). Uy vazifasi — slayd 15, shpargalka — slayd 16.

### Linux · Yakuniy lab (Linux bloki tugagach, slaydsiz)
**Lab:** `Linux/lab/final-linux.sh`

- Dars 2–12 boʻyicha yakuniy nazorat: 12 ta topshiriq (01–07 asosiy, 08–12 ★), 4 variant, har topshiriq — gapdan bitta soʻz
- Mavzular: FHS, havolalar va oqimlar, matn tahlili, foydalanuvchilar/huquqlar, jarayonlar, tarmoq, Bash skript, cron, arxiv/tiklash, systemd servis va timer, disklar (LVM, RAID)
- `--setup 1|2|3|4` (variant — kompyuter raqami boʻyicha), `--check [N]`, `--reset N|all`, `fba-badge 4|7|12`
- Talab: Ubuntu 24.04 VM (WSL emas), Rocky 9 ham ishlaydi; setup uchun internet kerak

---

# 2-BOSQICH · GIT (7–9 kun)

## 7-kun · Dars 13–14

### Dars 13 — Versiya nazorati va Git
**Fayl:** `Git/latn/git_dars01_latn.pdf`, `Git/cyrl/git_dars01_cyrl.pdf` · slayd 1–18
**Lab:** `Git/lab/git-part1-lab.sh` — G blok

- VCS siz hayot — slayd 2
- Tarix, parallel ish va avtomatika uchun asos — slayd 3
- Lokaldan taqsimlangangacha — slayd 4
- Bugungi standart — slayd 5
- Oʻzingizni tanishtiring — slayd 6
- Fayl qaysi holatda ekanini tushuning — slayd 7
- init, status, add, commit — slayd 8
- Ikki harfli holat kodlari — slayd 9
- Xatoni commit dan oldin tuzatish — slayd 10
- Bitta commit — bitta mantiqiy oʻzgarish — slayd 11
- Birinchi qadamlarda 6 ta tipik xato — slayd 12

**Amaliyot:** slayd 13–15 — `--setup G`, G1–G5 (darsda), G6–G10 ★ (uyda). Uy vazifasi — slayd 16, shpargalka — slayd 17.

☕ **Coffee break — 15 daqiqa**

### Dars 14 — Git ichida nima bor
**Fayl:** `Git/latn/git_dars02_latn.pdf`, `Git/cyrl/git_dars02_cyrl.pdf` · slayd 1–17
**Lab:** `Git/lab/git-part1-lab.sh` — I blok

- Git farqni emas, suratni saqlaydi — slayd 2
- Toʻrt xil obyekt — hammasi SHA bilan nomlangan — slayd 3
- Mazmun — manzil — slayd 4
- Repozitoriyning oʻzi — bitta papka — slayd 5
- Branch — nusxa emas, koʻrsatkich — slayd 6
- Porcelain buyruqlar ichida nima boʻladi — slayd 7
- Keraksiz fayllarni chetlash — slayd 8
- Qator oxirlari va binar fayllar — slayd 9
- Katta fayllar uchun — umumiy tasavvur — slayd 10
- Git ichki tuzilishida 6 ta tipik xato — slayd 11

**Amaliyot:** slayd 12–14 — `--setup I`, I1–I5 (darsda), I6–I10 ★ (uyda). Uy vazifasi — slayd 15, shpargalka — slayd 16.

---

## 8-kun · Dars 15–16

### Dars 15 — Tarixni oʻqish
**Fayl:** `Git/latn/git_dars03_latn.pdf`, `Git/cyrl/git_dars03_cyrl.pdf` · slayd 1–19
**Lab:** `Git/lab/git-part2-lab.sh` — H blok

- Commitga qanday murojaat qilinadi — slayd 2
- Tarixni qulay koʻrish — slayd 3
- Kerakli commitlarni ajratib olish — slayd 4
- Bu qator qachon paydo boʻldi? — slayd 5
- Oʻz formatingiz — hisobot va release notes uchun — slayd 6
- Toʻrtta asosiy taqqoslash — slayd 7
- Bitta obyektni koʻrish — slayd 8
- Har qator — qaysi commitdan — slayd 9
- Mashina oʻqiy oladigan commit xabari — slayd 10
- Relizga doimiy nom — slayd 11
- Oʻzgarishni fayl sifatida uzatish — slayd 12
- Tarix bilan ishlashda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup H`, H1–H5 (darsda), H6–H10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

☕ **Coffee break — 15 daqiqa**

### Dars 16 — Xatoni bekor qilish
**Fayl:** `Git/latn/git_dars04_latn.pdf`, `Git/cyrl/git_dars04_cyrl.pdf` · slayd 1–19
**Lab:** `Git/lab/git-part2-lab.sh` — R blok

- Nimani bekor qilyapsiz? — slayd 2
- Uch rejim — uch xil chuqurlik — slayd 3
- Squash va «raskommit» — slayd 4
- Eng xavfli rejim — slayd 5
- Bekor qilish — yangi commit bilan — slayd 6
- Qaysi birini tanlash — slayd 7
- Git ning «qora qutisi» — slayd 8
- Bitta faylni oʻtmishdan olish — slayd 9
- Branchlar bilan kundalik amallar — slayd 10
- Branch nomi — jamoa kelishuvi — slayd 11
- Bitta buyruq — bitta vazifa — slayd 12
- Bekor qilishda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup R`, R1–R5 (darsda), R6–R10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

---

## 9-kun · Dars 17–18

### Dars 17 — Branchlarni birlashtirish
**Fayl:** `Git/latn/git_dars05_latn.pdf`, `Git/cyrl/git_dars05_cyrl.pdf` · slayd 1–19
**Lab:** `Git/lab/git-part3-lab.sh` — M blok

- Fast-forward va merge commit — slayd 2
- Birlashtirish va natijani koʻrish — slayd 3
- Konflikt qachon chiqadi — slayd 4
- Markerlar va qadamlar — slayd 5
- Konflikt bilan ishlashni osonlashtirish — slayd 6
- Branchni yangi asos ustiga koʻchirish — slayd 7
- MR dan oldin tarixni tartiblash — slayd 8
- Qachon qaysi biri — slayd 9
- Ishni vaqtincha «choʻntakka» solish — slayd 10
- Bitta commitni boshqa branchga koʻchirish — slayd 11
- Xatoli commitni binar qidiruv bilan topish — slayd 12
- Birlashtirishda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup M`, M1–M5 (darsda), M6–M10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

☕ **Coffee break — 15 daqiqa**

### Dars 18 — Remote va jamoaviy ish
**Fayl:** `Git/latn/git_dars06_latn.pdf`, `Git/cyrl/git_dars06_cyrl.pdf` · slayd 1–19
**Lab:** `Git/lab/git-part3-lab.sh` — P blok

- Bitta repo — koʻp nusxa — slayd 2
- Repozitoriyni olish va remote larni boshqarish — slayd 3
- Parolsiz va xavfsiz ulanish — slayd 4
- Olish va birlashtirish — ikki qadam — slayd 5
- Serverga yuborish — slayd 6
- Tarixni qayta yozganda — --force-with-lease — slayd 7
- Tozalash va relizlarni yuborish — slayd 8
- Kod main ga qanday kiradi — slayd 9
- Yaxshi MR — tez review — slayd 10
- Review madaniyati — slayd 11
- Yana nimalar bor (bir qatordan) — slayd 12
- Remote bilan ishlashda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup P`, P1–P5 (darsda), P6–P10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

### Git · Yakuniy lab (Git bloki tugagach, slaydsiz)
**Lab:** `Git/lab/final-git.sh`

- Dars 13–18 boʻyicha yakuniy nazorat: 12 ta topshiriq (01–07 asosiy, 08–12 ★), 4 variant, har topshiriq — gapdan bitta soʻz
- Mavzular: init va `.gitignore`, reflog bilan qutqarish, tarix tergovi (`log -S`, `blame`, `--follow`), revert, konfliktlar, `rebase -i`, jamoa bilan push, bisect, cherry-pick, sirni tarixdan tozalash + `--force-with-lease`, reliz teglari, `.gitattributes`
- Lokal «server»lar (bare repo) va `post-receive` hook: push dan keyin `remote: ✔ FBA-CI …` va soʻz
- `--setup 1|2|3|4`, `--check [N]`, `--reset N|all`, `--badge N`; sudo kerak emas, WSL ham boʻladi, internet kerak emas

---

# 3-BOSQICH · DOCKER (10–14 kun)

## 10-kun · Dars 19–20

### Dars 19 — Konteynerlarga kirish
**Fayl:** `Docker/latn/docker_dars01_latn.pdf`, `Docker/cyrl/docker_dars01_cyrl.pdf` · slayd 1–19
**Lab:** `Docker/lab/docker-part1-lab.sh` — K blok

- «Mening kompyuterimda ishlayapti…» — slayd 2
- Konteyner — bu jarayon — slayd 3
- Jarayon nimani koʻradi — slayd 4
- Jarayon qancha resurs oladi — slayd 5
- Virtual mashina va konteyner — slayd 6
- Docker qayerda kerak — va qayerda emas — slayd 7
- Docker, OCI, containerd, runc — slayd 8
- Docker CE — rasmiy repozitoriydan — slayd 9
- sudo siz ishlash — va uning narxi — slayd 10
- docker run da nima boʻladi — slayd 11
- Izolyatsiyani tekshiramiz — slayd 12
- Boshlashda 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup K`, K1–K5 (darsda), K6–K10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

☕ **Coffee break — 15 daqiqa**

### Dars 20 — Docker asoslari
**Fayl:** `Docker/latn/docker_dars02_latn.pdf`, `Docker/cyrl/docker_dars02_cyrl.pdf` · slayd 1–19
**Lab:** `Docker/lab/docker-part1-lab.sh` — B blok

- Buyruq qayerga ketadi — slayd 2
- CLI dockerd bilan qanday gaplashadi — slayd 3
- Tizim haqida nimalarni koʻrish kerak — slayd 4
- Shablon va uning nusxasi — slayd 5
- Konteyner holatlari — slayd 6
- Eng koʻp ishlatiladigan flaglar — slayd 7
- Kuzatish va ichiga kirish — slayd 8
- Konteyner haqida hammasi — JSON da — slayd 9
- Resurslar va toʻxtatish — slayd 10
- Konteyner yiqilsa yoki server qayta yuklansa — slayd 11
- Disk qayerga ketdi — slayd 12
- Docker asoslarida 6 ta tipik xato — slayd 13

**Amaliyot:** slayd 14–16 — `--setup B`, B1–B5 (darsda), B6–B10 ★ (uyda). Uy vazifasi — slayd 17, shpargalka — slayd 18.

---

## 11-kun · Dars 21–22

### Dars 21 — Imageʼlar va registry
**Fayl:** `Docker/latn/docker_dars03_latn.pdf`, `Docker/cyrl/docker_dars03_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part2-lab.sh` — I blok

- Image nomi anatomiyasi: registry / namespace / repo : tag @ digest — slayd 2
- `docker pull` ichida nima boʻladi, `DISK USAGE` vs `CONTENT SIZE` (containerd image store) — slayd 3
- Tag vs digest: tag koʻchadi, digest — kafolat — slayd 4
- Multi-arch: manifest list, `--platform`, attestation — slayd 5
- Qatlamlar, `docker history`, `docker image inspect` — slayd 6–8
- `tag` / `rmi`, `save` / `load` vs `export` / `import` — slayd 9–10
- Registry turlari (Docker Hub, GHCR, GitLab, Harbor, Nexus, ECR/ACR/GAR), `docker login`, `--password-stdin` — slayd 11–12
- Lokal `registry:3` (eski qoʻllanmalarda `registry:2`), `insecure-registries` — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup I`, I1–I5 (darsda), I6–I10 ★ (uyda). Uy vazifasi — slayd 18, shpargalka — slayd 19.

☕ **Coffee break — 15 daqiqa**

### Dars 22 — Dockerfile
**Fayl:** `Docker/latn/docker_dars04_latn.pdf`, `Docker/cyrl/docker_dars04_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part2-lab.sh` — D blok
**Qoʻshimcha:** `Prezentatsiyalar/Docker/CMDvsENTRY.md`

- `docker commit` emas, Dockerfile; birinchi Dockerfile (aiohttp ilova) va build context — slayd 2–3
- Asosiy instruksiyalar: `FROM`, `WORKDIR`, `COPY`, `RUN` — slayd 4–5
- `ENV` vs `ARG`, sirlar image ga tushmasin — slayd 6
- `EXPOSE`, `USER` (root emas), `LABEL` — slayd 7
- **CMD vs ENTRYPOINT** — shell/exec forma, PID 1 va SIGTERM — slayd 8
- Kesh: instruksiyalar tartibi, `.dockerignore` — slayd 9–10
- Multi-stage build — slayd 11
- `HEALTHCHECK` (curl siz) — slayd 12
- Build bayroqlari, `docker build --check`, hadolint — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup D`, D1–D5 (darsda), D6–D10 ★ (uyda). Uy vazifasi — slayd 18, shpargalka — slayd 19.

---

## 12-kun · Dars 23–24

### Dars 23 — Konteynerlar bilan ishlash va volume
**Fayl:** `Docker/latn/docker_dars05_latn.pdf`, `Docker/cyrl/docker_dars05_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part3-lab.sh` — V blok

- `docker run` anatomiyasi: `-d`, `--name`, nima keyin oʻzgaradi, nima — yoʻq — slayd 2
- Portlar (Dars 2 dan chuqurlashtirish): `127.0.0.1:` bilan cheklash, `-p KONT`, `/udp`, `docker port`, ufw/firewalld ni chetlab oʻtish — slayd 3
- Muhit oʻzgaruvchilari: `-e`, `--env-file`, ustunlik tartibi, qoʻshtirnoq tuzogʻi, sirlar `inspect` da — slayd 4
- Restart policy: Docker · Dars 2 dan eslatma + yangi — `on-failure:N`, backoff, `RestartCount` — slayd 5
- Resurs cheklovlari: `--memory`, `--memory-swap`, `--cpus`, `--pids-limit`, OOM → 137 — slayd 6
- RW qatlam muammosi, uch xil mount: named volume, bind mount, tmpfs — slayd 7–8
- Named volume (copy-up, anonim volume, `prune`), bind mount (`-v` vs `--mount`, `:ro`) — slayd 9–10
- `--read-only` + `--tmpfs` — slayd 11
- Backup / restore (`alpine` + `tar -C /data .`) — slayd 12
- UID/GID: `--user "$(id -u):$(id -g)"`, nega `chmod 777` emas — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup V`, V1–V5 (darsda), V6–V10 ★ (uyda). Uy vazifasi — slayd 18, shpargalka — slayd 19.

☕ **Coffee break — 15 daqiqa**

### Dars 24 — Docker networking
**Fayl:** `Docker/latn/docker_dars06_latn.pdf`, `Docker/cyrl/docker_dars06_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part3-lab.sh` — N blok

- Tarmoq turlari: `bridge`, `host`, `none`, `overlay`, `macvlan` — slayd 2
- `docker0`, veth va virtual kommutator — slayd 3
- Default bridge da DNS yoʻq, oʻz tarmoq afzalliklari — slayd 4
- `docker network create` / `inspect`, `--subnet`, `--ip` — slayd 5
- Ichki DNS: `127.0.0.11` — slayd 6
- `--network-alias` va round-robin — slayd 7
- Izolyatsiya: ikki tarmoq va uch qatlam — slayd 8
- `connect` / `disconnect` — slayd 9
- `--internal` va `--network none` — slayd 10
- `--network host` va `--network container:` — slayd 11
- `-p` ichkaridan: DNAT, MASQUERADE, docker-proxy, `host-gateway` — slayd 12
- «Ulanmayapti» — pastdan yuqoriga 5 qadam — slayd 13
- 6 ta tipik xato (jumladan nginx IP keshi) — slayd 14

**Amaliyot:** slayd 15–17 — `--setup N`, N1–N5 (darsda), N6–N10 ★ (uyda). Uy vazifasi — slayd 18, shpargalka — slayd 19.

---

## 13-kun · Dars 25–26

### Dars 25 — Docker Compose
**Fayl:** `Docker/latn/docker_dars07_latn.pdf`, `Docker/cyrl/docker_dars07_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part4-lab.sh` — C blok
**Qoʻshimcha:** `presantations/docker-compose-.pdf` — shpargalka sifatida tarqatiladi

- Nega Compose: `docker run` lar oʻrniga bitta deklarativ fayl — slayd 2
- `compose.yaml` anatomiyasi: `services`, `networks`, `volumes`, `secrets`, `configs`; `version:` eskirgan — slayd 3
- Hayot sikli: `up -d`, `ps`, `ls`, `stop` vs `down` vs `down -v`, loyiha nomi — slayd 4
- `image` vs `build`, `up --build`, `command` — slayd 5
- Tarmoq va DNS: servis nomi, `<loyiha>_default`, `localhost` tuzogʻi — slayd 6
- Named volume va bind mount, `:ro` — slayd 7
- `.env` interpolyatsiyasi, `environment`, `env_file`, `${VAR:-x}` — slayd 8
- `secrets`: `/run/secrets/`, fayl ruxsatlari tuzogʻi — slayd 9
- `depends_on` + `healthcheck` (`condition: service_healthy`), `up --wait` — slayd 10
- `profiles` va `compose.override.yaml`, `-f` — slayd 11
- `--scale`, `exec`, `run --rm`, `137` chiqish kodi — slayd 12
- Tashxis — 5 qadam — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup C` (`~/docker-lab/cmp`: web + redis + worker + tools), C1–C5 (darsda), C6–C10 ★ (uyda). Uy vazifasi — slayd 18 (Dars 6 stack i Compose da), shpargalka — slayd 19.

☕ **Coffee break — 15 daqiqa**

### Dars 26 — Debugging va troubleshooting
**Fayl:** `Docker/latn/docker_dars08_latn.pdf`, `Docker/cyrl/docker_dars08_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part5-lab.sh` — T blok

- Yondashuv: simptom → faktlar → gipoteza → bitta oʻzgarish → tekshirish; dalillarni saqlash — slayd 2
- Konteyner holatlari, `docker ps -a` va filtrlar (`status=`, `health=`, `exited=137`) — slayd 3
- `docker logs` — `-f`, `--tail`, `--since`, `-t`; stdout/stderr va `2>&1 | grep` tuzogʻi, `json-file` — slayd 4
- Exit kodlar: 125/126/127, 128 + N (137, 139, 143), 255; `docker stop` = TERM → KILL — slayd 5
- `docker inspect` — `State` (`ExitCode`, `Error`, `OOMKilled`), `Config` va `HostConfig`, `Mounts`, tarmoqlar — slayd 6
- Ichkariga kirish: `exec`, `docker cp`, `--entrypoint sh`, `--network container:` (yondosh konteyner) — slayd 7
- Konteyner ishga tushmayapti — 8 ta tipik sabab (CRLF, `exec format error`, `-v` yaratgan papka …) — slayd 8
- OOM va `docker stop` farqi: `OOMKilled`, `docker events`, `docker stats`, `--memory-swap` — slayd 9
- Restart loop: `RestartCount`, backoff, `docker update --restart no` — slayd 10
- Healthcheck: `unhealthy`, `State.Health.Log`, image da yoʻq vosita — slayd 11
- Tarmoq ichkaridan: DNS → TCP → HTTP, xato matni boʻyicha qatlam — slayd 12
- «Port ochilmayapti» — 5 qadamli zanjir, `EXPOSE` ≠ `-p` — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup T` (`~/docker-lab/dbg`: 10 ta ataylab buzilgan insident), T1–T5 (darsda), T6–T10 ★ (uyda). Uy vazifasi — slayd 18 (T10 boʻyicha postmortem, juftlikda «buzib, almashing»), shpargalka — slayd 19.

---

## 14-kun · Dars 27–28

### Dars 27 — Optimizatsiya va production
**Fayl:** `Docker/latn/docker_dars09_latn.pdf`, `Docker/cyrl/docker_dars09_cyrl.pdf` · slayd 1–20
**Lab:** `Docker/lab/docker-part6-lab.sh` — P blok

- Nega optimizatsiya: `docker image ls` (`DISK USAGE` / `CONTENT SIZE`), `docker history` — 508 MB ichida nima bor — slayd 2
- Base image tanlash: `-slim`, `alpine` (musl), `ubi-micro`, `distroless`, `scratch` — hajm jadvali — slayd 3
- Multi-stage → `scratch`: `CGO_ENABLED=0`, `-ldflags "-s -w"`, `-trimpath` — slayd 4
- `scratch` tuzoqlari: `/etc/passwd` (raqamli `USER`), shell siz healthcheck, tzdata, CA sertifikatlar — slayd 5
- Qatlam tartibi, kesh va `.dockerignore`: context 31.5 MB → 112 B — slayd 6
- BuildKit: cache mount, secret mount, `ARG` dagi sir `docker history` da — slayd 7
- Runtime xavfsizlik: `--read-only`, `--cap-drop ALL`, `no-new-privileges`, `--memory`, `--pids-limit`; trivy, cosign, SBOM — slayd 8
- Registry: Docker Hub / GHCR / ECR / Harbor / `registry:3`, registry API, retention, immutable teglar, `--password-stdin` — slayd 9
- **Tagging va versioning:** semver, suzuvchi teglar, `sha-…`, pre-release, `latest` — kontrakt emas — slayd 10
- Versiya va OCI label lar: `ARG` + `-ldflags -X`, `org.opencontainers.image.*` — slayd 11
- Digest bilan deploy, rollback, canary — slayd 12
- CI/CD shabloni (GitHub Actions: `metadata-action`, `login-action` + `secrets`, `build-push-action`) — slayd 13
- 6 ta tipik xato — slayd 14

**Amaliyot:** slayd 15–17 — `--setup P` (`~/docker-lab/prod`: Go servis + git repo, registry `127.0.0.1:5050`), P1–P5 (darsda), P6–P10 ★ (uyda). Uy vazifasi — slayd 18 (reliz jurnali va rollback, oʻz ilovasini production holatiga keltirish + skan + CI), shpargalka — slayd 19.

☕ **Coffee break — 15 daqiqa**

### Dars 28 — Docker · Yakuniy lab va mini-loyiha (slaydsiz)
**Lab:** `Docker/lab/final-docker.sh`

**Darsda — yakuniy lab** (Linux va Git final lablari bilan bir xil format):
- Dars 19–27 boʻyicha yakuniy nazorat: 12 ta «incident» (01–07 asosiy, 08–12 ★), 4 variant, har topshiriq — gapdan bitta soʻz
- Mavzular: konteyner tergovi (`inspect`, exit code, OOM), image va registry teglari, Dockerfile (non-root, `HEALTHCHECK`, exec-forma, `.dockerignore`), volume (koʻchirish, zaxira, tiklash, bind mount egasi), user-defined tarmoq va DNS alias, `run` cheklovlari, Compose (`service_healthy`, named volume), buzilgan stack ni tuzatish, multi-stage → `scratch`, Compose `secrets`, production rejimi (`--read-only`, `--cap-drop ALL` + `--cap-add`, digest), `docker push --all-tags`, `docker cp`/`events` tergovi, rollback
- Lokal registry `127.0.0.1:5055` (`fd-reg`), barcha portlar faqat `127.0.0.1`
- `--setup 1|2|3|4`, `--check [N]`, `--reset N|all`, `--badge N`; sudo kerak emas (docker guruhi), kerak: Docker Engine + compose v2, `python3`, `curl`. Image larni darsdan oldin yuklab qoʻying (≈ 0.6 GB)

**Uy vazifasi — mini-loyiha** (Dars 34 dagi oraliq loyihaning asosi): oʻz ilovangizni (Node.js yoki Python) toʻliq konteynerlashtirish:
1. Multi-stage `Dockerfile`, non-root user, `.dockerignore`
2. `compose.yaml`: app + PostgreSQL + Redis, custom network, named volume
3. `healthcheck` + `depends_on: condition: service_healthy`
4. `.env` va `secrets` bilan konfiguratsiya
5. Lokal registryʼga semver tag bilan push

**Baholash:** image hajmi, xavfsizlik (root emas), `compose up -d` bir buyruq bilan ishlashi.

### Docker · Amaliy loyihalar (slaydsiz, tayyor ilova + README)
**Joyi:** `DevOps-UZB/Docker/projects/`. Ikkala loyihada tayyor ilova kodi va `README.md` (loyiha nima, stack, port, env, vazifa, qabul mezonlari) bor. Dockerfile va `compose.yaml` yoʻq, ularni README ga qarab oʻzimiz yozamiz. Yechim fayllari repoga qoʻyilmaydi.
- **Loyiha 1 — Notes API (FastAPI + PostgreSQL), ustoz demo:** boʻsh papkadan Dockerfile (layer kesh, `.dockerignore`, non-root, `HEALTHCHECK`) va `compose.yaml` (`db` + named volume, `.env`, `service_healthy`) bilan ishlayotgan stack gacha jonli quriladi. Buyruqlar faqat Docker · Dars 1–7.
- **Loyiha 2 — Visits Counter (Node.js + Redis), talaba mustaqil:** multi-stage Dockerfile, non-root, `HEALTHCHECK`, compose (`cache` + volume), `.env`, `--read-only`, `cap_drop`, `no-new-privileges`, resurs cheklovi, semver teg bilan lokal registryʼga push va rollback. Buyruqlar Docker · Dars 1–9.
- **Tekshiruv:** `projects/check.sh <1|2>` — README mezonlarining avtomatik qismini tekshiradi (restartdan keyin maʼlumot saqlanishi, registry/rollback, skan — qoʻlda).

---

# 4-BOSQICH · GITLAB (15–18 kun)

Modul ikki qism: **A — self-hosted GitLab ni oʻzimiz koʻtaramiz** (Dars 29–31), **B — CI/CD** (Dars 32–35). Xarita: `tools/maps/gitlab.tsv`. PDF lar: `GitLab/latn/gitlab_dars01..07_latn.pdf` va `GitLab/cyrl/gitlab_dars01..07_cyrl.pdf`. Lablar: `GitLab/lab/` — uchta skript: `gitlab-part1-lab.sh` (A1–A6, Dars 1–3), `gitlab-part2-lab.sh` (C1–C9, serversiz simulyator, Dars 4–5), `gitlab-part3-lab.sh` (G1–G8, haqiqiy GitLab VM va runner/prod VM lar, Dars 4–6). Stend (Dars 2 dan): GitLab VM (Omnibus), runner VM (apt paket, executor `shell`), prod VM (SSH + systemd); Docker faqat Dars 1 da. HTML manbalar: `slaydlar/GitLab/gitlab_dars01..06.html`.

## 15-kun · Dars 29–30

### Dars 29 — GitLab ni Docker orqali koʻtarish
**Fayl:** `GitLab/latn/gitlab_dars01_latn.pdf`, `GitLab/cyrl/gitlab_dars01_cyrl.pdf`
**Kerak (oldingidan):** Docker: compose, volume, port, `exec`, healthcheck. Linux: RAM va diskni koʻrish.
**Yangi:** `gitlab-ce` image, `GITLAB_OMNIBUS_CONFIG`, `external_url`, `shm_size`, `initial_root_password`, `gitlab-ctl status/tail`, birinchi kirish.

- GitLab nima va nimalardan iborat (Omnibus ichidagi servislar)
- Stend arxitekturasi, resurs talablari (stend: kamida 6 GB RAM, tavsiya 8 GB)
- `compose.yaml`: `gitlab-ce:19.5.3-ce.0`, `external_url`, port `8929`, SSH `2222`, 3 volume, `shm_size`
- Ishga tushirish, `healthy`, root paroli, birinchi kirish
- Tipik xatolar (xotira yetishmasligi, `external_url` va port nomuvofiqligi)

**Amaliyot:** compose stend, root bilan kirish, `gitlab-ctl status`. Image larni (≈ 2.5 GB) darsdan oldin yuklab qoʻying.

☕ **Coffee break — 15 daqiqa**

### Dars 30 — GitLab ni Dockersiz oʻrnatish (Omnibus paket)
**Fayl:** `GitLab/latn/gitlab_dars02_latn.pdf`, `GitLab/cyrl/gitlab_dars02_cyrl.pdf`
**Kerak (oldingidan):** GitLab · Dars 1 (`external_url`, stend tuzilishi). Linux: `apt`, `systemctl`.
**Yangi:** repo qoʻshish, `EXTERNAL_URL` bilan paket oʻrnatish, `gitlab.rb`, `gitlab-ctl reconfigure/restart`, HTTPS (Let's Encrypt).

- Docker va paket: qachon qaysi biri
- Omnibus paketni oʻrnatish (Ubuntu/Debian; RHEL oilasi — qisqa eslatma)
- `gitlab.rb` — asosiy sozlamalar, `reconfigure` nima qiladi
- HTTPS: Let's Encrypt va oʻz sertifikat
- Production resurs talablari va reference architectures (8 vCPU · 16 GB — production hajmi, stend emas)

**Amaliyot:** Docker orqali (Dars 29 dagi stend ustida `gitlab.rb` oʻzgartirish) — hamma talabada ishlaydi. Dockersiz oʻrnatish — Linux VM da (Mac da tekshirib boʻlmaydi, qoʻlda tekshiriladi).

---

## 16-kun · Dars 31–32

### Dars 31 — Boshqaruv: foydalanuvchilar, token, zaxira, yangilash
**Fayl:** `GitLab/latn/gitlab_dars03_latn.pdf`, `GitLab/cyrl/gitlab_dars03_cyrl.pdf`
**Kerak (oldingidan):** GitLab · Dars 1–2 (`gitlab-ctl`, `gitlab.rb`, Omnibus VM). Git: `clone`, `push`, SSH kalit. Linux: `apt`, `chown`, `ssh`.
**Yangi:** user/group/project, PAT va SSH, `gitlab-backup`, `gitlab-secrets.json`, SMTP, yangilash yoʻli.

- Guruh `fba` va loyiha `hello`; huquq darajalari
- Push: HTTP + PAT, SSH (serverning oddiy 22-porti)
- Zaxira va tiklash: `gitlab-backup create/restore`, `gitlab-secrets.json` ni alohida saqlash
- SMTP, yangilash (upgrade path, maintenance mode)

**Amaliyot:** guruh va loyiha yaratish, ikki xil push, zaxira olib tiklash. Uy vazifasi ★: yangilash mashqi.

☕ **Coffee break — 15 daqiqa**

### Dars 32 — CI/CD nazariyasi, Runner va birinchi pipeline
**Fayl:** `GitLab/latn/gitlab_dars04_latn.pdf`, `GitLab/cyrl/gitlab_dars04_cyrl.pdf`
**Kerak (oldingidan):** GitLab · Dars 1–3 (Omnibus VM, loyiha, token). Linux: `apt`, `curl`, `systemctl`, `journalctl`, `ssh`. Amaliyot — ikki VM: GitLab va alohida runner VM.
**Yangi:** DORA, `gitlab-runner` (apt paket, systemd), `register`, `glrt-`, `config.toml` (`url`, `concurrent`), executor `shell`, `.gitlab-ci.yml`, `stages/script/tags`, `default`, `artifacts` (`paths`, `expire_in` — oddiy shakli), Pipeline editor.

- CI → Continuous Delivery → Continuous Deployment; pipeline lugʻati; DORA metrikalari
- Runner: pull modeli, turlari, `shell` executor va uning xavfsizligi. Alohida VM ga paketdan oʻrnatish
- Roʻyxatdan oʻtkazish (`glrt-` token), `config.toml`: `url`, `concurrent`; ulanishni `curl` bilan tekshirish
- Birinchi uch bosqichli pipeline (`tags: [shell]`, `.venv`), job logini oʻqish

**Amaliyot:** C1–C2 (serversiz), G1–G2 (runner VM + GitLab): project runner «online», birinchi pipeline yashil. Server siz simulyator (`--plan FILE EVENT`) — qaysi job qaysi hodisada ishlashini koʻrsatadi (kerak: `python3` + PyYAML: `sudo apt install -y python3-yaml`).

---

## 17-kun · Dars 33–34

### Dars 33 — Pipeline chuqurroq: rules, variables, artifacts, cache
**Fayl:** `GitLab/latn/gitlab_dars05_latn.pdf`, `GitLab/cyrl/gitlab_dars05_cyrl.pdf`
**Kerak (oldingidan):** GitLab · Dars 4 (job, stage, runner). Git: branch, MR.
**Yangi:** `rules`, `workflow`, `needs`, `extends/include`, `cache`, `artifacts` (chuqurroq: `when`, `dependencies`), `variables` (masked/protected), `$CI_*` (shu jumladan `CI_COMMIT_TAG`), `when`.

- Hodisalar va `$CI_PIPELINE_SOURCE`; `rules`, `when`, manual va `allow_failure` tuzogʻi
- `workflow:rules` — MR va branch pipeline dublikati
- `needs` (DAG), `extends` / `default` / `include`
- `cache` va `artifacts`; variables: masked, protected (protected variable MR pipeline ida boʻsh)

**Amaliyot:** C3–C6 va G3 (darsda), C7–C9 va G4–G5 ★ (uyda): `rules` va `workflow`, dublikatsiz MR pipeline, pip cache amalda. Uy vazifasi ★: `needs` va `include`.

☕ **Coffee break — 15 daqiqa**

### Dars 34 — Reliz, paket registry, SSH deploy va oraliq loyiha
**Fayl:** `GitLab/latn/gitlab_dars06_latn.pdf`, `GitLab/cyrl/gitlab_dars06_cyrl.pdf`
**Kerak (oldingidan):** GitLab · Dars 3–5. Linux: `useradd`, `ln -s`, `tar`, `scp`, systemd unit. Git: teg.
**Yangi:** Package Registry (`packages/generic`, `JOB-TOKEN`), semver / `sha` versiya, prod VM (`deploy` user, `releases/` + `current` symlink, `sudoers`), CI dan SSH (`ssh-keyscan`, File variable), environments, rollback, Pipeline schedules.

- Reliz artefakti (`hello.tar.gz`) → GitLab Package Registry; `sha` va semver versiya
- Prod VM: `systemd` xizmati, eng kam huquq (`sudoers`), SSH orqali deploy, `current` symlink
- Environments, rollback, qoʻlda production deploy
- Schedule (cron, `Asia/Tashkent`), diagnostika

**Amaliyot:** G6–G8 ★: paketni Package Registry ga yuklash, prod VM ga SSH + systemd bilan qoʻlda deploy (`http://<prod IP>:8000`), tungi schedule.

**Oraliq loyiha (uy vazifasi, 100 ball, 1 hafta):**
Oʻz kichik ilovangizni GitLab ga koʻchirib, pipeline yozish: MR — lint + test; `main` — test + paket (`0.0.0-sha`) registry ga; teg `vX.Y.Z` — paket (`X.Y.Z`) + **qoʻlda** production (SSH + systemd); schedule — tungi tekshiruv. Sirlar masked + protected variable larda. Rollback mashqi ★. Ball taqsimoti (deck dagi taklif): MR pipeline 20 · `main` test + paket 20 · teg + qoʻlda prod + environment 20 · jadval 10 · sirlar 10 · README 10 · ★ rollback 10.

---

## 18-kun · Dars 35–36

### Dars 35 — Deploy strategiyalari: blue-green va canary
**Fayl:** `GitLab/latn/gitlab_dars07_latn.pdf`, `GitLab/cyrl/gitlab_dars07_cyrl.pdf` · slayd 1–24
**Lab:** `GitLab/lab/gitlab-part3-lab.sh` — G9–G11; zip: `lab-zips/gitlab-dars7-lab.zip` (ichida `prod-setup.sh`)
**Kerak (oldingidan):** GitLab · Dars 6 (Package Registry, SSH deploy, `sudoers`, environments, `when: manual`, rollback, Protected tags); Dars 4 (DORA). Linux: `systemd` unit, `curl`, `sort | uniq -c`, `for`. nginx — shu darsda oʻrgatiladi (Networking · Dars 4 keyin faqat health/sticky/TLS ni qoʻshadi).
**Yangi:** deploy strategiyalari (`recreate`, `rolling`, `blue-green`, `canary`), `systemd` shablon birligi `hello@.service` (`%i`), ikki slot + `nginx` asoslari (reverse proxy, `server`/`listen`/`location`/`proxy_pass`) va `upstream` vaznlari (`weight`, `down`, `nginx -t`, `reload`), `slot-deploy.sh` va `traffic.sh` (`canary` / `promote` / `abort`), `smoke` tekshiruv, `allow_failure` (manual job), himoyalangan teg + CE dagi tasdiq tartibi (Premium da *deployment approvals* — tushuncha), semver (`MAJOR/MINOR/PATCH`, `expand / contract`).

- Deploy ≠ reliz; strategiyalar jadvali va tanlash
- Stend: bitta prod VM, ikki slot (`blue` 8001, `green` 8002), `nginx` :8000
- Slot, `nginx`, `sudoers`; `slot-deploy.sh` (idle ga qoʻyish + `smoke`); `traffic.sh`
- Pipeline: `deploy-idle` (avtomatik) → `canary` / `promote` / `abort` (qoʻlda)
- `smoke` darvozasi, himoyalangan teg, semver

**Amaliyot:** G9–G11 ★: `v1.1.0` (blue-green) → `v1.2.0` (canary 10 % → promote) → buzuq `v1.2.1` (smoke toʻxtatadi) → `v1.2.2`. Uy vazifasi: 50 % bosqichi va oʻz loyihasi uchun strategiya tanlash (README).

### Dars 36 — GitHub Actions va Jenkins
**Fayl:** `GitLab/latn/gitlab_dars08_latn.pdf`, `GitLab/cyrl/gitlab_dars08_cyrl.pdf` · slayd 1–22 (belgi: Q)
**Lab:** `GitLab/lab/gitlab-part4-lab.sh` — G12–G14; zip: `lab-zips/gitlab-dars8-lab.zip`. Skript Jenkins VM da ishlaydi; GitHub API va Jenkins API orqali tekshiradi (`~/.fba-lab/cicd.env`: token, prod manzili)
**Kerak (oldingidan):** GitLab · Dars 4–7 (`stage`/`job`/`script`, `rules`, `needs`, variables, artifact, runner, SSH deploy, `slot-deploy.sh` / `traffic.sh`, `when: manual`, smoke); Git (remote, push, teg); Docker (`Dockerfile`, `docker build` / `run`, volume); Linux (`systemd`, `ssh`, `sudoers`).
**Yangi:** GitHub Actions (`workflow`, `on`, `jobs`/`steps`, `uses`/`run`, `runs-on`, `${{ }}`, `secrets`, `permissions`, `upload`/`download-artifact`, `environment` + Required reviewers, self-hosted runner), Jenkins (controller/agent, Docker da ishga tushirish, plugin, `Jenkinsfile`: `pipeline`/`agent`/`parameters`/`stages`, `credentials`, `withCredentials`, `input`, `archiveArtifacts`, Pipeline from SCM), uch vositani solishtirish va tanlash.

- Umumiy model: bir tushuncha — uch nom (GitLab CI ↔ Actions ↔ Jenkins)
- Actions: workflow fayli, test + paket (teg bilan), self-hosted runner (prod VM yopiq tarmoqda), `environment` (qoʻlda tasdiq), sirlar va xavfsizlik
- Jenkins: Docker da, `Dockerfile` (python3, ssh, plugin), credentials, `Jenkinsfile` (test, package, deploy-idle, promote + `input`), Pipeline from SCM
- Taqqoslash va tanlash; tipik xatolar

**Amaliyot:** G12–G14 ★: `v1.3.0` — Actions da test + paket; self-hosted runner va `promote` (tasdiq bilan); `1.4.0` — Jenkins da shu pipeline. Uy vazifasi: `workflow_dispatch`, uch vositani taqqoslash va jamoa uchun qaror (README).

---

## 19-kun · Dars 37

### Dars 37 — Pipeline sifati: hisobotlar, monorepo, child pipeline
**Fayl:** `GitLab/latn/gitlab_dars09_latn.pdf`, `GitLab/cyrl/gitlab_dars09_cyrl.pdf` · slayd 1–20 (belgi: Q)
**Lab:** `GitLab/lab/gitlab-part5-lab.sh` — G15–G17; zip: `lab-zips/gitlab-dars9-lab.zip`. Skript GitLab VM da ishlaydi (3-qismning tekshiruv tokenidan foydalanadi); `--setup H` — `mono-stand` (api/ va web/) kodini tayyorlaydi
**Kerak (oldingidan):** GitLab · Dars 4–7 (`stage`, `script`, `artifacts`, `rules`, `needs`, `extends`, `include`, `cache:key:files`, `deploy-idle` / `promote`); Python (`pytest`, `ruff`, `venv`).
**Yangi:** test hisoboti (`artifacts:reports:junit`, `--junitxml`, `when: always`), `coverage:` (`pytest-cov`, badge), `ruff format --check`, monorepo (`rules:changes:paths` + `compare_to`), child pipeline (`trigger:include`, `strategy: depend`, dinamik child — artifact), `GIT_DEPTH`, `cache:policy`, `resource_group`.

- Hisobotlar: JUnit va coverage MR da
- Lint qatlamlari (parallel, `needs: []`)
- Monorepo va child pipeline (oddiy va dinamik)
- Tezlik: oʻlchash, kritik yoʻl, kesh siyosati
- `resource_group`: deploy navbati (chegarasi bilan)

**Amaliyot:** G15–G17 ★: hello da hisobotlar va alohida lint; `fba/mono` da faqat oʻzgargan child; `resource_group` bilan `v1.5.0` → `v1.5.1`. Uy vazifasi: dinamik child, oʻz loyihasida hisobot va tezlashtirish.

---

# Keyingi bosqich (17–26 haftalar)

Prezentatsiyalar tayyor boʻlgach shu roadmapʼga qoʻshiladi:

1. ✅ **Monitoring va Observability** — tayyor: 8 dars (SLI/SLO, Prometheus, PromQL, Grafana, Alertmanager, Loki+Alloy, treys va K8s monitoringi (Q), incident/postmortem/chaos), har darsga loyiha zip va modul insidenti (`DevOps-UZB/Monitoring/`)
2. **Infrastructure as Code** — Terraform (provider, state, module), Ansible (playbook, role, inventory)
3. **Kubernetes** — arxitektura, Pod/Deployment/Service, ConfigMap/Secret, Gateway API (Ingress kontekstida), PV/PVC/StatefulSet, probes/HPA, DaemonSet/Job/CronJob/RBAC, Helm, ArgoCD (GitOps)
4. ✅ **DevSecOps** — tayyor: 7 dars (shift-left/threat model/OWASP, Vault+gitleaks, SAST/SCA, Trivy/SBOM/cosign, IaC xavfsizligi va Policy as Code, K8s xavfsizligi, DAST/compliance (Q)), har darsga loyiha zip va modul insidenti (`DevOps-UZB/DevSecOps/`)
5. **Yakuniy loyiha** — toʻliq pipeline: kod → CI → image → K8s deploy → monitoring

---

## Eslatmalar

- Dars raqami roadmap boʻyicha umumiy; PDF ichidagi raqam modul boʻyicha (masalan, roadmap Dars 23 = Docker · Dars 5).
- `linux_dars08` (Bash skriptlar) roadmap jadvalida alohida kunga ega emas — «8+» sifatida belgilangan.
- Slaydsiz darslar: Dars 28 — yakuniy lab va mini-loyiha. `CMDvsENTRY.md` diskda topilmadi.
- GitLab bloki (Dars 29–37) — `GitLab/` papkasida: 9 ta deck (latn/cyrl, 17–23 slayd), 3 ta lab skripti (1-qism — oʻrnatish va boshqaruv, 2-qism — serversiz CI/CD simulyatori, 3-qism — haqiqiy GitLab CE 19.5.3 Omnibus VM da; runner va prod — alohida VM lar; 4-qism — GitHub Actions va Jenkins, Jenkins VM da, GitHub va Jenkins API orqali; 5-qism — pipeline sifati, GitLab VM da); oʻqituvchi javoblari yaratilmaydi.
- `presantations/docker-cli.pptx` va `presantations/docker-compose-.pdf` — shpargalkalar, oʻquvchilarga tarqatib berish uchun.
- Har dars oxirida uy vazifasi: shu bobning 10 ta amaliyotidan bajarilmaganlari.
