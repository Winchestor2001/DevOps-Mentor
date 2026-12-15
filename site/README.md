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
