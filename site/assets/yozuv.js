/* Fido-Biznes Academy — saytda lotin ⇄ kirill (brauzerda, qayta yuklamasdan).
   Manba matn lotinda qoladi; kirillda text node lar uzCyrl bilan oʻgiriladi (original saqlanadi → «Lotin» ga qaytish).
   Tegilmaydi: code, kbd, pre (pre.term ichida faqat .cm izoh), .lat, KEEP_LATIN va glossary atamalari.
   uzCyrl — slaydlar/_theme/deck.js dagi bilan bir xil (qoida oʻzgarsa — ikkalasini yangilang). */
(function () {
  const STORE = "fba:yozuv";
  const root = document.documentElement;
  const get = () => { try { return localStorage.getItem(STORE); } catch (e) { return null; } };
  const put = (v) => { try { localStorage.setItem(STORE, v); } catch (e) { /* private rejim */ } };

    const uzCyrl = function (text, keep) {
    const map = { a:"а",b:"б",d:"д",e:"е",f:"ф",g:"г",h:"ҳ",i:"и",j:"ж",k:"к",l:"л",m:"м",n:"н",o:"о",p:"п",q:"қ",r:"р",s:"с",t:"т",u:"у",v:"в",x:"х",y:"й",z:"з",c:"ц",w:"в" };
    const vowels = "aeiouAEIOUўЎ";
    const up = (s) => s.toUpperCase();
    const conv = (w) => {
      let out = "";
      for (let i = 0; i < w.length; i++) {
        const ch = w[i], lo = ch.toLowerCase(), isUp = ch !== lo;
        const nx = w[i + 1] || "", nlo = nx.toLowerCase();
        const allUp = isUp && nx && nx === nx.toUpperCase() && nx !== nlo;
        const put = (c, two) => { out += isUp ? (two && !allUp ? c[0].toUpperCase() + c.slice(1) : up(c)) : c; };
        if ((lo === "o" || lo === "g") && /[ʻ‘'`]/.test(nx)) { put(lo === "o" ? "ў" : "ғ"); i++; continue; }
        if (lo === "s" && nlo === "h") { put("ш"); i++; continue; }
        if (lo === "c" && nlo === "h") { put("ч"); i++; continue; }
        if (lo === "y" && nlo === "e" && /[aeiou]/i.test(w[i - 1] || "")) { put("й"); continue; } // konveyer → конвейер (unli + ye)
        if (lo === "y" && "oaue".includes(nlo) && nlo && !/[ʻ‘'`]/.test(w[i + 2] || "")) {
          put({ o: "ё", a: "я", u: "ю", e: "е" }[nlo]); i++; continue;
        }
        if (lo === "e") { const prev = w[i - 1]; put(!prev || vowels.includes(prev) ? "э" : "е"); continue; }
        if (ch === "ʼ" || ch === "’") { out += "ъ"; continue; }
        if (map[lo]) { put(map[lo]); continue; }
        out += ch;
      }
      return out;
    };
    // lookbehind/lookahead: raqam yoki harf ichidagi harflar (4f2a9c1e, v1.0) alohida soʻz boʻlib ketmasin
    return text.replace(/(?<![\w])[A-Za-z][A-Za-zʻʼ‘’'`]*(?![\w])/g, (w) => {
      const bare = w.replace(/[ʻʼ‘’'`]+$/, "");
      if (keep && keep.has(bare.toLowerCase())) return w;
      return conv(w);
    });
  };

  // keep: KEEP_LATIN (tools/site_keep.py yigʻadi)
  const keep = new Set((window.KEEP_LATIN || []).map((w) => w.toLowerCase()));
  // Lotincha atama + oʻzbekcha qoʻshimcha, yopishib yozilgan (commitdan): atama lotinda, qoʻshimcha kirillda — commit’дан
  const SUF = /^(?:lar|ni|ning|ga|da|dan|ka|qa|ki|si|i|imiz|ingiz|dagi|gacha|ligi|lik|li|siz|ing|ini|ib|ish|lash|ladi|ida|dek|day|cha|chi|gina|mi)+$/;
  // yoʻl/domen boʻlaklariga (/etc/cron.d, example.com) tegilmaydi
  const WORD = /(?<![\w/]|\w\.)[A-Za-z][A-Za-zʻʼ‘’'`]*(?![\w/]|\.\w)/g;
  const convWord = (w) => {
    const lo = w.toLowerCase();
    if (keep.has(lo)) return w;
    for (let i = w.length - 1; i >= 3; i--) {
      const suf = lo.slice(i).replace(/^[’‘'ʼ]/, "");
      if (suf && keep.has(lo.slice(0, i)) && SUF.test(suf)) return w.slice(0, i) + "’" + uzCyrl(w.slice(i).replace(/^[’‘'ʼ]/, ""), keep);
    }
    return uzCyrl(w, keep);
  };
  const conv = (s) => s.replace(WORD, convWord);

  const SKIP = "code,kbd,script,style,textarea,.lat";
  const ATTRS = ["data-title", "data-sum", "data-tip", "title", "aria-label", "placeholder"];
  const origText = new Map(); // text node -> original
  const origAttr = new Map(); // element -> {attr: original}
  let on = false, mo = null;

  const skipNode = (n) => {
    const p = n.parentElement;
    if (!p) return true;
    if (p.closest(".tip .sr")) return false; // code.tip ichidagi izoh (ekran oʻquvchi uchun) — oʻzbekcha matn
    if (p.closest(SKIP)) return true;
    const pre = p.closest("pre");
    return !!pre && !p.closest(".cm, .cp"); // pre: faqat .cm (oʻzbekcha izoh) va «Nusxa» tugmasi
  };
  const doText = (n) => {
    if (skipNode(n)) return;
    const o = origText.has(n) ? origText.get(n) : n.nodeValue;
    const c = conv(o);
    if (c !== o) { origText.set(n, o); n.nodeValue = c; }
  };
  const doAttrs = (el) => {
    if (el.closest && el.closest(SKIP) && !el.classList.contains("tip")) return; // code.tip: data-tip oʻgiriladi
    ATTRS.forEach((a) => {
      if (!el.hasAttribute(a)) return;
      const rec = origAttr.get(el) || {};
      const o = a in rec ? rec[a] : el.getAttribute(a);
      const c = conv(o);
      if (c !== o) { rec[a] = o; origAttr.set(el, rec); el.setAttribute(a, c); }
    });
  };
  const walk = (node) => {
    if (node.nodeType === 3) return doText(node);
    if (node.nodeType !== 1) return;
    if (node.closest && node.closest("script,style")) return;
    doAttrs(node);
    node.querySelectorAll("*").forEach((el) => { if (!el.closest("script,style")) doAttrs(el); });
    const w = document.createTreeWalker(node, NodeFilter.SHOW_TEXT);
    const list = [];
    while (w.nextNode()) list.push(w.currentNode);
    list.forEach(doText);
  };
  let origTitle = null;
  const setTitle = (cyr) => {
    if (cyr) { if (origTitle === null) origTitle = document.title; document.title = conv(origTitle); }
    else if (origTitle !== null) { document.title = origTitle; origTitle = null; }
  };

  const btn = document.createElement("button");
  btn.type = "button";
  btn.className = "btn lat";
  btn.id = "yozuvBtn";
  const paintBtn = () => {
    btn.textContent = on ? "Lotin" : "Кирилл";
    btn.setAttribute("aria-label", on ? "Lotin yozuviga oʻtish" : "Кирилл ёзувига ўтиш");
    btn.setAttribute("aria-pressed", on ? "true" : "false");
  };

  const apply = (cyr, save) => {
    if (cyr === on && save) return;
    on = cyr;
    if (cyr) {
      root.lang = "uz-Cyrl";
      walk(document.body);
      setTitle(true);
      mo = new MutationObserver((ms) => ms.forEach((m) => m.addedNodes.forEach((n) => { if (!(n.id === "yozuvBtn")) walk(n); })));
      mo.observe(document.body, { childList: true, subtree: true });
    } else {
      if (mo) { mo.disconnect(); mo = null; }
      root.lang = "uz";
      origText.forEach((o, n) => { if (n.isConnected) n.nodeValue = o; });
      origAttr.forEach((rec, el) => Object.keys(rec).forEach((a) => el.setAttribute(a, rec[a])));
      origText.clear(); origAttr.clear();
      setTitle(false);
    }
    root.classList.toggle("cyr", cyr);
    paintBtn();
    if (save) put(cyr ? "cyrl" : "latn");
  };
  btn.addEventListener("click", () => apply(!on, true));

  const top = document.querySelector("header.top");
  if (top) {
    const ref = top.querySelector("#mentorBtn");
    ref ? top.insertBefore(btn, ref) : top.appendChild(btn);
  }
  const q = new URLSearchParams(location.search).get("yozuv");
  const want = q === "cyrl" ? true : q === "latn" ? false : get() === "cyrl";
  paintBtn();
  try { if (want) apply(true, false); } finally { root.classList.remove("yz-wait"); }
})();
