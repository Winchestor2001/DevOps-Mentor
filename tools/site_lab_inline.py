#!/usr/bin/env python3
"""Sayt: «Lab muhitini tayyorlash» bo'limlarini zip kartasiga almashtiradi (bir marta ishlatiladi; marker yo'qolsa o'tkazib yuboradi). Avval site_lab_files.py."""
import re, os
def card(mod, name, desc):
    sz = os.path.getsize(f'site/{mod}/files/{name}') / 1024
    return (f'<div class="dl"><span class="dl-ic">ZIP</span><div class="dl-body"><b>{name}</b><span>{desc}</span>'
            f'<small>{sz:.1f} KB · <code>unzip</code> → <code>README.md</code> → <code>./check.sh</code></small></div>'
            f'<a class="dl-btn" href="files/{name}" download>⬇ Yuklab olish</a></div>')
p = 'site/linux/index.html'; s = open(p).read()
out = []; last = 0
for m in list(re.finditer(r'<h3><small>(\d+\.\d+)</small>Lab muhitini tayyorlash[^<]*</h3>', s)):
    n = int(m.group(1).split('.')[0]); name = f'linux-dars{n}-lab.zip'
    nxt = s.find('<div class="lab">', m.end())
    out.append(s[last:m.start()])
    out.append(f'<h3><small>{m.group(1)}</small>Lab — zip loyiha</h3>\n' + card('linux', name, f'Dars {n} lab muhiti: README, lab skript va <code>check.sh</code> — qo‘lda muhit yasash shart emas.') + '\n  ')
    last = nxt
out.append(s[last:]); s = ''.join(out)
s = s.replace('<h3><small>LAB</small>Lab muhitini tayyorlash va L1–L10</h3>\n    <p>Avval muhit: <code>./linux-part1-lab.sh --setup</code> (hamma fayllar',
              '<h3><small>LAB</small>Topshiriqlar L1–L10</h3>\n    <p>Muhit — <a href="#fayllar"><code>linux-dars1-lab.zip</code></a> (<code>README.md</code> bo‘yicha: <code>./linux-part1-lab.sh --setup</code>; hamma fayllar')
open(p, 'w').write(s)
p = 'site/git/index.html'; s = open(p).read()
a = s.find('    <h3><small>LAB</small>Muhitni tayyorlash va sozlash (G1–G4)</h3>')
if a >= 0:
    b = s.find('    <div class="tasks">', a)
    s = s[:a] + '    <h3><small>LAB</small>Sozlash topshiriqlari (G1–G4)</h3>\n    ' + card('git', 'git-dars1-lab.zip', 'Dars 1 lab muhiti: <code>README.md</code> bo‘yicha <code>--setup G</code>, so‘ng <code>./check.sh</code> bilan tekshiring.') + '\n' + s[b:]
    open(p, 'w').write(s)
