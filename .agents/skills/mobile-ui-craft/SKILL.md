---
name: mobile-ui-craft
description: >-
  Mobile UI design and polish workflow combining jakubkrehel/skills craft
  (better-ui, better-typography, better-layout, better-colors,
  better-accessibility, better-writing), anti-AI-slop guardrails, and
  ui-ux-pro-max mobile ergonomics. Use when designing, auditing, or polishing
  mobile screens (Stitch HTML or React Native / Expo) to ensure production-grade
  visual craft, zero AI clichés, and one-handed thumb ergonomics.
---

# Mobile UI Craft (Anti-Slop + Jakub Krehel + Mobile Ergonomics)

Use this skill whenever creating, reviewing, or polishing mobile app screens so
every interface feels intentionally engineered rather than generically
AI-generated.

---

## 1. Anti-AI-Slop Guardrails (Zero Clichés)

- **No decorative filler:** Ban neon/purple gradients, glassmorphism, floating
  marketing hero banners, random decorative emojis, and generic 3-column KPI
  bloat that does not serve a real user task.
- **No middle-dot (`·`) connectors:** Never chain metadata or titles with middle
  dots (`D-014 · Si Belang`, `12 Nov · Reproduksi · Pak Slamet`,
  `ESP32-01 · 134,2 kHz`) — that pattern reads as generic AI output. Instead,
  separate distinct fields with clean spatial layout (stacked lines, spaced flex
  columns, subtle pills/badges, or natural Indonesian punctuation like commas or
  parentheses only where grammatical).
- **Token fidelity:** Read and use the project's existing design system tokens
  (`DESIGN.md` / `tailwind.config.js` / theme file) instead of inventing ad-hoc
  hex colors, shadows, or radii.
- **One job per card:** Every card or row must map directly to a user workflow
  or domain requirement. Remove redundant subtitles, duplicate status badges,
  and decorative dividers.

---

## 2. Interface Craft (`jakubkrehel/skills`)

### Surface & Optical Polish (`better-ui`)
- **Concentric border radii:** Nested containers must step down cleanly
  (`innerRadius = max(4px, outerRadius - padding)`). Example: `16px` outer card
  with `12–16px` padding holds `8px`–`10px` inner chips/inputs, never `16px`
  nested inside `16px`.
- **Optical alignment:** Align icons to text cap-height, keep icon stroke
  weights consistent across a screen, and ensure circular icon buttons center
  directional arrows optically.
- **Restrained elevation:** Prefer crisp `1px` structural borders and tonal
  surface shifts over muddy multi-layered drop shadows.

### Typography (`better-typography`)
- **Tabular numerals:** Always apply `tabular-nums` (`font-variant-numeric:
  tabular-nums`) to measurements, weights (`31,4 kg`), percentages (`+4,7%`),
  dates, timers, and RFID codes so columns align vertically and do not jitter.
- **Unbroken identifiers:** Never let permanent IDs (`SHP-0014`, `ESP32-01`) or
  short numeric units wrap across lines (`whitespace-nowrap`).
- **Hierarchy discipline:** Limit each card to at most 3 distinct visual weights
  (primary value, label/title, muted metadata). Use `text-pretty` on helper
  paragraphs to prevent orphan words.

### Layout & Grouping (`better-layout`)
- **Proximity & rhythm:** Use a consistent `4px` / `8px` spacing grid. Tighter
  spacing (`4–8px`) binds related label-value pairs; looser spacing (`16–20px`)
  separates distinct sections.
- **No dead voids:** Balance vertical rhythm so screens feel intentional without
  arbitrary 200px+ empty gaps above footer buttons.
- **Truncation safety:** Put `min-w-0` on flex children with `truncate` so long
  names or notes never push trailing badges or weights off-screen.

### Color & Accessibility (`better-colors`, `better-accessibility`)
- **Contrast floor:** Meet WCAG AA — at least **4.5:1** for body/label text and
  **3:1** for large text, icons, and input borders (critical for outdoor/barn
  daylight legibility).
- **Semantic restraint:** Reserve brand primary for key actions and active
  states, amber/warning for pending/sync/deactivation states, and red strictly
  for destructive or error states.
- **Accessible controls:** Every icon-only button requires `aria-label`; every
  input requires a `<label for="...">`; active chips/tabs declare
  `aria-pressed` or `aria-selected`; focusable controls expose
  `focus-visible:ring-2`.

### Microcopy & Motion (`better-writing`, `better-motion`)
- **Actionable labels:** Use concrete verbs (*Simpan Penugasan Tag*, *Pindai
  Ulang*, *Simpan Catatan*) instead of vague labels (*Submit*, *OK*, *Done*).
- **Snappy transitions:** Keep state transitions to `100–200ms` `ease-out` and
  animate only `transform`, `opacity`, `background-color`, or `border-color`.

---

## 3. Mobile Ergonomics (`ui-ux-pro-max`)

- **Minimum touch targets:** Every tappable control (buttons, top-bar icons,
  filter pills, tabs, chips, close/back triggers) must be at least **44×44 px**
  (`min-h-11 min-w-11`), with primary CTAs at **48–52 px** (`min-h-12`).
- **Tap collision buffer:** Maintain at least **8px** (`gap-2`) between adjacent
  interactive controls to prevent accidental mis-taps during one-handed field
  use.
- **Thumb-zone ergonomics:** Anchor primary CTAs, bottom navigation, and
  one-handed creation triggers in the lower screen zone. Separate destructive
  actions (e.g. *Lepas Tag RFID*) visually and spatially from primary confirm
  buttons.
- **Scroll & inset clearance:** When a screen has a fixed bottom navigation bar,
  sticky action footer, or FAB, add generous bottom padding (`pb-24` to `pb-28`)
  to the scrollable content so the last list item is never hidden underneath.
- **Touch-native feedback (no hover reliance):** Never rely on `:hover` alone
  for meaning or interactivity. Every tappable element must provide immediate
  pressed feedback (`active:scale-[0.98]`, `active:opacity-80`, or
  `active:bg-*`) without causing layout shift.

---

## 4. Audit Checklist (Run Before Marking Done)

1. Are all interactive targets ≥ 44×44 px (and primary CTAs ≥ 48 px) with ≥ 8px
   gap between neighbors?
2. Are all primary actions reachable in the thumb zone, with fixed bars/FABs
   never covering scrollable content?
3. Are all numbers, weights, dates, and IDs using `tabular-nums` and
   `whitespace-nowrap` where needed?
4. Do all nested cards/chips follow concentric radius math and clean `4/8px`
   spacing rhythm?
5. Do all icon buttons, inputs, tabs, and chips have proper ARIA attributes,
   daylight-safe contrast, and `active:` pressed states (no hover-only cues)?
6. Has every screen been rendered at `390px` width and visually inspected for
   clipping, wrapping, and visual balance?
