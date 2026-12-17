# Loyiha 1 — shop-api va xizmat sifati (SLI, SLO, error budget)

**Monitoring · Dars 1.** Bu darsda hali Prometheus yoʻq: faqat ilova loglari va hisob-kitob. Maqsad — «ilova yaxshi ishlayaptimi?» degan savolga raqam bilan javob berish.

## Boshlash

```bash
unzip 1-shop-logs.zip -d ~/monitoring-lab
cd ~/monitoring-lab/1-shop-logs
docker compose up -d --build
curl http://127.0.0.1:8000/health
./load.sh                      # 400 ta soʻrov: 300 ta /products + 100 ta /checkout
docker compose logs --no-log-prefix app | tail
```

`shop-api` endpointlari: `GET /health`, `GET /products`, `POST /checkout`. Har 10-chi `/checkout` soʻrovi `500` qaytaradi (toʻlov shlyuzi xatosi) — shuning uchun hisob-kitob natijasi aniq.

## Topshiriqlar (M1–M5)

Fayllarni shu papkaga yozing (`1-shop-logs/`). Tekshirish: `./lab.sh --check all` (yoki `--check M2`).

| # | Topshiriq | Fayl |
|---|---|---|
| M1 | Stackni koʻtaring, `/health` javob bersin | — |
| M2 | `./load.sh` dan keyin loglardan **SLI** ni hisoblang: muvaffaqiyatli soʻrovlar / barcha soʻrovlar, foizda | `sli.txt` (masalan `97.5`) |
| M3 | **SLO 99.9% / 30 kun** uchun **error budget** ni daqiqada hisoblang | `budget.txt` |
| M4 | Har stsenariy uchun qaysi signal kerakligini yozing: `metrika`, `log` yoki `treys` | `signals.txt` |
| M5 | **Burn rate** ni hisoblang: joriy xato ulushi / SLO ruxsat bergan xato ulushi | `burn.txt` |

**M4 stsenariylari:** `1=` oxirgi 5 daqiqada xatolar ulushi oshdimi? · `2=` buyurtma №4821 nega toʻlanmadi? · `3=` soʻrov 240 ms davom etdi, qaysi servisda sekin? · `4=` xotira sutkada qanday oʻsyapti? — javob formati: `1=metrika` (har satrda bittadan).

## Maslahat

- Soʻrovlar soni: `docker compose logs --no-log-prefix app | grep -c 'HTTP/1.1"'`; xatolar: `grep -c 'HTTP/1.1" 5'`.
- SLO 99.9% → ruxsat etilgan xato ulushi `1 − 0.999 = 0.001`.

## Tozalash

```bash
docker compose down -v
```

> Agar konfiguratsiya oʻzgargani konteynerda koʻrinmasa: `docker compose up -d --force-recreate <servis>`.
