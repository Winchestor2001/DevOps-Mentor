# Loyiha 5 — Alert qoidalari va Alertmanager

**Monitoring · Dars 5.** Prometheus alert qoidasini hisoblaydi, **Alertmanager** esa xabarni kimga, qachon va qanday yuborishni hal qiladi. Haqiqiy Telegram/Slack tokeni kerak emas: `sink` servisi webhook larni qabul qilib yozib qoʻyadi.

## Tarkib

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api` (har 10-chi `/checkout` xato, `/products` ~120 ms) |
| `prometheus` | 9090 | qoidalarni hisoblaydi (`prometheus.yml`, `rules/`) |
| `alertmanager` | 9093 | routing, guruhlash, silence, inhibit (`alertmanager.yml`) |
| `sink` | 5001 | «soxta Telegram»: `GET /received` — kelgan xabarlar |
| `loadgen` | — | uzluksiz trafik |

## Boshlash

```bash
unzip 5-alertmanager.zip -d ~/monitoring-lab
cd ~/monitoring-lab/5-alertmanager
docker compose up -d --build
curl -s http://127.0.0.1:5001/received      # boshida boʻsh
```

UI: Prometheus → **Alerts**; Alertmanager http://127.0.0.1:9093. Fayl oʻzgargach: `docker compose restart prometheus alertmanager`. **~2 daqiqa kuting** (`for:` va guruhlash vaqti).

## Topshiriqlar (A1–A6)

Tekshirish: `./lab.sh --check all` (yoki `--check A3`).

| # | Topshiriq | Fayl |
|---|---|---|
| A1 | Stackni koʻtaring | — |
| A2 | Alert `HighErrorRate` (5xx ulushi 1m > 0.01, `for: 30s`, `severity: critical`, `summary`), `rule_files` + `alerting` | `rules/alerts.yml`, `prometheus.yml` |
| A3 | Routing: `severity=critical` → receiver `oncall` (`http://sink:5001/oncall`), qolganlari → `team`; `group_by: [alertname]` | `alertmanager.yml` |
| A4 | Alert `LatencyHigh` (p95 1m > 0.1, `for: 30s`, `severity: warning`) → sink `/team` ga keladi | `rules/alerts.yml` |
| A5 | `LatencyHigh` uchun 1 soatlik **silence** | — (amtool yoki UI) |
| A6 | **inhibit_rules**: critical firing boʻlsa warning yuborilmasin (`equal: [service]`; ikkala alert ga `service: shop`) | `alertmanager.yml`, `rules/alerts.yml` |

## Maslahat

- Qoida tekshiruvi: `docker compose exec prometheus promtool check rules /etc/prometheus/rules/alerts.yml`
- Alertmanager konfig tekshiruvi: `docker compose exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml`
- Silence: `docker compose exec alertmanager amtool silence add alertname=LatencyHigh --duration=1h --comment=lab --alertmanager.url=http://localhost:9093`
- **Tartib:** avval A2–A4 (xabarlar sink ga kelsin), keyin A5 va A6 — silence/inhibit yangi xabarlarni toʻxtatadi.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
