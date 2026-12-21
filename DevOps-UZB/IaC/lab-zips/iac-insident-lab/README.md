# IaC · Insident lab — birgalikda insident (INC1–INC8)

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- Terraform, Git, curl, python3; INC4 va INC8 uchun Ansible, INC8 uchun nginx (Ubuntu 24.04: `sudo apt install -y nginx ansible`; Rocky Linux 9: `sudo dnf install -y nginx ansible-core`). Proxmox shart emas: insidentlar `local_file` / `terraform_data` bilan lokal ishlaydi.

## 1. Tayyorlash

```bash
unzip iac-insident-lab.zip && cd iac-insident-lab
chmod +x *.sh
./iac-insident-lab.sh --setup INC1      # muhitni yaratadi
```

`--setup` buzilgan holatni yaratadi va signalni ekranga chiqaradi. Boshqa insidentga o‘tish — `--setup INC2` va hokazo; buzib qo‘ysangiz — `--reset INC<N>`.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `iac-insident-lab.sh` | INC1 … INC8 |

```bash
./iac-insident-lab.sh --list          # barcha topshiriqlar
./iac-insident-lab.sh --task INC1     # topshiriq matni
./iac-insident-lab.sh --hint INC1     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

O‘qituvchi bilan birga: signal → tergov → tuzatish → `--check`. Har insident ≤ 15 daqiqa. `--setup INC<N>` buzilgan holatni yaratadi, `--reset INC<N>` boshiga qaytaradi. ⚠ `force-unlock`, `state mv`, `destroy` faqat lab muhitida. INC1 8765-portda kichik state serveri ishga tushiradi, INC8 — 8088-portda nginx (`--clean` ularni toʻxtatadi).

## 3. Tekshirish

Bitta topshiriq:

```bash
./iac-insident-lab.sh --check INC1
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./iac-insident-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./iac-insident-lab.sh --task INC1`.
