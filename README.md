# JBS digital contact cards

Scan-to-save contact cards for Johannesburg Business School staff.

A card is one HTML page plus a set of QR images. The QR carries the whole
vCard, not a link — scanning it saves the contact with **no app, no network
and no server**. Nothing here needs hosting to work.

## Cards

| Person | Folder |
|---|---|
| Prof. Arnesh Telukdarie | [`cards/telukdarie/`](cards/telukdarie/) |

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

Edit the `CARD` block at the top of the `<script>` in `index.html`, then:

    tools/build-card.sh cards/telukdarie

That regenerates the `.vcf` and every QR from the page, so they can never
drift apart. Requires `qrencode` and `rsvg-convert` (`brew install qrencode librsvg`).

## Notes

- The UJ mark in `assets/` is the Wikipedia copy, cleaned. Replace it with the
  official asset from UJ Marketing when available; its fill is `#F26522`.
- Keep this repository **private** while the cards carry personal mobile
  numbers. Published once, they are scrapeable for good.
