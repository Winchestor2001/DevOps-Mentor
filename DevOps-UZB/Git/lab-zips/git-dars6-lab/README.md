# Git · Dars 6 — Remote: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Git. Internet shart emas: «server» — lokal bare repo.

## 1. Tayyorlash

```bash
unzip git-dars6-lab.zip && cd git-dars6-lab
chmod +x *.sh
./git-part3-lab.sh --setup P      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `git-part3-lab.sh` | P1 … P10 |

```bash
./git-part3-lab.sh --list          # barcha topshiriqlar
./git-part3-lab.sh --task P1     # topshiriq matni
./git-part3-lab.sh --hint P1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Hamkasbni (Bob) siz «uyg‘otasiz»: `--bob P4|P6|P7|P8` — qachon ekani topshiriq matnida yozilgan.

## 3. Tekshirish

Bitta topshiriq:

```bash
./git-part3-lab.sh --check P1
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

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./git-part3-lab.sh --task P1`.
