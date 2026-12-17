#!/usr/bin/env python3
"""«Lab muhitini tayyorlash» slaydini zip-loyiha slaydiga almashtiradi (idempotent emas: marker yo'qolgach o'tkazib yuboradi)."""
import re, os, sys
sys.path.insert(0, os.path.dirname(__file__))
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
import importlib.util
spec = importlib.util.spec_from_file_location("m", os.path.join(R, "tools", "make_lab_zips.py"))
src = open(os.path.join(R, "tools", "make_lab_zips.py")).read().split("for mod, folder, n, title")[0]
ns = {"__file__": os.path.join(R, "tools", "make_lab_zips.py")}; exec(src, ns)
for mod, folder, n, title, parts, pre, note in ns["L"]:
    name = f"{folder.lower()}-dars{n}-lab"
    p = os.path.join(R, "slaydlar", mod, f"{folder.lower()}_dars{n:02d}.html")
    s = open(p).read()
    i = s.find("Lab muhitini tayyorlash")
    if i < 0: print("skip", p); continue
    a = s.rfind('<section class="slide">', 0, i); b = s.find("</section>", i) + len("</section>")
    cmds = [f"$ unzip {name}.zip && cd {name}", "$ cat README.md        # nima qilish kerakligi shu yerda"]
    for sc, arg, ids, chk in parts:
        cmds.append(f"$ ./{sc} --setup {arg}".rstrip())
    cmds.append("$ ./check.sh            # natijani o‘zingiz tekshirasiz")
    new = f'''<section class="slide">
  <div class="kicker">Lab · loyiha</div>
  <h2>Lab — zip loyiha</h2>
  <pre class="term">
{chr(10).join(cmds)}</pre>
  <div class="row">
    <div class="card" data-n="1"><h4>Yuklab oling</h4><p><code>{name}.zip</code> — saytdagi «Fayllar» bo‘limida. Ichida: <code>README.md</code>, lab skript, <code>check.sh</code>.</p></div>
    <div class="card" data-n="2"><h4>README bo‘yicha ishlang</h4><p>Muhitni tayyorlash, topshiriqlar ro‘yxati, maslahat va tozalash — hammasi shu faylda.</p></div>
    <div class="card" data-n="3"><h4>O‘zingiz tekshiring</h4><p><code>./check.sh</code> har topshiriq uchun ✓ yoki ✗ (sabab bilan) ko‘rsatadi. Maqsad — hamma ✓.</p></div>
  </div>
</section>'''
    open(p, "w").write(s[:a] + new + s[b:]); print("ok", p)
