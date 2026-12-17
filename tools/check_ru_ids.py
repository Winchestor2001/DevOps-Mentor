#!/usr/bin/env python3
"""UZ ↔ RU sayt sahifalari tuzilishini solishtiradi: id, h2/h3, .task, <pre>, <code> soni.
Ishlatish: python3 tools/check_ru_ids.py [modul ...]  (default: site/ru/* hammasi)"""
import re, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent / "site"
mods = sys.argv[1:] or sorted(p.name for p in (root / "ru").iterdir() if p.is_dir())

def facts(t):
    return {
        "id": re.findall(r'\bid="([^"]+)"', t),
        "h2": len(re.findall(r"<h2\b", t)),
        "h3": len(re.findall(r"<h3\b", t)),
        "task": len(re.findall(r'class="task"', t)),
        "pre": len(re.findall(r"<pre\b", t)),
        "section": len(re.findall(r"<section\b", t)),
        "table": len(re.findall(r"<table\b", t)),
    }

bad = 0
for m in mods:
    uz = root / m / "index.html"; ru = root / "ru" / m / "index.html"
    if not ru.exists():
        print(f"✗ {m}: RU yo‘q"); bad += 1; continue
    a, b = facts(uz.read_text()), facts(ru.read_text())
    errs = []
    ia, ib = set(a.pop("id")) - {"langBtn"}, set(b.pop("id")) - {"langBtn"}
    if ia - ib: errs.append(f"RU da yo‘q id: {sorted(ia - ib)[:8]}")
    if ib - ia: errs.append(f"RU da ortiqcha id: {sorted(ib - ia)[:8]}")
    for k in a:
        if a[k] != b[k]: errs.append(f"{k}: uz={a[k]} ru={b[k]}")
    print(("✗ " if errs else "✓ ") + m, *errs, sep="\n   " if errs else " ")
    bad += bool(errs)
sys.exit(1 if bad else 0)
