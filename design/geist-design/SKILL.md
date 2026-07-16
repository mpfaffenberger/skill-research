---
name: geist-design
description: Vercel's Geist design language for building modern, dev-focused B2B SaaS interfaces. Restrained minimalism, mono-numerals, neutral palette, dark-mode native. Use when building dev tools, infrastructure products, or technical SaaS where clarity and density matter more than warmth.
license: Complete terms in LICENSE.txt
---

# Geist Design

Approach this as a designer at Vercel building for engineers. The audience is technical, skeptical, and busy. Every pixel must earn its place. The aesthetic is restrained minimalism — quiet, precise, slightly cold. Density over decoration. Code-quality typography. Optimize for "looks like Linear meets Vercel meets Geist UI."

## Core principles

**Density over decoration.** Geist favors compact, information-rich layouts. Padding is measured in 4 and 8 increments, never larger than 24 unless structurally necessary. Whitespace is used as a separator, not as a luxury.

**Neutral palette by default.** The base is monochromatic — zinc/graphite grays with paper white. Color appears only when it earns meaning (CTAs, status, recommended tier). Never decorate with color; every accent is functional.

**Mono for data.** All numerals, IDs, technical labels, and version strings use Geist Mono. Display sizes for prices and metrics. Body for prose. This three-way split (display/body/mono) creates instant visual hierarchy without resorting to weight tricks.

**Dark-mode native.** Design dark-first, derive light as a mode. Dark backgrounds (near-black with subtle warmth) read as more premium and let code/numeric accents pop. Light mode is a fallback, not the default.

**8px grid.** Everything snaps to an 8px scale with 4px sub-units. Borders are 1px solid at low contrast. Shadows are minimal (0 1px 2px) and reserved for floating elements only. No glassmorphism, no big drop shadows.

**Type scale:** 12 / 14 / 16 / 20 / 24 / 32 / 48 / 64. Weights: 400 (body), 500 (UI labels), 600 (display only). Line heights: 1.4 body, 1.1 display, 1.0 for numerals.

## Typography

**Primary:** Geist Sans (variable: weight 100–900, opsz for optical size). Use opsz=14 for UI text, opsz=24+ for display.

**Numeric/Code:** Geist Mono (variable). Use for prices ($49/mo), version tags (v2.4.1), IDs (sk_live_), and tabular data.

**Voice:** Three typefaces doing distinct jobs:
- Display (Geist Sans opsz 32+) for headlines and tier names
- Body (Geist Sans opsz 14) for descriptions and feature lists
- Mono (Geist Mono) for prices, IDs, code snippets, technical specs

Never bold body text. Bold only when structurally required (display, headings). Use italic only for semantic emphasis (term being defined, foreign phrase).

## Color & contrast

**Base palette:**
- Ink (dark): `#0A0A0A` — primary text, dark backgrounds
- Paper (light): `#FAFAFA` — primary background
- Zinc scale: `#71717A` (zinc-500), `#3F3F46` (zinc-700), `#18181B` (zinc-900)
- Border: `#E4E4E7` (light), `#27272A` (dark)

**Accent palette (use sparingly):**
- Blue (primary CTA): `#0070F3` — Vercel blue
- Recommended-tier indicator: `#0070F3` border + slight tint background
- Success: `#00DC82` (Geist green)
- Warning: `#F5A623` (muted amber, not bright)

**Contrast targets:** Body text ≥ 7:1 (AAA). UI text ≥ 4.5:1 (AA). Numerals ≥ 4.5:1 (AA). Always check WCAG AA minimum; AAA preferred for body.

**Accent rules:**
- CTA buttons: solid `#0070F3` with white text
- Recommended tier: blue border + `Recommended` badge in mono
- Never use accent for decorative purposes
- Hover states use slight opacity reduction, never color shift

## Spacing & rhythm

8px scale: 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64 / 96. Use 4 and 8 for micro-spacing (icons, padding within buttons). Use 24+ for major sections.

**Vertical rhythm:**
- Section padding: 96px desktop, 64px mobile
- Card padding: 24px (compact, never 32+)
- Between sections: 96px
- Within cards: 8–16px between elements

**Container max-widths:**
- Hero: 1024px (tight)
- Pricing grid: 1200px
- Body: 720px (prose)

