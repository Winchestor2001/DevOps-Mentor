# GitLab · Dars 2 — Omnibus oʻrnatish (VM): lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- VM (Ubuntu/Debian), kamida 4 GB RAM; GitLab Omnibus shu VM da oʻrnatiladi.

## 1. Tayyorlash

```bash
unzip gitlab-dars2-lab.zip && cd gitlab-dars2-lab
chmod +x *.sh
./gitlab-part1-lab.sh --setup A      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part1-lab.sh` | A2 |

```bash
./gitlab-part1-lab.sh --list          # barcha topshiriqlar
./gitlab-part1-lab.sh --task A2     # topshiriq matni
./gitlab-part1-lab.sh --hint A2     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Skript VM ichida ishlaydi: `scp` bilan VM ga yuboring, `ssh` orqali kirib shu yerda ishlang. A2 gitlab.rb dagi vaqt zonasini tekshiradi.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part1-lab.sh --check A2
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

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part1-lab.sh --task A2`.
