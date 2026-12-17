# Git · Dars 4 — Bekor qilish va branchlar: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Git.

## 1. Tayyorlash

```bash
unzip git-dars4-lab.zip && cd git-dars4-lab
chmod +x *.sh
./git-part2-lab.sh --setup R      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `git-part2-lab.sh` | R1 … R10 |

```bash
./git-part2-lab.sh --list          # barcha topshiriqlar
./git-part2-lab.sh --task R1     # topshiriq matni
./git-part2-lab.sh --hint R1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Har topshiriq — alohida repo. Buzib qo‘ysangiz, `--setup R` hammasini qayta yaratadi (avval `reflog` bilan o‘zingiz tiklab ko‘ring).

## 3. Tekshirish

Bitta topshiriq:

```bash
./git-part2-lab.sh --check R1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./git-part2-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./git-part2-lab.sh --task R1`.
