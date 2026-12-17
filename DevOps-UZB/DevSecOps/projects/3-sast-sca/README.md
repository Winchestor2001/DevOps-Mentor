# Loyiha 3 — SAST va SCA

**DevSecOps · Dars 3.** Zaif Flask kodi va zaif `requirements.txt`. Siz: semgrep bilan kodni, pip-audit bilan kutubxonalarni skanerlaysiz, tuzatasiz, o‘z qoidangizni yozasiz va quality gate yasaysiz.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `app/server.py`, `app/requirements.txt` | **siz tuzatadigan** kod va bog‘liqliklar |
| `samples/` | o‘zgarmas zaif nusxa (A3, A4, A6 sinovlari uchun) — tegmang |
| `rules/python-basics.yml` | tayyor semgrep qoidalari (4 ta) |
| `rules/no-debug.yml.template` | A3 uchun shablon |
| `compose.yaml`, `Dockerfile.audit` | `semgrep` va `audit` asbob konteynerlari |
| `gate.sh` | A6: to‘ldirishingiz kerak |
| `lab.sh` | `--task / --hint / --check` |

## Boshlash

```bash
unzip 3-sast-sca.zip -d ~/devsecops-lab
cd ~/devsecops-lab/3-sast-sca
docker compose run --rm semgrep --config rules/ app/ --metrics=off
docker compose run --rm audit -r app/requirements.txt --no-deps --disable-pip
./lab.sh --check all
```

Birinchi ishga tushirish image yuklaydi (semgrep, python) va `audit` ni yig‘adi — bir necha daqiqa.

## Topshiriqlar (A1–A6)

| # | Mavzu | Natija |
|---|---|---|
| A1 | semgrep JSON hisoboti (**tuzatishdan oldin!**) | `semgrep.json` ≥ 4 topilma |
| A2 | 4 ta kod topilmasini tuzatish | 0 topilma, endpointlar saqlangan |
| A3 | o‘z semgrep qoidangiz | `rules/no-debug.yml` |
| A4 | SCA: nechta paket zaif | `vuln-count.txt` |
| A5 | paketlarni yangilash | pip-audit: 0 zaiflik |
| A6 | quality gate | `./gate.sh app` → 0, `./gate.sh samples` → 1 |

Eslatma: pip-audit internetdagi zaifliklar bazasidan so‘raydi — internet kerak. Agar eng yangi versiyada ham zaiflik chiqsa, hisobotdagi **Fix Versions** ga qarang.

## Tozalash

```bash
docker compose down -v --rmi local
```
