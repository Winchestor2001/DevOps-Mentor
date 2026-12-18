# GitLab · Dars 4 — Runner va birinchi pipeline: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- 2-qism (C) — istalgan VM da, GitLab siz (fayllar ustida); kerak: `python3-yaml` (`sudo apt install -y python3-yaml`). 3-qism (G) — haqiqiy GitLab VM da; avval 1-dars stendi tayyor bo‘lsin.

## 1. Tayyorlash

```bash
unzip gitlab-dars4-lab.zip && cd gitlab-dars4-lab
chmod +x *.sh
./gitlab-part2-lab.sh --setup C      # muhitni yaratadi
./gitlab-part3-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part2-lab.sh` | C1 … C4 |
| `gitlab-part3-lab.sh` | G1 … G2 |

```bash
./gitlab-part2-lab.sh --list          # barcha topshiriqlar
./gitlab-part2-lab.sh --task C1     # topshiriq matni
./gitlab-part2-lab.sh --hint C1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

G1–G2 uchun GitLab VM da `gitlab-part1-lab.sh --check A3` o‘tishi kerak (hello repo tayyor).

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part2-lab.sh --check C1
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

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part2-lab.sh --task C1`.
