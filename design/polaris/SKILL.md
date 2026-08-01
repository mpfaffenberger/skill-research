---
name: polaris
description: Shopify's official design system. Built for commerce and merchant-facing products, with strict accessibility, semantic tokens, and a thoughtful density system. Use for e-commerce, merchant dashboards, and any product where merchandising clarity and accessibility are first priorities.
license: Complete terms in LICENSE.txt
---

# Polaris Design System (Shopify)

Polaris is Shopify's design system for commerce. It is built for merchants — non-designers running real businesses — so accessibility, clarity, and information density matter more than delight. The aesthetic is unmistakably Shopify: Inter for body, sharp 12px radii, indigo accent, generous spacing, and a distinct "polaris" green accent for the recommended-tier CTA. It is the visual language of Shopify Admin, Shop Pay, and the entire Shopify merchant ecosystem.

## The system

**Color.** Token-based, semantic, theme-aware.

- Page background: `#ffffff` (light) or `#1a1a1a` (dark)
- Surface: `#ffffff` — card/panel
- Surface subdued: `#fafbfb` — sectioned off areas
- Surface elevated: `#ffffff` with shadow
- Foreground: `#1a1a1a` body text, `#5c5f62` subdued, `#8c9196` hint, `#bfbfbf` disabled
- Border: `#e1e3e5` (subdued), `#c9cccf` (base), `#8c9196` (strong)
- Accent: Indigo `#5c6ac4` (interactive), `#3e4e9c` (hover), `#212f7a` (active)
- Recommended CTA: Polaris Green `#008060` (interactive), `#006e52` (hover)
- Critical: `#d72c0d` (red), Warning: `#b98900` (amber), Success: `#008060` (green), Info: `#2c6ecb` (blue), Highlight: `#f3ed81` (yellow highlight)

Polaris has TWO interactive colors: Indigo for general CTAs and Green for the recommended-tier CTA and key actions (Save, Confirm, Primary CTA). Use them with discipline.

**Typography.** One face: Inter, plus a strict type scale.

- Body: **Inter** weight 400, size 14px (default), line-height 1.5
- Display: Inter weight 700 (bold)
- Mono: **JetBrains Mono** or IBM Plex Mono for tabular numerals and code
- Scale: 12, 13, 14, 15, 16, 18, 20, 24, 28, 32, 40, 48
- H1 Display: 32/40px weight 700
- H2: 28/32px weight 600
- H3: 24/28px weight 600
- H4: 20/24px weight 600
- H5: 16/20px weight 600
- Body: 14/20px weight 400
- Caption: 13/16px weight 400
- Code: JetBrains Mono 13/20px

Inter is the only face. Pair with JetBrains Mono or Plex Mono for code/numerals. Never pair with a serif display face.

**Spacing.** 4px base grid. 16px is the default.

- Spacing tokens: 4, 8, 10, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64, 80, 96
- Page padding: 16px mobile, 24px tablet, 32px desktop
- Section vertical rhythm: 64px mobile, 96px desktop
- Card padding: 16px standard, 20px generous
- Stack gap: 16px within, 20-24px between, 32-48px sections

Polaris is *moderately* generous. The default gap is 16px (more than Tailwind's 12px, less than Mantine's 20px). The rhythm is consistent — sections separated by 64-96px, content separated by 16-24px.

**Corners.** 12px standard, 8px small, 4px compact, 999px (pill) for status only.

- Default: `border-radius: 8px` for buttons, inputs, badges
- Cards: `border-radius: 12px`
- Modals: `border-radius: 16px` or 20px
- Pills (status only): `border-radius: 999px`

Polaris favors a slightly smaller radius than competitors. 8-12px is the sweet spot. Don't balloon past 20px. Pills are reserved for status (success/warning) and tags only — never CTAs.

**Borders.** Hairlines, expressive but minimal.

- Default border: `1px solid #e1e3e5` (subdued)
- Strong border: `1px solid #c9cccf` (base) — for emphasis
- Focus: `2px solid #5c6ac4` (indigo), 2px offset
- No thick borders. No decorative borders.

**Shadows.** Soft, low-spread, layered.

- Card resting: `0 1px 0 rgba(0,0,0,0.05)` (subtle)
- Card hover: `0 4px 12px rgba(0,0,0,0.08)`
- Modal: `0 12px 36px rgba(0,0,0,0.16)` with backdrop blur
- Popover: `0 6px 18px rgba(0,0,0,0.12)`

