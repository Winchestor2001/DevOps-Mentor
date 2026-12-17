# Loyiha 8 — Incident, postmortem, chaos va capacity

**Monitoring · Dars 8.** Bu darsda tizimni **ataylab sindirasiz** (chaos), alert qanday yonishini koʻrasiz, soʻng hodisani rasmiylashtirasiz: postmortem, runbook va hisob-kitoblar.

## Tarkib

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api` (toʻlovni `toxiproxy` orqali chaqiradi) |
| `payments` | — | toʻlov servisi (100 ms) |
| `toxiproxy` | 8474 | `app` ↔ `payments` oʻrtasidagi proxy; **toxic** (kechikish/uzilish) qoʻshish API si |
| `prometheus`, `alertmanager`, `sink` | 9090, 9093, 5001 | Dars 5 dagidek; qoidalar `rules/alerts.yml` da tayyor |
| `loadgen` | — | uzluksiz trafik |

## Boshlash

```bash
unzip 8-incident-chaos.zip -d ~/monitoring-lab
cd ~/monitoring-lab/8-incident-chaos
docker compose up -d --build
curl -s http://127.0.0.1:8474/proxies          # payments proxy si koʻrinadi
```

**Chaos (C2):**
```bash
# kechikish qoʻshish
curl -s -X POST http://127.0.0.1:8474/proxies/payments/toxics -d '{"type":"latency","attributes":{"latency":800}}'
# ... Prometheus → Alerts da LatencyHigh yonishini kuting (~1 daqiqa) ...
# tiklash
curl -s -X DELETE http://127.0.0.1:8474/proxies/payments/toxics/latency_downstream
```

## Topshiriqlar (C1–C7)

Tekshirish: `./lab.sh --check all` (yoki `--check C4`). Hujjatlarda **«TODO:» ning hammasini** oʻz matningiz bilan almashtiring.

| # | Topshiriq | Fayl |
|---|---|---|
| C1 | Stackni koʻtaring | — |
| C2 | Chaos tajribasi: `latency` toxic → `LatencyHigh` yonadi → toxic olib tashlanadi | — |
| C3 | Tajriba hisoboti: Gipoteza, Tajriba, Natija, Xulosa | `experiment.md` |
| C4 | Postmortem (blameless), C2 ni hodisa deb oling; ≥ 3 action item (egasi va muddati bilan) | `postmortem.md` |
| C5 | Runbook (Tekshirish da ≥ 2 konkret buyruq) + `runbook_url` annotation `HighErrorRate` ga; Prometheus restart | `runbook.md`, `rules/alerts.yml` |
| C6 | `timeline.csv` dan **MTTD** va **MTTR** (daqiqada) | `mttd.txt`, `mttr.txt` |
| C7 | Capacity: kerakli pod soni (shart pastda) | `pods.txt` |

### C6 — taʼriflar
- **MTTD** = alert yonish vaqti − muammo boshlanish vaqti.
- **MTTR** = hodisa yopilish vaqti − muammo boshlanish vaqti.

### C7 — shartlar
Hozirgi choʻqqi yuk **120 req/s**. Keyingi chorakda **+50%** oʻsish kutiladi. Bitta pod maksimal **40 req/s** ushlaydi, lekin uni **70%** dan ortiq yuklamaymiz (zaxira). Bitta pod yiqilsa ham ishlashi uchun **+1 pod (N+1)**. Kerakli pod soni nechta? (kasr chiqsa — yuqoriga yaxlitlang.)

## Maslahat
- Postmortem — ayblash emas: «kim aybdor» emas, «tizim nega buni oʻtkazib yubordi».
- Prometheus ni restart: `docker compose restart prometheus`.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
