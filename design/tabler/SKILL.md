---
name: tabler
description: A free, open-source admin dashboard template and component library built on Bootstrap 5. Optimized for back-office tools, dashboards, and B2B SaaS admin panels. Use for dashboards, internal tools, and any product where admin-style functionality matters more than marketing polish.
license: Complete terms in LICENSE.txt
---

# Tabler

Tabler is a free, open-source admin dashboard template and UI kit built on Bootstrap 5. It is the visual language of choice for back-office tools, internal dashboards, and B2B SaaS admin panels. The aesthetic is unmistakably "admin": blue accent, gray-200 neutrals, 4-8px radii, and a no-nonsense approach to tables, forms, and navigation. It is not a marketing page system — it is a *work* system.

## The system

**Color.** Cool grays + Bootstrap-style blue. Two themes: light (default) and dark.

- Page background: `#f8fafc` (very light) or `#1e293b` (dark slate)
- Surface: `#ffffff`
- Surface subdued: `#f1f5f9`
- Surface elevated: `#ffffff` with subtle shadow
- Foreground Primary: `#0f172a` (slate-900) body text, `#475569` (slate-600) subdued, `#64748b` (slate-500) hint, `#94a3b8` (slate-400) disabled
- Border: `#e2e8f0` (slate-200), `#cbd5e1` (slate-300)
- Accent: Bootstrap-style blue `#206bc4` (interactive), `#1a569d` (hover), `#1a4f89` (active) — Tabler's signature
- Semantic: Success `#2fb344` (green), Warning `#d63384` (pink — Tabler uses pink, not amber), Danger `#d63939` (red), Info `#4f46e5` (indigo), Yellow `#f59f00` (yellow)

The palette is *larger* than shadcn-ui but more restrained than Chakra. Bootstrap Blue is the interactive color. Tabler uses pink for "warning" (unusual — this is signature).

**Typography.** Inter + monospace stack. Slightly bigger than shadcn-ui.

- Body: **Inter** weight 400, size 14px (default), line-height 1.5
- Display: Inter weight 600 or 700 for headings
- Mono: **JetBrains Mono** (preferred) or system mono for tabular numerals
- Scale: 12, 14, 16, 18, 20, 22, 24, 28, 32, 36, 42
- H1: 36/44px weight 700 (admin-style bold)
- H2: 28/36px weight 600
- H3: 24/32px weight 600
- H4: 20/28px weight 600
- H5: 18/24px weight 600
- Body: 14/20px weight 400
- Caption: 12/16px weight 400

Inter at slightly larger sizes than shadcn-ui. The 36px H1 is signature — Tabler is *not* a 28-32px H1 system. The heft is the personality.

**Spacing.** 4px base grid, 16px common. Tabler uses Bootstrap-style spacing.

- Spacing tokens: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96
- Default page padding: `px-4` mobile (16px), `px-6` tablet (24px), `px-8` desktop (32px)
- Section vertical rhythm: `py-12` mobile (48px), `py-20` desktop (80px)
- Card padding: `p-4` (16px) compact, `p-6` (24px) standard, `p-8` (32px) generous
- Stack gap: `gap-3` (12px) within, `gap-6` (24px) between, `gap-12` (48px) sections

Tabler is *Bootstrap-like* in density — denser than shadcn-ui but more generous than Bootstrap proper. 16px gaps are common.

**Corners.** Small and uniform. 4px standard, 8px for cards.

- Default: `rounded` (4px) for buttons, inputs, badges
- Cards: `rounded` (4px) or `rounded-md` (6px) — Tabler signature is small radii
- Modals: `rounded-md` (6px)
- Pills (status only): `rounded-full`
- Inputs: `rounded` (4px)

4-6px is the signature. Tabler is not "premium-rounded" — it reads "admin" and small radii are part of that.

**Borders.** Hairlines, expressive.

- Default border: `border` (1px) with `border-slate-200`
- Strong border: `border-slate-300`
- Focus: 2px outline in Bootstrap Blue, 2px offset
- No thick borders. No decorative borders.

**Shadows.** Soft, low-spread, layered.

- Card: `shadow-sm` (subtle)
- Hover lift: `shadow-md`
- Modal: `shadow-lg` with backdrop blur
- Popover: `shadow-md`