Polaris shadows are *subtle*. The card shadow is a single pixel — not a Tailwind shadow-lg.

## Layout principles

**Hierarchy through scale and color, not decoration.**

The recommended (middle) tier is signaled by exactly four cues, used together:
1. The card has a 2px border in Polaris Green (`#008060`)
2. The CTA button is solid in Polaris Green (`#008060`) — not Indigo
3. A small "Most popular" badge above the card name in Polaris Green
4. The card may have slightly more padding (20px vs 16px) or scale up by 4px

Other tiers use:
- White background
- 1px border in `#c9cccf` (base)
- Indigo CTA (`#5c6ac4`)

**Container width.** Max-width 1200px or 1280px (use 1280px default). Pricing grids fit 3 cards of 384-400px each with 20-24px gap.

**Asymmetric hero.** Strong preference for text-left, product-right layouts. The hero is two columns: a copy column and a visual column (product UI mockup or dashboard preview). On mobile, stack vertically with the visual *below* the headline.

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 customer logos (gray, monochrome, single-row)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001) as small pills with 1px border
- Testimonial block with avatar (32x32 rounded-full), name, role, company, 1-2 line quote

## Component conventions

**Buttons.** Three styles, used with discipline.

- Primary: `background: #5c6ac4` (indigo) or `#008060` (Polaris Green for recommended) — solid, white text
- Secondary: `background: #ffffff; color: #1a1a1a; border: 1px solid #c9cccf` — outline
- Tertiary: `background: transparent; color: #5c6ac4` — link-style
- Destructive: `background: #ffffff; color: #d72c0d; border: 1px solid #d72c0d` — outline critical

Height: 36px default, 44px hero CTAs, 28px compact. Radius: 8px (Polaris signature). Font: Inter 14px weight 500. Padding: 16px horizontal.

**Inputs.** Single style, 36px tall.

- Height: 36px
- Border: 1px solid `#c9cccf` resting, 2px `#5c6ac4` focus
- Radius: 8px
- Padding: 12px horizontal
- Label above input, helper text below in `#5c5f62` 13px

**Cards.** The most-used component.

- Padding: 16px standard, 20px generous
- Border: 1px solid `#e1e3e5` resting
- Radius: 12px
- Background: `#ffffff`
- Hover: 0 4px 12px rgba(0,0,0,0.08), transition 200ms

Cards in Polaris are *gently* elevated. The shadow is subtle, single-pixel, and only the resting state.

**Badges and pills.**

- Height: ~24px
- Padding: 6px 10px
- Border: 1px optional
- Radius: 999px (pill) for status badges
- Radius: 8px for non-status badges
- Font: Inter 12px weight 500

A "Most popular" badge is a single Polaris Green pill (`#008060` background, white text), often with a small icon.

**Navigation.** Header is 56px tall.

- Logo left, primary nav center or right, account/help/CTA right
- Background: `#ffffff` solid — no blur
- Active state: subtle Polaris Green underline (2px) or text color change

Polaris has *no* sticky-blur nav. Solid, simple, square.

**Tables (if used for comparison).**

- Header `#fafbfb` background, `font-weight: 600`
- Zebra striping optional via `#fafbfb` on alternate rows
- Cell padding 16px

## Trust and compliance

Treat trust signals as design material:
- SOC 2 / GDPR / ISO badges: small pills with 1px border
- "Trusted by" logo bars: 5-6 grayscale logos, single row
- Stats: large numbers + small labels, tabular numerals
- Status indicator: green dot + "All systems operational" in 12px

## What NOT to do

- Don't add a third interactive color beyond Indigo and Polaris Green. Two is the limit.
- Don't use emoji as icons (or use them very sparingly).
- Don't gradient-fill large areas. The system is flat.
- Don't balloon radii past 20px.
- Don't use drop shadows with color tints.
- Don't pull in unrelated typefaces (no serif display, no display script).
- Don't add decorative dividers (SVG waves, dotted lines, etc.).
- Don't animate everything. One orchestrated moment is worth more than ten scattered effects.

## Tone

Conversational, plain, active voice. Buttons say what they do: "Start free trial," "Talk to sales," "Get a demo." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs.
