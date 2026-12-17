# Loyiha 4 — Container va ta’minot zanjiri

**DevSecOps · Dars 4.** Zaif image (`shop:1.0`) ni skanerlaysiz, tuzatib `shop:2.0` yasaysiz, SBOM chiqarasiz, registry ga digest bilan push qilasiz va cosign bilan imzolaysiz.

## Tarkib

| Fayl | Vazifa |
|---|---|
| `Dockerfile`, `requirements.txt`, `app/` | **zaif** boshlang‘ich holat (eski base, eski paketlar, root) — tuzatasiz |
| `compose.yaml` | `registry` (`localhost:5000`), `trivy`, `cosign` asbob konteynerlari |
| `scan-gate.sh` | T4: to‘ldirishingiz kerak |
| `lab.sh` | `--task / --hint / --check` |

## Boshlash

```bash
unzip 4-supply-chain.zip -d ~/devsecops-lab
cd ~/devsecops-lab/4-supply-chain
docker compose up -d registry
docker build -t shop:1.0 .                       # T1 — Dockerfile ni o‘zgartirishdan OLDIN
docker compose run --rm trivy image --severity HIGH,CRITICAL --ignore-unfixed shop:1.0
./lab.sh --check all
```

Birinchi `trivy` ishga tushirishda zaifliklar bazasi yuklanadi (bir necha daqiqa). Docker Desktop da `trivy` image larni `docker.sock` orqali ko‘radi.

## Topshiriqlar (T1–T6)

| # | Mavzu | Natija |
|---|---|---|
| T1 | zaif image va hisobot | `shop:1.0`, `trivy-before.json` |
| T2 | tuzatish | `shop:2.0` (non-root, HIGH/CRITICAL yo‘q) |
| T3 | SBOM | `sbom.json` (CycloneDX) |
| T4 | gate | `./scan-gate.sh shop:2.0` → 0, `shop:1.0` → 1 |
| T5 | registry va digest | `pinned-image.txt` |
| T6 | cosign | `cosign.key/pub`, 2.0 imzolangan, 1.0 imzosiz |

Eslatma: trivy bazasi o‘zgarib turadi, shuning uchun T2 vaqt o‘tishi bilan yangi topilma berishi mumkin — `apt-get upgrade` va eng yangi paketlar bilan qayta yig‘ing (`docker build --no-cache`). `cosign.key` — lab uchun (parolsiz), gitga qo‘ymang.

## Tozalash

```bash
docker compose down -v
docker rmi shop:1.0 shop:2.0 localhost:5000/shop:1.0 localhost:5000/shop:2.0
```