Tabler shadows are similar to Tailwind defaults — subtle, no colored tints.

## Layout principles

**Hierarchy through scale and weight, not elevation.**

The recommended (middle) tier is signaled by exactly four cues, used together:
1. The card has a slightly thicker border (2px in Bootstrap Blue) — no shadow
2. The CTA button is solid in Bootstrap Blue (`#206bc4`), not outline
3. A small "Most popular" badge above the card name in Bootstrap Blue text
4. The card may be slightly larger or have additional emphasis (a feature the others don't have)

Other tiers use:
- White background
- 1px `border-slate-200`
- Outline CTA (`bg-white; border border-slate-300`)

**Container width.** Max-width 1280px (use `container` default). Pricing grids fit 3 cards of 360-400px each with 24px gap.

**Asymmetric hero.** Strong preference for text-left, product-right layouts. The hero is two columns: a copy column and a visual column (product UI mockup or dashboard preview). On mobile, stack vertically with the visual *below* the headline.

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 customer logos (gray monochrome, single-row)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001) as small pills with 1px border
- Testimonial block with avatar (24x24 rounded), name, role, company, 1-2 line quote

## Component conventions

**Buttons.** Three styles, plus destructive.

- Primary: `background: #206bc4; color: #ffffff; padding: 8px 16px` — solid
- Outline: `background: #ffffff; color: #0f172a; border: 1px solid #cbd5e1` — secondary
- Ghost: `background: transparent; color: #206bc4; border: none` — link
- Destructive: `background: #d63939; color: #ffffff` — solid red

Height: 36px default, 44px hero CTAs, 32px compact. Radius: 4px (Tabler signature). Font: Inter 14px weight 500.

**Inputs.** 36px tall.

- Height: 36px
- Border: 1px solid #cbd5e1 resting, 2px #206bc4 focus
- Radius: 4px
- Padding: 8px 12px
- Label above input, helper text below in #64748b 12px

**Cards.** Square-ish, hairline border, subtle shadow.

- Padding: 16px standard, 24px generous
- Border: 1px solid #e2e8f0 resting
- Radius: 4-6px (Tabler signature is small)
- Background: #ffffff
- Hover: shadow-md transition

Cards in Tabler are small-radius. The signature 4-6px corner is the strongest visual tell.

**Badges and pills.**

- Height: ~22-24px
- Padding: 4px 8px
- Border: 1px solid #e2e8f0
- Background: #f1f5f9 (gray)
- Radius: 4px for non-status badges, 999px (pill) for status
- Font: Inter 12px weight 500

A "Most popular" badge in Tabler is a small blue badge (`bg-blue-100 text-blue-800`), not a pill. This is signature Tabler.

**Navigation.** Header is 60px tall, NOT 64-72px luxury.

- Logo left, primary nav center or right, account/help/CTA right
- Background: #ffffff solid
- Border-bottom: 1px #e2e8f0
- Active state: subtle blue underline (2px) or text color change

Tabler has *no* sticky-blur nav. Solid, simple, square.

**Tables (the workhorse — Tabler excels here).**

- Header #f1f5f9 background, font-weight 600
- Zebra striping optional via #f8fafc on alternate rows
- Cell padding 12px 16px
- Border-bottom 1px #e2e8f0 between rows

## Trust and compliance

Treat trust signals as design material:
- SOC 2 / GDPR / ISO badges: small pills with 1px border
- "Trusted by" logo bars: 5-6 grayscale logos, single row
- Stats: large numbers + small labels, tabular numerals
- Status indicator: green dot + "All systems operational" in 12px

## What NOT to do

- Don't add rounded pill badges (except status indicators). Tabler uses 4-6px corners.
- Don't use a soft drop shadow on cards. Tabler shadows are subtle and small.
- Don't add a rainbow of accents. Bootstrap Blue + semantic colors only.
- Don't use a non-Inter typeface. Inter is the visual identity.
- Don't add decorative dividers or SVG waves.
- Don't balloon radii past 8px.
- Don't animate gratuitously. Tabler uses motion for hover states only.

## Tone

Technical, plain, declarative. Buttons say what they do: "Continue," "Submit," "Save," "Add to Cart." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs. Active voice. Sentence case for headings and buttons.
