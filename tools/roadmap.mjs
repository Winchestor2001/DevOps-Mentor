// roadmap.sh uslubidagi kurs xaritasi: KURS-REJASI.md asosida → DevOps-UZB/roadmap_{latn,cyrl}.svg
// Ishlatish: node tools/roadmap.mjs
// Matnda {…} ichidagi qism kirillga oʻgirilmaydi (texnik atamalar).
import { readFileSync, writeFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const window = {};
const deck = readFileSync(join(root, "slaydlar/_theme/deck.js"), "utf8");
new Function("window", deck.slice(deck.indexOf("window.uzCyrl = function")))(window);
new Function("window", readFileSync(join(root, "slaydlar/_theme/keep-latin.js"), "utf8"))(window);
const KEEP = new Set([...(window.KEEP_LATIN || []), "devops", "fido", "biznes", "academy", "image", "registry",
  "volume", "networking", "debugging", "troubleshooting", "reverse", "proxy", "subnet", "pipeline", "deploy",
  "runner", "production", "remote", "variables", "outputs", "modules", "roles", "observability", "exporterlar",
  "recording", "rules", "dashboardlar", "alertmanager", "incident", "response", "postmortem", "shift", "left",
  "compliance", "error", "budget", "rolling", "update", "probes", "limits", "locking", "drift", "route",
  "on", "call", "state", "dora", "monitoring"]);

// s: "ok" tayyor · "fix" tayyor, tuzatilmoqda · "new" rejada;  q: true — qoʻshimcha (Q) dars
const M = [
  { n: "0", t: "Kirish", s: "ok", L: [["DevOps{ʼ}ga kirish", "ok"]] },
  { n: "1", t: "{Linux}", s: "ok", L: [
    ["Linux bilan ilk qadamlar", "ok"], ["Fayl tizimi va paketlar", "ok"],
    ["Fayllar va oqimlar", "ok"], ["Matn bilan ishlash", "ok"],
    ["Foydalanuvchilar va huquqlar", "ok"], ["Jarayonlar", "ok"],
    ["Tarmoq ({Linux} darajasida)", "ok"], ["{SSH} va kalitlar", "new"],
    ["{Bash} skriptlar", "fix"], ["{Cron}", "ok"],
    ["Arxivlash va zaxira", "ok"], ["{systemd}", "ok"],
    ["Disklar, {LVM}, {RAID}", "ok", 1], ["Troubleshooting, unumdorlik", "new", 1]] },
  { n: "2", t: "{Networking}", s: "new", L: [
    ["{OSI}, {TCP/IP}, {CIDR} va subnet", "new"], ["{DNS}, {HTTP/HTTPS}, {curl}", "new"],
    ["{TLS} sertifikatlar, {certbot}", "new"], ["{nginx}: reverse proxy, {LB}", "new"],
    ["Diagnostika: {tcpdump}, {mtr}", "new", 1]] },
  { n: "3", t: "{Scripting}", s: "new", L: [
    ["{Bash} chuqur: {set -euo}, {trap}", "new"], ["{JSON}/{jq}, {YAML}/{yq}, {.env}", "new"],
    ["{Python} avtomatlashtirish", "new"], ["{Makefile}, {shellcheck}, testlar", "new", 1]] },
  { n: "4", t: "{Git}", s: "fix", L: [
    ["Versiya nazorati va {Git}", "fix"], ["{Git} ichida nima bor", "fix"],
    ["Tarixni oʻqish", "fix"], ["Xatoni bekor qilish", "fix"],
    ["Branchlarni birlashtirish", "fix"], ["{Remote} va jamoaviy ish", "fix"]] },
  { n: "5", t: "{Docker}", s: "fix", L: [
    ["Konteynerlarga kirish", "ok"], ["{Docker} asoslari", "fix"],
    ["Image{ʼ}lar va registry", "fix"], ["{Dockerfile}", "fix"],
    ["Konteynerlar va volume", "fix"], ["{Docker} networking", "fix"],
    ["{Docker Compose}", "fix"], ["Debugging va troubleshooting", "fix", 1],
    ["Optimizatsiya va production", "fix"], ["Yakuniy lab + mini-loyiha", "fix"]] },
  { n: "6", t: "{CI/CD}", s: "ok", L: [
    ["{CI/CD} nazariyasi, {DORA}", "ok"], ["{GitLab CI}: imkoniyatlar", "ok"],
    ["Stend va runner", "ok"], ["Birinchi pipeline + loyiha", "ok"],
    ["Deploy strategiyalari", "new"], ["{GitHub Actions} va {Jenkins}", "new", 1],
    ["Pipeline sifati, kesh", "new", 1]] },
  { n: "7", t: "{Cloud (AWS)}", s: "new", L: [
    ["Bulut asoslari, {IAM}, budjet", "new"], ["{EC2}, {Security Groups}, {EBS}", "new"],
    ["{VPC}: subnet, route, {NAT}", "new"], ["{S3} va zaxira", "new"],
    ["{ELB}, {Auto Scaling}, {Route 53}", "new"], ["{RDS}, {Secrets Manager}, {CloudWatch}", "new"],
    ["{Lambda}, {SQS/SNS}, xarajatlar", "new", 1]] },
  { n: "8", t: "{IaC}", s: "new", L: [
    ["{Terraform} asoslari", "new"], ["Variables, outputs, {for_each}", "new"],
    ["{State}: remote, locking, drift", "new"], ["Modules va muhitlar, {CI}", "new"],
    ["{Ansible} asoslari", "new"], ["{Ansible} roles, {Vault}", "new"],
    ["{CloudFormation}, {Pulumi}, {OpenTofu}", "new", 1]] },
  { n: "9", t: "{Kubernetes}", s: "new", L: [
    ["Arxitektura, {kind}, {kubectl}", "new"], ["{Pods} va {YAML} manifest", "new"],
    ["{Deployments}, rolling update", "new"], ["{Services} va klaster {DNS}", "new"],
    ["{ConfigMaps}, {Secrets}, {Namespaces}", "new"], ["{Ingress}, {cert-manager}", "new"],
    ["{PV/PVC}, {StatefulSets}", "new"], ["Probes, limits, {HPA}", "new"],
    ["{DaemonSets}, {Jobs}, {RBAC}", "new"], ["{Helm}", "new"],
    ["{GitOps} — {ArgoCD}, troubleshooting", "new"]] },
  { n: "10", t: "{Monitoring}", s: "new", L: [
    ["Observability, {SLI/SLO}, error budget", "new"], ["{Prometheus}, exporterlar", "new"],
    ["{PromQL}, recording rules", "new"], ["{Grafana} dashboardlar", "new"],
    ["{Alertmanager}, on-call", "new"], ["Loglar: {Loki}, {ELK}", "new"],
    ["Treyslar: {OpenTelemetry}, {Tempo}", "new", 1], ["Incident response, postmortem", "new"]] },
  { n: "11", t: "{DevSecOps}", s: "new", L: [
    ["Shift-left, {OWASP Top 10}", "new"], ["Sirlar: {Vault}, {gitleaks}", "new"],
    ["{SAST}/{SCA}: {Semgrep}, {SonarQube}", "new"], ["{Trivy}, {SBOM}, {cosign}", "new"],
    ["{IaC} xavfsizligi, {OPA}/{Kyverno}", "new"], ["{K8s} xavfsizligi, {Falco}", "new"],
    ["{DAST} ({ZAP}), compliance", "new", 1]] },
];
const FINAL = { t: "Yakuniy loyiha", sub: "kod → {CI} → registry → {Terraform} → {K8s} → monitoring → postmortem" };

// --- matn ---
function tr(s, cyrl) {
  return s.split(/(\{[^}]*\})/).map((p) => p.startsWith("{") ? p.slice(1, -1) : (cyrl ? window.uzCyrl(p, KEEP) : p)).join("");
}
const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

