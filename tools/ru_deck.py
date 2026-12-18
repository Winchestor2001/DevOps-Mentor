#!/usr/bin/env python3
"""Slayd deck (uz) -> rus tili varianti: matnni ajratish va tarjimani joyiga qoʻyish.

  python3 tools/ru_deck.py extract slaydlar/Git/git_dars01.html > /tmp/u.json
      -> [{"id": 0, "t": "<ichki HTML>"}, ...]  (tarjima qilinadigan birliklar)
  python3 tools/ru_deck.py apply slaydlar/Git/git_dars01.html tr.json
      -> slaydlar/Git/git_dars01_ru.html   (tr.json: {"0": "<tarjima>", ...}; yoʻq id — oʻzgarmaydi)

Birlik = blok ichidagi matn + inline teglar (b, i, span, code, kbd, a, ...). Tarjimada inline teglar
soni/tartibi va <code>/<kbd> mazmuni asl nusxadagidek boʻlishi shart (apply tekshiradi).
pre ichida faqat «# izoh» dumlari va <span class="uz"> birlik boʻladi (kod oʻzgarmaydi).
"""
import json, re, sys
from pathlib import Path

INLINE = {"b", "i", "em", "strong", "span", "code", "kbd", "a", "small", "sup", "sub", "br", "u", "mark", "s"}
VOID = {"meta", "link", "br", "img", "hr", "input", "col", "wbr"}
SKIP = {"script", "style"}
TOK = re.compile(r"(<!--.*?-->|<![^>]*>|</?[a-zA-Z][^>]*>)", re.S)
TAGNAME = re.compile(r"</?([a-zA-Z0-9]+)")
LETTER = re.compile(r"[A-Za-zʻʼ‘’А-Яа-яЁё]")


def units(src: str):
    """[(start, end, kind)] — kind: 'run' | 'cm' (pre izohi)."""
    out = []
    pos = 0
    stack = []  # ochiq teglar nomlari
    run_start = None  # joriy run boshi
    run_end = None
    toks = [(m.start(), m.end()) for m in TOK.finditer(src)]
    # matn bo'laklari + teglar ketma-ketligi
    seq = []
    last = 0
    for s, e in toks:
        if s > last:
            seq.append(("text", last, s))
        seq.append(("tag", s, e))
        last = e
    if last < len(src):
        seq.append(("text", last, len(src)))

    def flush():
        nonlocal run_start, run_end
        if run_start is not None:
            seg = src[run_start:run_end]
            if LETTER.search(re.sub(r"<[^>]+>", "", seg)):
                # chetdagi boʻsh joylarni qirqamiz
                a = run_start + (len(seg) - len(seg.lstrip()))
                b = run_end - (len(seg) - len(seg.rstrip()))
                out.append((a, b, "run"))
        run_start = run_end = None

    for kind, s, e in seq:
        if kind == "text":
            if any(t in SKIP for t in stack):
                continue
            if "pre" in stack:
                # pre: faqat izoh dumlari
                txt = src[s:e]
                for m in re.finditer(r"(?:(?<=\s)|^)#[ \t]+([^\n<]+)", txt):
                    if LETTER.search(m.group(1)):
                        out.append((s + m.start(1), s + m.end(1), "cm"))
                continue
            if run_start is None:
                run_start = s
            run_end = e
            continue
        tag = src[s:e]
        if tag.startswith("<!--") or tag.startswith("<!"):
            continue
        name = TAGNAME.match(tag).group(1).lower()
        closing = tag.startswith("</")
        selfclose = tag.endswith("/>") or name in VOID
        if "pre" in stack and name == "span" and not closing and 'class="uz"' in tag:
            # <span class="uz">…</span> pre ichida — birlik
            close = src.find("</span>", e)
            out.append((e, close, "run"))
            stack.append("span")
            continue
        if name in INLINE:
            if "pre" in stack or any(t in SKIP for t in stack):
                pass
            elif run_start is not None or True:
                if run_start is None and not closing:
                    run_start = s
                if run_start is not None:
                    run_end = e
        else:
            if "pre" not in stack:
                flush()
        if closing:
            for i in range(len(stack) - 1, -1, -1):
                if stack[i] == name:
                    del stack[i:]
                    break
        elif not selfclose:
            stack.append(name)
    flush()
    # run oxiri inline yopuvchi tegda tugasa ham, bosh teg yetim boʻlsa — tekshiruv apply da
    return sorted(out)


UZ = re.compile(r"[ʻʼ‘’]|\b(va|bilan|uchun|yo|qil\w*|bo\w*l\w*|qayta|kerak\w*|faqat|hech|keyin|oldin|ham|emas|ishlat\w*|dagi|ning|ni|da|dan|ga|lar|dars\w*|nima|qanday|bor|yoq|bir|har|oʻz\w*)\b", re.I)
COMMON = Path(__file__).with_name("ru_common.json")  # uz -> ru: qayta ishlatiladigan birliklar (apply oʻzi toʻldiradi)


def _mask(t: str):
    z = re.findall(r"<code>[\w.-]+\.zip</code>", t)
    return re.sub(r"<code>[\w.-]+\.zip</code>", "<code>@ZIP@</code>", t), z


