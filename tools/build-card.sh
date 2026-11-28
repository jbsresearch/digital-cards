#!/bin/bash
# Regenerate a card's vCard, QR and static HTML fragments from its card.json.
#
# The page ships every contact detail as static HTML: it must work with no
# JavaScript, on a conference network, inside an in-app browser. JS only
# enhances (copy buttons, save feedback). This script keeps the markup, the
# .vcf and the QR from ever drifting out of step with card.json.
#
# Usage: tools/build-card.sh telukdarie
set -euo pipefail
DIR="${1:?usage: build-card.sh <card-dir>}"
JSON="$DIR/card.json"; HTML="$DIR/index.html"
[ -f "$JSON" ] || { echo "no card.json in $DIR" >&2; exit 1; }
command -v qrencode >/dev/null || { echo "missing qrencode — brew install qrencode" >&2; exit 1; }

NAME=$(basename "$DIR")
VCF="$DIR/$NAME.vcf"

node - "$JSON" "$VCF" <<'NODE'
const fs=require("fs");
const C=JSON.parse(fs.readFileSync(process.argv[2],"utf8"));
const esc=s=>String(s).replace(/([,;\\])/g,"\\$1");
const has=v=>typeof v==="string"&&v.trim()!=="";
const full=[C.honorific,C.first,C.last].filter(has).join(" ");
const a=C.adr||{};
const L=["BEGIN:VCARD","VERSION:3.0",
 `N:${esc(C.last)};${esc(C.first)};;${esc(C.honorific||"")};`,
 `FN:${esc(full)}`,
 `ORG:${esc(C.org)};${esc(C.unit)}`,
 // TITLE stays short: most phones truncate it on sight. Chair goes in ROLE.
 `TITLE:${esc(C.role)}`];
if(has(C.chair)) L.push(`ROLE:${esc(C.chair)}`);
for(const r of C.rows||[]){
  if(!r.href) continue;
  if(r.href.startsWith("tel:"))
    L.push(`TEL;TYPE=${r.key==="Mobile"?"CELL":"WORK"},VOICE:${esc(r.value)}`);
  if(r.href.startsWith("mailto:"))
    L.push(`EMAIL;TYPE=WORK,INTERNET:${esc(r.value)}`);
}
// Structured address: street/locality/region/postcode in their own components,
// so phones format it and map lookups resolve.
L.push(`ADR;TYPE=WORK:;${esc(a.extended||"")};${esc(a.street||"")};${esc(a.locality||"")};${esc(a.region||"")};${esc(a.postcode||"")};${esc(a.country||"")}`);
for(const l of C.links||[]) L.push(`URL:${esc(l.url)}`);
L.push("END:VCARD");
fs.writeFileSync(process.argv[3], L.join("\r\n")+"\r\n");
NODE
echo "  vcf      $VCF ($(wc -c < "$VCF" | tr -d ' ') bytes)"

# QR at error-correction M: L leaves no damage tolerance for a phone-to-phone
# scan across a table. Generated at build time so the page needs no CDN.
# qrencode's own SVG emits one <rect> per module (~246 KB); we fold each row's
# runs into a single <path> instead, which is ~9x smaller and renders identically.
qrencode -t ASCII -l M -m 0 -o "$DIR/_qr.txt" -r "$VCF"
python3 -I - "$DIR/_qr.txt" "$DIR/_qr.svg" <<'PY'
import sys, pathlib
rows=[[c=="#" for c in ln[::2]] for ln in pathlib.Path(sys.argv[1]).read_text().rstrip("\n").split("\n")]
n=len(rows); parts=[]
for y,row in enumerate(rows):
    x=0
    while x<len(row):
        if row[x]:
            run=1
            while x+run<len(row) and row[x+run]: run+=1
            parts.append(f"M{x} {y}h{run}v1h-{run}z"); x+=run
        else: x+=1
pathlib.Path(sys.argv[2]).write_text(
  f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {n} {n}" shape-rendering="crispEdges" '
  f'aria-hidden="true" focusable="false"><path fill="#fff" d="M0 0h{n}v{n}H0z"/>'
  f'<path fill="#000" d="{"".join(parts)}"/></svg>')
print(f"  qr       error-correction M, {n} modules, {len(parts)} runs")

