/* Fido-Biznes Academy — slayd yordamchisi.
   1) har slaydga pastki qator (footer) va sahifa raqami qoʻyadi — slaydlar sonini qoʻlda yozish shart emas;
   2) pre.term ichida "$ " qatorlarni buyruq, "#" ni izoh sifatida boʻyaydi;
   3) lab topshiriqlariga «TEKSHIRISH» yorligʻini qoʻshadi;
   4) ?yozuv=cyrl boʻlsa — matnni kirill yozuviga oʻgiradi (kod, buyruq va KEEP_LATIN soʻzlariga tegmaydi);
   5) sigʻmagan slaydlarni qizil ramka bilan belgilaydi (build.mjs buni xato deb chiqaradi). */
document.addEventListener("DOMContentLoaded", function () {
  const params = new URLSearchParams(location.search);
  const CYRL = params.get("yozuv") === "cyrl";
  const RU = document.documentElement.lang === "ru"; // *_ru.html — rus tilidagi nusxa (tools/ru_deck.py)
  const body = document.body;
  const modul = body.dataset.modul || "";
  const dars = body.dataset.dars || "";
  const footText = body.dataset.foot || ["Fido-Biznes Academy", modul, dars && (RU ? "Урок " : "Dars ") + dars].filter(Boolean).join(" · ");

  // 1. footer
  const slides = [...document.querySelectorAll(".slide")];
  slides.forEach((s, i) => {
    if (s.classList.contains("cover")) return;
    const f = document.createElement("div");
    f.className = "foot";
    f.innerHTML = "<span></span><b></b>";
    f.firstChild.textContent = footText;
    f.lastChild.textContent = String(i + 1).padStart(2, "0");
    s.appendChild(f);
  });

  // 2. terminal
  const esc = (t) => t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
  // Dockerfile: <pre class="term df"> — qator boshidagi instruksiya va # izohlar
  document.querySelectorAll("pre.term.df").forEach((pre) => {
    const lines = pre.textContent.replace(/^\n/, "").replace(/\s+$/, "").split("\n");
    pre.innerHTML = lines.map((ln) => {
      if (/^\s*#/.test(ln)) return '<span class="cm">' + esc(ln) + "</span>";
      const m = ln.match(/^(\s*)([A-Z]{2,}(?= |$))(.*)$/);
      let out = m ? m[1] + '<span class="k">' + m[2] + "</span>" + esc(m[3]) : esc(ln);
      return out.replace(/(\s{2,}#.*)$/, '<span class="cm">$1</span>');
    }).join("\n");
  });
  // YAML (compose.yaml): <pre class="term yml"> — qator boshidagi "kalit:" va # izohlar
  document.querySelectorAll("pre.term.yml").forEach((pre) => {
    const lines = pre.textContent.replace(/^\n/, "").replace(/\s+$/, "").split("\n");
    pre.innerHTML = lines.map((ln) => {
      if (/^\s*#/.test(ln)) return '<span class="cm">' + esc(ln) + "</span>";
      let cm = "";
      const c = ln.match(/^(.*?)(\s{2,}#.*)$/);
      if (c) { ln = c[1]; cm = '<span class="cm">' + esc(c[2]) + "</span>"; }
      const m = ln.match(/^(\s*(?:- )?)([\w.-]+)(:)(.*)$/);
      return (m ? esc(m[1]) + '<span class="k">' + esc(m[2]) + "</span>" + m[3] + esc(m[4]) : esc(ln)) + cm;
    }).join("\n");
  });
  document.querySelectorAll("pre.term:not(.raw):not(.df):not(.yml)").forEach((pre) => {
    if (pre.querySelector("span")) return; // qoʻlda belgilangan
    const lines = pre.textContent.replace(/^\n/, "").replace(/\s+$/, "").split("\n");
    pre.innerHTML = lines.map((ln) => {
      let m;
      if ((m = ln.match(/^(\s*)\$ (.*)$/))) {
        let cmd = m[2], cm = "";
        const c = cmd.match(/^(.*?)(\s{2,}#.*)$/);
        if (c) { cmd = c[1]; cm = c[2]; }
        return m[1] + '<span class="pr">$</span> <span class="cmd">' + esc(cmd) + "</span>" + (cm ? '<span class="cm">' + esc(cm) + "</span>" : "");
      }
      if (/^\s*#/.test(ln)) return '<span class="cm">' + esc(ln) + "</span>";
      return esc(ln);
    }).join("\n");
  });

  // 3. lab topshirigʻi
  document.querySelectorAll(".task .chk").forEach((c) => c.insertBefore(document.createTextNode(RU ? "ПРОВЕРКА " : CYRL ? "ТЕКШИРИШ " : "TEKSHIRISH "), c.firstChild));

  // 4. kirill
  if (CYRL) {
    document.documentElement.lang = "uz-Cyrl";
    const keep = new Set((window.KEEP_LATIN || []).map((w) => w.toLowerCase()));
    const SKIP = "code,pre,kbd,script,style,.lat,.chk,.foot b,.err .bad,.err .good";
    const walker = document.createTreeWalker(body, NodeFilter.SHOW_TEXT);
    const nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);
    nodes.forEach((n) => {
      if (n.parentElement.closest(SKIP) && !n.parentElement.closest(".uz")) return; // .uz — kod bloki ichidagi oʻzbekcha matn
      n.textContent = window.uzCyrl(n.textContent, keep);
    });
    document.title = window.uzCyrl(document.title, keep);
  }

  // 5. sigʻmaganlar
  const bad = [];
  const check = () => {
    slides.forEach((s, i) => {
      const limit = s.getBoundingClientRect().bottom - (s.classList.contains("cover") ? 0 : 40);
      let over = s.scrollHeight > s.clientHeight + 1 || s.scrollWidth > s.clientWidth + 1;
      s.querySelectorAll(":scope > :not(.foot):not(.points)").forEach((el) => {
        if (el.getBoundingClientRect().bottom > limit + 1) over = true;
      });
      if (over) { s.classList.add("overflow"); bad.push(i + 1); }
    });
    body.dataset.overflow = bad.join(",");
    body.dataset.ready = "1";
  };
  (document.fonts ? document.fonts.ready : Promise.resolve()).then(check);
});

/* Oʻzbek lotin → kirill. keep — oʻzgarmaydigan soʻzlar (kichik harfda). */
window.uzCyrl = function (text, keep) {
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
