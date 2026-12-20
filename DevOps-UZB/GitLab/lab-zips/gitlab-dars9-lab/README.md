# GitLab · Dars 9 — Pipeline sifati: hisobotlar, monorepo, child pipeline: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- GitLab VM, runner (4-dars), fba/hello (Dars 7 holati: v1.2.2 gacha chiqarilgan, prod VM da ikki slot) va yangi fba/mono. Avval 3-qismda `./gitlab-part3-lab.sh --check G1` (tekshiruv tokeni yaratiladi).

## 1. Tayyorlash

```bash
unzip gitlab-dars9-lab.zip && cd gitlab-dars9-lab
chmod +x *.sh
./gitlab-part5-lab.sh --setup H      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part5-lab.sh` | G15 … G17 |

```bash
./gitlab-part5-lab.sh --list          # barcha topshiriqlar
./gitlab-part5-lab.sh --task G15     # topshiriq matni
./gitlab-part5-lab.sh --hint G15     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

`--setup H` mono-stand (api/ va web/) papkasini tayyorlaydi; fba/mono loyihasini GitLab da oʻzingiz yaratasiz. G15 va G17 — fba/hello da, G16 — fba/mono da. Teglar: v1.5.0, v1.5.1.

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part5-lab.sh --check G15
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./gitlab-part5-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part5-lab.sh --task G15`.
