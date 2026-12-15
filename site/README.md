# Fido-Biznes Academy — oʻquv sayti (namuna: Git moduli)

Statik sayt: HTML + CSS + vanilla JS. Build vositasi va dependency yoʻq.

## Lokal ochish
```bash
python3 -m http.server -d site 8000
# http://localhost:8000/        — bosh sahifa
# http://localhost:8000/git/    — Git moduli
```

## GitHub Pages
Deploy — `.github/workflows/pages.yml` (faqat `site/` papkasini yuboradi; branch deploy `/site` ni qoʻllamaydi).
1. Repo → Settings → Pages → **Source: GitHub Actions** (bir marta).
2. `main` ga push qilinganda `site/**` oʻzgargan boʻlsa, workflow avtomatik ishlaydi (qoʻlda: Actions → *Pages* → Run workflow).
3. Sayt manzili: `https://<user>.github.io/<repo>/`.

Barcha yoʻllar nisbiy (`../assets/…`), shuning uchun repo nomi ostida ham ishlaydi.

## Tuzilma
- `site/index.html` — modullar roʻyxati
- `site/git/index.html` — Git moduli (bitta toʻliq sahifa, 10 boʻlim)
- `site/assets/` — `site.css`, `site.js`, shriftlar
- Mentor rejimi: yuqoridagi tugma — «Bugun oʻtiladi» belgilari (localStorage)

Manba slaydlar (`slaydlar/`), PDF va lab skriptlari oʻzgarmaydi.

## Lotin ⇄ kirill
Sahifalar lotinda yoziladi (yagona manba). Header dagi «Кирилл / Lotin» tugmasi matnni brauzerda kirillga oʻgiradi (qayta yuklamasdan; tanlov `localStorage` da, `?yozuv=cyrl|latn` bilan majburan ham boʻladi).
- `assets/yozuv.js` — oʻgirish: text node lar, `data-title`/`data-sum`/`data-tip` kabi attributlar, dinamik qoʻshilgan matn (MutationObserver); original saqlanadi, «Lotin» ga qaytish toʻliq.
- Oʻgirilmaydi: `code`, `kbd`, `pre` (faqat `.cm` izohlar va «Nusxa» tugmasi oʻgiriladi), `.lat`, `keep-latin.js` dagi texnik atamalar (`commit`, `Docker` …); lotincha atama + qoʻshimcha — `commit’дан`.
- `assets/keep-latin.js` — **avtomatik**: `python3 -I tools/site_keep.py` (deck ro‘yxati + saytdagi kod tokenlari + glossary). Qoʻlda tahrir qilmang: oʻzbekcha soʻz lotincha qolib ketsa — `REMOVE`ga, inglizcha atama kirillga oʻtib ketsa — `EXTRA`ga qoʻshing (skript ichida) va qayta ishga tushiring.
- Yangi modul/matn qoʻshilganda skriptni qayta ishga tushiring.
