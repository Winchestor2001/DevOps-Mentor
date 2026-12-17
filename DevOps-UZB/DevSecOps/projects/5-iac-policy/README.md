# Loyiha 5 — IaC xavfsizligi va policy as code

**DevSecOps · Dars 5.** Zaif Terraform (AWS), Dockerfile va Kubernetes manifest. Siz: checkov va trivy config bilan skanerlaysiz, tuzatasiz, asoslangan istisno qo‘yasiz, Rego da o‘z qoidalaringizni yozasiz va gate yasaysiz. **Hech narsa bulutga deploy qilinmaydi** — faqat fayllar tekshiriladi.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `terraform/main.tf` | **tuzatiladigan** zaif Terraform (S3, SG, RDS) |
| `docker/Dockerfile` | tuzatiladigan zaif Dockerfile |
| `k8s/bad.yaml`, `k8s/good.yaml` | qoidalarni sinash uchun namunalar |
| `policy/k8s.rego.template` | P4 uchun shablon |
| `iac-gate.sh` | P6: to‘ldirishingiz kerak |
| `samples/terraform/` | o‘zgarmas zaif nusxa (gate sinovi) — tegmang |
| `compose.yaml` | `checkov`, `trivy`, `conftest` asbob konteynerlari |
| `lab.sh` | `--task / --hint / --check` |

## Boshlash

```bash
unzip 5-iac-policy.zip -d ~/devsecops-lab
cd ~/devsecops-lab/5-iac-policy
docker compose run --rm -T checkov -d terraform --quiet -o json > checkov-before.json   # P1 — tuzatishdan OLDIN
docker compose run --rm checkov -d terraform --compact --quiet
./lab.sh --check all
```

## Topshiriqlar (P1–P6)

| # | Mavzu | Natija |
|---|---|---|
| P1 | checkov hisoboti | `checkov-before.json` (≥ 15 failed) |
| P2 | 5 ta kritik tuzatish | CKV_AWS_24/20/16/17, CKV2_AWS_6 |
| P3 | Dockerfile | `trivy config` (MEDIUM+) toza |
| P4 | Rego qoidalari | `policy/k8s.rego` |
| P5 | asoslangan istisno | `#checkov:skip=CKV_AWS_382:sabab` |
| P6 | gate | `./iac-gate.sh terraform` → 0, `samples/terraform` → 1 |

Eslatma: checkov va trivy qoidalari yangilanib turadi; tekshiruvlar faqat yuqoridagi aniq ID lar bo‘yicha. Tugagach: `docker compose down -v --rmi local`.
