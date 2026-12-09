---
name: ui-feedback-and-motion
description: "Use when UI feedback or motion feels off or needs review."
version: 1.0.0
author: Lucy
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [ui, ux, motion, micro-interactions, animation, accessibility, review]
    category: creative
---

# UI Feedback and Motion

## When to Use

Building, reviewing or fixing any interface where the user gets **feedback** (did my tap
land?), **transitions** (where did that thing go?) or **decisions** (too many choices,
too small targets, too slow). Load this when a UI animates, when a click feels dead, when
a state change is confusing, or when reviewing someone else's interaction code.

It complements `creative/emil-design-eng` (animation mechanics, springs, performance) and
`creative/frontend-design` (visual system). This skill is the **interaction layer**: ten
rules for how a UI acknowledges, moves and decides.

Provenance — where each rule came from and which claims are verified vs. opinion:
`references/source-notes.md`.

## The One Law Above All Ten

These are **defaults, not laws**. Every rule below loses to two measurements:

1. **Frequency** — how many times per session does the user hit this? The more often, the
   less it may animate or decorate itself.
2. **Consequence** — is the user waiting on it, choosing with it, or ignoring it?

A rule applied without those two numbers is cargo cult: "pulse to confirm" on a
keyboard-driven list becomes a lag machine. State the frequency tier before writing any
animation code (rule 7 is the gate).

## Rule 1 — Pulse to confirm success

**Do:** the control that was acted on changes state itself, in under 100 ms. Scale, color,
fill or a ring, on the same element. Text toasts come after, never instead.

**Why:** the user is looking at the finger/cursor, not at the corner of the screen. Feedback
that appears anywhere else is a notification, not a confirmation.

```css
.pulse { animation: pulse 240ms var(--ease-out); }
@keyframes pulse { 50% { transform: scale(1.06); } }
```

* Pair with `navigator.vibrate(8)` on touch — one tick, not a pattern.
* Keep the pulse off layout: `transform` only, never `width`/`margin`.
* **Fails when:** the button looks identical after the tap and a toast 300 ms later is the
  only proof. Users double-tap, then the action runs twice — which exposes the missing
  idempotency guard too.

## Rule 2 — Expand the same element

**Do:** morph the tapped element into the destination (card → detail, row → sheet). Same
node, same identity, growing into place.

**Why:** the eye tracks one continuous object. A cross-dissolve between two nodes forces the
brain to re-find the thing it just touched.

* CSS: `view-transition-name` on the source and target, then
  `document.startViewTransition(...)`. View Transitions are Baseline-newly-available since
  2025-10-14 (Chrome 111 shipped same-document in 2023); feature-detect and fall back to
  FLIP or a plain fade.
* FLIP fallback: measure `getBoundingClientRect()` before, apply the final layout, compute
  the delta, animate `transform` from delta → identity, 200–300 ms, `--ease-out`.
* Border-radius, shadow and content must interpolate too, or the morph reads as a generic
  scale-up.
* **Fails when:** the list item and the detail panel are unrelated components with
  different keys, so nothing shares an identity.

## Rule 3 — Crossfade icons with a blur

**Do:** stack both icons, cross-fade them, and blur only the outgoing one. 150–200 ms.

**Why:** an instant swap of a stroked glyph reads as a rendering glitch (a flicker of double
ink). A 2–4 px blur across the swap reads as a morph — the eye interpolates shapes it never
saw.

```css
.icon-a { transition: opacity 160ms ease, filter 160ms ease; }
.icon-b { opacity: 0; filter: blur(2px); transition: opacity 160ms ease, filter 160ms ease; }
[data-on="true"] .icon-a { opacity: 0; filter: blur(2px); }
[data-on="true"] .icon-b { opacity: 1; filter: blur(0); }
```

* Both icons absolutely positioned in the same box — no size jump, no layout shift.
* Blur is a filter: it rasterizes the layer. Small icons only (≤32 px). Never blur a
  full-width element or a list of them under scroll.
* Same-command-count SVG paths can morph directly (`d` attribute or `flubber`) — better than
  a blur if the shapes cooperate.
* **Fails when:** one glyph fades out fully before the other fades in (a gap reads as
  broken), or the swap is instant with no blur (reads as a glitch).

## Rule 4 — Rubber band past the edge

**Do:** allow small overshoot with diminishing resistance, then spring back.

**Why:** a hard clamp means the drag dies mid-gesture — the interface stops answering while
the finger is still moving. That reads as frozen, not as a limit. Resistance reads as a
physical boundary that *responds*.

