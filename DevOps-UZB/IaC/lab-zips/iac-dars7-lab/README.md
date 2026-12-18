# IaC · Dars 7 — yakuniy lab: Terraform + GitLab state + Ansible: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Terraform (`terraform version`), Proxmox qiymatlari `~/.fba-iac.env` da (zipdagi `.env.example` dan nusxa: `cp .env.example ~/.fba-iac.env && chmod 600 ~/.fba-iac.env`). Ansible ham kerak.

## 1. Tayyorlash

```bash
unzip iac-dars7-lab.zip && cd iac-dars7-lab
chmod +x *.sh
./iac-part5-lab.sh --setup F      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `iac-part5-lab.sh` | F1 … F4 |

```bash
./iac-part5-lab.sh --list          # barcha topshiriqlar
./iac-part5-lab.sh --task F1     # topshiriq matni
./iac-part5-lab.sh --hint F1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Zanjir: Terraform 2 VM (state — GitLab) → inventory.ini → Ansible nginx roli → tekshiruv → destroy. Tartib: F1 → F2 → F3 → F4 (destroy eng oxirida).

## 3. Tekshirish

Bitta topshiriq:

```bash
./iac-part5-lab.sh --check F1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./iac-part5-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./iac-part5-lab.sh --task F1`.
