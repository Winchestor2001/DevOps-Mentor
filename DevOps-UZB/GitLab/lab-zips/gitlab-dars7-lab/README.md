# GitLab · Dars 7 — Deploy strategiyalari: blue-green, canary: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- GitLab VM, runner (4-dars) va production VM — Dars 6 holati: G6–G8 oʻtgan (`./gitlab-part3-lab.sh --check G7`), `v1.0.0` chiqarilgan.

## 1. Tayyorlash

```bash
unzip gitlab-dars7-lab.zip && cd gitlab-dars7-lab
chmod +x *.sh
./gitlab-part3-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part3-lab.sh` | G9 … G11 |

```bash
./gitlab-part3-lab.sh --list          # barcha topshiriqlar
./gitlab-part3-lab.sh --task G9     # topshiriq matni
./gitlab-part3-lab.sh --hint G9     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Avval prod VM da `sudo bash prod-setup.sh` (zipdagi fayl; oldin oʻqing): nginx, `hello@.service`, `sudoers`. Birinchi reliz (v1.1.0) gacha `:8000` javob bermaydi — bu normal. G9–G11 ketma-ket: v1.1.0 (blue-green) → v1.2.0 (canary) → v1.2.1 (buzuq) → v1.2.2.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part3-lab.sh --check G9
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

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part3-lab.sh --task G9`.
