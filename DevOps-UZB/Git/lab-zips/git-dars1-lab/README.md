# Git · Dars 1 — Birinchi qadamlar: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Linux/macOS terminal, o‘rnatilgan Git (G1 shuni tekshiradi).

## 1. Tayyorlash

```bash
unzip git-dars1-lab.zip && cd git-dars1-lab
chmod +x *.sh
./git-part1-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `git-part1-lab.sh` | G1 … G10 |

```bash
./git-part1-lab.sh --list          # barcha topshiriqlar
./git-part1-lab.sh --task G1     # topshiriq matni
./git-part1-lab.sh --hint G1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./git-part1-lab.sh --check G1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./git-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./git-part1-lab.sh --task G1`.