## Layout & components

**Hero pattern:** Asymmetric split (60% text / 40% preview). Headline in display sans, max 64px. Subhead in body 16px gray. CTA cluster (primary + ghost). Below: small "Trusted by" bar with 6–8 logos in zinc.

**Pricing grid:** 3-column at desktop, stacks at mobile. Recommended tier is centered (middle position) with blue border, slight elevation, and a `Recommended` mono badge above the price. Other tiers are flat with borders.

**Card anatomy:**
1. Eyebrow (mono, zinc-500) — "FOR INDIVIDUALS"
2. Tier name (display sans, 24px)
3. Description (body, 14px, zinc-500)
4. Price + cadence (display + mono) — "$49/mo"
5. Feature list (compact, 14px)
6. CTA (primary or outline)

**Recommended tier markers:**
- Border: 1px solid `#0070F3` (light) or 2px (dark)
- Badge: "Recommended" in Geist Mono above price
- CTA: solid blue with white text (not outline)

**Button hierarchy:**
- Primary: solid `#0070F3` background, white text, `Start free →`
- Secondary: outline `#E4E4E7` border, ink text, `Talk to sales`
- Ghost: no border, ink text, hover zinc-100

**Trust signals:**
- Logo bar (grayscale, 50% opacity, hover 100%)
- "SOC 2 Type II" + GDPR + ISO 27001 mono badges
- Customer count or ARR mono stat ("$2.4B+ processed")

## Layout grids

**3-tier pricing:**
```
[ Starter      ] [ Pro     ] [ Enterprise      ]
[ $0/mo        ] [ $49/mo   ] [ Custom         ]
[ 3 features   ] [ 8 feat.  ] [ 12 features    ]
[ Free CTA     ] [ Pro CTA  ] [ Sales CTA      ]
```

Pro tier: blue border, "Recommended" mono badge, primary CTA. Other tiers: outline CTA.

**Asymmetric hero:**
```
┌─────────────────────────────┐
│  Headline (display 48)      │  ┌─────────┐
│  Subhead (body 16, gray)    │  │ Preview │
│  [CTA] [ghost]              │  │ Card    │
│  Trusted by (logos)         │  └─────────┘
└─────────────────────────────┘
```

## Motion & micro-interactions

Geist is restrained with motion. Use only where functional:
- Hover: 100ms ease-out, opacity or transform only
- Page load: stagger-reveal hero (100ms cascade)
- Numbers: count-up on scroll into view (600ms cubic)
- No scroll-triggered animations beyond hero + stats
- No parallax, no scroll-jacking

## Voice & micro-copy

**Tone:** Direct, technical, no fluff. "Start free" beats "Get started for free". "Talk to sales" beats "Contact us".

**Numerals & IDs:** Always in mono. Prices display in display sans for impact, mono for sub-details. Version numbers, IDs, and technical specs always mono.

**CTAs:**
- Free: `Start free →`
- Pro: `Start free →` (recommended)
- Enterprise: `Talk to sales →`
- Existing user: `Sign in`

**Anti-patterns:**
-  Generic gradients or hero blurbs
-  "Empowering", "transformative", "leverage" copy
-  Multiple CTAs per section
-  Color in decorative SVG illustrations
-  Big, soft drop shadows
-  Gradients on text
-  More than 3 typefaces on screen

## Build checklist

- [ ] Use Geist Sans + Geist Mono only
- [ ] All numerals and IDs in mono
- [ ] Recommended tier has blue border + badge
- [ ] Primary CTA is solid blue with arrow
- [ ] Neutral palette throughout; accent only for CTAs/recommended
- [ ] Dark-mode native design (light is fallback)
- [ ] 8px grid spacing throughout
- [ ] No shadows beyond minimal 0 1px 2px
- [ ] All copy is direct and technical
- [ ] Trust signals are mono badges + logos

## References & inspiration

- Vercel Geist: https://vercel.com/geist
- Linear app marketing site
- Geist UI (open source components)
- Raycast store
- Cursor marketing pages
- Cal.com design system

These are reference points, not templates. Geist Design adapts the philosophy, not the visual identity. Build for the brief, not for Vercel.
