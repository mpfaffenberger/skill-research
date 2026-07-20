---
name: carbon
description: IBM's open-source enterprise design system. Built on a strict token-based foundation with IBM Plex typography and the iconic IBM Blue. Use for cloud dashboards, enterprise B2B, technical data products, and any product where rigor, accessibility, and information density matter more than delight.
license: Complete terms in LICENSE.txt
---

# Carbon Design System (IBM)

Carbon is IBM's open-source enterprise design system. It is built for products where rigor, consistency, accessibility (WCAG 2.1 AA across the board), and information density matter more than delight. The aesthetic is unmistakable: IBM Plex (sans + mono + serif), IBM Blue (#0f62fe), strict 8px grid, hairline 1px borders, and small (0px corner) radii that read "this is software." It is the visual language of IBM Cloud, Watson, and the majority of large-bank and large-pharma enterprise consoles.

## The system

**Color.** Token-based, theme-aware. Two themes: White (g100, g90, g80, g10) and Gray 10 (g100, g90, g80, g10).

- Page background: `#ffffff` (White) or `#161616` (Gray 100) for dark mode
- Layer 01: `#f4f4f4` (Gray 10) — light surface
- Layer 02: `#e0e0e0` (Gray 20)
- Field 01: `#ffffff` — input background
- Text Primary: `#161616` (Gray 100)
- Text Secondary: `#525252` (Gray 70)
- Text Helper: `#6f6f6f` (Gray 60)
- Text on Color: `#ffffff`
- Border Subtle: `#e0e0e0` (Gray 20)
- Border Strong: `#8d8d8d` (Gray 50)
- Accent: IBM Blue `#0f62fe` (interactive primary), `#002d9c` (hover), `#0353e9` (focus)
- Support Red `#da1e28`, Green `#24a148`, Yellow `#f1c21b`, Purple `#8a3ffc`, Cyan `#1192e8`, Teal `#0072c3`, Magenta `#ee539b`, Orange `#ff832b`

The palette is intentional. IBM Blue is *the* interactive color. Status colors are semantic and distinct. No soft gradients. No rainbow accents.

**Typography.** Three faces — IBM Plex Sans (body), IBM Plex Mono (code/numerals), IBM Plex Serif (display, rare).

- Body: **IBM Plex Sans** weight 400, size 16px (default), line-height 1.5
- Display: IBM Plex Sans weight 600 (light or regular for large sizes)
- Mono: **IBM Plex Mono** for code, IDs, tabular numerals
- Scale: 12, 14, 16, 18, 20, 24, 28, 32, 36, 42, 48, 54, 60 (16 increments at large sizes)
- Display 01: 54/60, weight 300 (Light)
- Display 02: 42/50, weight 300
- Heading 01: 32/40, weight 600
- Heading 02: 28/36, weight 400
- Heading 03: 24/30, weight 400
- Body 01: 16/24, weight 400
- Body 02: 16/24, weight 400
- Caption: 12/16, weight 400
- Label: 12/16, weight 400

Plex is technical. It is not Helvetica, not Inter, not a "designed for screens" face. The "P" has a distinctive cut. The "g" is single-storey. Use it confidently — pair only with Plex Mono or Plex Serif, never Inter or Roboto.

**Spacing.** Strict 8px grid (with 4px micro-step).

- Spacing tokens: `$spacing-01` 2px, `$spacing-02` 4px, `$spacing-03` 8px, `$spacing-04` 12px, `$spacing-05` 16px (1rem), `$spacing-06` 24px, `$spacing-07` 32px, `$spacing-08` 40px, `$spacing-09` 48px, `$spacing-10` 64px, `$spacing-11` 80px, `$spacing-12` 96px
- Default page padding: `padding-left/right: $spacing-05` (16px) mobile, `$spacing-07` (32px) tablet, `$spacing-09` (48px) max desktop
- Section vertical rhythm: `$spacing-10` (64px) mobile, `$spacing-12` (96px) desktop
- Card padding: `$spacing-05` (16px) standard, `$spacing-06` (24px) generous
- Stack gap: `$spacing-05` (16px) within, `$spacing-07` (32px) between

Carbon is *not* generous. Information density is the point. A 16px gap is normal. A 48px gap is large. Anything beyond 64px between sections feels wrong.

**Corners.** Small. Mostly square.

- Default: `0px` (none) for inputs, tiles, structural blocks
- Tags: `0px` — tags are square by convention
- Cards: `0px` or very rare `1px` — never more than `2px`
- Buttons: `0px` — Carbon buttons are square
- Modals: `0px` (or rare 1px)

Carbon is square. The 0px radius is signature. Pill shapes (`border-radius: 999px`) are reserved for status indicators only. This is the strongest visual tell of Carbon.

**Borders.** Hairlines, 1px, expressive.

- Default border: `1px solid $border-subtle` (Gray 20)
- Strong border: `1px solid $border-strong` (Gray 50) — for emphasis
- Focus: `2px solid $focus` (IBM Blue) inset or 1px outside with offset
- No thick borders. No decorative borders.

Carbon relies on borders, not shadows, for separation. The 1px gray hairline is everywhere.

**Shadows.** Almost none. Used sparingly and only when absolutely necessary.

