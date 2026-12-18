# GitLab · Dars 6 — Package Registry, SSH deploy, schedule: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- GitLab VM, runner (4-dars) va production VM (SSH orqali deploy).

## 1. Tayyorlash

```bash
unzip gitlab-dars6-lab.zip && cd gitlab-dars6-lab
chmod +x *.sh
./gitlab-part3-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part3-lab.sh` | G6 … G8 |

```bash
./gitlab-part3-lab.sh --list          # barcha topshiriqlar
./gitlab-part3-lab.sh --task G6     # topshiriq matni
./gitlab-part3-lab.sh --hint G6     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

G6–G8 4–5-darslardagi stendga tayanadi: runner va ishlaydigan pipeline kerak.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part3-lab.sh --check G6
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./gitlab-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part3-lab.sh --task G6`.
