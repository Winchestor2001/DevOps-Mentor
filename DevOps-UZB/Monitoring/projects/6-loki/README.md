# Loyiha 6 — Loglar: Loki, Alloy va LogQL

**Monitoring · Dars 6.** Metrika «nima boʻldi» desa, log «aynan nima» ni aytadi. `shop-api` endi **strukturali JSON log** yozadi; **Alloy** log faylini oʻqib **Loki** ga yuboradi; siz **LogQL** bilan qidirasiz.

## Tarkib

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api`; log: stdout va `/var/log/shop/app.log` (JSON) |
| `loki` | 3100 | loglarni saqlaydi, LogQL ga javob beradi |
| `alloy` | 12345 | log faylini oʻqiydi va Loki ga yuboradi (`config.alloy`) |
| `loadgen` | — | uzluksiz trafik; har 10-chi `/checkout` xato |

Log satri namunasi: `{"ts": "...", "level": "error", "msg": "payment failed", "order_id": 10, "reason": "gateway_timeout"}`.

## Boshlash

```bash
unzip 6-loki.zip -d ~/monitoring-lab
cd ~/monitoring-lab/6-loki
docker compose up -d --build
docker compose logs app | tail
```

Loki ~30 soniyada tayyor boʻladi: `curl -s http://127.0.0.1:3100/ready`. Konfiguratsiya oʻzgargach: `docker compose restart alloy`.

LogQL ni sinash (API):

```bash
curl -s -G http://127.0.0.1:3100/loki/api/v1/query_range \
  --data-urlencode 'query={job="shop-api"} | json | level="error"' --data-urlencode 'limit=5'
```

## Topshiriqlar (L1–L6)

Tekshirish: `./lab.sh --check all` (yoki `--check L3`).

| # | Topshiriq | Fayl |
|---|---|---|
| L1 | Stackni koʻtaring: Loki va Alloy ishlasin | — |
| L2 | `local.file_match` + `loki.source.file`: `/var/log/shop/app.log`, `job="shop-api"`; Alloy restart | `config.alloy` |
| L3 | Faqat `level=error` qatorlari (`\| json` + filtr) | `l3.logql` |
| L4 | Oxirgi 1 daqiqadagi error qatorlari **soni** (`count_over_time`, `sum`) | `l4.logql` |
| L5 | `loki.process` (`stage.json` + `stage.labels`): `level` label boʻlsin | `config.alloy` |
| L6 | Buyurtma №10 muvaffaqiyatsiz boʻlgan log satri; sababi (`reason`) | `l6.logql`, `reason.txt` |

## Maslahat

- Label lar **kam va barqaror** boʻlsin (`job`, `level`). `order_id` kabi koʻp qiymatli maydonni **label qilmang** — qidirishda `| json` bilan oling.
- `config.alloy` da blok nomlari: `local.file_match`, `loki.source.file`, `loki.process`, `loki.write`.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
