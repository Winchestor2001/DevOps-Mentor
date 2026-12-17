# Loyiha 7 (qoʻshimcha) — Treyslar va Kubernetes monitoringi

**Monitoring · Dars 7.** Ikki qism: **A)** OpenTelemetry + Tempo bilan treys (docker compose), **B)** Kubernetes da kube-prometheus-stack va ServiceMonitor (kind klaster, Kubernetes moduli asosida).

## A) Treys (T1–T4)

`shop-api` `/checkout` da toʻlovni **`payments`** servisiga yuboradi — bitta soʻrov ikki servis boʻylab oʻtadi. Ikkalasi ham treysni Tempo ga yuboradi (OTLP).

| Servis | Port | Vazifa |
|---|---|---|
| `app` | 8000 | `shop-api` (OpenTelemetry bilan) |
| `payments` | — | toʻlov (200 ms kutadi, har 10-chi xato) |
| `tempo` | 3200 | treyslarni qabul qiladi va saqlaydi |

```bash
unzip 7-tracing-k8s.zip -d ~/monitoring-lab
cd ~/monitoring-lab/7-tracing-k8s
docker compose up -d --build
curl -s http://127.0.0.1:3200/ready      # ~30 s dan keyin "ready"
./load.sh
curl -s "http://127.0.0.1:3200/api/search?tags=service.name%3Dshop-api&limit=20"
curl -s -H "Accept: application/json" http://127.0.0.1:3200/api/traces/<traceID>
```

| # | Topshiriq | Fayl |
|---|---|---|
| T1 | Stackni koʻtaring, `./load.sh`; Tempo da treyslar paydo boʻlsin | — |
| T2 | `POST /checkout` trace ini toping (shop-api + payments), traceID | `trace.txt` |
| T3 | Shu trace da qaysi servis eng koʻp vaqt oladi? | `slow.txt` |
| T4 | Xato (`STATUS_CODE_ERROR`) bilan tugagan `POST /checkout` trace ining ID si | `error-trace.txt` |

## B) Kubernetes monitoringi (T5–T7)

Klaster nomi: **`mon`** (context `kind-mon`). Kamida ~4 GB RAM Docker ga berilgan boʻlishi kerak.

| # | Topshiriq | Fayl |
|---|---|---|
| T5 | `kind create cluster --name mon`; `docker build -t shop-api:7 .`; `kind load docker-image shop-api:7 --name mon`; `kubectl apply -f k8s/shop.yaml` | `k8s/shop.yaml` (tayyor) |
| T6 | `helm install kps prometheus-community/kube-prometheus-stack -n monitoring --create-namespace -f k8s/values.yaml` | `k8s/values.yaml` (tayyor) |
| T7 | `ServiceMonitor` yozing: `app=shop-api`, port `http`, yoʻl `/metrics`; `up{job="shop-api"}` = 1 | `k8s/servicemonitor.yaml` |

Maslahat:
- Chart repo: `helm repo add prometheus-community https://prometheus-community.github.io/helm-charts`.
- `ServiceMonitor` Service ning **label** iga qaraydi (Deployment ga emas) va port **nomi** boʻyicha ishlaydi.
- Natijani koʻrish: `kubectl -n monitoring port-forward svc/kps-kube-prometheus-stack-prometheus 9090:9090` → http://127.0.0.1:9090 → Status → Targets.

## Tekshirish

`./lab.sh --check all` (yoki `--check T7`).

## Tozalash

```bash
docker compose down -v
kind delete cluster --name mon
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
