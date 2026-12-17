# Linux · Dars 3 — Fayllar va oqimlar: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Linux (Ubuntu/Debian) terminali; ba’zi topshiriqlar `sudo` talab qiladi. Skriptni **o‘z serveringizda/VM da** ishlating, ish kompyuteringizda emas.

## 1. Tayyorlash

```bash
unzip linux-dars3-lab.zip && cd linux-dars3-lab
chmod +x *.sh
./linux-part1-lab.sh --setup      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `linux-part1-lab.sh` | F1 … F10 |

```bash
./linux-part1-lab.sh --list          # barcha topshiriqlar
./linux-part1-lab.sh --task F1     # topshiriq matni
./linux-part1-lab.sh --hint F1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./linux-part1-lab.sh --check F1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./linux-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./linux-part1-lab.sh --task F1`.
