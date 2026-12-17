# Loyiha 6 — Kubernetes xavfsizligi

**DevSecOps · Dars 6.** Zaif Deployment (root, privileged) bilan boshlaysiz. Siz: namespace ga Pod Security ni qo‘yasiz, podni `securityContext` bilan qotirasiz, NetworkPolicy bilan trafikni cheklaysiz, ServiceAccount ga minimal huquq berasiz va admission qoidasi yozasiz. Hammasi **lokal kind klasterida** (`sec`) — hech qanday bulut kerak emas.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `k8s/insecure.yaml` | zaif Deployment + Service (namespace `shop`) |
| `k8s/test-pod.yaml` | K2: rad etilishi kerak bo‘lgan privileged pod |
| `k8s/clients.yaml` | K4: sinov podlari `frontend` va `intruder` |
| `k8s/policy.yaml.template` | K6 uchun shablon |
| `lab.sh` | `--task / --hint / --check` |

Siz yozasiz: `k8s/secure.yaml` (K3), `k8s/netpol.yaml` (K4), `k8s/rbac.yaml` (K5), `k8s/policy.yaml` (K6).

## Boshlash

```bash
unzip 6-k8s-security.zip -d ~/devsecops-lab
cd ~/devsecops-lab/6-k8s-security
kind create cluster --name sec
kubectl apply -f k8s/insecure.yaml
./lab.sh --check all
```

## Topshiriqlar (K1–K6)

| # | Mavzu | Natija |
|---|---|---|
| K1 | klaster + zaif ilova | Deployment `shop` tayyor |
| K2 | Pod Security | `enforce=restricted`, `test-pod.yaml` rad etiladi |
| K3 | securityContext | `secure.yaml` restricted ga mos, pod Running |
| K4 | NetworkPolicy | `frontend` → ✓, `intruder` → ✗ |
| K5 | ServiceAccount + RBAC | faqat `get/list pods`; token mount yo‘q |
| K6 | admission qoidasi | `replicas` > 3 rad etiladi |

Eslatma: birinchi ishga tushirishda `python:3.12-slim` image yuklanadi. Tugagach: `kind delete cluster --name sec`.
