# Docker · Dars 3 — Image va registry: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker Engine + Compose v2 (`docker compose version`), `docker` guruhiga kiritilgan foydalanuvchi.

## 1. Tayyorlash

```bash
unzip docker-dars3-lab.zip && cd docker-dars3-lab
chmod +x *.sh
./docker-part2-lab.sh --setup I      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `docker-part2-lab.sh` | I1 … I10 |

```bash
./docker-part2-lab.sh --list          # barcha topshiriqlar
./docker-part2-lab.sh --task I1     # topshiriq matni
./docker-part2-lab.sh --hint I1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./docker-part2-lab.sh --check I1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./docker-part2-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./docker-part2-lab.sh --task I1`.
