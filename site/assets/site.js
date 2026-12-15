/* Fido-Biznes Academy — o'quv sayti yordamchisi (build vositasiz, bog'liqliksiz).
   1) jadvallarni gorizontal aylantiriladigan o'ramga soladi;
   2) pre.term: "$ " — buyruq, "# " — izoh; «Nusxa» tugmasi faqat buyruqlarni nusxalaydi;
   3) mundarija (sidebar) va bosh sahifadagi xarita .sec elementlaridan quriladi; scrollspy + o'qish chizig'i;
   4) mentor rejimi: bo'limlarni belgilash, «faqat tanlanganlar», localStorage. */
(function () {
  const $ = (s, r) => (r || document).querySelector(s);
  const $$ = (s, r) => [...(r || document).querySelectorAll(s)];
  const body = document.body;
  const KEY = "fba-" + (body.dataset.modul || "modul");
  const store = {
    get(k, d) { try { return JSON.parse(localStorage.getItem(KEY + ":" + k)) ?? d; } catch (e) { return d; } },
    set(k, v) { try { localStorage.setItem(KEY + ":" + k, JSON.stringify(v)); } catch (e) { /* private rejim */ } },
  };
  const esc = (t) => t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

  // 1. jadvallar
  $$("table.tbl").forEach((t) => {
    if (t.parentElement.classList.contains("tw")) return;
    const w = document.createElement("div");
    w.className = "tw";
    t.replaceWith(w);
    w.appendChild(t);
  });

  // 2. terminal
  $$("pre.term:not(.raw)").forEach((pre) => {
    const lines = pre.textContent.replace(/^\n/, "").replace(/\s+$/, "").split("\n");
    const cmds = [];
    pre.innerHTML = lines.map((ln) => {
      let m;
      if ((m = ln.match(/^(\s*)\$ (.*)$/))) {
        let cmd = m[2], cm = "";
        const c = cmd.match(/^(.*?)(\s{2,}#.*)$/);
        if (c) { cmd = c[1]; cm = c[2]; }
        cmds.push(cmd);
        return m[1] + '<span class="pr">$</span> <span class="cmd">' + esc(cmd) + "</span>" + (cm ? '<span class="cm">' + esc(cm) + "</span>" : "");
      }
      if (/^\s*#/.test(ln)) return '<span class="cm">' + esc(ln) + "</span>";
      return esc(ln);
    }).join("\n");
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "cp";
    btn.textContent = "Nusxa";
    btn.addEventListener("click", () => {
      const text = cmds.length ? cmds.join("\n") : lines.join("\n");
      (navigator.clipboard ? navigator.clipboard.writeText(text) : Promise.reject()).then(
        () => { btn.textContent = "✓ Nusxalandi"; setTimeout(() => (btn.textContent = "Nusxa"), 1400); },
        () => { btn.textContent = "Nusxalab bo‘lmadi"; setTimeout(() => (btn.textContent = "Nusxa"), 1400); });
    });
    pre.appendChild(btn);
  });

  // 2b. termin tooltip: har bo'limda atamaning birinchi uchrashuvi (assets/glossary.js)
  (function () {
    const G = window.FBA_GLOSSARY;
    if (!G) return;
    const list = (G.common || []).concat(G[body.dataset.modul] || []);
    const forms = new Map(); // shakl -> {d, from}
    list.forEach((e) => [e.k].concat(e.a || []).forEach((f) => forms.set(f, { d: e.d, from: e.from || 1 })));
    if (!forms.size) return;
    const reEsc = (t) => t.replace(/[.*+?^${}()|[\]\\\/-]/g, "\\$&");
    const keys = [...forms.keys()].sort((a, b) => b.length - a.length);
    const re = new RegExp("(^|[^\\w/~^.\\-])(" + keys.map(reEsc).join("|") + ")(?![\\w/~^\\-]|\\.\\w)", "g");
    const SKIP = "pre,h1,h2,h3,h4,h5,h6,a,button,label,script,style,summary,details:not([open]),.sec-head,.later,.cp,.tip,table.tbl th";
    const mk = (tag, text, d) => {
      const el = document.createElement(tag);
      el.className = "tip";
      el.tabIndex = 0;
      el.dataset.tip = d;
      el.textContent = text;
      const sr = document.createElement("span");
      sr.className = "sr";
      sr.textContent = " (" + d + ")";
      el.appendChild(sr);
      return el;
    };
    $$(".sec[id]").forEach((sec, idx) => {
      const n = idx + 1, seen = new Set();
      const w = document.createTreeWalker(sec, NodeFilter.SHOW_TEXT, {
        acceptNode: (t) => (t.parentElement.closest(SKIP) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT),
      });
      const nodes = [];
      while (w.nextNode()) nodes.push(w.currentNode);
      nodes.forEach((t) => {
        const txt = t.nodeValue, par = t.parentElement;
        if (par.tagName === "CODE") { // <code> ichida faqat to'liq mos atama
          const f = forms.get(txt.trim());
          if (f && f.from <= n && !seen.has(f.d) && par.childNodes.length === 1) {
            seen.add(f.d);
            par.replaceWith(mk("code", txt, f.d));
          }
          return;
        }
        let last = 0, m, frag = null;
        re.lastIndex = 0;
        while ((m = re.exec(txt))) {
          const f = forms.get(m[2]);
          if (f.from > n || seen.has(f.d)) continue;
          seen.add(f.d);
          frag = frag || document.createDocumentFragment();
          const start = m.index + m[1].length;
          frag.appendChild(document.createTextNode(txt.slice(last, start)));
          frag.appendChild(mk("span", m[2], f.d));
          last = start + m[2].length;
        }
        if (frag) { frag.appendChild(document.createTextNode(txt.slice(last))); t.replaceWith(frag); }
      });
    });
    // bitta suzuvchi tooltip-quti: hover / focus / tap
    const box = document.createElement("div");
    box.id = "tipbox";
    box.setAttribute("role", "tooltip");
    box.setAttribute("aria-hidden", "true"); // ekran o'quvchi uchun izoh .sr ichida
    document.body.appendChild(box);
    let cur = null, shownAt = 0;
    const hide = () => { box.classList.remove("on"); cur = null; };
    const show = (t) => {
      if (cur === t) return;
      cur = t;
      shownAt = Date.now();
      box.textContent = t.dataset.tip;
      box.style.left = "0px"; box.style.top = "0px";
      box.classList.add("on");
      const r = t.getClientRects()[0] || t.getBoundingClientRect(), bw = box.offsetWidth, bh = box.offsetHeight;
      const below = r.top < bh + 70 && innerHeight - r.bottom > bh + 16;
      const left = Math.max(8, Math.min(r.left + r.width / 2 - bw / 2, innerWidth - bw - 8));
      box.classList.toggle("below", below);
      box.style.left = left + "px";
      box.style.top = (below ? r.bottom + 8 : Math.max(8, r.top - bh - 8)) + "px";
      box.style.setProperty("--ax", Math.round(Math.min(bw - 14, Math.max(14, r.left + r.width / 2 - left))) + "px");
    };
    const tipOf = (e) => (e.target.closest ? e.target.closest(".tip") : null);
    document.addEventListener("mouseover", (e) => { const t = tipOf(e); if (t) show(t); else if (cur) hide(); });
    document.addEventListener("mouseleave", hide);
    document.addEventListener("focusin", (e) => { const t = tipOf(e); if (t) show(t); });
    document.addEventListener("focusout", hide);
    document.addEventListener("click", (e) => {
      const t = tipOf(e);
      if (!t) return hide();
      if (cur === t && Date.now() - shownAt > 350) hide(); else show(t); // sensorli: 2-tap yopadi
    });
    document.addEventListener("keydown", (e) => { if (e.key === "Escape") hide(); });
    let y0 = scrollY;
    addEventListener("scroll", () => { if (Math.abs(scrollY - y0) > 12) { hide(); y0 = scrollY; } }, { passive: true });
    addEventListener("resize", hide);
  })();

  // 3. mundarija va xarita
  const secs = $$(".sec[id]");
  const toc = $("#toc");
  const map = $("#map");
  secs.forEach((s) => {
    const n = s.dataset.n || "", title = $("h2", s).textContent;
    if (toc) {
      const li = document.createElement("li");
      li.dataset.id = s.id;
      li.innerHTML = '<a href="#' + s.id + '"><i>' + n + "</i><span></span></a>";
      $("span", li).textContent = title;
      toc.appendChild(li);
    }
    if (map) {
      const a = document.createElement("a");
      a.href = "#" + s.id;
      a.dataset.n = n;
      a.innerHTML = "<b></b><span></span>";
      $("b", a).textContent = title;
      $("span", a).textContent = s.dataset.sum || "";
      map.appendChild(a);
    }
  });
  const links = toc ? $$("a", toc) : [];
  const setActive = (id) => links.forEach((a) => a.classList.toggle("act", a.getAttribute("href") === "#" + id));
  if ("IntersectionObserver" in window) {
    const io = new IntersectionObserver((es) => {
      es.forEach((e) => { if (e.isIntersecting) setActive(e.target.id); });
    }, { rootMargin: "-80px 0px -65% 0px" });
    secs.forEach((s) => io.observe(s));
  }
  const bar = $(".progress");
  const onScroll = () => {
    const h = document.documentElement;
    const p = h.scrollTop / Math.max(1, h.scrollHeight - h.clientHeight);
    if (bar) bar.style.width = Math.min(100, p * 100) + "%";
  };
  addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  // mobil menyu
  const burger = $("#burger");
  if (burger) burger.addEventListener("click", () => body.classList.toggle("nav"));
  if (toc) toc.addEventListener("click", (e) => { if (e.target.closest("a")) body.classList.remove("nav"); });

  // 4. mentor rejimi
  let picks = new Set(store.get("picks", []));
  const mBtn = $("#mentorBtn"), onlyBtn = $("#onlyBtn"), clrBtn = $("#clrBtn"), allBtn = $("#allBtn"), note = $("#mnote");
  const paint = () => {
    secs.forEach((s) => s.classList.toggle("picked", picks.has(s.id)));
    $$("li", toc || document.createElement("ul")).forEach((li) => li.classList.toggle("picked", picks.has(li.dataset.id)));
    $$(".pick input").forEach((i) => (i.checked = picks.has(i.closest(".sec").id)));
    if (note) note.textContent = picks.size ? "Tanlangan: " + picks.size + " / " + secs.length : "Hech narsa tanlanmagan — bo‘lim sarlavhasidagi katakchani belgilang.";
    store.set("picks", [...picks]);
  };
  secs.forEach((s) => {
    const head = $(".sec-head", s) || s;
    const lab = document.createElement("label");
    lab.className = "pick";
    lab.innerHTML = '<input type="checkbox"> <span>Bugun o‘tiladi</span>';
    $("input", lab).addEventListener("change", (e) => { e.target.checked ? picks.add(s.id) : picks.delete(s.id); paint(); });
    head.appendChild(lab);
  });
  const setMentor = (on) => {
    body.classList.toggle("mentor", on);
    if (mBtn) mBtn.classList.toggle("on", on);
    if (!on) setOnly(false);
    store.set("mentor", on);
  };
  const setOnly = (on) => {
    body.classList.toggle("only", on);
    if (onlyBtn) onlyBtn.classList.toggle("on", on);
    store.set("only", on);
  };
  if (mBtn) mBtn.addEventListener("click", () => setMentor(!body.classList.contains("mentor")));
  if (onlyBtn) onlyBtn.addEventListener("click", () => setOnly(!body.classList.contains("only")));
  if (clrBtn) clrBtn.addEventListener("click", () => { picks = new Set(); paint(); });
  if (allBtn) allBtn.addEventListener("click", () => { picks = new Set(secs.map((s) => s.id)); paint(); });
  paint();
  setMentor(store.get("mentor", false));
  if (store.get("mentor", false)) setOnly(store.get("only", false) && picks.size > 0);
  if (location.hash) { const t = document.getElementById(location.hash.slice(1)); if (t) setTimeout(() => t.scrollIntoView(), 50); }
})();
