# Loyiha 4 — Grafana: datasource va dashboard (provisioning)

**Monitoring · Dars 4.** Stackda `shop-api`, Prometheus, **Grafana** va `loadgen` (uzluksiz trafik) bor. Datasource va dashboard ni **fayllar orqali** (provisioning) berasiz — shunda ular git da saqlanadi va stack qayta koʻtarilsa ham yoʻqolmaydi.

## Boshlash

```bash
unzip 4-grafana.zip -d ~/monitoring-lab
cd ~/monitoring-lab/4-grafana
docker compose up -d --build
```

Grafana: http://127.0.0.1:3000 (labda login talab qilinmaydi — faqat lab uchun!). Prometheus: http://127.0.0.1:9090.

## Fayllar

| Yoʻl | Vazifa |
|---|---|
| `provisioning/datasources/` | datasource fayllari (**siz yozasiz**) |
| `provisioning/dashboards/dashboards.yml` | dashboard provider (tayyor): `dashboards/` papkasini 10 s da oʻqiydi |
| `dashboards/shop.json` | dashboard «Shop API», `uid: shop-api` (boshida boʻsh) |

## Topshiriqlar (G1–G6)

Tekshirish: `./lab.sh --check all` (yoki `--check G3`).

| # | Topshiriq | Fayl |
|---|---|---|
| G1 | Stackni koʻtaring, Grafana ochilsin | — |
| G2 | Prometheus datasource: `uid: prometheus`, `url: http://prometheus:9090`, default. Keyin `docker compose restart grafana` | `provisioning/datasources/prometheus.yml` |
| G3 | Dashboard «Shop API» da panel «Request rate»; UI dan **Export → Export as JSON → Save to file** | `dashboards/shop.json` |
| G4 | **RED**: yana 2 panel — Errors (5xx ulushi), Duration (p95). Jami ≥ 3 panel | `dashboards/shop.json` |
| G5 | Oʻzgaruvchi `route` (`label_values(http_requests_total, route)`), panelda `$route` | `dashboards/shop.json` |
| G6 | Barcha `rate(...)` larda qoʻlda `[5m]` oʻrniga `$__rate_interval` | `dashboards/shop.json` |

## Maslahat

- Panel soʻrovlari Dars 3 dagidek: `sum(rate(http_requests_total[5m]))`, `...{status=~"5.."}`, `histogram_quantile(...)`.
- Export da **«Export for sharing externally»** ni **yoqmang** — aks holda datasource uid oʻrniga `${DS_...}` yoziladi.
- Dashboard faylini oʻzgartirgach Grafana 10 s ichida qayta oʻqiydi.
- Panel turi: **Time series**. RED = Rate, Errors, Duration.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
