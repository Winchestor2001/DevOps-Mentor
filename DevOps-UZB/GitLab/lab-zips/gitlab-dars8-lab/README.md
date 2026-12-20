# GitLab · Dars 8 — GitHub Actions va Jenkins: lab

Bu papka — shu darsning lab muhiti. Slaydga qaytmasdan, shu fayl bo‘yicha ishlang: muhit tayyorlanadi, topshiriqlarni bajarasiz, natijani o‘zingiz tekshirasiz.

## Kerak

- GitHub akkaunti (ommaviy repo), prod VM (Dars 7 holati: ikki slot) va Docker bor VM (Jenkins). Skript Jenkins VM da ishlaydi, internet kerak (GitHub API).

## 1. Tayyorlash

```bash
unzip gitlab-dars8-lab.zip && cd gitlab-dars8-lab
chmod +x *.sh
./gitlab-part4-lab.sh --setup G      # muhitni yaratadi
```

`--setup` nima yaratganini ekranga chiqaradi (papkalar, javoblar fayli). Buzib qo‘ysangiz — shu buyruqni qaytaring.

## 2. Topshiriqlar

| Skript | Topshiriqlar |
|---|---|
| `gitlab-part4-lab.sh` | G12 … G14 |

```bash
./gitlab-part4-lab.sh --list          # barcha topshiriqlar
./gitlab-part4-lab.sh --task G12     # topshiriq matni
./gitlab-part4-lab.sh --hint G12     # maslahat (avval o‘zingiz urinib ko‘ring)
```

★ belgili topshiriqlar murakkabroq — bazaviylarni tugatgach boshlang.

## E’tibor

Avval `./gitlab-part4-lab.sh --setup G`, keyin `~/.fba-lab/cicd.env` ni toʻldiring (GitHub token, prod manzili, Jenkins login/API token). G12 → G13 → G14: v1.3.0 (Actions) → 1.4.0 (Jenkins).

## 3. Tekshirish

Bitta topshiriq:

```bash
./gitlab-part4-lab.sh --check G12
```

Hammasi bir yo‘la:

```bash
./check.sh
```

Har topshiriq uchun ✓ yoki ✗ chiqadi; ✗ bo‘lsa sabab yoziladi. Maqsad — hamma ✓.

## 4. Tozalash

```bash
./gitlab-part4-lab.sh --clean
```

Kirill yozuvida o‘qish uchun: `FBA_YOZUV=cyrl ./gitlab-part4-lab.sh --task G12`.
