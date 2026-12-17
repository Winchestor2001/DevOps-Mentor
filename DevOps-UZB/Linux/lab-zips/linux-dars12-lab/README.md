# Linux · Dars 12 — Disklar, LVM, RAID: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Linux (Ubuntu/Debian) terminali; ba’zi topshiriqlar `sudo` talab qiladi. Skriptni **o‘z serveringizda/VM da** ishlating, ish kompyuteringizda emas.

## 1. Tayyorlash

```bash
unzip linux-dars12-lab.zip && cd linux-dars12-lab
chmod +x *.sh
./linux-part4-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `linux-part4-lab.sh` | K1 … K10 |

```bash
./linux-part4-lab.sh --list          # barcha topshiriqlar
./linux-part4-lab.sh --task K1     # topshiriq matni
./linux-part4-lab.sh --hint K1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./linux-part4-lab.sh --check K1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./linux-part4-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./linux-part4-lab.sh --task K1`.
