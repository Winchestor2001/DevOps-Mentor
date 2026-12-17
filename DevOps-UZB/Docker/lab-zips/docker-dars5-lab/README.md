# Docker · Dars 5 — Konteyner va volume: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker Engine + Compose v2 (`docker compose version`), `docker` guruhiga kiritilgan foydalanuvchi.

## 1. Tayyorlash

```bash
unzip docker-dars5-lab.zip && cd docker-dars5-lab
chmod +x *.sh
./docker-part3-lab.sh --setup V      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `docker-part3-lab.sh` | V1 … V10 |

```bash
./docker-part3-lab.sh --list          # barcha topshiriqlar
./docker-part3-lab.sh --task V1     # topshiriq matni
./docker-part3-lab.sh --hint V1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./docker-part3-lab.sh --check V1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./docker-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./docker-part3-lab.sh --task V1`.