def common_get(com, t):
    k, z = _mask(t)
    v = com.get(k)
    if v is None:
        return None
    for x in z:
        v = v.replace("<code>@ZIP@</code>", x, 1)
    return v


def inline_sig(s: str):
    return re.findall(r"</?[a-zA-Z0-9]+[^>]*>", s)


def protected(s: str):
    return re.findall(r"<(?:code|kbd)[^>]*>.*?</(?:code|kbd)>", s, re.S)


def main():
    cmd, deck = sys.argv[1], Path(sys.argv[2])
    src = deck.read_text(encoding="utf-8")
    us = units(src)
    com = json.loads(COMMON.read_text(encoding="utf-8")) if COMMON.exists() else {}
    if cmd == "list":  # ixcham: faqat tarjima kerak boʻlganlar, «id| matn»
        for i, (a, b, k) in enumerate(us):
            t = src[a:b]
            rest = re.sub(r"<(code|kbd)[^>]*>.*?</\1>|<[^>]+>|&\w+;", "", t, flags=re.S)
            if LETTER.search(rest) and t.strip() != "Fido-Biznes Academy" and common_get(com, t) is None:
                print(f"{i}| " + t.replace("\n", "\\n"))
        return
    if cmd == "extract":
        json.dump([{"id": i, "t": src[a:b]} for i, (a, b, k) in enumerate(us)], sys.stdout, ensure_ascii=False, indent=0)
        print()
        return
    raw = Path(sys.argv[3]).read_text(encoding="utf-8")
    if sys.argv[3].endswith(".json"):
        tr = json.loads(raw)
    else:  # matn format: har qatorda «id| tarjima» (qator ichida \\n = yangi qator)
        tr = {}
        for ln in raw.split("\n"):
            m = re.match(r"^(\d+)\|\s?(.*)$", ln)
            if m:
                tr[m.group(1)] = m.group(2).replace("\\n", "\n")
    res, last, bad = [], 0, 0
    for i, (a, b, k) in enumerate(us):
        res.append(src[last:a])
        old = src[a:b]
        new = tr.get(str(i))
        if new is None:
            new = common_get(com, old)
            if new is not None:
                new = "!" + new  # umumiy lugʻatdan — oldin tekshirilgan
        if new is None:
            res.append(old)
        else:
            force = new.startswith("!")  # «!» — tekshiruvni oʻtkazib yuborish (kod ichidagi oʻrinbosar, masalan fayl→файл)
            if force:
                new = new[1:].lstrip()
            if k == "run" and not force and (sorted(inline_sig(new)) != sorted(inline_sig(old)) or sorted(protected(new)) != sorted(protected(old))):
                print(f"✗ id {i}: inline teglar/code mos emas\n   asl: {old}\n   tr : {new}", file=sys.stderr)
                bad += 1
                res.append(old)
            else:
                res.append(new)
                tok = lambda t: set(x.rstrip(".") for x in re.findall(r"[A-Za-z]*\d[\w.]*", re.sub(r"<[^>]+>", " ", t)))
                miss = tok(old) - tok(new)
                if miss:
                    print(f"⚠ id {i}: tarjimada yoʻq: {sorted(miss)[:4]} — id ni tekshiring")
        last = b
    res.append(src[last:])
    out = "".join(res)
    if '<html lang="uz">' not in out:
        sys.exit('✗ <html lang="uz"> topilmadi — manba deck emasmi?')
    out = out.replace('<html lang="uz">', '<html lang="ru">', 1)
    if deck.stem.endswith("_ru"):
        sys.exit("✗ manba sifatida *_ru.html berilmaydi")
    dst = deck.with_name(deck.stem + "_ru.html")
    if bad:
        print(f"{bad} ta birlik rad etildi — {dst.name} yozilmadi", file=sys.stderr)
        sys.exit(1)
    dst.write_text(out, encoding="utf-8")
    for i, (a, b, k) in enumerate(us):  # oʻrganish: qisqa, kodsiz juftliklar
        if str(i) in tr and len(src[a:b]) < 220 and tr[str(i)] != src[a:b]:
            v = tr[str(i)]
            v = v[1:].lstrip() if v.startswith("!") else v
            com[_mask(src[a:b])[0]] = _mask(v)[0]
    COMMON.write_text(json.dumps(com, ensure_ascii=False, indent=0, sort_keys=True), encoding="utf-8")
    left = sum(1 for i in range(len(us)) if str(i) not in tr)
    for i, (a, b, k) in enumerate(us):  # tarjimasiz qolgan matnli birliklar
        t = src[a:b]
        rest = re.sub(r"<(code|kbd)[^>]*>.*?</\1>|<[^>]+>|&\w+;", "", t, flags=re.S)
        if str(i) not in tr and common_get(com, t) is None and LETTER.search(rest) and t.strip() != "Fido-Biznes Academy" and UZ.search(rest):
            print(f"⚠ tarjimasiz id {i}: {t[:90]}")
    print(f"✓ {dst} · {len(us)} birlik, tarjimasiz: {left}")


if __name__ == "__main__":
    main()
