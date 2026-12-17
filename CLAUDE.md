# DevOps kursi — modul yaratish qoidalari

Kurs: Fido-Biznes Academy, oʻzbek tilida (latn + cyrl). Roadmap — `ROADMAP.md`. Tayyor modullar — `DevOps-UZB/<Modul>/` (`latn/`, `cyrl/`, `lab/`).
Yangi modul (Monitoring, IaC, Kubernetes, DevSecOps …) va mavjud modulni tahrirlash — quyidagi qoidalar bilan.

## 1. Modul — pazl: har dars oldingisining ustiga quriladi

Git modulida xato boʻlgan: `tag`, `branch` kabi buyruqlar oʻz darsiga yetmasdan oldingi darslarda ishlatilgan. Bu takrorlanmasin.

1. **Har bir buyruq / flag / kalit soʻz / tushunchaning bitta «uyi» bor** — u birinchi marta *tushuntiriladigan* dars.
2. «Uy»dan **oldingi** darslarda u hech qayerda ishlatilmaydi: na slayd kodida, na lab topshirigʻi yoki maslahatida, na tipik xatolarda, na uy vazifasida, na shpargalkada.
3. **Ruxsat etilgan istisno — faqat matn:** «Keyingi dars: …» qatori yoki «→ Docker · Dars 7 da» kabi bitta havola. Buyruq sintaksisi koʻrsatilmaydi va undan foydalanish talab qilinmaydi.
4. Keyingi darslarda eski buyruqni ishlatish — **kerak** (spiral takrorlash), lekin «Dars N dan eslatma» deb; bir mavzu ikki darsda noldan, toʻliq jadval bilan oʻqitilmaydi. Chuqurlashtirish boʻlsa — faqat yangi qism koʻrsatiladi.
5. Lab topshiriqlari faqat shu va oldingi darslarda oʻtilgan buyruqlar bilan bajariladi. Shpargalka — faqat shu dars (va kerak boʻlsa oldingilar), keyingi darsdan hech narsa.
6. Oldingi modullarga suyanish mumkin (Linux → Git → Docker → GitLab …), keyingi modulga — yoʻq. Masalan, Docker modulida CI/CD pipeline yozdirilmaydi — u GitLab modulida.
7. Modul tugaganda: har bir asosiy tushuncha kamida bitta lab topshirigʻida va yakuniy labda bor — talabada mustahkam baza qoladi.
   **Istisno — Cloud (AWS):** yangi darslar (masalan, arxitektura asoslari) lab siz, faqat deck + sayt bo‘limi sifatida tushuntiriladi; modulga yangi insident zip va yangi `lab/*.sh` qo‘shilmaydi. Mavjud Cloud lab lari (LocalStack) o‘zgarmaydi.

## 2. Ish tartibi (har yangi modul uchun)

1. **Avval tushunchalar xaritasi**, slayd emas: `tools/maps/<modul>.tsv` — har qatorda `regex<TAB>dars raqami<TAB>izoh`. Qaysi buyruq qaysi darsda oʻrgatilishini shu yerda hal qiling; ikki darsga toʻgʻri kelsa — bittasini tanlang.
2. Har dars rejasining boshida ikki roʻyxat: **«Kerak boʻladi (oldingi darslardan)»** va **«Yangi (shu darsda)»**. Kod misollari faqat shu ikki roʻyxatdan.
3. Deck va lablarni yigʻgandan keyin tekshiruv:
   `python3 tools/ketma_ketlik.py tools/maps/<modul>.tsv DevOps-UZB/<Modul>/latn/*_dars*_latn.pdf`
   (cyrl uchun ham). `✓ Ketma-ketlik buzilmagan` chiqmaguncha topshirmang. Skript faqat xaritadagi tokenlarni tutadi — xaritani toʻliq tuting.
4. Lab skripti (`--check`) va slayddagi topshiriq bir-biriga mos boʻlsin: slayd oʻzgarsa — `lab/*.sh` skripti ham yangilanadi. Oʻqituvchi javoblari (`*_answers.md`) yaratilmaydi.

## 3. Taqdimot shakli

- **Slaydlar soni har darsda har xil boʻlishi mumkin.** Mazmun hajmini belgilaydi: 20 ga yetkazish uchun toʻldirmang, sigʻmasa — siqmang. Doimiy qismlar (muqova, lab muhiti, bazaviy/★ topshiriqlar, uy vazifasi, shpargalka, xulosa) qoladi, nazariya slaydlari soni — erkin.
- Havolalar doim **modul ichidagi raqam bilan**: `Docker · Dars 5`, `Linux · Dars 11`. Roadmap umumiy raqamlari («Dars 27») slaydda ishlatilmaydi — ular faqat `ROADMAP.md` da.
- Havola raqamini tekshiring (masalan, UID/huquqlar — Linux · Dars 5, jarayonlar — Linux · Dars 6).
- Yangi modul qoʻshilganda `ROADMAP.md` ham yangilanadi.
