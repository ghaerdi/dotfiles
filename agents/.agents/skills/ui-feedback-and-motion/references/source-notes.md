# Source notes — where these ten rules come from

## Primary source

Instagram reel, `https://www.instagram.com/reel/DgOXXIOtR2O/`

* Creator: **David Feldman** (`@theecommguy`), 2026-11-27, 49.5 s.
* Caption: "Here are 10 design tips for better UX and UI. Save this video for your next
  project. Comment TIPS if you want to see number 10 and I'll send it over to my DMs
  totally free."
* Engagement at capture: 12,593 likes / 602 comments (ratio 0.048 — roughly 2× the account's
  usual baseline, the classic comment-keyword CTA signature).
* Format: talking head over a burned-in title list, one tip per ~4.5 s, each with a
  Before/After pair and a caption line. No case study, no data.

## The ten lines, verbatim from the transcript

1. Pulse to confirm success. Don't just say saved. Make them actually feel it.
2. Expand the same element. Don't swap it out. Grow it so your eye never loses it.
3. Crossfade icons with a blur. A heart swap looks like a glitch, but a blur looks like a morph.
4. Rubber band past the edge. Hard stop feels broken. Resistance feels real.
5. Reveal with masks. Fades are fine, but a wipe makes it a real entrance.
6. Stage the focus. If everything's loud, nothing is. Dim the rest.
7. Frequency of use. The more you use it, the less it should animate.
8. Fitt's law. Big and close beats tiny and far. Every single time.
9. Hick's law. Every extra choice slows people down. Cut the menu.
10. Doherty threshold. Respond in under 400 milliseconds or it feels broken.

Number 10 is the one the CTA withholds — the reel states it anyway, and the comment
keyword is a DM-automation funnel, not a content gate.

## What was verified, and what was not

| Claim | Status |
| --- | --- |
| Fitts (1954): target acquisition time grows with distance, shrinks with size | Real. Name is **Fitts's law**; the reel spells it "Fitt's". |
| Hick (1952): choice reaction time grows ~log₂(n+1) | Real. Named for W. E. Hick and R. Hyman. |
| Doherty threshold ≈ 400 ms | Real in effect, loose in citation. Doherty & Thadani, *The Economic Value of Rapid Response Time*, IBM Systems Journal, 1982. The 400 ms figure is a later summary; the paper argues against the then-standard 2 s. |
| Apple target 44×44 pt | Apple HIG: 44×44 pt default control, 28×28 pt floor. |
| Material target 48×48 dp | Material: 48×48 dp touch target, ≥8 dp spacing. |
| WCAG 2.2 target | 2.5.8 AA = 24×24 CSS px minimum; 2.5.5 AAA = 44×44. |
| View Transitions available everywhere | Baseline newly-available 2025-10-14; Chrome same-document since 111 (2023). Feature-detect. |
| Everything else | Opinion / craft heuristics. Reasonable, not measured. |

## How to read it

The ten rules are a **taste checklist**, and nine of them are cheap to apply. What the reel
skips is the cost side: blur filters, clip reveals and spring bounces all tax mid-range
phones, and the frequency gate (rule 7) is the only thing standing between "feels premium"
and "feels slow after a week". Apply the rule, then measure fps under 4× CPU throttle and
re-check with reduce-motion on.
