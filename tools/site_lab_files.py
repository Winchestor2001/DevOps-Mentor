#!/usr/bin/env python3
"""lab zip larni site/<modul>/files/ ga nusxalab, sahifa boshiga «Fayllar» blokini qo'yadi (qayta ishga tushirsa yangilaydi)."""
import os, re, shutil
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(R, "tools", "make_lab_zips.py")).read().split("for mod, folder, n, title")[0]
ns = {"__file__": os.path.join(R, "tools", "make_lab_zips.py")}; exec(src, ns)
def size(n): return f"{n/1024:.1f} KB"
by = {}
for mod, folder, n, title, parts, pre, note in ns["L"]: by.setdefault(mod, []).append((folder, n, title, parts))
START, END = "<!--fayllar-->", "<!--/fayllar-->"
for mod, items in by.items():
    folder = items[0][0].lower()
    fd = os.path.join(R, "site", folder, "files"); os.makedirs(fd, exist_ok=True)
    cards = []
    for f, n, title, parts in items:
        name = f"{f.lower()}-dars{n}-lab.zip" if n != "final" else f"{f.lower()}-final-lab.zip"
        shutil.copy(os.path.join(R, "DevOps-UZB", mod, "lab-zips", name), fd)
        ids = ", ".join(f"{p[2][0]}–{p[2][-1]}" if len(p[2]) > 1 else p[2][0] for p in parts)
        cards.append(f'<div class="dl"><span class="dl-ic">ZIP</span><div class="dl-body"><b>{name}</b>'
                     f'<span>{"Dars " + str(n) if n != "final" else "Yakuniy lab"} — {title}. Topshiriqlar: <code>{ids}</code>. Ichida: README, lab skript, <code>check.sh</code>.</span>'
                     f'<small>{size(os.path.getsize(os.path.join(fd, name)))} · <code>unzip</code> → <code>README.md</code> → <code>./check.sh</code></small></div>'
                     f'<a class="dl-btn" href="files/{name}" download>⬇ Yuklab olish</a></div>')
    block = (f'{START}\n<details class="files" id="fayllar">\n<summary><h3>Fayllar — lab loyihalari</h3></summary>\n'
             f'<p class="muted">Har dars uchun alohida zip. Oching, <code>README.md</code> bo‘yicha ishlang, natijani <code>./check.sh</code> bilan o‘zingiz tekshiring.</p>\n'
             + "\n".join(cards) + f'\n</details>\n{END}\n')
    p = os.path.join(R, "site", folder, "index.html"); s = open(p).read()
    if START in s: s = re.sub(re.escape(START) + ".*?" + re.escape(END) + "\n", lambda m: block, s, flags=re.S)
    else:
        i = s.find('<section class="sec'); s = s[:i] + block + "\n" + s[i:]
    open(p, "w").write(s); print(folder, len(cards))
