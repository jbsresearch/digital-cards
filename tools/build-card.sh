#!/bin/bash
# Regenerate a card's .vcf and QR images from its index.html.
# Usage: tools/build-card.sh cards/telukdarie
set -euo pipefail
DIR="${1:?usage: build-card.sh <card-dir>}"
HTML="$DIR/index.html"
[ -f "$HTML" ] || { echo "no index.html in $DIR" >&2; exit 1; }
for b in qrencode rsvg-convert; do
  command -v "$b" >/dev/null || { echo "missing $b — brew install qrencode librsvg" >&2; exit 1; }
done

NAME=$(basename "$DIR")
OUT="$DIR/$NAME.vcf"

# Pull the CARD object out of the page and rebuild the vCard from it, so the
# page stays the single source of truth. node writes the file directly:
# command substitution would strip the trailing CRLF the spec requires.
node -e '
const fs=require("fs");
const src=fs.readFileSync(process.argv[1],"utf8");
const m=src.match(/var CARD = (\{[\s\S]*?\n\});/);
if(!m){console.error("CARD block not found");process.exit(1);}
const CARD=eval("("+m[1]+")");
const esc=s=>String(s).replace(/([,;\\])/g,"\\$1");
const has=v=>typeof v==="string"&&v.trim()!=="";
const full=[CARD.honorific,CARD.first,CARD.last].filter(has).join(" ");
const L=["BEGIN:VCARD","VERSION:3.0",
 `N:${esc(CARD.last)};${esc(CARD.first)};;${esc(CARD.honorific||"")};`,
 `FN:${esc(full)}`,
 `ORG:${esc(CARD.org)}${has(CARD.unit)?";"+esc(CARD.unit):""}`,
 `TITLE:${esc(CARD.role+(has(CARD.chair)?" | "+CARD.chair:""))}`];
if(has(CARD.mobile))   L.push(`TEL;TYPE=CELL,VOICE:${esc(CARD.mobile)}`);
if(has(CARD.tel))      L.push(`TEL;TYPE=WORK,VOICE:${esc(CARD.tel)}`);
if(has(CARD.email))    L.push(`EMAIL;TYPE=WORK,INTERNET:${esc(CARD.email)}`);
if(has(CARD.office))   L.push(`ADR;TYPE=WORK:;;${esc(CARD.office)};;;;`);
if(has(CARD.website))  L.push(`URL:${esc(CARD.website)}`);
if(has(CARD.scholar))  L.push(`URL;TYPE=GoogleScholar:${esc(CARD.scholar)}`);
if(has(CARD.linkedin)) L.push(`URL;TYPE=LinkedIn:${esc(CARD.linkedin)}`);
if(has(CARD.orcid))    L.push(`URL;TYPE=ORCID:${esc(CARD.orcid)}`);
if(CARD.focus&&CARD.focus.length) L.push(`NOTE:${esc("Focus: "+CARD.focus.join("; "))}`);
L.push("END:VCARD");
fs.writeFileSync(process.argv[2], L.join("\r\n")+"\r\n");
' "$HTML" "$OUT"
echo "  wrote $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"

qrencode -t PNG -l L -m 2 -s 12 -o "$DIR/qr-contact.png"    -r "$DIR/$NAME.vcf"
qrencode -t SVG -l L -m 1 -o "$DIR/qr-contact.svg"          -r "$DIR/$NAME.vcf"
qrencode -t PNG -l L -m 2 -s 4  -o "$DIR/qr-signature.png"  -r "$DIR/$NAME.vcf"
qrencode -t SVG -l L -m 2 --foreground=F26522 --background=FFFFFF \
         -o "$DIR/qr-contact-uj.svg" -r "$DIR/$NAME.vcf"
rsvg-convert -w 900 -h 900 -o "$DIR/qr-contact-uj.png" "$DIR/qr-contact-uj.svg"
echo "  regenerated 5 QR assets"
echo "  note: lock-screen-qr.png is composed separately — rebuild it if details changed"
