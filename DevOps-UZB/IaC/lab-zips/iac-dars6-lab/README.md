# IaC · Dars 6 — roles, templates, handlers, Vault, Terraform → inventory: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Ansible, Terraform; 5-dars muhiti (`~/ansible-lab`) va Proxmox VM.

## 1. Tayyorlash

```bash
unzip iac-dars6-lab.zip && cd iac-dars6-lab
chmod +x *.sh
./ansible-part2-lab.sh --setup A      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `ansible-part2-lab.sh` | A6 … A11 |

```bash
./ansible-part2-lab.sh --list          # barcha topshiriqlar
./ansible-part2-lab.sh --task A6     # topshiriq matni
./ansible-part2-lab.sh --hint A6     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Vault paroli `~/ansible-lab/.vault_pass` da — gitga qoʻshmang.

## 3. Tekshirish

Bitta topshiriq:

```bash
./ansible-part2-lab.sh --check A6
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./ansible-part2-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./ansible-part2-lab.sh --task A6`.
