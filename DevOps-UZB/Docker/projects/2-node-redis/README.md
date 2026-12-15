# Loyiha 2 — Visits Counter (Node.js + Redis)

**Rol:** talabaning mustaqil ishi. Ilova tayyor, Docker fayllari yoʻq. Ularni oʻzingiz yozasiz.
Bu yerda qadamlar berilmagan, faqat nimani olish kerakligi va qabul mezonlari bor. Loyiha 1
(`../1-fastapi-pg`) da koʻrgan yondashuvni boshqa stackda takrorlang.

## Bu nima

Tashrif hisoblagich. Har soʻrovda Redis dagi hisoblagich 1 ga oshadi.

| Endpoint | Vazifa |
|---|---|
| `GET /health` | Redis ga `PING`: `{"status":"ok"}`, Redis yoʻq boʻlsa `503` |
| `GET /visits` | Hisoblagichni oshiradi: `{"visits": 7}` |

## Texnik maʼlumotlar

- **Stack:** Node.js 20+, Express 4, `redis` 4. Kod: `app/server.js`. Bogʻliqliklar: `package.json` va `package-lock.json`.
- **Ishga tushirish:** `node app/server.js` (loyiha ildizidan). Faqat production bogʻliqliklari kerak.
- **Port:** `3000` (`PORT` env bilan oʻzgaradi).
- **Env:**

| Oʻzgaruvchi | Majburiy | Misol |
|---|---|---|
| `REDIS_URL` | ha, boʻlmasa jarayon xato bilan tugaydi | `redis://cache:6379` |
| `PORT` | yoʻq (default 3000) | `3000` |

- Redis da hisoblagich `visits` kaliti ostida. Redis toʻxtasa ilova oʻzi qayta ulanadi.
- Ilova `SIGTERM` ni toʻgʻri qayta ishlaydi: toʻxtatganda darrov yopiladi.

## Vazifa

Ilovani production sifatida konteynerlashtiring va bitta stack qilib koʻtaring:

1. Image **kichik** va **xavfsiz** boʻlsin: bogʻliqliklar alohida bosqichda oʻrnatilsin, yakuniy image da build
   vositalari qolmasin, `.dockerignore` boʻlsin.
2. Ilova **root emas** user bilan ishlasin va `HEALTHCHECK` ga ega boʻlsin.
3. `compose.yaml`: `app` + `cache` (Redis). Redis maʼlumoti volume da saqlansin.
4. `REDIS_URL` va boshqa sozlamalar `.env` dan kelsin. `.env` repoga tushmasin.
5. `app` faqat Redis tayyor boʻlgandan keyin ishga tushsin. Redis hostga ochilmasin.
6. Ilova konteyneri himoyalangan boʻlsin: fayl tizimi faqat oʻqish, keraksiz capability lar olib tashlangan,
   `no-new-privileges`.
7. Resurs cheklovi: `app` uchun xotira va CPU chegarasi.
8. Image ni semver teg bilan (`1.0.0`) lokal registryʼga push qiling va keyingi versiya (`1.0.1`) bilan
   yangilab, rollback qilishni sinab koʻring.

## Qabul mezonlari

- [ ] `docker compose up -d` bitta buyruq bilan hammasini koʻtaradi, `docker compose ps` da `app` `healthy`
- [ ] `curl -s http://127.0.0.1:3000/visits` har safar katta son qaytaradi
- [ ] `docker compose down` + `up -d` dan keyin hisoblagich nolga tushmaydi
- [ ] Image hajmi **< 200 MB** (`docker images`)
- [ ] Konteynerda jarayon root emas (`id`), fayl tizimi yozib boʻlmaydi (`touch /x` xato beradi)
- [ ] `docker inspect` da `ReadonlyRootfs: true`, `CapDrop` da `ALL`, `NoNewPrivileges`, xotira/CPU cheklovi bor
- [ ] Redis porti hostda yoʻq
- [ ] Registryʼda `1.0.0` va `1.0.1` teglari bor, rollback `1.0.0` ga ishlaydi
- [ ] Repoda parol yoʻq, `.env` `.gitignore` da
- [ ] Image ni skaner bilan tekshirdingiz va natijani izohlay olasiz
