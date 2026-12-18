#!/usr/bin/env node
// HTML slaydlar → PDF (latn + cyrl).
//
//   node build.mjs                         # hamma deck lar
//   node build.mjs Docker                  # bitta modul
//   node build.mjs Docker/docker_dars01.html
//   node build.mjs Docker --tekshir        # faqat sigʻmagan slaydlarni tekshirish, PDF yozmaydi
//   node build.mjs Docker --faqat-latn
//   node build.mjs Docker --ru             # uz (latn+cyrl) + rus nusxalar (<nom>_ru.html → ru/<nom>_ru.pdf)
//   node build.mjs Docker --faqat-ru       # faqat *_ru.html
//
// Natija: slaydlar/<Modul>/<nom>.html → DevOps-UZB/<Modul>/latn/<nom>_latn.pdf va cyrl/<nom>_cyrl.pdf
//         slaydlar/<nom>.html        → DevOps-UZB/<nom>_latn.pdf (modulsiz deck, masalan devops_intro)
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, statSync } from "node:fs";
import { basename, dirname, join, relative, resolve } from "node:path";
import { tmpdir } from "node:os";
import { fileURLToPath, pathToFileURL } from "node:url";

const ROOT = dirname(fileURLToPath(import.meta.url));
const OUT = process.env.SLAYD_OUT ? resolve(process.env.SLAYD_OUT) : resolve(ROOT, "../DevOps-UZB");
const CHROME = process.env.CHROME || "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const args = process.argv.slice(2);
const flags = new Set(args.filter((a) => a.startsWith("--")));
const targets = args.filter((a) => !a.startsWith("--"));

const walk = (d) => readdirSync(d).flatMap((f) => {
  if (f.startsWith("_") || f.startsWith(".")) return [];
  const p = join(d, f);
  return statSync(p).isDirectory() ? walk(p) : p.endsWith(".html") ? [p] : [];
});
const decks = (targets.length ? targets : ["."]).flatMap((t) => {
  const p = resolve(ROOT, t);
  return statSync(p).isDirectory() ? walk(p) : [p];
}).filter((d) => {
  const ru = d.endsWith("_ru.html");
  return flags.has("--faqat-ru") ? ru : flags.has("--ru") ? true : !ru;
}).sort();

const profile = mkdtempSync(join(tmpdir(), "slayd-chrome-"));
const chrome = (extra, url) => execFileSync(CHROME, [
  "--headless=new", "--disable-gpu", "--no-first-run", "--hide-scrollbars",
  `--user-data-dir=${profile}`, "--virtual-time-budget=15000", "--run-all-compositor-stages-before-draw",
  ...extra, url,
], { encoding: "utf8", maxBuffer: 1 << 28, stdio: ["ignore", "pipe", "ignore"] });

let failed = 0;
for (const deck of decks) {
  const rel = relative(ROOT, deck);
  const name = basename(deck, ".html");
  const modul = dirname(rel) === "." ? "" : dirname(rel);
  const yozuvlar = name.endsWith("_ru") ? ["ru"] : flags.has("--faqat-latn") ? ["latn"] : ["latn", "cyrl"];
  for (const y of yozuvlar) {
    const url = pathToFileURL(deck).href + (y === "cyrl" ? "?yozuv=cyrl" : "");
    const dom = chrome(["--dump-dom"], url);
    const ready = /data-ready="1"/.test(dom);
    const over = (dom.match(/data-overflow="([^"]*)"/) || [])[1] || "";
    const n = (dom.match(/<section[^>]*class="[^"]*\bslide\b/g) || []).length;
    let status = `${n} slayd`;
    if (!ready) { status += " · ⚠ deck.js ishlamadi"; failed++; }
    if (over) { status += ` · ✗ sigʻmagan slaydlar: ${over}`; failed++; }
    if (!flags.has("--tekshir")) {
      const dir = modul ? join(OUT, modul, y) : OUT;
      if (!existsSync(dir)) mkdirSync(dir, { recursive: true });
      const pdf = join(dir, y === "ru" ? `${name}.pdf` : `${name}_${y}.pdf`);
      chrome(["--no-pdf-header-footer", `--print-to-pdf=${pdf}`], url);
      status += ` → ${relative(resolve(ROOT, ".."), pdf)}`;
    }
    console.log(`${over || !ready ? "✗" : "✓"} ${rel} [${y}] ${status}`);
  }
}
if (failed) { console.log(`\n${failed} ta muammo — slaydlarni brauzerda oching, qizil ramkali slaydlar sigʻmagan.`); process.exit(1); }
