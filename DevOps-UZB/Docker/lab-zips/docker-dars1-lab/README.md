# Docker · Dars 1 — Kirish: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker Engine + Compose v2 (`docker compose version`), `docker` guruhiga kiritilgan foydalanuvchi.

## 1. Tayyorlash

```bash
unzip docker-dars1-lab.zip && cd docker-dars1-lab
chmod +x *.sh
./docker-part1-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `docker-part1-lab.sh` | K1 … K10 |

```bash
./docker-part1-lab.sh --list          # barcha topshiriqlar
./docker-part1-lab.sh --task K1     # topshiriq matni
./docker-part1-lab.sh --hint K1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./docker-part1-lab.sh --check K1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./docker-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./docker-part1-lab.sh --task K1`.
