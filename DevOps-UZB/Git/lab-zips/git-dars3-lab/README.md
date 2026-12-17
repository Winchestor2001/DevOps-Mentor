# Git · Dars 3 — Tarix: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Git. Tarix hamma talabada bir xil — SHA larni qo‘shningiz bilan solishtirish mumkin.

## 1. Tayyorlash

```bash
unzip git-dars3-lab.zip && cd git-dars3-lab
chmod +x *.sh
./git-part2-lab.sh --setup H      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `git-part2-lab.sh` | H1 … H10 |

```bash
./git-part2-lab.sh --list          # barcha topshiriqlar
./git-part2-lab.sh --task H1     # topshiriq matni
./git-part2-lab.sh --hint H1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./git-part2-lab.sh --check H1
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

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./git-part2-lab.sh --task H1`.
