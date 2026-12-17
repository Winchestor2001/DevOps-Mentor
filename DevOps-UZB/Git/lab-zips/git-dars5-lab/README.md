# Git · Dars 5 — Birlashtirish: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Git; `rebase -i` uchun muharrir sozlangan bo‘lsin.

## 1. Tayyorlash

```bash
unzip git-dars5-lab.zip && cd git-dars5-lab
chmod +x *.sh
./git-part3-lab.sh --setup M      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `git-part3-lab.sh` | M1 … M10 |

```bash
./git-part3-lab.sh --list          # barcha topshiriqlar
./git-part3-lab.sh --task M1     # topshiriq matni
./git-part3-lab.sh --hint M1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./git-part3-lab.sh --check M1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./git-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./git-part3-lab.sh --task M1`.
