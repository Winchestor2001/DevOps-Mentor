# Kubernetes · Dars 1 — Klaster va kubectl: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker, `kind`, `kubectl`; lokal klaster `kind-fido` (1-dars yaratadi: `kind create cluster --name fido`). Fayllar `~/k8s-lab` papkasida.

## 1. Tayyorlash

```bash
unzip kubernetes-dars1-lab.zip && cd kubernetes-dars1-lab
chmod +x *.sh
./k8s-part1-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `k8s-part1-lab.sh` | K1 … K3 |

```bash
./k8s-part1-lab.sh --list          # barcha topshiriqlar
./k8s-part1-lab.sh --task K1     # topshiriq matni
./k8s-part1-lab.sh --hint K1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Klaster 1-dars topshiriqlarida yaratiladi — keyingi darslar shu `kind-fido` klasteriga tayanadi.

## 3. Tekshirish

Bitta topshiriq:

```bash
./k8s-part1-lab.sh --check K1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./k8s-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./k8s-part1-lab.sh --task K1`.
