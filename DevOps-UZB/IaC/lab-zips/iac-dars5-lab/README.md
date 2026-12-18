# IaC · Dars 5 — Ansible asoslari: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Ansible (`ansible --version`); host — 2-darsda Terraform yaratgan Proxmox VM (web), SSH kaliti `~/.ssh` da.

## 1. Tayyorlash

```bash
unzip iac-dars5-lab.zip && cd iac-dars5-lab
chmod +x *.sh
./ansible-part1-lab.sh --setup A      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `ansible-part1-lab.sh` | A1 … A5 |

```bash
./ansible-part1-lab.sh --list          # barcha topshiriqlar
./ansible-part1-lab.sh --task A1     # topshiriq matni
./ansible-part1-lab.sh --hint A1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

VM maʼlumoti `~/ansible-lab/inventory.ini` ga yoziladi. Host IP: `terraform -chdir=~/iac-lab/t2 output -raw web_ip`.

## 3. Tekshirish

Bitta topshiriq:

```bash
./ansible-part1-lab.sh --check A1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./ansible-part1-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./ansible-part1-lab.sh --task A1`.
