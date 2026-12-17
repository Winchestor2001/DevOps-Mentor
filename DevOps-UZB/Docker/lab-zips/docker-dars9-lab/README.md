# Docker · Dars 9 — Optimizatsiya va production: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker Engine + Compose v2 (`docker compose version`), `docker` guruhiga kiritilgan foydalanuvchi.

## 1. Tayyorlash

```bash
unzip docker-dars9-lab.zip && cd docker-dars9-lab
chmod +x *.sh
./docker-part6-lab.sh --setup P      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `docker-part6-lab.sh` | P1 … P10 |

```bash
./docker-part6-lab.sh --list          # barcha topshiriqlar
./docker-part6-lab.sh --task P1     # topshiriq matni
./docker-part6-lab.sh --hint P1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./docker-part6-lab.sh --check P1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./docker-part6-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./docker-part6-lab.sh --task P1`.
