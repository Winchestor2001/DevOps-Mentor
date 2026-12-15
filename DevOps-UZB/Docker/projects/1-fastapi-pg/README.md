# Loyiha 1 — Notes API (FastAPI + PostgreSQL)

**Rol:** oʻqituvchi demo. Ilova tayyor, Docker fayllari yoʻq. Dockerfile va `compose.yaml` ni README dagi
maʼlumotlarga qarab noldan yozamiz va stackni koʻtaramiz.

## Bu nima

Oddiy qaydlar (notes) API si. Qaydni qoʻshadi va roʻyxatini beradi. Maʼlumot PostgreSQL da saqlanadi.

| Endpoint | Vazifa |
|---|---|
| `GET /health` | Bazaga ulanishni tekshiradi. Baza yoʻq boʻlsa `503`, aks holda `{"status":"ok"}` |
| `POST /notes` | Body: `{"text": "..."}` → `201`, `{"id":1,"text":"..."}` |
| `GET /notes` | Barcha qaydlar roʻyxati |
| `GET /docs` | Swagger UI |

## Texnik maʼlumotlar

- **Til/stack:** Python 3.12, FastAPI, SQLAlchemy 2 (async), asyncpg, uvicorn.
- **Kod:** `app/main.py` (bitta fayl). Bogʻliqliklar: `requirements.txt`.
- **Ishga tushirish buyrugʻi:** `uvicorn main:app --host 0.0.0.0 --port 8000` (`app/` papkasi ichidan).
- **Port:** `8000`.
- **Baza:** PostgreSQL 16. Jadvalni ilova oʻzi yaratadi (migratsiya yoʻq).
- **Env oʻzgaruvchilar:**

| Oʻzgaruvchi | Kim oʻqiydi | Misol |
|---|---|---|
| `DATABASE_URL` | ilova (majburiy, boʻlmasa ishga tushmaydi) | `postgresql+asyncpg://notes:change-me@db:5432/notes` |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | PostgreSQL konteyneri | `.env.example` ga qarang |

- Ilova baza tayyor boʻlguncha 30 soniyagacha qayta ulanishga urinadi.

## Docker siz sinab koʻrish (ixtiyoriy)

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
cd app && DATABASE_URL=postgresql+asyncpg://notes:change-me@localhost:5432/notes uvicorn main:app --port 8000
```

`.env.example` dagi `DATABASE_URL` host i `db` (compose servis nomi). Docker siz ishga tushirganda host `localhost` boʻladi.

## Vazifa (darsda birga qilamiz)

1. Ilova uchun **Dockerfile** yozing va image yigʻing. Layer keshi toʻgʻri ishlasin (bogʻliqliklar kod
   nusxasidan oldin).
2. `.dockerignore` yozing.
3. Ilovani **root emas** user bilan ishga tushiring.
4. Ilova uchun `HEALTHCHECK` qoʻying (`/health` ga asoslanib).
5. `compose.yaml`: `app` + `db` (postgres:16). Maʼlumot konteyner oʻchirilganda yoʻqolmasin.
   Parol va sozlamalar `.env` dan olinsin, `.env` repoga tushmasin.
6. `db` tayyor boʻlmaguncha `app` kutib tursin.
7. Port faqat `127.0.0.1:8000` da ochiq boʻlsin. Baza tashqariga ochilmasin.

## Qabul mezonlari

- [ ] `docker compose up -d` bitta buyruq bilan ikkala servisni koʻtaradi
- [ ] `curl -s http://127.0.0.1:8000/health` → `{"status":"ok"}`
- [ ] `POST /notes` bilan qayd qoʻshiladi, `GET /notes` da koʻrinadi
- [ ] `docker compose down` + `docker compose up -d` dan keyin qaydlar saqlanib qoladi
- [ ] Ilova konteynerida jarayon root emas (`docker compose exec app id`)
- [ ] `docker compose ps` da `app` holati `healthy`
- [ ] `db` porti hostda ochilmagan (`docker compose port db 5432` boʻsh)
- [ ] `.env` da parollar bor, Dockerfile va `compose.yaml` ichida parol yoʻq
