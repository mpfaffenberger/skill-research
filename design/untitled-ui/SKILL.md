---
name: untitled-ui
description: Premium React UI component library with a clean, modern aesthetic. Used by thousands of startups and B2B SaaS products. Composable, accessible, theme-able. Use for marketing sites, dashboards, and product UIs that need a distinctive, premium feel with a flexible theming model.
license: Complete terms in LICENSE.txt
---

# Untitled UI Design System

Untitled UI is the world's largest open-source React UI library, designed to be the most beautiful and accessible foundation for B2B SaaS products. Built on top of React Aria primitives with Tailwind CSS styling, it provides a refined, premium aesthetic that doesn't feel like a template.

The library succeeds by being opinionated about what matters (accessibility, sensible defaults, refined visual details) and unopinionated about what doesn't (color values, brand identity). It's a system that adapts to your product, not a system that fights it.

## The system

**Color.** Sophisticated neutrals + a single primary scale.

- Base background: `white` (#FFFFFF) for page, `gray-50` (#F9FAFB) for subtle surface elevation
- Foreground/text: `gray-900` (#111827) for headings, `gray-700` (#374151) for body, `gray-500` (#6B7280) for muted, `gray-400` (#9CA3AF) for low-emphasis
- Border: `gray-200` (#E5E7EB) hairlines — 1px solid throughout
- Surface elevation: `gray-50` (#F9FAFB) on `white` for alternating sections
- Primary accent: `indigo-600` (#4F46E5) or `blue-600` (#2563EB) — used for CTAs, links, recommended tier
- Tints: `indigo-50` (#EEF2FF) for subtle backgrounds (badge fills, hover states)

The palette is intentionally limited. One primary accent + gray scale + one border color = restraint. Don't introduce secondary accents.

**Typography.** Inter for everything, deliberate scale.

- Default: **Inter** (or system stack: `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`)
- Display weight: 600 or 700 for headings
- Body weight: 400 for prose, 500 for emphasis, 600 for buttons
- Tracking: tight (`-0.025em`) on H1/H2, default on body
- Type scale: 12 / 14 / 16 / 18 / 20 / 24 / 30 / 36 / 48 / 60
- Line height: tight (1.2) for headings, default (1.5) for body, relaxed (1.7) for marketing copy
- Numerals: tabular numerals (`font-variant-numeric: tabular-nums`) on prices and stats

No display face. Inter carries the whole page. This is a restraint choice — the system doesn't try to be a magazine.

**Spacing.** 4px base grid, sensible scale.

- Use Tailwind's spacing scale: 1 (4px), 2 (8px), 3 (12px), 4 (16px), 5 (20px), 6 (24px), 8 (32px), 10 (40px), 12 (48px), 16 (64px), 20 (80px), 24 (96px)
- Default page padding: 24px mobile / 32px tablet / 48px desktop
- Section vertical rhythm: 64px mobile / 96px desktop
- Card padding: 24px standard, 32px generous
- Stack gap: 16px within, 32px between, 48px sections

Generous but not lavish. Just enough white space, never excessive.

**Corners.** Default radius per context.

- Default: 6px for buttons, inputs, badges
- Cards: 8px or 12px — never balloon past 16px unless it's a hero image
- Modals: 12px
- Avatars, badges, pills: 9999px (full radius)

One default, scaled by context. No more, no less.

**Shadow.** Single elevation scale, used sparingly.

- Default card: `0 1px 2px rgba(0,0,0,0.04)` — barely there
- Recommended tier: `0 4px 12px rgba(0,0,0,0.08)` — soft lift
- Modal: `0 10px 25px rgba(0,0,0,0.1)` — confident depth
- Hover: `0 2px 6px rgba(0,0,0,0.06)` — subtle feedback

Shadows are quiet. The page reads flat-first with depth reserved for the recommended tier and modal surfaces.

## Patterns

**Hero.** Asymmetric, two-column at md+ breakpoint, stacked on mobile.

- Eyebrow (text-xs, uppercase, tracking 0.05em, primary): category or product type
- Headline (text-5xl mobile / text-6xl desktop, weight 700, gray-900): the value proposition
- Subhead (text-xl, weight 400, gray-700): supporting context
- CTA row: solid primary + outline secondary, 16px gap
- Trust row: gray-700 logo strip, 6 logos, 32px gap

**Pricing tier card.** Three cards in a row, recommended tier elevated.

- Border: 1px gray-200 default, 2px primary on recommended
- Background: white default, gray-50 on recommended (subtle distinction)
- Recommended badge: floating pill above the card, primary fill, white text, 12px below the top edge
- Padding: 32px
- Stack gap: 16px between elements
- CTA: solid primary on recommended, gray-100 on others
- Shadow: default on non-recommended, lift on recommended

**Trust strip.** Single row of brand logos.

- 6 logos, gray-700, monochrome treatment
- 32px gap between logos
- Caption above: "Trusted by teams at" — text-sm, gray-500, uppercase, letter-spaced

**Footer.** Multi-column sitemap.

- 4 columns: Product / Solutions / Resources / Company
- Logo + tagline in left column
- Compliance microcopy at bottom: SOC 2 II / GDPR / ISO 27001 — text-xs, gray-500
- Status indicator with green dot

## Voice

Untitled UI is a system, not a personality. The components are quiet so your product can speak.

- **Tone:** neutral, technical, confident
- **Headlines:** declarative, not promotional. "Predictable pricing" not "Unlock amazing savings!"
- **Body:** plain, accessible. "All plans include..." not "Take advantage of our comprehensive suite of..."
- **CTAs:** imperative, action-first. "Get started" not "Get started today!"
- **Eyebrows:** functional, not editorial. "Pricing" not "Plans & pricing"

## What this is not

- **Not Bootstrap.** No utility-first helpers in HTML. No default blue link styling.
- **Not Material.** No elevation theater. No FAB. No M3 tonal palette.
- **Not Tailwind-only.** React Aria primitives with Tailwind styling — accessibility is the foundation.
- **Not a design system that wants to be your brand.** Untitled UI adapts. It doesn't impose.

## Defaults to honor

When in doubt:

1. Reach for `gray-700` for body, not `gray-900` — slightly softer is the call
2. Use 32px gaps, not 24px or 48px — the magic middle
3. Default to white backgrounds, gray-50 only for alternating sections
4. CTA primary only — never introduce a second accent
5. Shadow on the recommended tier, not on every card
6. Tabular numerals on prices and stats — alignment matters
7. Border radius 6px for buttons, 8px for cards — readable scale

If the page could be mistaken for any other React UI library with reasonable defaults, you've failed. The system should be recognizable without being noisy.

## When to break the rules

Almost never. The point of Untitled UI is restraint. If you need to break the grid, do it deliberately and in one place only — usually the hero.