const UI = {
  title: "DevOps muhandisi", sub: "Fido-Biznes Academy · yoʻl xaritasi",
  meta: (m, l, ok) => `${m} modul · ${l} dars · ${ok} tayyor`,
  leg: ["Tayyor", "Tayyor, tuzatilmoqda", "Rejada", "Asosiy dars (A)", "Qoʻshimcha dars (Q)"],
  hint: "Q darslarni mentor guruhga qarab oʻtkazib yuborishi mumkin — keyingi A darslar ularga tayanmaydi.",
  lesson: "dars",
};

// --- geometriya ---
const W = 1240, CX = W / 2, BW = 330, BH = 36, GAP = 10, MW = 230, MH = 50;
const LX = 70, RX = W - 70 - BW;
const C = {
  bg: "#ffffff", ink: "#111111", spine: "#2b78e4", main: "#fdff00", sub: "#ffe599",
  q: "#fff8dd", plan: "#f3f3f3", muted: "#6b6b6b", ok: "#26a269", fix: "#e5a50a", nw: "#9a9a9a",
};

function badge(x, y, s) {
  const col = s === "ok" ? C.ok : s === "fix" ? C.fix : C.nw;
  const g = s === "ok" ? `<path d="M${x - 4} ${y} l3 3 l5 -6" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`
    : s === "fix" ? `<path d="M${x - 3.5} ${y + 3.5} l7 -7" stroke="#fff" stroke-width="2" stroke-linecap="round"/><circle cx="${x + 3}" cy="${y - 3}" r="2" fill="#fff"/>`
    : `<circle cx="${x}" cy="${y}" r="2" fill="#fff"/>`;
  return `<circle cx="${x}" cy="${y}" r="8" fill="${col}"/>${g}`;
}