```ts
export function rubberBand(rawDelta: number, maxOverscroll = 96): number {
  const sign = Math.sign(rawDelta);
  const d = Math.abs(rawDelta);
  // tracks the finger 1:1 at first, then resists; asymptote at maxOverscroll
  return sign * maxOverscroll * (1 - 1 / (1 + d / maxOverscroll));
}
```

The shape matters, not just the cap: the derivative at 0 must be 1 (the first pixels track the
finger exactly, which is what makes it feel grabbed) and it must approach — never reach —
`maxOverscroll`. A formula whose slope starts below 1 feels sticky from the first pixel; one
that starts above 1 overshoots before the user has moved.

* On release, animate back with a spring (stiffness ~300, damping ~30) or
  `cubic-bezier(0.34, 1.56, 0.64, 1)` — a touch of overshoot sells the elasticity.
* Track velocity, not position, for the release animation; a slow drag and a flick must
  settle differently.
* `prefers-reduced-motion`: snap to the boundary without the bounce.
* **Fails when:** `translateY = Math.max(0, delta)` — mathematically correct, feels dead.

## Rule 5 — Reveal with masks

**Do:** ship content in with `clip-path` or a gradient `mask`, not with opacity alone.

**Why:** a fade says "this existed and became visible". A wipe says "this arrived". The
clip gives direction, which the eye turns into causality.

```css
.reveal { animation: wipe 420ms var(--ease-out) both; }
@keyframes wipe { from { clip-path: inset(0 100% 0 0); } to { clip-path: inset(0); } }
```

* Give the content inside an opposing 8–12 px offset over the same duration — parallax
  inside the mask is what makes it feel layered rather than cropped.
* Soft edges: `mask-image: linear-gradient(90deg, #000 70%, transparent)` instead of a hard
  `clip-path` line.
* Direction must match the layout's reading direction; in RTL, mirror the inset.
* **Accessibility hard line:** never reveal essential text only through motion. With
  `prefers-reduced-motion: reduce`, the content must be fully visible at rest.
* **Fails when:** the whole hero only fades, or the wipe runs 900 ms so the user waits for
  the page to "finish arriving".

## Rule 6 — Stage the focus

**Do:** when one thing takes over (modal, spotlight, onboarding step), dim everything else to
40–60% and leave the focused element untouched at 100%.

**Why:** if everything is loud, nothing is. Contrast is a budget; spend it on the one thing
the user must act on.

* Delay the dim ~120–150 ms after the focus element appears. Simultaneous changes have no
  perceived cause and effect; a short stagger tells the story.
* Scrim: `rgb(0 0 0 / 0.5)` with the focused node lifted above it (or `z-index` + shadow),
  never a full-black scrim.
* Background blur, if used, stays ≤8 px and only on the scrim layer — blurring the focused
  element destroys the staging.
* **Fails when:** the modal arrives on a dimmed backdrop *and* the page behind keeps
  scrolling, or the scrim goes to 90% black so the context vanishes.

## Rule 7 — Frequency of use (the gate)

**Do:** decide whether it animates at all from how often it is used.

**Why:** the hundredth time is the real experience. Delight on the first run is tax on every
run after.

| Frequency | Decision |
| --- | --- |
| 100+/day (shortcuts, command palette, list nav) | No animation. `duration: 0`. |
| Tens/day (hovers, tab switches) | Opacity/color only, ≤100 ms. |
| Occasional (modals, drawers, toasts) | Standard animation, 200–300 ms. |
| Rare / first-time (onboarding, success, empty state) | Delight allowed. |

* **Never animate keyboard-initiated actions** — the user typed it, they want it now.
* In a burst (holding a key, repeated taps), animate the first instance and drop the rest.
* **Fails when:** the same `motion.div` wrapper is applied to every component in the app
  without anyone asking how often it runs.

## Rule 8 — Fitts's law

**Do:** make targets big and close to where the hand already is.

**Why:** time to hit a target grows with distance and shrinks with size. "Big and close
beats tiny and far" is arithmetic, not taste.

* Touch targets: **44×44 pt** (Apple default; 28 pt is the floor for anything tappable),
  **48×48 dp** (Material), **24×24 CSS px** legal minimum under WCAG 2.2 AA (2.5.8), 44×44
  for AAA.
* Grow the hit area, not the visual: `padding` or an `::after { position:absolute; inset:-8px }`
  overlay. Respect the visible rhythm of the design.
* ≥8 px between adjacent targets; destructive actions sit far from primary ones.
* On mobile, primary actions live in the thumb arc — bottom third of the viewport.
* **Fails when:** a 24 px icon is the only hit area, or the close button is 4 px from the
  submit button.
