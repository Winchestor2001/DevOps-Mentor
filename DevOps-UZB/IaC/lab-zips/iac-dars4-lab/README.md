# IaC · Dars 4 — modullar, muhitlar, workspaces, CI: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Terraform (`terraform version`), Proxmox qiymatlari `~/.fba-iac.env` da (zipdagi `.env.example` dan nusxa: `cp .env.example ~/.fba-iac.env && chmod 600 ~/.fba-iac.env`).

## 1. Tayyorlash

```bash
unzip iac-dars4-lab.zip && cd iac-dars4-lab
chmod +x *.sh
./iac-part4-lab.sh --setup T      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `iac-part4-lab.sh` | T16 … T20 |

```bash
./iac-part4-lab.sh --list          # barcha topshiriqlar
./iac-part4-lab.sh --task T16     # topshiriq matni
./iac-part4-lab.sh --hint T16     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

State GitLab da (3-dars) — `GITLAB_*` / `TF_HTTP_*` qiymatlari `~/.fba-iac.env` da boʻlsin.

## 3. Tekshirish

Bitta topshiriq:

```bash
./iac-part4-lab.sh --check T16
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./iac-part4-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./iac-part4-lab.sh --task T16`.
