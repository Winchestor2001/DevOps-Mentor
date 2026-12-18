# Kubernetes · Dars 8 — Probes, resources, HPA: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker, `kind`, `kubectl`; lokal klaster `kind-fido` (1-dars yaratadi: `kind create cluster --name fido`). Fayllar `~/k8s-lab` papkasida.

## 1. Tayyorlash

```bash
unzip kubernetes-dars8-lab.zip && cd kubernetes-dars8-lab
chmod +x *.sh
./k8s-part8-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `k8s-part8-lab.sh` | K37 … K42 |

```bash
./k8s-part8-lab.sh --list          # barcha topshiriqlar
./k8s-part8-lab.sh --task K37     # topshiriq matni
./k8s-part8-lab.sh --hint K37     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

`metrics-server` yoʻq — HPA uchun faqat manifest tekshiriladi.

## 3. Tekshirish

Bitta topshiriq:

```bash
./k8s-part8-lab.sh --check K37
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./k8s-part8-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./k8s-part8-lab.sh --task K37`.
