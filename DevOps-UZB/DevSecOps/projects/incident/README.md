# Modul insidenti — zaif shop-api va uning quvuri

**DevSecOps moduli · yakuniy topshiriq.** Jamoa `shop-api` ni chiqardi, lekin xavfsizlik tekshiruvidan o‘tmagan: kodda zaifliklar, kutubxonalarda CVE, Dockerfile, Terraform va Kubernetes manifestida kamchiliklar, sarlavhalar va audit yo‘q. Siz xavfsizlik muhandisisiz: topib tuzating. 10 ta mustaqil nosozlik bor.

Bu DevSecOps moduli 1–7 darslaridagi hamma narsaning amaliy imtihoni. Yechim tayyor berilmaydi — faqat alomatlar va tekshiruv.

## Tarkib

| Fayl | Nima |
|---|---|
| `app/` | `shop-api` kodi (`main.py`, `settings.py`, `requirements.txt`) |
| `docker/Dockerfile` | ilova image i |
| `terraform/main.tf` | bulut resurslari (S3, security group, RDS) |
| `k8s/deploy.yaml`, `policy/k8s.rego` | manifest va siyosat (conftest) |
| `compose.yaml` | `app` (:8000) va asboblar: `gitleaks`, `audit`, `trivy`, `checkov`, `conftest` |
| `incident.sh` | `--task / --hint / --check` |

Test foydalanuvchilar: `alice` / `alice-pass-1`, `bob` / `bob-pass-2`, `admin` / `admin-pass-3` (faqat lab uchun).

## Boshlash

```bash
unzip incident.zip -d ~/devsecops-lab
cd ~/devsecops-lab/incident
docker compose up -d --build --wait
./incident.sh --check all        # hammasi ✗ bo‘lishi kerak
./incident.sh --task I1          # topshiriq matni
./incident.sh --hint I1          # yo‘naltiruvchi maslahat (javob emas)
```

Kodni o‘zgartirgach: `docker compose up -d --build --wait`, keyin `./incident.sh --check <ID>`.
Asboblar: `docker compose run --rm <gitleaks|audit|trivy|checkov|conftest> ...`

## Alomatlar (nima ko‘rinadi)

| # | Alomat |
|---|---|
| I1 | `/products?name=' OR '1'='1` barcha mahsulotni qaytaradi |
| I2 | oddiy foydalanuvchi boshqaning buyurtmasini va `/admin/users` ni ko‘ra oladi |
| I3 | parollar bazada oddiy md5 |
| I4 | `gitleaks` `app/` da kalit topadi |
| I5 | `pip-audit` `app/requirements.txt` da zaiflik topadi |
| I6 | `trivy config` Dockerfile da MEDIUM+ topilma beradi |
| I7 | `checkov` Terraform da 5 ta tekshiruvdan yiqiladi |
| I8 | `conftest` Deployment manifestida xato beradi |
| I9 | javoblarda xavfsizlik sarlavhalari yo‘q |
| I10 | parol logga tushadi, audit hodisalari yo‘q |

## Qoidalar

- Tuzating: `app/`, `docker/`, `terraform/`, `k8s/deploy.yaml`. **Siyosatni (`policy/`) o‘zgartirmang** — manifestni siyosatga moslang.
- Xavfni `skip` / `ignore` bilan yashirmang — tuzating.
- Har tuzatishdan keyin `./incident.sh --check <ID>` bilan tekshiring.
- Tushunmasangiz: `--hint`, asboblar chiqishi, `docker compose logs app`.

## Tozalash

```bash
docker compose down -v
```
