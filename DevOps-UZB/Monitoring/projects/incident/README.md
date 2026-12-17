# Modul insidenti — buzilgan monitoring stack

**Monitoring moduli · yakuniy topshiriq.** Jamoa monitoring stackini tayyorladi, lekin u **ishlamayapti**: metrikalar yigʻilmayapti, alertlar yonmayapti, xabar yetib bormayapti, dashboard va loglar boʻsh. Siz navbatchi muhandissiz: sababni toping va tuzating. 10 ta mustaqil nosozlik bor.

Bu Monitoring moduli 1–8 darslaridagi hamma narsaning (Prometheus, alert, Alertmanager, Grafana, Loki) amaliy imtihoni. Yechim tayyor berilmaydi — faqat alomatlar va tekshiruv.

## Stack

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api` (har 10-chi `/checkout` xato, `/products` ~120 ms) |
| `prometheus` | 9090 | metrikalar va alert qoidalari (`prometheus.yml`, `rules/`) |
| `alertmanager` | 9093 | routing (`alertmanager.yml`) |
| `sink` | 5001 | «soxta Telegram»: `GET /received` |
| `grafana` | 3000 | `grafana/provisioning/`, `grafana/dashboards/` |
| `loki`, `alloy` | 3100, 12345 | loglar (`config.alloy`) |
| `loadgen` | — | uzluksiz trafik |

## Boshlash

```bash
unzip incident.zip -d ~/monitoring-lab
cd ~/monitoring-lab/incident
docker compose up -d --build
./incident.sh --check all        # hammasi ✗ boʻlishi kerak
./incident.sh --task I1          # topshiriq matni
./incident.sh --hint I1          # yoʻnaltiruvchi maslahat (javob emas)
```

Konfiguratsiya oʻzgargach tegishli servisni qayta ishga tushiring: `docker compose restart <servis>`.

## Alomatlar (nima koʻrinadi)

| # | Alomat |
|---|---|
| I1 | Prometheus da `rate(...[1m])` boʻsh natija beradi |
| I2 | Prometheus ilovani koʻrmayapti (`up` 0 yoki yoʻq) |
| I3 | Alert qoidalari yuklanmayapti; Prometheus konteyneri turmayapti |
| I4 | Ilovada xatolar bor, lekin `HighErrorRate` hech qachon yonmaydi |
| I5 | `critical` alertlar notoʻgʻri receiver ga ketyapti |
| I6 | `oncall` receiver ga yuborilgan xabar sink ga yetib kelmayapti |
| I7 | Grafana da Prometheus datasource «Save & test» xato beradi |
| I8 | Dashboard «Shop API» da panel lardan biri «No data» |
| I9 | Loki da `job="shop-api"` loglari yoʻq |
| I10 | Loki da koʻp qiymatli maydon label ga aylangan (sekinlashish xavfi) |

## Qoidalar

- Faqat **konfiguratsiya fayllarini** (`prometheus.yml`, `rules/`, `alertmanager.yml`, `config.alloy`, `grafana/`) tuzating. `app/` ni oʻzgartirmang.
- Har tuzatishdan keyin `./incident.sh --check <ID>` bilan tekshiring. Alert va xabar uchun ~1.5–2 daqiqa kuting.
- Tushunmasangiz: `--hint`, `docker compose logs <servis>`, UI lar (Prometheus **Status**, **Alerts**; Alertmanager; Grafana; Alloy `:12345`).

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
