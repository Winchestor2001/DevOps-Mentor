#!/usr/bin/env python3
"""Modul ketma-ketligini tekshirish: buyruq o'z darsidan OLDIN ishlatilganmi?

Ishlatish:
  python3 tools/ketma_ketlik.py tools/maps/docker.tsv DevOps-UZB/Docker/latn/docker_dars*_latn.pdf

Xarita (TSV): har qatorda  <regex>\t<dars raqami>\t<izoh>
  dars raqami — modul ichidagi raqam (docker_dars05 -> 5).
  '#' bilan boshlangan qatorlar — izoh.

Natija: har bir buzilish uchun  dars/slayd, token, qaysi darsda o'rgatilishi.
Exit code 1 — buzilish topilsa (CI yoki build skriptida ishlatish mumkin).
"""
import re
import subprocess
import sys
from pathlib import Path


def load_map(path):
    rules = []
    for ln in Path(path).read_text(encoding="utf-8").splitlines():
        if not ln.strip() or ln.lstrip().startswith("#"):
            continue
        parts = ln.split("\t")
        rules.append((re.compile(parts[0]), int(parts[1]), parts[2] if len(parts) > 2 else ""))
    return rules


def lesson_no(pdf):
    m = re.search(r"dars(\d+)", Path(pdf).name)
    return int(m.group(1)) if m else 0


def pages(pdf):
    out = subprocess.run(["pdftotext", "-layout", str(pdf), "-"],
                         capture_output=True, text=True, check=True).stdout
    return out.split("\f")


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(2)
    rules = load_map(sys.argv[1])
    bad = 0
    for pdf in sorted(sys.argv[2:], key=lesson_no):
        n = lesson_no(pdf)
        for i, text in enumerate(pages(pdf), 1):
            # «Keyingi dars:» qatori — ataylab teaser, tekshirilmaydi
            # (kirill variantda: «Кейинги дарс»)
            text = "\n".join(l for l in text.splitlines() if "Keyingi dars" not in l and "Кейинги дарс" not in l)
            for rx, intro, note in rules:
                if intro > n and rx.search(text):
                    bad += 1
                    print(f"Dars {n:02d} · slayd {i:02d}: «{rx.pattern}» — Dars {intro} da o'rgatiladi {note}")
    print(f"\nJami: {bad} ta oldinga sakrash" if bad else "✓ Ketma-ketlik buzilmagan")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
