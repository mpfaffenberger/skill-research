---
name: shadcn-ui
description: Modern component-based design system built on Tailwind CSS and Radix primitives. Composable, accessible, theme-able. Use for B2B SaaS, dashboards, marketing sites, or any product that needs a restrained, premium aesthetic with developer-friendly code.
license: Complete terms in LICENSE.txt
---

# shadcn/ui Design System

shadcn/ui is not a traditional component library — it's a collection of copy-paste components built on Radix UI primitives and styled with Tailwind CSS. The aesthetic is restrained, modern, and deliberately minimal: zinc-based neutrals, soft shadows, generous radii, and a single accent color. It is the visual language of choice for the modern dev-tool and B2B SaaS web (Cursor, Linear, Cal.com, Resend, Plausible, etc.).

## The system

**Color.** Two-layer neutrals plus a single accent.

- Base background: `white` (#FFFFFF) or `zinc-50` (#FAFAFA) for the page
- Foreground/text: `zinc-950` (#09090B) for body, `zinc-500` (#71717A) for muted, `zinc-400` (#A1A1AA) for low-emphasis
- Border: `zinc-200` (#E4E4E7) hairlines — 1px solid throughout
- Surface elevation: `zinc-50` (#FAFAFA) or `white` on a `zinc-100` (#F4F4F5) page
- Accent: choose one — typical choices are neutral `zinc-900` (black on white), `blue-600` (#2563EB), `indigo-600` (#4F46E5), `emerald-600` (#059669), or `violet-600` (#7C3AED). Use the accent sparingly: the recommended-tier CTA, the recommended tier badge, the brand mark, the active nav state. Nothing else.

The palette is small. Three neutrals (background, foreground, muted) + one border + one accent = 5 colors total. Constraint is the point. This is not a place for pastel gradients or a rainbow of accents.

**Typography.** One typeface, two weights.

- Default: **Inter** (or the system stack `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`)
- Display weight: 600 or 700 for headings
- Body weight: 400 or 500 for prose, 600 for buttons
- Tracking: `tracking-tight` (-0.025em) on H1/H2; default on body; tabular numerals (`font-variant-numeric: tabular-nums`) on prices and stats
- Type scale: text-sm (14px), text-base (16px), text-lg (18px), text-xl (20px), text-2xl (24px), text-3xl (30px), text-4xl (36px), text-5xl (48px), text-6xl (60px)
- Line height: tight (1.2) for headings, default (1.5) for body, relaxed (1.7) for marketing copy

There is no display face. Inter carries the whole page. Pairing is rarely needed and rarely welcome — if you must pair, use a serif (Lora, Source Serif) for editorial flavor, but do it deliberately.

**Spacing.** 4px base grid, 8px common.

- Use Tailwind's spacing scale: `1` (4px), `2` (8px), `3` (12px), `4` (16px), `5` (20px), `6` (24px), `8` (32px), `10` (40px), `12` (48px), `16` (64px), `20` (80px), `24` (96px)
- Default page padding: `px-6` mobile / `px-8` tablet / `px-12` desktop (24 / 32 / 48)
- Section vertical rhythm: `py-16` mobile / `py-24` desktop (64 / 96)
- Card padding: `p-6` (24px) standard, `p-8` (32px) generous
- Stack gap: `gap-4` (16px) within, `gap-8` (32px) between, `gap-12` (48px) sections

Generous but not lavish. The skill is about *just enough* white space, never excessive.

**Corners.** One radius per context, scaled.

- Default: `rounded-md` (6px) for buttons, inputs, badges, small cards
- Cards: `rounded-lg` (8px) or `rounded-xl` (12px) — never balloon past `rounded-2xl` (16px) unless it's a hero image
- Modals, large surfaces: `rounded-xl` (12px)
- Avatars, badges, pills: `rounded-full`

Don't mix radii arbitrarily. The small-card radius should be smaller than the large-card radius — never equal, and never inverted.

**Shadows.** Soft, low-spread, layered.

- Card: `shadow-sm` (subtle) or `shadow` (default)
- Hover lift: `shadow-md` or `shadow-lg`
- Modal: `shadow-2xl` with a backdrop blur

Avoid hard shadows. Avoid colored shadows. Default shadow color is `rgb(0 0 0 / 0.1)` — that's it.

**Borders.** Hairlines are a feature, not a fallback.

- Default border: `border` (1px) with `border-zinc-200`
- Focus: 2px outline in the accent color, `outline-offset: 2px`
- No thick borders. No double borders. No decorative dividers.

## Layout principles

**Hierarchy through scale, not decoration.**

The recommended (middle) tier is signaled by exactly four cues, used together:
1. The card is visually elevated: `shadow` instead of `border`, or slightly larger
2. The CTA button is solid in the accent color (`bg-zinc-900` or accent), not outline
3. A small "Most popular" or "Recommended" pill above the card name, in the accent color
4. The card may have a subtle accent border (`border-zinc-900` or accent, 2px on top edge)

Other tiers use:
- White background
- 1px `border-zinc-200`
- Outline or ghost CTA (`variant="outline"`)

**Container width.** Max-width 1280px or `container` (Tailwind default 80rem = 1280px). Pricing grids usually fit 3 cards of 360-400px each with `gap-8`.

**Asymmetric hero.** Strong preference for text-left, product-right layouts. The hero is two columns: a copy column (eyebrow, H1, paragraph, CTA pair) and a visual column (product UI mockup, dashboard preview, or simple illustration). On mobile, stack vertically with the visual *below* the headline.

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 customer logos (gray, monochrome, single-row)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001) as small pills in `border-zinc-200`
- Testimonial block with avatar (24x24 or 32x32 rounded-full), name, role, company, 1-2 line quote

## Component conventions

**Buttons.** Three styles, used with discipline.

- Primary: `bg-zinc-900 text-white` (or accent) — single most important action on screen
- Outline: `border border-zinc-200 bg-white text-zinc-900` — secondary actions
- Ghost: no border, transparent bg, `text-zinc-900` — tertiary, nav items, "Learn more"

Height: `h-10` (40px) default, `h-9` (36px) compact, `h-12` (48px) hero CTAs. Padding: `px-4` for default, `px-6` for hero. Radius: `rounded-md` (6px). Font: `text-sm font-medium`.

**Inputs.** Single style.

- Height: `h-10` (40px)
- Border: `border border-zinc-200` resting, `border-zinc-400` hover, accent focus
- Radius: `rounded-md`
- Padding: `px-3` (12px)
- Label above input, helper text below in `text-zinc-500 text-sm`

**Cards.** The most-used component.

- Padding: `p-6` or `p-8`
- Border: `border border-zinc-200` resting, `shadow-sm` for elevated
- Radius: `rounded-lg` or `rounded-xl`
- Background: `bg-white`
- Hover: `hover:shadow-md transition-shadow`

**Badges and pills.**

- Height: ~22-24px
- Padding: `px-2.5` (10px)
- Border: `border` optional, often solid `bg-zinc-100 text-zinc-700`
- Radius: `rounded-full` for tags, `rounded-md` for status pills
- Font: `text-xs font-medium`

A "Most popular" badge is a single accent-colored pill, often with `border` matching the accent and small text.

**Navigation.** Sticky top nav, hairline bottom border.

- Height: `h-16` (64px) or `h-14` (56px)
- Logo left, primary nav center or right, account/help/CTA right
- Background: `bg-white/80 backdrop-blur` for sticky, solid `bg-white` otherwise
- Active state: subtle accent underline or `text-zinc-900` vs `text-zinc-500`

**Tables (if used for comparison).**

- Zebra striping via `bg-zinc-50` on alternate rows
- Header `bg-zinc-50` with `font-semibold text-zinc-900`
- Cell padding `px-4 py-3`
- Sticky header for scrollable tables

## Trust and compliance

Treat trust signals as design material:
- SOC 2 / GDPR / ISO badges: small pills with `border border-zinc-200 text-zinc-700`
- "Trusted by" logo bars: 5-6 grayscale logos, single row
- Stats: large numbers + small labels, tabular numerals
- Status indicator: green dot + "All systems operational" in `text-xs text-zinc-500`

## What NOT to do

- Don't add a second accent color. One is the limit.
- Don't use emoji as icons (or use them very sparingly).
- Don't gradient-fill large areas. The system is flat.
- Don't balloon radii past `rounded-2xl`.
- Don't use drop shadows with color tints.
- Don't pull in unrelated typefaces (no serif display, no display script).
- Don't add decorative dividers (SVG waves, dotted lines, etc.).
- Don't animate everything. One orchestrated moment is worth more than ten scattered effects.

## Tone

Conversational, plain, active voice. Buttons say what they do: "Start free trial," "Talk to sales," "Get a demo." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs.