function build(cyrl) {
  const T = (s) => esc(tr(s, cyrl));
  const out = [];
  let y = 70;
  // sarlavha
  const total = M.reduce((a, m) => a + m.L.length, 0);
  const ready = M.reduce((a, m) => a + m.L.filter((l) => l[1] !== "new").length, 0);
  out.push(`<text x="${CX}" y="${y}" class="h1" text-anchor="middle">${T(UI.title)}</text>`);
  out.push(`<text x="${CX}" y="${y + 34}" class="h2" text-anchor="middle">${T(UI.sub)}</text>`);
  out.push(`<text x="${CX}" y="${y + 60}" class="meta" text-anchor="middle">${T(UI.meta(M.length, total, ready))}</text>`);
  // legenda
  const lg = 22, lx = W - 300, ly = 30;
  out.push(`<rect x="${lx - 16}" y="${ly - 14}" width="276" height="${5 * lg + 24}" rx="6" fill="#fff" stroke="${C.ink}" stroke-width="1.5"/>`);
  ["ok", "fix", "new"].forEach((s, i) => {
    out.push(badge(lx + 4, ly + 6 + i * lg, s));
    out.push(`<text x="${lx + 22}" y="${ly + 11 + i * lg}" class="leg">${T(UI.leg[i])}</text>`);
  });
  out.push(`<rect x="${lx - 4}" y="${ly - 2 + 3 * lg}" width="16" height="14" rx="3" fill="${C.sub}" stroke="${C.ink}" stroke-width="1.5"/>`);
  out.push(`<text x="${lx + 22}" y="${ly + 11 + 3 * lg}" class="leg">${T(UI.leg[3])}</text>`);
  out.push(`<rect x="${lx - 4}" y="${ly - 2 + 4 * lg}" width="16" height="14" rx="3" fill="${C.q}" stroke="${C.ink}" stroke-width="1.5" stroke-dasharray="3 2"/>`);
  out.push(`<text x="${lx + 22}" y="${ly + 11 + 4 * lg}" class="leg">${T(UI.leg[4])}</text>`);

  y = 210;
  const spine = [y - 30];
  let n = 0;
  for (const [mi, m] of M.entries()) {
    // darslarni chap/oʻngga navbat bilan
    const left = [], right = [];
    m.L.forEach((l, i) => (i % 2 === 0 ? left : right).push({ l, i }));
    const rows = Math.max(left.length, right.length, 1);
    const blockH = rows * BH + (rows - 1) * GAP;
    const my = y + blockH / 2 - MH / 2;
    const mcy = my + MH / 2;
    const draw = (arr, x, side) => arr.forEach(({ l, i }, r) => {
      const [txt, s, q] = l;
      const by = y + r * (BH + GAP) + (rows - arr.length) * (BH + GAP) / 2;
      const cy = by + BH / 2;
      // ulovchi chiziq (roadmap.sh dagi koʻk nuqtali)
      const x1 = side === "L" ? x + BW : x, x2 = side === "L" ? CX - MW / 2 : CX + MW / 2;
      const mx = (x1 + x2) / 2;
      out.push(`<path d="M${x1} ${cy} C${mx} ${cy} ${mx} ${mcy} ${x2} ${mcy}" class="link"/>`);
      const fill = s === "new" ? (q ? "#fafafa" : C.plan) : q ? C.q : C.sub;
      out.push(`<rect x="${x}" y="${by}" width="${BW}" height="${BH}" rx="5" fill="${fill}" stroke="${s === "new" ? "#8a8a8a" : C.ink}" stroke-width="1.6"${q ? ' stroke-dasharray="5 3"' : ""}/>`);
      out.push(`<text x="${x + 14}" y="${cy + 5}" class="num${s === "new" ? " dim" : ""}">${m.n === "0" ? "1" : i + 1}</text>`);
      out.push(`<text x="${x + 40}" y="${cy + 5}" class="item${s === "new" ? " dim" : ""}">${T(txt)}</text>`);
      out.push(badge(x + BW - 18, cy, s));
    });
    draw(left, LX, "L");
    draw(right, RX, "R");
    // modul tugunlari
    out.push(`<rect x="${CX - MW / 2}" y="${my}" width="${MW}" height="${MH}" rx="6" fill="${m.s === "new" ? "#fdfdb0" : C.main}" stroke="${C.ink}" stroke-width="2.4"/>`);
    out.push(`<text x="${CX - MW / 2 + 16}" y="${mcy + 6}" class="mnum">${m.n}</text>`);
    out.push(`<text x="${CX + 8}" y="${mcy + 7}" class="mod" text-anchor="middle">${T(m.t)}</text>`);
    out.push(`<text x="${CX + MW / 2 - 10}" y="${mcy + 5}" class="mcount" text-anchor="end">${m.L.length}</text>`);
    spine.push(my, my + MH);
    n += m.L.length;
    y += blockH + 70;
  }
  // yakuniy loyiha
  const fy = y + 10, FW = 600, FH = 74;
  spine.push(fy);
  out.push(`<rect x="${CX - FW / 2}" y="${fy}" width="${FW}" height="${FH}" rx="8" fill="${C.main}" stroke="${C.ink}" stroke-width="2.8"/>`);
  out.push(`<text x="${CX}" y="${fy + 31}" class="mod" text-anchor="middle">${T(FINAL.t)} 🏁</text>`);
  out.push(`<text x="${CX}" y="${fy + 55}" class="fin" text-anchor="middle">${T(FINAL.sub)}</text>`);
  const H = fy + FH + 90;
  out.push(`<text x="${CX}" y="${fy + FH + 50}" class="meta" text-anchor="middle">${T(UI.hint)}</text>`);
  // umurtqa (spine) — tugunlar orasidagi kesmalar
  const segs = [];
  for (let i = 0; i < spine.length - 1; i += 2) segs.push(`<line x1="${CX}" y1="${spine[i]}" x2="${CX}" y2="${spine[i + 1]}" class="spine"/>`);

  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" font-family="'Balsamiq Sans','Comic Neue','Segoe UI',system-ui,sans-serif">
<style>
  @import url('https://fonts.googleapis.com/css2?family=Balsamiq+Sans:wght@400;700&amp;display=swap');
  .h1{font-size:40px;font-weight:700;fill:${C.ink}}
  .h2{font-size:20px;fill:${C.ink}}
  .meta{font-size:15px;fill:${C.muted}}
  .leg{font-size:14px;fill:${C.ink}}
  .mod{font-size:21px;font-weight:700;fill:${C.ink}}
  .mnum{font-size:15px;font-weight:700;fill:${C.muted}}
  .mcount{font-size:12px;fill:${C.muted}}
  .item{font-size:15px;fill:${C.ink}}
  .num{font-size:13px;font-weight:700;fill:${C.muted}}
  .dim{fill:#5a5a5a}
  .fin{font-size:14px;fill:${C.ink}}
  .link{fill:none;stroke:${C.spine};stroke-width:2;stroke-dasharray:1 5;stroke-linecap:round}
  .spine{stroke:${C.spine};stroke-width:4}
</style>
<rect width="100%" height="100%" fill="${C.bg}"/>
${segs.join("\n")}
${out.join("\n")}
</svg>
`;
}

for (const [k, cy] of [["latn", false], ["cyrl", true]]) {
  const p = join(root, `DevOps-UZB/roadmap_${k}.svg`);
  writeFileSync(p, build(cy));
  console.log("→", p);
}
