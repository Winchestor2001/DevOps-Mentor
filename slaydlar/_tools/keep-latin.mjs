// Kirill PDF lardagi lotin yozuvida qolgan soʻzlardan KEEP_LATIN roʻyxatini yigʻadi.
// Ishlatish: node _tools/keep-latin.mjs _arxiv/asl-pdf  → _theme/keep-latin.js
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync, readdirSync, statSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
const here = dirname(fileURLToPath(import.meta.url));
const window = {};
const src = readFileSync(join(here, "../_theme/deck.js"), "utf8");
new Function("window", src.slice(src.indexOf("window.uzCyrl = function")))(window);
const walk = (d) => readdirSync(d).flatMap((f) => { const p = join(d, f); return statSync(p).isDirectory() ? walk(p) : [p]; });
const pdfs = walk(process.argv[2]).filter((p) => p.endsWith("_cyrl.pdf"));
let text = "";
for (const p of pdfs) text += execFileSync("pdftotext", [p, "-"], { encoding: "utf8", maxBuffer: 1 << 26 });
const prose = text.split("\n").filter((l) => !/^\s*[$#]/.test(l)).join("\n");
const cnt = new Map();
for (const w of prose.match(/[A-Za-z]{2,}/g) || []) cnt.set(w, (cnt.get(w) || 0) + 1);
const keep = [...cnt.keys()].filter((w) => !text.includes(window.uzCyrl(w)) || window.uzCyrl(w) === w);
// kod namunalaridan kirib qolgan oʻzbekcha soʻzlar — ular kirillga oʻgiriladi
const UZ = new Set("berilmagan bermadi chegirmani devori dilnoza edingiz guruhi karimova ketdingiz mahsulot opsiyalar optimizatsiya salom savatcha savatchaga stsenariylar tushirgan uzunligi yadrosini yozilmayapti aziz sardor bexruz sayfiddinov ali bob dars host".split(" "));
// asl PDF larda uchramagan, lekin lotincha qolishi kerak boʻlgan atamalar (yangi darslar uchun shu yerga qoʻshing)
const EXTRA = "ci ip rw ro dir tcp udp dns ssh tls http https url json yaml restore nat lan round robin ipv endpoint defined proxy".split(" ");
const uniq = [...new Set([...keep.map((w) => w.toLowerCase()), ...EXTRA])].filter((w) => !UZ.has(w)).sort();
writeFileSync(join(here, "../_theme/keep-latin.js"),
  "/* Kirill yozuvida ham lotincha qoladigan soʻzlar (texnik atamalar). Qoʻlda qoʻshish mumkin. */\nwindow.KEEP_LATIN = " + JSON.stringify(uniq) + ";\n");
console.log(pdfs.length, "pdf,", uniq.length, "soʻz");
