# GitLab · Dars 3 — Boshqaruv, zaxira, oʻrnatish usuli: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Ishlayotgan GitLab VM (2-dars stendi).

## 1. Tayyorlash

```bash
unzip gitlab-dars3-lab.zip && cd gitlab-dars3-lab
chmod +x *.sh
./gitlab-part1-lab.sh --setup A      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part1-lab.sh` | A3 … A6 |

```bash
./gitlab-part1-lab.sh --list          # barcha topshiriqlar
./gitlab-part1-lab.sh --task A3     # topshiriq matni
./gitlab-part1-lab.sh --hint A3     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Skript GitLab VM ichida ishlaydi. A5 (zaxiradan tiklash) A4 dagi zaxira nusxaga tayanadi — tartib bilan bajaring.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part1-lab.sh --check A3
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./gitlab-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part1-lab.sh --task A3`.
