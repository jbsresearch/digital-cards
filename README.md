# JBS digital contact cards

Scan-to-save contact cards for Johannesburg Business School staff.

A card is one HTML page plus a set of QR images. The QR carries the whole
vCard, not a link — scanning it saves the contact with **no app, no network
and no server**. Nothing here needs hosting to work.

## Cards

| Person | Folder |
|---|---|
| Prof. Arnesh Telukdarie | [`telukdarie/`](telukdarie/) |

## What each folder holds

| File | Use |
|---|---|
| `lock-screen-qr.png` | phone wallpaper — hold up the locked phone, they scan it |
| `qr-signature.png` | email signature, 372 px |
| `qr-contact-uj.png` | slides and print, UJ orange, 900 px |
| `qr-contact.svg` | vector, scales to any size |
| `*.vcf` | the contact file itself (vCard 3.0) |
| `index.html` | the full card page, self-contained apart from web fonts |

## Updating someone's details

Edit `<name>/card.json`, then:

    tools/build-card.sh telukdarie

`card.json` is the single source of truth. The script regenerates the `.vcf`,
the QR, and the contact rows, links and chips **as static HTML** inside the
page's `BUILD:` markers.

Every contact detail ships in the served HTML, and the save button points at a
committed `.vcf`. The page works with JavaScript disabled, blocked, or still
loading — which is the normal state on a conference network or inside an
in-app browser. JavaScript only adds copy buttons and save feedback.

Requires `qrencode` (`brew install qrencode`); `rsvg-convert` (`brew install
librsvg`) only for regenerating the lock-screen image.

## Notes

- The UJ mark in `assets/` is the Wikipedia copy, cleaned. Replace it with the
  official asset from UJ Marketing when available; its fill is `#F26522`.
- Keep this repository **private** while the cards carry personal mobile
  numbers. Published once, they are scrapeable for good.
