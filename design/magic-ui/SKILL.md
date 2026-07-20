---
name: magic-ui
description: A shadcn-based component library emphasizing animations, gradients, and visual flair. Built on Tailwind CSS with rich motion design, glowing borders, and gradient accents. Use for marketing pages, hero sections, and any product where animation and visual personality matter more than utility.
license: Complete terms in LICENSE.txt
---

# Magic UI

Magic UI is a shadcn-based component library with a strong emphasis on motion design, gradients, and visual flair. The aesthetic is unmistakably "modern animated SaaS" — Glowing cards, animated marquees, gradient borders, shimmering buttons, and gentle motion throughout. It is the visual language of choice for trendy AI B2B marketing pages and developer tools that want to feel cutting-edge and approachable.

## The system

**Color.** Two-layer neutrals + a primary accent (often blue, violet, or sky) + occasional gradient accents.

- Base background: `white` (#FFFFFF) or `zinc-50` (#FAFAFA) for the page
- Foreground/text: `zinc-950` (#09090B) for body, `zinc-500` (#71717A) for muted, `zinc-400` (#A1A1AA) for low-emphasis
- Border: `zinc-200` (#E4E4E7) hairlines — 1px solid throughout
- Surface elevation: `zinc-50` (#FAFAFA) or `white` on a `zinc-100` (#F4F4F5) page
- Primary accent: blue-600 (#2563EB), violet-600 (#7C3AED), or sky-500 (#0EA5E9) — used for CTAs, brand mark, and active states
- Gradient accents: blue-500 → violet-500, or sky-500 → blue-500 — used on hero CTAs and primary buttons (this is a Magic UI signature)
- Glow colors: same as accent, with 40-60% opacity radial halo around featured elements

The palette is small but gradients are *expected*. A Magic UI CTA is often a gradient button (blue-600 → violet-600 or similar). Use gradients deliberately — they are the visual identity.

**Typography.** One typeface (Inter), but with weight + scale that supports display weight.

- Default: **Inter** (or the system stack `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`)
- Display weight: 700 (bold) for headings — heavier than shadcn-ui
- Body weight: 400 or 500 for prose, 600 for buttons
- Tracking: `tracking-tight` (-0.025em) on H1/H2; default on body; tabular numerals (`font-variant-numeric: tabular-nums`) on prices and stats
- Type scale: text-sm (14px), text-base (16px), text-lg (18px), text-xl (20px), text-2xl (24px), text-3xl (30px), text-4xl (36px), text-5xl (48px), text-6xl (60px), text-7xl (72px) — Magic UI pushes to 7xl for hero display
- Line height: tight (1.2) for headings, default (1.5) for body, relaxed (1.7) for marketing copy

There is no display face. Inter at 700 carries the page. The heft comes from weight and size, not from a different typeface.

**Spacing.** 4px base grid, 8px common.

- Use Tailwind's spacing scale: `1` (4px), `2` (8px), `3` (12px), `4` (16px), `5` (20px), `6` (24px), `8` (32px), `10` (40px), `12` (48px), `16` (64px), `20` (80px), `24` (96px)
- Default page padding: `px-6` mobile / `px-8` tablet / `px-12` desktop (24 / 32 / 48)
- Section vertical rhythm: `py-20` mobile / `py-28` or `py-32` desktop (80 / 112 / 128) — slightly more generous than shadcn-ui
- Card padding: `p-6` (24px) standard, `p-8` (32px) generous
- Stack gap: `gap-4` (16px) within, `gap-8` (32px) between, `gap-16` (64px) sections

Generous with a slight *more generous* tendency than shadcn-ui. The system feels "airy" because of the animated transitions, even though spacing values are similar.

**Corners.** One radius per context, slightly larger than shadcn-ui.

- Default: `rounded-md` (6px) for buttons, inputs, badges, small cards
- Cards: `rounded-xl` (12px) or `rounded-2xl` (16px) — slightly bigger than shadcn-ui
- Modals, large surfaces: `rounded-2xl` (16px)
- Avatars, badges, pills: `rounded-full`

Magic UI uses *slightly* larger radii than shadcn-ui. The recommended tier might use `rounded-2xl` (16px) where shadcn-ui would use `rounded-xl` (12px).

**Shadows.** Soft, but with colored glow accents for featured elements.

- Card: `shadow-sm` (subtle) or `shadow` (default)
- Hover lift: `shadow-md` or `shadow-lg`
- Modal: `shadow-2xl` with backdrop blur
- Featured/Recommended: `shadow-lg` PLUS a colored glow halo (`box-shadow: 0 0 40px rgba(blue, 0.4)`) — this is a Magic UI signature
- Gradient border: implemented as a conic-gradient or pseudo-element border, often animated

The colored glow on the featured tier is the strongest Magic UI signature. Use `box-shadow: 0 0 40px -10px <accent-color>` or `ring-1 ring-<accent>/30` plus a soft shadow.

**Borders.** Hairlines are the default, with gradient borders for featured elements.

- Default border: `border` (1px) with `border-zinc-200`
- Focus: 2px outline in the accent color, `outline-offset: 2px`
- Featured tier: 1px transparent border replaced with a conic-gradient ring (`background: conic-gradient(from var(--angle), <accent>, <accent-dark>, <accent>)`) — animated
- No thick borders. No double borders.

## Layout principles

**Hierarchy through scale, motion, and accent.**

The recommended (middle) tier is signaled by exactly five cues, used together:
1. The card is visually elevated with `shadow-lg` AND a colored glow halo (e.g., `shadow-[0_0_60px_-15px_rgba(99,102,241,0.5)]`)
2. The CTA is a gradient button (e.g., `bg-gradient-to-r from-blue-600 to-violet-600`)
3. A small "Most popular" pill above the card name in the accent color
4. The card may use a slightly larger radius (`rounded-2xl` vs `rounded-xl` elsewhere)
5. The card may have a subtle hover animation (lift on hover, scale on tap)

Other tiers use:
- White background
- 1px `border-zinc-200`
- Outline or ghost CTA
- Standard `rounded-xl`

**Container width.** Max-width 1280px or `container` (Tailwind default 80rem = 1280px). Pricing grids usually fit 3 cards of 360-400px each with `gap-6` to `gap-8`.

**Asymmetric hero.** Strong preference for text-left, product-right layouts. The hero is two columns: a copy column (eyebrow, H1, paragraph, CTA pair) and a visual column (product UI mockup, dashboard preview, or simple illustration). On mobile, stack vertically with the visual *below* the headline.

**Hero signature.** A Magic UI hero often features:
- A gradient border on the product mockup card
- A glowing halo behind the CTA (`shadow-[0_0_40px_-10px_<accent>/50]`)
- A subtle animated marquee of logos below the hero (this is a Magic UI signature move)
- A background gradient blob in the hero corner (`absolute -top-20 -right-20 w-72 h-72 bg-blue-500/20 rounded-full blur-3xl`)

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 customer logos (gray, monochrome, single-row)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001) as small pills in `border-zinc-200`
- Testimonial block with avatar (32x32 rounded-full), name, role, company, 1-2 line quote

## Component conventions

**Buttons.** Three styles, plus the gradient button signature.

- Primary: solid accent color (`bg-blue-600 text-white`) — single most important action
- Gradient: `bg-gradient-to-r from-blue-600 to-violet-600 text-white shadow-lg` — recommended-tier CTA
- Outline: `border border-zinc-200 bg-white text-zinc-900` — secondary actions
- Ghost: no border, transparent bg, `text-zinc-900` — tertiary, nav items, "Learn more"

Height: `h-10` (40px) default, `h-9` (36px) compact, `h-12` (48px) hero CTAs. Padding: `px-4` for default, `px-6` for hero. Radius: `rounded-md` (6px) — or `rounded-full` for the pill CTA. Font: `text-sm font-medium`.

**Inputs.** Single style.

- Height: `h-10` (40px)
- Border: `border border-zinc-200` resting, `border-zinc-400` hover, accent focus
- Radius: `rounded-md`
- Padding: `px-3` (12px)
- Label above input, helper text below in `text-zinc-500 text-sm`

**Cards.** The most-used component.

- Padding: `p-6` or `p-8`
- Border: `border border-zinc-200` resting, `shadow-sm` for elevated
- Radius: `rounded-xl` or `rounded-2xl` (slightly bigger than shadcn-ui)
- Background: `bg-white`
- Hover: `hover:shadow-md hover:-translate-y-1 transition-all` — Magic UI loves lift-on-hover

Cards in Magic UI hover-lift by default. This is part of the visual identity.

**Badges and pills.**

- Height: ~22-24px
- Padding: `px-2.5` (10px)
- Border: `border` optional, often solid `bg-zinc-100 text-zinc-700`
- Radius: `rounded-full` for tags (Magic UI prefers pills over squares), `rounded-md` for status pills
- Font: `text-xs font-medium`

A "Most popular" badge is a single accent-colored pill, often with a gradient or shadow.

**Navigation.** Sticky top nav, hairline bottom border.

- Height: `h-16` (64px) or `h-14` (56px)
- Logo left, primary nav center or right, account/help/CTA right
- Background: `bg-white/80 backdrop-blur` for sticky, solid `bg-white` otherwise
- Active state: subtle accent underline or `text-zinc-900` vs `text-zinc-500`

**Animated elements (Magic UI signature).**

Use these tastefully:
- Animated marquee of logos (`<Marquee>` component, or CSS marquee)
- Glowing border on featured cards (conic-gradient border)
- Hover lift on cards (`hover:-translate-y-1`)
- Background blobs in hero corners (`blur-3xl` colored shapes at low opacity)
- Animated gradient text on H1 (`bg-gradient-to-r from-blue-600 to-violet-600 bg-clip-text text-transparent`)

The signature magic moment is the *animated marquee* of customer logos just under the hero — that's a Magic UI signature.

## Trust and compliance

Treat trust signals as design material:
- SOC 2 / GDPR / ISO badges: small pills with `border border-zinc-200 text-zinc-700`
- "Trusted by" logo bars: 5-6 grayscale logos, single row
- Stats: large numbers + small labels, tabular numerals
- Status indicator: green dot + "All systems operational" in `text-xs text-zinc-500`

## What NOT to do

- Don't add a rainbow of accent colors. One is the limit.
- Don't use emoji as icons (or use them very sparingly).
- Don't animate everything. One orchestrated moment (e.g., a marquee or a gradient border) is worth more than ten scattered effects.
- Don't add gratuitous gradient backgrounds. Gradients belong on featured CTAs and the hero gradient border — not as page bg.
- Don't use drop shadows with color tints — except for the featured-tier glow, where it's signature.
- Don't balloon radii past `rounded-3xl` (24px).
- Don't pull in unrelated typefaces (no serif display, no display script).
- Don't add decorative dividers (SVG waves, dotted lines, etc.) — except for the marquee, which is signature.

## Tone

Conversational, plain, active voice. Buttons say what they do: "Start free trial," "Talk to sales," "Get a demo." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs.