- `$shadow-1`: `0 1px 2px rgba(0,0,0,0.20)` — toast or popover
- `$shadow-2`: `0 2px 4px rgba(0,0,0,0.20)` — modal
- Avoid colored shadows entirely. Avoid shadows on cards.

Carbon uses shadows only for floating elements (teleported UI). Cards use borders.

## Layout principles

**Hierarchy through density and weight, not elevation.**

The recommended (middle) tier is signaled by exactly four cues, used together:
1. The card has a stronger border (1px `$border-strong` or 2px IBM Blue border) — no shadow
2. The CTA button is solid in IBM Blue (`#0f62fe`), not outline
3. A small "Most popular" or "Recommended" tag *above* the card name, in IBM Blue on white (square, not pill)
4. The card may be sized slightly taller or have additional emphasis (a feature the others don't have)

Other tiers use:
- White background
- 1px `$border-subtle` border
- Ghost or outline CTA (`background: transparent; border: 1px solid $border-strong`)

**Container width.** Max-width 1584px (`$container-max-width`). Pricing grids fit 3 cards of 384-432px each with `$spacing-07` (32px) gap.

**Asymmetric hero.** Strong preference for text-left, product-right layouts with a 2-column grid (8 of 16 cols for copy, 7 of 16 for visual + 1 col gap). Mobile stacks with visual below text.

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 enterprise customer logos (Gray 60 monochrome, single-row, smaller than marketing pages)
- Stat strip with 3-4 metrics (IBM Plex Mono numerals + small label)
- Compliance badges (SOC 2, GDPR, ISO 27001, HIPAA) as small tags with square corners, 1px border
- Testimonial block with 32x32 avatar, name, role, company, quote

## Component conventions

**Buttons.** Three styles, all 48px tall (NOT 40px).

- Primary: `background: #0f62fe; color: #ffffff; padding: 16px` — single most important action
- Secondary: `background: #393939; color: #ffffff` — solid dark
- Tertiary: `background: transparent; color: #0f62fe; border: 1px solid #0f62fe` — outline
- Ghost: `background: transparent; color: #161616` — destructive or low-priority

Height: 48px (3rem) default, 32px (2rem) small, 40px (2.5rem) field. Radius: 0px (square). Font: IBM Plex Sans 14px weight 400.

**Inputs.** Square, 40px tall.

- Height: 40px (2.5rem)
- Border: 1px solid `$border-strong` resting, 2px solid `$focus` focus
- Radius: 0px (square — Carbon signature)
- Padding: 16px
- Label above input, helper text below in `$text-helper`

**Cards.** Square, hairline border, NO shadow.

- Padding: 16px or 24px
- Border: 1px solid `$border-subtle` resting
- Radius: 0px (square)
- Background: `$layer-01` (#f4f4f4 light surface) or `#ffffff`
- Hover: background lightens by one shade

Cards in Carbon are NOT elevated. They are bordered. The square corner + hairline is the strongest visual signal.

**Tags and status.**

- Square corners (0px) — NOT pill
- Padding: 8px 12px
- Border: 1px solid `$border-subtle`
- Background: `$layer-accent` (#e0e0e0) or transparent
- Font: IBM Plex Sans 12px weight 400
- Status indicator: green/yellow/red dot, NOT pill, with 1px label border

A "Most popular" tag in Carbon is a square tag, not a pill. This is a signature difference from Tailwind-based systems.

**Navigation.** Header is 48px or 64px tall, NOT 64px luxury.

- Logo left, primary nav center, account/help/CTA right
- Background: `$layer-01` or `#ffffff` solid — no blur
- Active state: 3px IBM Blue underline (`border-bottom: 3px solid #0f62fe`) on nav item, NOT subtle

Carbon has *no* sticky-blur nav. Solid, simple, square.

**Tables (the workhorse).**

- Header `$layer-02` background, `font-weight: 600`
- Zebra striping optional via `$layer-01` on alternate rows
- Cell padding 16px
- 1px `$border-subtle` between rows

## Trust and compliance

Carbon is built for trust. Compliance is a first-class design concern:
- SOC 2 / GDPR / ISO badges: small square tags with 1px border, IBM Plex Sans 12px
- "Trusted by" logo bars: 5-6 grayscale logos, single row, smaller than Tailwind systems
- Stats: 36-42px IBM Plex Sans Light, NOT bold; tabular Plex Mono on numbers
- Status indicator: green dot + 12px Plex Sans label — NOT pill

## What NOT to do

- Don't add rounded corners. Carbon is square. (This is the #1 mistake people make adapting Carbon.)
- Don't add soft shadows to cards. Carbon uses borders.
- Don't use a serif display face. Plex Sans Light at large size replaces the need.
- Don't add a rainbow of accents. IBM Blue + semantic colors only.
- Don't use a non-Plex typeface. Plex is the visual identity.
- Don't add decorative dividers or SVG waves.
- Don't use balloon-type pill badges. Carbon tags are square.
- Don't animate gratuitously. Carbon uses motion for loading states only.

## Tone

Technical, plain, declarative. Buttons say what they do: "Continue," "Submit," "Save." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs. Active voice. Sentence case for headings and buttons.
