#!/usr/bin/env python3
"""site/assets/keep-latin.js ni qayta yigʻadi: kirill rejimida lotincha qoladigan soʻzlar.
Manbalar: (1) slaydlar/_theme/keep-latin.js (kirill PDF lardan), (2) site/*/index.html dagi <code>/<kbd>/<pre> tokenlari,
(3) EXTRA (qoʻlda), minus REMOVE (oʻzbekcha soʻz — kirillga oʻtadi). Ishlatish: python3 -I tools/site_keep.py"""
import json, re, sys
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# qoʻlda: asl ro'yxatda yoʻq, lekin lotincha qolishi kerak atamalar
EXTRA = set("""
fido biznes academy hex hook linter parser vendor manifest packer kafka drift idempotent headless replica taint toleration
stateless stateful inbound outbound listener rolling reclaim encrypt deadlock metrics render edge aes sla tier delivery integration
fabric reporter play overview subscription large
compute elastic infrastructure management machine software testing based agreement assessment factor indicator initiative language
objective point relational research area
applicationset architected architectures background workspaces idempotency ipc kubeconfig location maintenance oac protect replace
restrictions subject tool ce cost crd cfr etcd execution ecs hoc c
router explorer fedora hardware foundation excellence operational optimization responsibility general initialize invite join poll rate
retired visualize well who dead guest board assignment letter
bsl eip eks iso kms mpl minio mysql nlb poddisruptionbudget sni sso tb tstp usd uts gvisor
""".split())
# oʻzbekcha (yoki qoʻshimcha) soʻzlar: kod ichida uchrasa ham prozada kirill boʻlsin
REMOVE = set("""
modul da ga ni dan lar ning si ka qa ki ham bob dars host
salom ali valiyev dilnoza karimova sardor aziz bexruz sayfiddinov
va bilan har emas nima xato qaysi bor ishga dagi siz ta mumkin huquqlar nega yerda tayyor egasi guruh yozish muhit konflikt
yozuv papkasi daqiqa hajm standart hamkasb kamida matni havolalar hozircha hujjat misollar bayt jami manzili holatida hisoblash
tartibida konfiguratsiya yozavering ulanib boshlanadi mahsulot vazifalar katalog yaratilmaydi tushmadi berdi mijozlar kutilmoqda
yangilandi summasini fayl kerak skript papka
yangi konteyner buyruq kod nom nomi kalit servis eski natija versiya javob loyiha resurs vaqt qiymat qisqa sozlama hisob matn
shablon muallif hodisa amal javoblar argumentlar opsiyalar ismingiz tavsif yoq
bu teg parol manzil deb ha ism tur li mi ini ad ere
ilova qoida qoidalar metrika metrikalar muammo sabab bir shu hamma reja ishlatish xavfsizlik yoziladi ketdi ruxsat yerdan treys autentifikatsiya
yuqori daq daraja yadro oddiy foydalanuvchi paket hammasi uchun qabul
""".split())

class H(HTMLParser):
    """strong — inline <code>/<kbd> va pre dagi «$ » buyruq qatorlari; weak — pre natija qatorlari."""
    def __init__(s):
        super().__init__(); s.stack = []; s.strong = []; s.weak = []; s.raw = 0
    def handle_starttag(s, t, a):
        if t in ("code", "kbd", "pre"):
            s.stack.append(t)
            if t == "pre" and "raw" in (dict(a).get("class") or "").split(): s.raw += 1
    def handle_endtag(s, t):
        if t == "pre" and s.raw and "pre" in s.stack: s.raw -= 1
        if t in s.stack:
            while s.stack and s.stack.pop() != t: pass
    def handle_data(s, d):
        if not s.stack: return
        if "pre" in s.stack:
            for ln in d.split("\n"):
                ln = re.sub(r"(^|\s)#.*$", "", ln)
                if re.match(r"\s*\$ ", ln):
                    s.strong.append(re.sub(r"\"[^\"]*\"|'[^']*'", " ", ln))
                elif not s.raw:
                    s.weak.append(ln)
        else:
            s.strong.append(d)

def main():
    src = (ROOT / "slaydlar/_theme/keep-latin.js").read_text(encoding="utf-8")
    deck = set(json.loads(src[src.index("["):src.rindex("]") + 1]))
    strong, weak = set(), set()
    for p in sorted((ROOT / "site").glob("*/index.html")):
        h = H(); h.feed(p.read_text(encoding="utf-8"))
        strong |= {w.lower() for w in re.findall(r"[A-Za-z]{2,}", " ".join(h.strong))}
        weak |= {w.lower() for w in re.findall(r"[A-Za-z]{3,}", " ".join(h.weak))}
    # glossary: faqat bitta tokenli, bosh harf/raqam/defis bor shakllar (HEAD, SHA-1, CI) — oʻzbekcha atamalar (papka, modul) emas
    g = (ROOT / "site/assets/glossary.js").read_text(encoding="utf-8")
    gl = set()
    for f in re.findall(r'(?:\bk|\ba):\s*(?:"([^"]+)"|\[([^\]]*)\])', g):
        for x in ([f[0]] if f[0] else re.findall(r'"([^"]+)"', f[1])):
            if re.fullmatch(r"[A-Za-z0-9.\-]+", x) and re.search(r"[A-Z0-9\-]", x):
                gl |= {w.lower() for w in re.findall(r"[A-Za-z]{2,}", x)}
    strong |= gl
    # glossary izohlaridagi inglizcha ochilmalar: ketma-ket bosh harfli 2+ soʻz (Key Performance Indicator)
    for d in re.findall(r'\bd:\s*"((?:[^"\\]|\\.)*)"', g):
        for run in re.findall(r"\b[A-Z][a-z]+(?:[ -][A-Z][a-z]+)+\b", d):
            strong |= {w.lower() for w in re.findall(r"[A-Za-z]{2,}", run)}
    harvested = strong | weak
    words = sorted((deck | harvested | EXTRA) - REMOVE)
    (ROOT / "site/assets/keep-latin.js").write_text(
        "/* Kirill rejimida lotincha qoladigan soʻzlar. Avtomatik: python3 -I tools/site_keep.py (qoʻlda tahrir qilmang — EXTRA/REMOVE skriptda). */\n"
        "window.KEEP_LATIN = " + json.dumps(words) + ";\n", encoding="utf-8")
    print(len(deck), "deck +", len(harvested), "kod tokenlari →", len(words))

if __name__ == "__main__":
    main()
