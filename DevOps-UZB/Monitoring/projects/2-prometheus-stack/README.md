# Loyiha 2 — Prometheus, scrape va exporterlar

**Monitoring · Dars 2.** `shop-api` endi `/metrics` beradi. Prometheus uni, node-exporter ni va blackbox-exporter ni oʻz vaqtida soʻrab yigʻadi.

## Tarkib

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api` (`/health`, `/products`, `/checkout`, **`/metrics`**) |
| `prometheus` | 9090 | metrikalarni yigʻadi va saqlaydi (`prometheus.yml`) |
| `node-exporter` | — | host (mashina) metrikalari |
| `blackbox` | — | tashqaridan HTTP tekshiruv (`probe_success`) |

## Boshlash

```bash
unzip 2-prometheus-stack.zip -d ~/monitoring-lab
cd ~/monitoring-lab/2-prometheus-stack
docker compose up -d --build
curl -s http://127.0.0.1:8000/metrics | head -30
./load.sh
```

Prometheus UI: http://127.0.0.1:9090 → **Status → Targets**. Konfiguratsiyani oʻzgartirgach: `docker compose restart prometheus`.

## Topshiriqlar (P1–P6)

Tekshirish: `./lab.sh --check all` (yoki `--check P3`).

| # | Topshiriq | Fayl |
|---|---|---|
| P1 | Stackni koʻtaring: Prometheus va `/metrics` ochilsin | — |
| P2 | `# TYPE` qatorlariga qarab uchta metrikaning turini yozing | `metrics.txt` |
| P3 | `prometheus.yml` ga `shop-api` job qoʻshing (`app:8000`), `up{job="shop-api"}` = 1 | `prometheus.yml` |
| P4 | `node` job qoʻshing (`node-exporter:9100`), `up{job="node"}` = 1 | `prometheus.yml` |
| P5 | `app` ni toʻxtating, `up` = 0 ni koʻring, `app` ni qayta yoqing | `up.txt` |
| P6 | Tayyor `blackbox` job: `probe_success` qiymatini koʻring | `probe.txt` |

`metrics.txt` formati (har satrda bittadan): `http_requests_total=...`, `process_resident_memory_bytes=...`, `http_request_duration_seconds=...` — qiymat: `counter`, `gauge` yoki `histogram`.

## Maslahat

- Konfiguratsiyani tekshirish: `docker compose exec prometheus promtool check config /etc/prometheus/prometheus.yml`
- `up` metrikasi: target scrape qilinsa `1`, qilinmasa `0`. Prometheus UI → **Graph** da `up` deb yozing.
- Lab uchun scrape oraligʻi 5 s. Productionda 15 s boʻladi.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
