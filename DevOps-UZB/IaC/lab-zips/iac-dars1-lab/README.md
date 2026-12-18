# IaC · Dars 1 — Terraform asoslari: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Terraform (`terraform version`), Proxmox qiymatlari `~/.fba-iac.env` da (zipdagi `.env.example` dan nusxa: `cp .env.example ~/.fba-iac.env && chmod 600 ~/.fba-iac.env`).

## 1. Tayyorlash

```bash
unzip iac-dars1-lab.zip && cd iac-dars1-lab
chmod +x *.sh
./iac-part1-lab.sh --setup T      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `iac-part1-lab.sh` | T1 … T5 |

```bash
./iac-part1-lab.sh --list          # barcha topshiriqlar
./iac-part1-lab.sh --task T1     # topshiriq matni
./iac-part1-lab.sh --hint T1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Dars 1–2 da Proxmox siz mashq ham bor: `--target local` (local_file resursi) — `./check.sh --target local` hammasiga uzatiladi. Tartib: T1–T4 → apply holati → T5 destroy (T1–T4 destroy dan keyin oʻtmaydi).

## 3. Tekshirish

Bitta topshiriq:

```bash
./iac-part1-lab.sh --check T1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./iac-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./iac-part1-lab.sh --task T1`.
