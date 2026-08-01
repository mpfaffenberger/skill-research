---
name: blueprint
description: Palantir's open-source data-dense UI toolkit for desktop-grade web applications. Optimized for technical products where information density, keyboard-first interactions, and dense data displays matter more than marketing polish. Use for engineering tools, dashboards, IDEs, and any product where power users live.
license: Complete terms in LICENSE.txt
---

# Blueprint (Palantir)

Blueprint is Palantir's UI toolkit for the desktop-grade web. It is built for power users — engineers, analysts, ops teams — who need to scan dense data fast. The aesthetic is technical and unmistakable: 2px radii, no rounded pill badges, a constrained gray-and-blue palette, dense tables, and a focus on inputs over marketing polish. It is the visual language of Palantir Foundry, Polaris, and a generation of fintech/quant dashboards.

## The system

**Color.** Cool gray + blueprint blue. Two themes: light (default) and dark.

- App background: `#f6f7f9` (light) or `#252a31` (dark)
- Surface: `#ffffff` (light) or `#2f343c` (dark)
- Surface elevated: `#ffffff` with shadow
- Foreground Primary: `#11181c` (light) or `#f6f7f9` (dark)
- Foreground Secondary: `#5c7080` (light) or `#abb3bf` (dark)
- Foreground Hint: `#5c7080` opacity 0.6
- Border: `#e1e8ed` (light) or `#404854` (dark)
- Divider: `#e1e8ed` opacity 0.5
- Accent: Blueprint Blue `#215db0` (intents.primary), `#18599f` (hover), `#1a4e88` (active)
- Intents:
  - Primary: `#215db0` (blue)
  - Success: `#1c6e42` (green)
  - Warning: `#c87619` (amber/orange)
  - Danger: `#ac2f33` (red)
- Semantic: `#738091` (gray)

The palette is *intentionally cool*. Blues and grays dominate. There is no warm accent — no orange CTA, no purple. Blueprint is a tool for working, not marketing.

**Typography.** System fonts default; optionally Inter for body, plus strict type scale.

- Body default: System UI stack (`-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Oxygen, Ubuntu, Cantarell, sans-serif`)
- Recommended: **Inter** for body, **JetBrains Mono** for tabular numerals/code
- Scale: 11, 12, 14, 16, 18, 20, 24, 28, 32
- H1: 28/36px weight 700
- H2: 24/32px weight 600
- H3: 20/28px weight 600
- H4: 18/24px weight 600
- H5: 16/22px weight 600
- Body: 14/20px weight 400
- Caption: 12/16px weight 400
- Code: 13/20px JetBrains Mono weight 400

Blueprint does NOT use a display face. Inter at the right weight and size carries the page. The lack of personality is the personality.

**Spacing.** 10px base grid (NOT 4px or 8px). Blueprint uses 10px because 10px is divisible into most reasonable densities.

- Spacing tokens: 5, 10, 15, 20, 30, 40, 50, 60, 80, 100
- Default page padding: 20px mobile, 30px tablet, 40px desktop
- Section vertical rhythm: 40-50px mobile, 60-80px desktop
- Card padding: 15px compact, 20px standard
- Stack gap: 10px within, 15-20px between, 30-40px sections

10px is dense. Blueprint is *not* generous with whitespace. A 60px section gap is large; 40px is normal.

**Corners.** Small and uniform. 2px standard, 0px for inputs.

- Default: `border-radius: 2px` for buttons, inputs, badges
- Cards: `border-radius: 3px` (very rare 4px)
- Modals: `border-radius: 4px`
- Tags/pills: `border-radius: 2px` — NEVER pill
- Inputs: `border-radius: 0px` (square)

2px is the signature. Pills are reserved for status indicators only (and even then, often square). This is the strongest visual tell of Blueprint.

**Borders.** Hairlines, 1px, expressive.

- Default border: `1px solid #e1e8ed`
- Strong border: `1px solid #5c7080` — for emphasis
- Focus: `1px solid #215db0` outline, 1px offset
- No thick borders. No decorative borders.

**Shadows.** Almost none. Used sparingly.

- Card resting: `0 1px 1px rgba(16,22,26,0.04), 0 1px 4px rgba(16,22,26,0.06)` (extremely subtle)
- Card hover: `0 1px 2px rgba(16,22,26,0.08)`
- Modal: `0 0 0 1px rgba(16,22,26,0.1), 0 10px 40px rgba(16,22,26,0.2)`
- Popover: `0 0 0 1px rgba(16,22,26,0.1), 0 4px 11px rgba(16,22,26,0.12)`

Blueprint shadows use *dark* color (rgba 16,22,26 — a near-black), not Tailwind's pure black. The shadows are subtle and short-spread.