* Spelling note: "Fitts's law" (Paul Fitts, 1954). The reel's caption writes "Fitt's"; the
  model is the same, the name is not.

## Rule 9 — Hick's law

**Do:** cut the visible menu. Group the rest one layer down.

**Why:** decision time grows with the log of the number of choices. Every visible option is
charged to the user before they act.

* Aim for ≤5–7 visible options in one decision group. Beyond that, chunk (groups with
  labels) or hide behind progressive disclosure.
* One primary action per screen. Two "equal" primaries means the design has not decided.
* Search beats a long menu for anything the user can name.
* **Fails when:** a settings screen shows 30 toggles at once, or a modal offers five
  equally-styled buttons and no hierarchy.

## Rule 10 — Doherty threshold

**Do:** acknowledge every interaction in under 400 ms — and locally in under 100 ms.

**Why:** the 400 ms figure comes from Doherty & Thadani's 1982 IBM Systems Journal paper on
response time; past it, users lose the thread and the system feels broken. Modern local
feedback is held to a tighter bar because the hardware can meet it.

* <100 ms: press feedback, hover, the control's own state change.
* 100–400 ms: skeleton or optimistic render already on screen.
* >400 ms: the interaction needs an explicit progress story (skeleton with the final
  layout, not a spinner). No spinner under 1 s — a spinner that flashes is worse than none.
* Optimistic UI: apply the change immediately, reconcile on response, roll back with a
  visible message if it fails. React: `useOptimistic` / `useTransition`.
* **Fails when:** the click produces nothing for half a second and the user clicks again.

## Cross-cutting defaults

```css
:root {
  --ease-out: cubic-bezier(0.23, 1, 0.32, 1);      /* enter */
  --ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);  /* on-screen move */
  --ease-spring-back: cubic-bezier(0.34, 1.56, 0.64, 1);
}
```

* **Animate only `transform`, `opacity`, `filter`, `clip-path`.** `width`/`height`/`top`/
  `left` cause layout and drop frames on mid-range Android.
* **Every rule has a reduced-motion variant.** `@media (prefers-reduced-motion: reduce)`
  removes motion, never information: no scale, no wipe, no bounce, no parallax — the end
  state must be immediately reachable.
* **Interruptibility:** a transition that cannot be interrupted (keyframes) fights the user
  on fast tapping. Prefer CSS transitions or spring animation values that retarget.
* Durations: press 100–160 ms, tooltip/popover 125–200 ms, dropdown 150–250 ms, modal/
  drawer 200–500 ms, reveal/wipe 300–500 ms.

## Review checklist (run it in this order)

1. **Frequency tier** named for each animated element — anything at 100+/day with motion is
   a finding.
2. **Acknowledgement** under 100 ms on the element acted on, for every mutating action.
3. **Identity preserved** in transitions: same node or shared `view-transition-name`.
4. **No hard stops** in any drag; overscroll has resistance and a settle.
5. **Reveals** use clip/mask with direction, not opacity alone.
6. **One focus** per view; scrim ≤60% opacity, focused node unblurred.
7. **Targets** ≥44×44 pt / 48×48 dp, ≥8 px apart, primary action in the thumb arc.
8. **Choices** ≤7 visible per group, one primary action.
9. **No silent waits** >400 ms; skeletons match final layout; no spinner under 1 s.
10. **`prefers-reduced-motion`** honored on every rule above, content still reachable.

Report findings as: rule → file/line → what the user feels ("the drag dies at the edge,
reads as frozen") → the smallest fix. Keep rules that already pass out of the report.

## Anti-patterns seen when these rules get over-applied

* Wrapping a whole app in a page-transition so every route cross-fades — the user loses the
  sense of place, and back-navigation feels slow.
* Scale-bouncing every button on hover (rule 1 applied to rule 7's high-frequency tier).
* Blur filters animating on scroll — the single fastest way to melt a mid-range phone.
* Mask reveals on a table of data, so rows arrive after the user already started reading.
* "Cut the menu" taken to mean hiding navigation behind a hamburger on desktop.

## How to verify it, not just claim it

* Throttle CPU 4× in devtools and retest. Motion that is smooth on a laptop is often 20 fps
  on a phone.
* Record and step frame by frame (`ffmpeg -i rec.mp4 -vf fps=30 frame_%03d.png`) to catch the
  flicker between two cross-faded icons and the layout shift inside a morph.
* Toggle OS "reduce motion" and walk the flow — every end state must be reachable.
* Click twice fast on every mutating control: if you can fire it twice, the guard is missing
  above the animation.
