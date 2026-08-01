---
name: aceternity-ui
description: A shadcn-based component library with bold animations, glowing borders, and visual flair. Inspired by Aceternity UI's signature animated cards, gradient text, and motion design. Use for marketing pages, hero sections, and any product where visual personality and motion design matter more than utility.
license: Complete terms in LICENSE.txt
---

# Aceternity UI

Aceternity UI is a shadcn-based component library with a strong emphasis on bold animations, glowing borders, gradient text, and visual flair. The aesthetic is unmistakably "modern animated SaaS marketing" — Background gradient blobs, animated cards with hover effects, gradient text on H1s, and gentle motion throughout. It is the visual language of choice for trendy AI B2B marketing pages and developer tools that want to feel cutting-edge.

## The system

**Color.** Two-layer neutrals + a primary accent + signature gradient text.

- Base background: `white` (#FFFFFF) or `zinc-950` (#09090B) for dark mode
- Foreground/text: `zinc-950` (#09090B) for body, `zinc-400` (#A1A1AA) for muted, `zinc-500` (#71717A) for low-emphasis
- Border: `zinc-800` (#27272A) for dark mode, `zinc-200` (#E4E4E7) for light — 1px solid throughout
- Surface elevation: `zinc-950` (#09090B) or `zinc-900` (#18181B) on a `zinc-950` page
- Primary accent: violet-500 (#8B5CF6) or indigo-500 (#6366F1) — used for CTAs, brand mark, and active states
- Gradient accents: indigo-500 → violet-500 (`from-indigo-500 to-violet-500`), or sky-400 → blue-500 (`from-sky-400 to-blue-500`) — used on hero text and primary buttons
- Glow colors: same as accent, with 40-60% opacity radial halo around featured elements

The palette is small but gradients are *expected*. An Aceternity UI H1 is gradient text (`bg-gradient-to-r from-indigo-500 via-purple-500 to-pink-500 bg-clip-text text-transparent`). Use gradients deliberately — they are the visual identity.

**Typography.** One typeface (Inter), but with weight + scale that supports display weight.

- Default: **Inter** (or the system stack `Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`)
- Display weight: 700 (bold) for headings — heavier than shadcn-ui
- Body weight: 400 or 500 for prose, 600 for buttons
- Tracking: `tracking-tight` (-0.025em) on H1/H2; default on body; tabular numerals (`font-variant-numeric: tabular-nums`) on prices and stats
- Type scale: text-sm (14px), text-base (16px), text-lg (18px), text-xl (20px), text-2xl (24px), text-3xl (30px), text-4xl (36px), text-5xl (48px), text-6xl (60px), text-7xl (72px), text-8xl (96px) — Aceternity UI pushes to 8xl for hero display
- Line height: tight (1.2) for headings, default (1.5) for body, relaxed (1.7) for marketing copy

There is no display face. Inter at 700 carries the page. The heft comes from weight and size, and from gradient text.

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

Aceternity UI uses *slightly* larger radii than shadcn-ui. The recommended tier might use `rounded-2xl` (16px) where shadcn-ui would use `rounded-xl` (12px).

**Shadows.** Soft, but with colored glow accents for featured elements.

- Card: `shadow-sm` (subtle) or `shadow` (default)
- Hover lift: `shadow-md` or `shadow-lg`
- Modal: `shadow-2xl` with backdrop blur
- Featured/Recommended: `shadow-lg` PLUS a colored glow halo (`box-shadow: 0 0 60px -15px <accent-color>`) — this is a signature Aceternity UI move
- Gradient border: implemented as a conic-gradient or pseudo-element border

The colored glow on the featured tier is the strongest Aceternity UI signature. Use `box-shadow: 0 0 60px -15px rgba(99,102,241,0.5)` or `ring-1 ring-<accent>/30` plus a soft shadow.

**Borders.** Hairlines are the default, with gradient borders for featured elements.

- Default border: `border` (1px) with `border-zinc-800` (dark mode) or `border-zinc-200` (light)
- Focus: 2px outline in the accent color, `outline-offset: 2px`
- Featured tier: 1px transparent border replaced with a conic-gradient ring
- No thick borders. No double borders.

## Layout principles

**Hierarchy through scale, motion, and accent.**

The recommended (middle) tier is signaled by exactly five cues, used together:
1. The card is visually elevated with `shadow-lg` AND a colored glow halo (e.g., `shadow-[0_0_60px_-15px_rgba(99,102,241,0.5)]`)
2. The CTA is a gradient button (e.g., `bg-gradient-to-r from-indigo-500 to-violet-500`)
3. A small "Most popular" pill above the card name in the accent color
4. The card may use a slightly larger radius (`rounded-2xl` vs `rounded-xl` elsewhere)
5. The card has a subtle hover animation (lift + glow intensifies on hover)

Other tiers use:
- White background (or zinc-950 for dark mode)
- 1px `border-zinc-800` or `border-zinc-200`
- Outline or ghost CTA
- Standard `rounded-xl`

**Container width.** Max-width 1280px or `container` (Tailwind default 80rem = 1280px). Pricing grids usually fit 3 cards of 360-400px each with `gap-6` to `gap-8`.

**Asymmetric hero.** Strong preference for text-left, product-right layouts. The hero is two columns: a copy column (eyebrow, H1 with gradient text, paragraph, CTA pair) and a visual column (product UI mockup with gradient border, dashboard preview, or animated illustration). On mobile, stack vertically with the visual *below* the headline.

**Hero signature.** An Aceternity UI hero often features:
- Gradient text on the H1 (`bg-gradient-to-r from-indigo-500 via-purple-500 to-pink-500 bg-clip-text text-transparent`)
- A glowing border on the product mockup card
- A glowing halo behind the CTA (`shadow-[0_0_40px_-10px_<accent>/50]`)
- Background gradient blobs in the hero corners (`absolute -top-20 -right-20 w-72 h-72 bg-indigo-500/20 rounded-full blur-3xl`)
- Subtle animated grid or dot pattern in the background

**Trust and social proof.**

Treat trust signals as part of the design, not afterthoughts:
- Logo bar of 5-6 customer logos (gray, monochrome, single-row)
- Stat strip with 3-4 metrics (large number + small label, tabular numerals)
- Compliance badges (SOC 2, GDPR, ISO 27001) as small pills in `border-zinc-800` or `border-zinc-200`
- Testimonial block with avatar (32x32 rounded-full), name, role, company, 1-2 line quote

## Component conventions

**Buttons.** Three styles, plus the gradient button signature.

- Primary: solid accent color (`bg-violet-600 text-white`) — single most important action
- Gradient: `bg-gradient-to-r from-indigo-500 to-violet-500 text-white shadow-lg` — recommended-tier CTA
- Outline: `border border-zinc-800 bg-transparent text-zinc-100` (dark) or `border border-zinc-200 bg-white text-zinc-900` (light) — secondary actions
- Ghost: no border, transparent bg, `text-zinc-900` — tertiary, nav items, "Learn more"

Height: `h-10` (40px) default, `h-9` (36px) compact, `h-12` (48px) hero CTAs. Padding: `px-4` for default, `px-6` for hero. Radius: `rounded-md` (6px) — or `rounded-full` for the pill CTA. Font: `text-sm font-medium`.

**Inputs.** Single style.

- Height: `h-10` (40px)
- Border: `border border-zinc-800` resting, `border-zinc-700` hover, accent focus
- Radius: `rounded-md`
- Padding: `px-3` (12px)
- Label above input, helper text below in `text-zinc-500 text-sm`

**Cards.** The most-used component.

- Padding: `p-6` or `p-8`
- Border: `border border-zinc-800` resting, `shadow-sm` for elevated
- Radius: `rounded-xl` or `rounded-2xl` (slightly bigger than shadcn-ui)
- Background: `bg-zinc-950` (dark mode) or `bg-white` (light)
- Hover: `hover:shadow-md hover:-translate-y-1 transition-all` — Aceternity UI loves lift-on-hover

Cards in Aceternity UI hover-lift by default. This is part of the visual identity.

**Badges and pills.**

- Height: ~22-24px
- Padding: `px-2.5` (10px)
- Border: `border` optional, often solid `bg-zinc-900 text-zinc-100` (dark) or `bg-zinc-100 text-zinc-700` (light)
- Radius: `rounded-full` for tags (Aceternity UI prefers pills over squares), `rounded-md` for status pills
- Font: `text-xs font-medium`

A "Most popular" badge is a single accent-colored pill, often with a gradient or shadow.

**Navigation.** Sticky top nav, hairline bottom border.

- Height: `h-16` (64px) or `h-14` (56px)
- Logo left, primary nav center or right, account/help/CTA right
- Background: `bg-zinc-950/80 backdrop-blur` (dark mode) or `bg-white/80 backdrop-blur` (light)
- Active state: subtle accent underline or `text-zinc-50` vs `text-zinc-400`

**Animated elements (Aceternity UI signature).**

Use these tastefully:
- Background gradient blobs (`absolute -top-20 -right-20 w-72 h-72 bg-indigo-500/20 rounded-full blur-3xl`)
- Glowing border on featured cards (conic-gradient or pseudo-element border)
- Hover lift on cards (`hover:-translate-y-1 hover:shadow-xl`)
- Animated gradient text on H1 (`bg-gradient-to-r from-indigo-500 via-purple-500 to-pink-500 bg-clip-text text-transparent`)
- Background grid pattern (`bg-[linear-gradient(to_right,#4f4f4f2e_1px,transparent_1px),linear-gradient(to_bottom,#4f4f4f2e_1px,transparent_1px)]`)

The signature magic moment is the *gradient text on the H1* combined with a *background blob* in the hero corner — that's an Aceternity UI signature move.

## Trust and compliance

Treat trust signals as design material:
- SOC 2 / GDPR / ISO badges: small pills with `border border-zinc-800 text-zinc-100` (dark) or `border border-zinc-200 text-zinc-700` (light)
- "Trusted by" logo bars: 5-6 grayscale logos, single row
- Stats: large numbers + small labels, tabular numerals
- Status indicator: green dot + "All systems operational" in `text-xs text-zinc-500`

## What NOT to do

- Don't add a rainbow of accent colors. One is the limit.
- Don't use emoji as icons (or use them very sparingly).
- Don't animate everything. One orchestrated moment (e.g., a gradient text or a background blob) is worth more than ten scattered effects.
- Don't add gratuitous gradient backgrounds. Gradients belong on H1 text, featured CTAs, and the hero gradient border — not as page bg.
- Don't use drop shadows with color tints — except for the featured-tier glow, where it's signature.
- Don't balloon radii past `rounded-3xl` (24px).
- Don't pull in unrelated typefaces (no serif display, no display script).
- Don't add decorative dividers (SVG waves, dotted lines, etc.) — except for the background blobs, which are signature.

## Tone

Conversational, plain, active voice. Buttons say what they do: "Start free trial," "Talk to sales," "Get a demo." No marketing fluff ("Revolutionize your workflow!"). No clever puns in CTAs.