# Scan geometry, checked rather than assumed. If the payload grows the module
# count rises, each module gets physically smaller at a fixed CSS size, and
# scanability degrades silently. This fails the build before that ships.
MM_PER_PX = 25.4/96        # CSS reference pixel
MIN_X_MM  = 0.40           # module width floor for phone cameras on screens
SCAN_RATIO = 10            # min symbol width = scan distance / 10
import sys
bad = False
for label, px in (("mobile", 232), ("desktop", 252)):
    mm = px*MM_PER_PX; x = mm/n
    print(f"           {label:<8} {px}px = {mm:.1f}mm, {x:.3f}mm/module, "
          f"scans to ~{mm*SCAN_RATIO:.0f}mm")
    if x < MIN_X_MM:
        print(f"           !! {label} below the {MIN_X_MM}mm floor — enlarge it "
              f"or trim the payload"); bad = True
print(f"           floor for {n} modules: {MIN_X_MM*n/MM_PER_PX:.0f}px")
if bad: sys.exit(1)
PY

node - "$DIR" "$JSON" "$VCF" <<'NODE'
const fs=require("fs"), path=require("path");
const dir=process.argv[2];
const C=JSON.parse(fs.readFileSync(process.argv[3],"utf8"));
const vcf=fs.readFileSync(process.argv[4],"utf8");
const qr=fs.readFileSync(path.join(dir,"_qr.svg"),"utf8")
  .trim();
const h=s=>String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
const ICON={
 mobile:'<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M17 1H7a2 2 0 00-2 2v18a2 2 0 002 2h10a2 2 0 002-2V3a2 2 0 00-2-2zm0 18H7V5h10v14z"/></svg>',
 tel:'<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6.6 10.8c1.4 2.8 3.8 5.1 6.6 6.6l2.2-2.2c.3-.3.7-.4 1-.2 1.1.4 2.3.6 3.6.6.6 0 1 .4 1 1V20c0 .6-.4 1-1 1-9.4 0-17-7.6-17-17 0-.6.4-1 1-1h3.5c.6 0 1 .4 1 1 0 1.2.2 2.4.6 3.6.1.3 0 .7-.2 1l-2.3 2.2z"/></svg>',
 email:'<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 4H4c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z"/></svg>',
 office:'<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2a7 7 0 00-7 7c0 5.2 7 13 7 13s7-7.8 7-13a7 7 0 00-7-7zm0 9.5A2.5 2.5 0 1112 6.5a2.5 2.5 0 010 5z"/></svg>'};

const rows='<div class="list">\n'+C.rows.map(r=>{
 const inner=`<span class="leading">${ICON[r.icon]}</span><span class="itxt"><span class="k">${h(r.key)}</span><span class="v">${h(r.value)}</span></span>`;
 const face=r.href?`<a class="face" href="${h(r.href)}">${inner}</a>`:`<span class="face">${inner}</span>`;
 return `        ${face}<button class="iconbtn" type="button" data-copy="${h(r.value)}" aria-label="Copy ${h(r.key.toLowerCase())}">Copy</button>`;
}).map(s=>`        <div class="item">${s.trim()}</div>`).join("\n")+'\n      </div>';

const links='<div class="links">\n'+C.links.map(l=>
 `        <a href="${h(l.url)}" target="_blank" rel="noopener">${h(l.label)}</a>`).join("\n")+'\n      </div>';

const chips='<div class="section">\n        <h2>Research focus</h2>\n        <div class="chips">'+
 C.focus.map(f=>`<span class="chip">${h(f)}</span>`).join("")+'</div>\n      </div>';

let page=fs.readFileSync(path.join(dir,"index.html"),"utf8");
const put=(tag,body)=>{
  const re=new RegExp(`(<!-- BUILD:${tag} -->)[\\s\\S]*?(<!-- /BUILD:${tag} -->)`);
  if(!re.test(page)) throw new Error(`marker BUILD:${tag} not found`);
  page=page.replace(re,`$1\n      ${body}\n      $2`);
};
put("ROWS",rows); put("LINKS",links); put("CHIPS",chips);
put("QR",`<div class="qrbox">${qr}</div>`);
put("VCF",`<pre id="raw" tabindex="0">${h(vcf.replace(/\r\n/g,"\n")).trimEnd()}</pre>`);
fs.writeFileSync(path.join(dir,"index.html"),page);
console.log("  html     rows, links, chips, QR and vCard text inlined");
NODE
rm -f "$DIR/_qr.svg" "$DIR/_qr.txt"
