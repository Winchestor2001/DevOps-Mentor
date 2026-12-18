# IaC · Dars 3 — state: remote (GitLab), import, drift: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Terraform (`terraform version`), Proxmox qiymatlari `~/.fba-iac.env` da (zipdagi `.env.example` dan nusxa: `cp .env.example ~/.fba-iac.env && chmod 600 ~/.fba-iac.env`). GitLab state uchun `GITLAB_*` va `TF_HTTP_*` qiymatlari ham shu faylda.

## 1. Tayyorlash

```bash
unzip iac-dars3-lab.zip && cd iac-dars3-lab
chmod +x *.sh
./iac-part3-lab.sh --setup T      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `iac-part3-lab.sh` | T11 … T15 |

```bash
./iac-part3-lab.sh --list          # barcha topshiriqlar
./iac-part3-lab.sh --task T11     # topshiriq matni
./iac-part3-lab.sh --hint T11     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Skript legacy VM ni qoʻlda yaratilgan holda tayyorlaydi (import uchun). GitLab (GitLab · Dars 2–3) ishlab turishi kerak.

## 3. Tekshirish

Bitta topshiriq:

```bash
./iac-part3-lab.sh --check T11
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./iac-part3-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./iac-part3-lab.sh --task T11`.
