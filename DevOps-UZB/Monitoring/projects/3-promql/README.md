# Loyiha 3 — PromQL va recording rules

**Monitoring · Dars 3.** Stackda `shop-api`, Prometheus va **`loadgen`** (uzluksiz trafik: har aylanishda 5 ta `/products` + 1 ta `/checkout`; har 10-chi `/checkout` xato beradi, `/products` ~120 ms) bor. Maʼlumot oʻzi yigʻiladi — siz soʻrov yozasiz.

## Boshlash

```bash
unzip 3-promql.zip -d ~/monitoring-lab
cd ~/monitoring-lab/3-promql
docker compose up -d --build
```

Prometheus UI: http://127.0.0.1:9090 → **Graph**. **~3 daqiqa kuting**: `rate` va `increase` uchun maʼlumot yigʻilishi kerak.

## Topshiriqlar (Q1–Q6)

Soʻrovni UI da sinab koʻring, soʻng faylga yozing. Tekshirish: `./lab.sh --check all` (yoki `--check Q2`).

| # | Topshiriq | Fayl |
|---|---|---|
| Q1 | Barcha soʻrovlarning soniyadagi oʻrtacha tezligi (5 daqiqa), **bitta** raqam | `q1.promql` |
| Q2 | 5xx javoblar ulushi (5xx tezligi / barcha tezlik), bitta raqam | `q2.promql` |
| Q3 | Soʻrovlar tezligi `route` boʻyicha ajratilgan | `q3.promql` |
| Q4 | `/products` uchun p95 kechikish (`histogram_quantile`) | `q4.promql` |
| Q5 | Recording rule `shop:http_requests:rate5m` = Q1 dagi ifoda; `rule_files` qoʻshing, `promtool` bilan tekshiring, restart | `rules/shop.yml`, `prometheus.yml` |
| Q6 | Oxirgi 2 daqiqada 5xx javoblar **soni** (`increase`) | `q6.promql` |

## Maslahat

- Q5 tekshiruvi: `docker compose exec prometheus promtool check rules /etc/prometheus/rules/shop.yml`.
- Metrikalar: `http_requests_total{method,route,status}`, `http_request_duration_seconds_bucket{route,le}`.
- Natija bir nechta qator boʻlsa — agregatsiya (`sum`) yetishmayapti.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
