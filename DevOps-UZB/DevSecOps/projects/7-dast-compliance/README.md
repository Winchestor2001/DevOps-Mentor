# Loyiha 7 — DAST, sarlavhalar, audit va compliance

**DevSecOps · Dars 7.** `shop-api` (Dars 1 dagi zaifliklar tuzatilgan) ishlab turibdi, lekin xavfsizlik sarlavhalari va audit yo‘q. ZAP bilan tashqaridan skanerlaysiz, kamchiliklarni tuzatasiz, gate qurasiz va compliance jadvalini dalil bilan to‘ldirasiz.

> ZAP ni **faqat** shu lab dagi servislarga (`app`, `app-bad`) yo‘naltiring. Begona saytni skanerlash — huquqbuzarlik.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `app/main.py` | ilova — **shuni tuzatasiz** (D2 sarlavhalar, D5 audit; `TODO` izohlari) |
| `compose.yaml` | `app` (:8000), `app-bad` (sarlavhasiz nusxa, profil `bad`), `zap` (asbob, profil `tools`) |
| `samples/app/` | o‘zgarmas nusxa — `app-bad` shundan yig‘iladi |
| `zap.conf` | ZAP qoidalari: `<id> TAB FAIL/WARN/IGNORE TAB izoh` (D4) |
| `dast-gate.sh` | DAST gate skripti — to‘ldirasiz (D4) |
| `compliance.md` | nazorat → amaliyot → dalil jadvali (D6) |
| `reports/` | ZAP JSON hisobotlari |
| `lab.sh` | `--task / --hint / --check` |

Test foydalanuvchilar: `alice` / `alice-pass-1`, `bob` / `bob-pass-2`, `admin` / `admin-pass-3` (faqat lab uchun).

## Boshlash

```bash
unzip 7-dast-compliance.zip -d ~/devsecops-lab
cd ~/devsecops-lab/7-dast-compliance
docker compose up -d --build --wait
docker compose run --rm zap zap-baseline.py -t http://app:8000 -J reports/zap-before.json -m 1   # D1 (birinchi marta ~2 GB image yuklanadi)
./lab.sh --task D2        # topshiriq matni
./lab.sh --hint D2        # maslahat
./lab.sh --check all
```

Kodni o‘zgartirgach: `docker compose up -d --build --wait`, keyin `./lab.sh --check D2`.

## Topshiriqlar (D1–D6)

| # | Ish |
|---|---|
| D1 | ZAP baseline → `reports/zap-before.json` (**kodni tuzatishdan oldin**) |
| D2 | xavfsizlik sarlavhalari middleware (CSP, nosniff, X-Frame-Options, HSTS, Permissions-Policy, no-store) |
| D3 | tuzatilgan ilovada ZAP → `reports/zap-after.json` |
| D4 | `zap.conf` + `dast-gate.sh` (tuzatilgan → 0, `app-bad` → 0 emas) |
| D5 | audit trail: JSON hodisalar (`login_ok`, `login_fail`, `order_created`, `admin_denied`) |
| D6 | `compliance.md` — 6 nazorat, dalillar bilan |

## Tozalash

```bash
docker compose --profile bad down -v
```
