---
target: telukdarie/index.html
total_score: 27
max_score: 40
na_heuristics: 
p0_count: 1
p1_count: 3
target_identity: "file:/Users/mphogodfrey/Developer/jbs-digital-cards/telukdarie/index.html"
target_fingerprint: "sha256:ce27ddd286d5a00d483209345f9e0c8baba1a0dd4cb218d43f2658bc9e1a956b"
target_path: /Users/mphogodfrey/Developer/jbs-digital-cards/telukdarie/index.html
timestamp: 2026-11-28T04-39-01Z
slug: telukdarie-index-html
---
# Design Critique — Telukdarie contact card

Method: dual-agent (A: design review · B: detector + browser evidence), isolated.

## Design Health Score

| # | Heuristic | Score | Key issue |
|---|---|---|---|
| 1 | Visibility of System Status | 2 | Save produces no response; "Nothing happened?" admits it |
| 2 | Match System / Real World | 3 | "Card text (vCard)" is a file format, not a user concept |
| 3 | User Control and Freedom | 3 | No tel:/mailto: — you can copy, not act |
| 4 | Consistency and Standards | 3 | Two filled buttons, contradicting the file's own rule |
| 5 | Error Prevention | 2 | Swallowed blob download undetectable; try/catch never fires |
| 6 | Recognition Rather Than Recall | 3 | Visible and labelled; must still recall what a vCard is |
| 7 | Flexibility and Efficiency | 3 | Three save routes; none accelerated |
| 8 | Aesthetic and Minimalist Design | 3 | Calm; ~450x550px dead space at 1440 |
| 9 | Error Recovery | 2 | Failure state is the word "Select"; QR fallback misaddressed |
| 10 | Help and Documentation | 3 | Good inline help; nothing explains post-Save behaviour |
| **Total** | | **27/40** | **Acceptable** |

## Design Specificity Verdict

Disciplined craft, templated thinking (~6/10). Authorship lives in details: tonal palette
derived from #F26522, brand orange quarantined to the logo tile, shared left edge holding at
all six widths. Structurally textbook M3 — nothing in the layout knows it describes an
academic. Google Scholar carries the same weight as "Website".

Deterministic scan: 1 finding, `overused-font` (Roboto, 87% of text), warning/slop.
FALSE POSITIVE — Material 3 was the explicit brief and Roboto is its reference face; the
type scale is metrically designed around it. Recorded as a deliberate exception.

## Priority Issues

- **[P0] Contact details are JS-injected with no fallback; button degrades to href="#".**
  JS blocked/slow => no number, no email, no address in the served HTML. Fix: static HTML,
  committed .vcf, JS enhances.
- **[P1] Numbers/email not actionable.** span + user-select:all; tapping highlights instead
  of dialling. Fix: tel:/mailto:, target extended over the icon.
- **[P1] Failure pre-announced, success silent.** "Nothing happened?" shown before any tap.
  Fix: success label + aria-live; reveal fallback only after first tap.
- **[P1] QR marginal and stuck at 168px.** 89x89 modules, ECC L, 677-char payload.
  `.qrbox svg{width:252px}` in the 760px media query is overridden by an identical-specificity
  rule 68 lines later. 1.89 CSS px/module (~0.25mm) vs ~0.5mm recommended.
- **[P2] Five touch targets under 44px**: #showraw 16px, summary 21px, 2x #f-links a 40px,
  #copyraw 40px.
- **[P2] Two filled buttons**, the second inside the fallback panel.
- **[P3] UJ wordmark illegible at 56px**; alt duplicates adjacent visible text.

## Persona Red Flags

- **Casey (mobile):** 16px fallback target, number not tappable, QR dead weight on mobile.
- **Sam (screen reader):** Save announces nothing; Copy label pinned by aria-label so
  "Copied" is never heard; no aria-live anywhere; zero landmarks; QR SVG absent from AX tree.
- **Riley (stress):** JS off => no contact data. cdnjs blocked => fallback copy tells a live
  visitor to visit the live page.

## Minor Observations

Dead sticky rule; favicon 404 (only console error); chip borders 1.46:1 in dark; three corner
radii; ADR puts city/postcode in the street component; TITLE ~110 chars; no noscript; no
Open Graph tags despite link-sharing being the stated channel.

## Measured clean

Horizontal overflow clean at 320/390/430/768/1024/1440 (real viewports via CDP device
metrics). Text contrast 33/33 pass in both schemes, floor 5.63:1. Heading outline clean.
Focus indicators correct on all 9 primary tab stops. Zero JS exceptions, zero failed loads.
