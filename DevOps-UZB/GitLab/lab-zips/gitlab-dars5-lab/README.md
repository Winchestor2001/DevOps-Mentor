# GitLab · Dars 5 — rules, needs, variable, MR, cache: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- C5–C9 — istalgan VM da (GitLab siz, fayllar ustida); kerak: `python3-yaml` (`sudo apt install -y python3-yaml`). G3–G5 — haqiqiy GitLab VM va roʻyxatdan oʻtgan runner da (4-dars stendi).

## 1. Tayyorlash

```bash
unzip gitlab-dars5-lab.zip && cd gitlab-dars5-lab
chmod +x *.sh
./gitlab-part2-lab.sh --setup C      # muhitni yaratadi
./gitlab-part3-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part2-lab.sh` | C5 … C9 |
| `gitlab-part3-lab.sh` | G3 … G5 |

```bash
./gitlab-part2-lab.sh --list          # barcha topshiriqlar
./gitlab-part2-lab.sh --task C5     # topshiriq matni
./gitlab-part2-lab.sh --hint C5     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

G3–G5 uchun 4-darsdagi runner (G1) va birinchi pipeline (G2) ishlab turishi kerak.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part2-lab.sh --check C5
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./gitlab-part2-lab.sh --clean
./gitlab-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part2-lab.sh --task C5`.
