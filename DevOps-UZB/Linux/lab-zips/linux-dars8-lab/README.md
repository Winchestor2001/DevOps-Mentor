# Linux · Dars 8 — Bash skriptlar: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Linux (Ubuntu/Debian) terminali; ba’zi topshiriqlar `sudo` talab qiladi. Skriptni **o‘z serveringizda/VM da** ishlating, ish kompyuteringizda emas.

## 1. Tayyorlash

```bash
unzip linux-dars8-lab.zip && cd linux-dars8-lab
chmod +x *.sh
./linux-part3-lab.sh --setup      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `linux-part3-lab.sh` | B1 … B10 |

```bash
./linux-part3-lab.sh --list          # barcha topshiriqlar
./linux-part3-lab.sh --task B1     # topshiriq matni
./linux-part3-lab.sh --hint B1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./linux-part3-lab.sh --check B1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./linux-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./linux-part3-lab.sh --task B1`.
