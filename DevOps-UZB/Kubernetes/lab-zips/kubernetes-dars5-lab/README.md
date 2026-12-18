# Kubernetes · Dars 5 — Namespace, ConfigMap, Secret: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker, `kind`, `kubectl`; lokal klaster `kind-fido` (1-dars yaratadi: `kind create cluster --name fido`). Fayllar `~/k8s-lab` papkasida.

## 1. Tayyorlash

```bash
unzip kubernetes-dars5-lab.zip && cd kubernetes-dars5-lab
chmod +x *.sh
./k8s-part5-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `k8s-part5-lab.sh` | K19 … K23 |

```bash
./k8s-part5-lab.sh --list          # barcha topshiriqlar
./k8s-part5-lab.sh --task K19     # topshiriq matni
./k8s-part5-lab.sh --hint K19     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./k8s-part5-lab.sh --check K19
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./k8s-part5-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./k8s-part5-lab.sh --task K19`.
