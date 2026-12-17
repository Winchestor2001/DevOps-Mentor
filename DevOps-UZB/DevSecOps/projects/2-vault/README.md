# Loyiha 2 — Vault va gitleaks

**DevSecOps · Dars 2.** Vault (dev rejim) + postgres. Siz: KV sirlar, policy, dinamik DB sirlari; hamda sir sizgan git repozitoriyni gitleaks bilan topib tuzatasiz.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `compose.yaml` | `vault` (dev, `127.0.0.1:8200`), `postgres` (db `shop`) |
| `sql/init.sql` | `products` jadvali |
| `sql/shop-ro.sql` | dinamik foydalanuvchi uchun SQL shabloni (V4) |
| `policies/` | policy fayllaringiz shu yerga (V3) |
| `setup-leak.sh` | sirli `leaky-repo` yaratadi (V5, V6) |
| `lab.sh` | `--task / --hint / --check` |

Lab da: Vault root token `lab-root-token` (faqat dev rejim!). `docker compose exec vault vault …` da `VAULT_ADDR` va `VAULT_TOKEN` tayyor.

## Boshlash

```bash
unzip 2-vault.zip -d ~/devsecops-lab
cd ~/devsecops-lab/2-vault
docker compose up -d
./setup-leak.sh
docker compose exec vault vault status
./lab.sh --check all
```

## Topshiriqlar (V1–V6)

| # | Mavzu | Natija |
|---|---|---|
| V1 | Stack va leaky-repo | Vault unsealed, postgres tayyor |
| V2 | KV | `secret/shop/db` (username, password) |
| V3 | Policy + token | `shop-read`, `shop-token.txt` |
| V4 | Dinamik sirlar | `database/roles/shop-ro`, creds ishlaydi |
| V5 | gitleaks | `leak-commit.txt` |
| V6 | Tuzatish | koddan sir yo‘q, Vault da `secret/shop/api` |

Eslatma: dev Vault xotirada ishlaydi — `docker compose down` qilsangiz Vault dagi hamma narsa o‘chadi. Tugagach: `docker compose down -v`.
