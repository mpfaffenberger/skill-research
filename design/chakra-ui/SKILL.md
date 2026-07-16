---
name: chakra-ui
description: Modern React component library built on Emotion. Composable, theme-able, accessible by default. Use for B2B SaaS, dashboards, and product UIs that need a clean, modern aesthetic with strong accessibility primitives and a flexible theming model.
license: Complete terms in LICENSE.txt
---

# Chakra UI Design System

Chakra UI is a modular, accessible component library that gives you the building blocks you need to build your React applications. The aesthetic is clean, modern, and developer-friendly: thoughtful defaults, restrained palette, accessible primitives, and a flexible theming model that adapts to your brand without becoming a hostage to it.

The library is opinionated where it matters (accessibility, responsive props, sensible defaults) and unopinionated where it doesn't (color values, typography choices). This means you get a real system to work within, not a finished design to be memorized.

## The system

**Color.** Gray-scale neutrals + a single primary scale + semantic colors only when needed.

- Base background: `white` (#FFFFFF) for page, `gray.50` (#F7FAFC) for subtle surface elevation
- Foreground/text: `gray.900` (#1A202C) for headings, `gray.700` (#2D3748) for body, `gray.500` (#718096) for muted, `gray.400` (#A0AEC0) for low-emphasis
- Border: `gray.200` (#E2E8F0) hairlines — 1px solid throughout
- Surface elevation: `gray.50` (#F7FAFC) on `white` for alternating sections
- Primary accent: `blue.500` (#3182CE) — used for CTAs, links, the recommended tier badge
- Tints: `blue.50` (#EBF8FF) for subtle backgrounds (badge fills, hover states)

The palette is intentionally small. One primary accent + semantic gray + one border color = restraint. Don't introduce secondary accents. If you need a second color, you've moved past the system.

**Typography.** Inter as the system face, one weight scale.

- Default: **Inter** (or system stack: `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`)
- Display weight: 700 for H1/H2, 600 for H3/H4
- Body weight: 400 for prose, 500 for emphasis, 600 for buttons
- Tracking: default on body, `-0.01em` on H1, `-0.005em` on H2
- Type scale: 12 / 14 / 16 / 18 / 20 / 24 / 30 / 36 / 48 / 60 (text-xs → text-6xl equivalent)
- Line height: tight (1.25) for headings, default (1.5) for body, relaxed (1.7) for marketing copy
- Numerals: tabular numerals (`font-variant-numeric: tabular-nums`) on prices and stats

No display face. Inter carries the whole page. This is a restraint choice — Chakra doesn't try to be a magazine.

**Spacing.** 4px base grid, multiples of 4.

- Use the Chakra spacing scale: 1 (4px), 2 (8px), 3 (12px), 4 (16px), 5 (20px), 6 (24px), 8 (32px), 10 (40px), 12 (48px), 16 (64px), 20 (80px), 24 (96px)
- Default page padding: 16px mobile / 32px tablet / 48px desktop
- Section vertical rhythm: 64px mobile / 96px desktop
- Card padding: 24px standard, 32px generous
- Stack gap: 16px within, 32px between, 48px sections

Generous but not lavish. Chakra believes in *just enough* white space. Never excessive.

**Corners.** Default radius per context.

- Default: 6px (`md`) for buttons, inputs, badges
- Cards: 8px (`lg`) or 12px (`xl`) — never balloon past 16px unless it's a hero image
- Modals: 12px (`xl`)
- Avatars, badges, pills: 9999px (full radius)

One default, scaled by context. No more, no less.

**Shadow.** Single elevation scale, used sparingly.

- Default card: `0 1px 3px rgba(0,0,0,0.08)` — barely there
- Recommended tier: `0 4px 12px rgba(0,0,0,0.08)` — soft lift
- Modal: `0 10px 25px rgba(0,0,0,0.1)` — confident depth
- Hover: `0 2px 6px rgba(0,0,0,0.08)` — subtle feedback

Shadows are quiet. The page reads flat-first with depth reserved for the recommended tier and modal surfaces.

## Patterns

**Hero.** Asymmetric, two-column at md+ breakpoint, stacked on mobile.

- Eyebrow (text-xs, uppercase, tracking 0.05em, blue.500): category or product type
- Headline (text-5xl mobile / text-6xl desktop, weight 700, gray.900): the value proposition
- Subhead (text-xl, weight 400, gray.700): supporting context
- CTA row: solid blue.500 primary + outline secondary, 16px gap
- Trust row: gray-700 logo strip, 6 logos, 32px gap

**Pricing tier card.** Three cards in a row, recommended tier elevated.

- Border: 1px gray.200 default, 2px blue.500 on recommended
- Background: white default, gray.50 on recommended (subtle distinction)
- Recommended badge: floating pill above the card, blue.500 fill, white text, 12px below the top edge
- Padding: 32px
- Stack gap: 16px between elements
- CTA: solid blue.500 on recommended, gray.100 on others
- Shadow: default on non-recommended, lift on recommended

**Trust strip.** Single row of brand logos.

- 6 logos, gray.700, monochrome treatment
- 32px gap between logos
- Caption above: "Trusted by teams at" — text-sm, gray.500, uppercase, letter-spaced

**Footer.** Multi-column sitemap.

- 4 columns: Product / Solutions / Resources / Company
- Logo + tagline in left column
- Compliance microcopy at bottom: SOC 2 II / GDPR / ISO 27001 — text-xs, gray.500
- Status indicator with green dot

## Voice

Chakra UI is a system, not a personality. The components are quiet so your product can speak.

- **Tone:** neutral, technical, confident
- **Headlines:** declarative, not promotional. "Predictable pricing" not "Unlock amazing savings!"
- **Body:** plain, accessible. "All plans include..." not "Take advantage of our comprehensive suite of..."
- **CTAs:** imperative, action-first. "Get started" not "Get started today!"
- **Eyebrows:** functional, not editorial. "Pricing" not "Plans & pricing"

## What this is not

- **Not Bootstrap.** No utility-first helpers in HTML. No default blue link styling. No Roboto.
- **Not Material.** No elevation theater. No FAB. No Roboto Flex. No M3 tonal palette.
- **Not Tailwind-only.** CSS-in-JS is the default — Emotion-based, themable, but still HTML-friendly when used right.
- **Not a design system that wants to be your brand.** Chakra adapts. It doesn't impose.

## Defaults to honor

When in doubt:

1. Reach for `gray.700` for body, not `gray.900` — slightly softer is the call
2. Use 32px gaps, not 24px or 48px — the magic middle
3. Default to white backgrounds, gray.50 only for alternating sections
4. CTA blue.500 only — never introduce a second accent
5. Shadow on the recommended tier, not on every card
6. Tabular numerals on prices and stats — alignment matters
7. Border radius 6px for buttons, 8px for cards — readable scale

If the page could be mistaken for any other React UI library with reasonable defaults, you've failed. The system should be recognizable without being noisy.

## When to break the rules

Almost never. The point of Chakra UI is restraint. If you need to break the grid, do it deliberately and in one place only — usually the hero.
