# Loyiha 1 — Zaif shop-api (shift-left)

**DevSecOps · Dars 1.** `shop-api` ataylab zaif yozilgan. Avval hujumni **o‘z ko‘zingiz bilan** ko‘rasiz, keyin kodni tuzatasiz. Faqat o‘z lab ingizda ishlating — productionga qo‘ymang.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `app/main.py` | FastAPI + SQLite ilova (7 ta zaiflik) — **shuni tuzatasiz** |
| `compose.yaml`, `Dockerfile` | ilova `127.0.0.1:8000` da |
| `exploit.sh` | 5 ta hujum namoyishi |
| `threat-model.md` | to‘ldirish uchun shablon (S8) |
| `lab.sh` | `--task / --hint / --check` |

Test foydalanuvchilar: `alice` / `alice-pass-1`, `bob` / `bob-pass-2`, `admin` / `admin-pass-3` (faqat lab uchun).

## Boshlash

```bash
unzip 1-shift-left.zip -d ~/devsecops-lab
cd ~/devsecops-lab/1-shift-left
docker compose up -d --build
./exploit.sh                    # hujumlar ishlaydi
./lab.sh --check all            # S1 ✓, qolganlari ✗
./lab.sh --task S2              # topshiriq matni
./lab.sh --hint S2              # yo‘naltiruvchi maslahat
```

Kodni o‘zgartirgach: `docker compose up -d --build` — keyin `./lab.sh --check S2`.

## Topshiriqlar (S1–S8)

| # | Zaiflik / ish | OWASP |
|---|---|---|
| S1 | Ilovani ko‘tarish, hujumlarni ko‘rish | — |
| S2 | SQL injection → parametrlangan so‘rov | A03 |
| S3 | IDOR: boshqaning buyurtmasi | A01 |
| S4 | `/admin/users` — rol tekshiruvi | A01 |
| S5 | md5 → salt + `pbkdf2_hmac` | A02 |
| S6 | Xato javobida traceback | A05 |
| S7 | Manfiy `quantity` → validation | A04 |
| S8 | `threat-model.md` — STRIDE | A04 |

## Tozalash

```bash
docker compose down -v
```

> Agar o‘zgarish konteynerda ko‘rinmasa: `docker compose up -d --build --force-recreate`.
