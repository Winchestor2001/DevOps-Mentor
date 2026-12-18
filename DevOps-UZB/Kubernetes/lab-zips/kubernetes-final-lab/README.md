# Kubernetes · Yakuniy lab — barcha dars tushunchalari bir joyda

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Docker, `kind`, `kubectl`; lokal klaster `kind-fido` (1-dars yaratadi: `kind create cluster --name fido`). Fayllar `~/k8s-lab` papkasida. Barcha dars tushunchalari birlashadi.

## 1. Tayyorlash

```bash
unzip kubernetes-final-lab.zip && cd kubernetes-final-lab
chmod +x *.sh
./k8s-final-lab.sh --setup K      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `k8s-final-lab.sh` | F1 … F4 |

```bash
./k8s-final-lab.sh --list          # barcha topshiriqlar
./k8s-final-lab.sh --task F1     # topshiriq matni
./k8s-final-lab.sh --hint F1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Modulni yakunlovchi lab: Deployment + probe + resources, ConfigMap, Service va boshqalar.

## 3. Tekshirish

Bitta topshiriq:

```bash
./k8s-final-lab.sh --check F1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./k8s-final-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./k8s-final-lab.sh --task F1`.