## Layout principles

**Hierarchy through density and weight, not elevation.**

The recommended (middle) tier is signaled by exactly four cues, used together:
1. The card has a 2px border in Blueprint Blue (`#215db0`) — slightly thicker than other tiers
2. The CTA button is solid in Blueprint Blue (`#215db0`), not outline
3. A small "Most popular" label above the card name in Blueprint Blue text (NOT badge — small text label)
4. The card may have a stronger shadow or a small icon to set it apart

Other tiers use:
- White background
- 1px `#e1e8ed` border
- Subtle outline CTA (`background: #ffffff; border: 1px solid #5c7080`)

**Container width.** Max-width 1200px (Blueprint is conservative — not 1280, not 1440). Pricing grids fit 3 cards of 360-380px each with 20-30px gap.

**Asymmetric hero.** Two-column grid (5/12 + 7/12 or 7/12 + 5/12). Mobile stacks vertically with visual below text.

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 enterprise customer logos (gray monochrome, single-row, smaller than marketing pages)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001, HIPAA) as small tags with 1px border — NOT pill
- Testimonial block with avatar, name, role, company, quote

## Component conventions

**Buttons.** Three styles, 30px tall (NOT 36 or 40).

- Primary: `background: #215db0; color: #ffffff; padding: 10px 16px` — solid
- Secondary: `background: #f6f7f9; color: #11181c; border: 1px solid #5c7080` — outline
- Minimal: `background: transparent; color: #215db0; border: none` — link
- Disable/disabled: `background: rgba(115,128,145,0.2); color: rgba(115,128,145,0.6)` — grayed

Height: 30px (compact), 40px (default), 50px (large). Radius: 2px (Blueprint signature). Font: 14px weight 500. Padding: 10px 14px.

**Inputs.** 30px tall, square.

- Height: 30px (compact), 36px (default)
- Border: 1px solid #5c7080 resting, 1px solid #215db0 focus
- Radius: 0px or 2px
- Padding: 8px 10px
- Label above input, helper text below in 12px #5c7080

**Cards.** Square, hairline border, very subtle shadow.

- Padding: 15px compact, 20px standard
- Border: 1px solid #e1e8ed resting
- Radius: 2-3px
- Background: #ffffff
- Hover: shadow-md transition

Cards in Blueprint are *barely* elevated. The shadow is a single-pixel, and that's the maximum.

**Tags and status.**

- Square corners (2px) — NOT pill (this is a strong Blueprint tell)
- Padding: 4px 8px
- Border: 1px solid #e1e8ed
- Background: #f6f7f9 (gray)
- Font: 12px weight 500
- Status indicator: small colored dot + 12px label (square)

A "Most popular" tag in Blueprint is a square tag with 2px corners, not a pill. This is a signature difference from Tailwind-based systems.

**Navigation.** Header is 50px tall, NOT 64px.

- Logo left, primary nav center or right, account/help/CTA right
- Background: #f6f7f9 or #ffffff solid
- Active state: subtle Blueprint Blue text or 2px bottom border

Blueprint has *no* sticky-blur nav. Solid, simple, square.

**Tables (the workhorse — Blueprint excels here).**

- Header #f6f7f9 background, font-weight 600
- Zebra striping via #f6f7f9 on alternate rows
- Cell padding 10px 10px (compact)
- Sticky header for scrollable tables
- Border-bottom 1px #e1e8ed between rows

## Trust and compliance

Blueprint is built for trust. Compliance is a first-class design concern:
- SOC 2 / GDPR / ISO badges: small square tags with 1px border, 12px weight 500
- "Trusted by" logo bars: 5-6 grayscale logos, single row, smaller than Tailwind systems
- Stats: 28-32px weight 600 (NOT bold black like Tailwind) — restrained
- Status indicator: green dot + 12px label — NOT pill

## What NOT to do

- Don't add rounded pill badges. Blueprint is square with 2px radii (this is the #1 mistake).
- Don't use a soft drop shadow on cards. Blueprint shadows are subtle.
- Don't use a display face. Inter alone is the personality.
- Don't add a rainbow of accents. Blueprint Blue + semantic colors only.
- Don't use a non-Inter typeface for body. Inter or system stack.
- Don't add decorative dividers or SVG waves.
- Don't balloon-type pill badges. Tags are square.
- Don't animate gratuitously. Blueprint uses motion for loading states only.
- Don't add a warm accent color (orange, pink, etc.).

## Tone

Technical, plain, declarative. Buttons say what they do: "Continue," "Submit," "Save." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs. Active voice. Sentence case for headings and buttons.
