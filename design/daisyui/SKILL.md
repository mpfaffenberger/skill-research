---
name: daisyui
description: The most popular free open-source component library for Tailwind CSS. Ships with 30+ semantic theme variables (primary, secondary, accent, base-100, info, success, warning, error) and 35+ built-in themes (light, dark, cupcake, corporate, business, emerald, dracula). The aesthetic is "Tailwind but friendlier" — slightly larger radii than shadcn, bolder colors, and a more approachable personality. Use when you want Tailwind utility-first CSS without writing the design tokens yourself, or when you want fast theme switching across light/dark/colored themes.
license: Complete terms in LICENSE.txt
---

# daisyUI Design System

daisyUI is a Tailwind CSS plugin that ships semantic component classes (`.btn`, `.card`, `.badge`, `.alert`, `.stat`, `.hero`) styled via CSS variables. It's the most popular open-source Tailwind component library and the natural alternative to shadcn-ui when you want pre-built theme tokens instead of copying component code.

## The system

**Color.** Semantic CSS variables — the entire palette is themed.

daisyUI uses CSS variables (`--p`, `--s`, `--a`, `--n`, `--b1`, `--b2`, `--b3`, `--in`, `--su`, `--wa`, `--er`) that can be swapped at runtime. Default light theme uses cool slate-blue primaries; dark inverts the surface. Other themes (`corporate`, `business`, `emerald`, `dracula`) swap the palette wholesale.

- Default primary: `#2596be` (cyan-blue) on light, `#2596be` on dark
- Base background: `base-100` (white #FFFFFF light, `#1d232a` dark)
- Body text: `base-content` (near-black)
- Borders/dividers: `base-300` (#e7e6e4 light, `#191e24` dark)
- Semantic colors: info (`#2094f3`), success (`#36d399`), warning (`#fbbd23`), error (`#f87272`)
- Accent: `accent` (chromatic — varies by theme)

daisyUI doesn't enforce a single palette the way Material does. Pick a theme and commit. Default `light` is the safest B2B choice; `corporate` and `business` are good enterprise alternatives.

**Typography.** Tailwind defaults — sans-serif system stack.

- Default font: Tailwind's `font-sans` — Inter, ui-sans-serif, system-ui, sans-serif
- Display weight: 700 (font-bold)
- Body weight: 400 (normal)
- Line height: 1.5 default, tight on headings
- Scale: Tailwind's `text-xs` through `text-6xl` (12 → 60px)

daisyUI uses Tailwind's default type scale. No display face — everything is the same sans. Pair with `font-mono` (JetBrains Mono) sparingly for tabular numerals if you need them.

**Spacing.** Tailwind base, slightly looser.

- Container padding: `px-4` mobile, `px-8` desktop
- Section padding: `py-12` mobile / `py-24` desktop
- Card padding: `card-body` defaults to `p-6` (24px)
- Stack gap: `gap-4` (16px) within, `gap-8` (32px) between sections

daisyUI leans a touch more spacious than raw Tailwind. The defaults are friendly, not airy.

**Corners.** Generous, more playful than shadcn.

- Buttons: `rounded-btn` defaults to 8px (medium)
- Cards: `rounded-box` defaults to 16px (lg)
- Badges: `rounded-btn` (8px)
- Inputs: `rounded-btn` (8px)
- Avatars, status pills: `rounded-full`

daisyUI's signature is the slightly larger radii — 8px buttons and 16px cards read "playful premium" rather than "dev tool."

**Shadows.** Soft, sometimes tinted.

- Card: subtle `shadow-sm` default, `shadow-xl` on hover
- Modal: large soft shadow with backdrop
- Use color-tinted shadows (e.g., `--p` at low opacity) sparingly for accent depth

Avoid hard drop shadows. daisyUI's defaults are soft.

## The daisyUI personality

daisyUI reads **friendly and slightly playful**. It's Tailwind with batteries-included — more approachable than shadcn-ui's stripped-down minimalism, less austere than Chakra, less corporate than Ant Design. Some signature moves:

- **Theme tokens over utility classes** — swap the entire palette by changing one attribute (`data-theme="corporate"`)
- **Slightly larger radii** — `.btn` at 8px and `.card` at 16px read "approachable," not "dev tool"
- **Primary-color shadows** — accent-colored drop shadows at low opacity create soft "glow" feel
- **Colorful accents** — the default cyan-blue is more vibrant than shadcn's indigo-600
- **Built-in hero mockups** — `.mockup-code`, `.mockup-window`, `.mockup-phone` give you product UI elements for free

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- Add the `badge` "Most popular" at the top, solid primary with white text
- Use the `.card-bordered` style on the featured tier (visible border)
- Optionally apply `shadow-xl` to the featured tier only
- The CTA on the recommended tier should be `.btn-primary`; others get `.btn-outline` or `.btn-ghost`

Don't add extra icons or illustrations to the recommended tier alone. The badge + accent border + lift is enough.

## Buttons and CTAs

Three variants, expressive but restrained:

- **Solid** (`.btn-primary`) — primary CTA, recommended-tier CTA
- **Outline** (`.btn-outline`) — secondary, non-recommended tier CTAs
- **Ghost** (`.btn-ghost`) — tertiary, navigation actions

Buttons should use `rounded-btn` (8px) and standard sizes (`.btn-sm` 32px, `.btn-md` 48px, `.btn-lg` 64px). For a pricing page, `.btn-md` is appropriate — don't balloon to `.btn-lg` for hero CTAs.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Centered. Eyebrow ("PRICING"), H1 (40-60px), supporting paragraph, primary CTA + secondary.
2. **Tier cards** — 3 cards in a row using `.card .card-bordered`. Recommended tier gets primary border + "Most popular" badge. Each card has tier name, price, short description, feature list, and CTA.
3. **Trust section** — Logo bar (5-6 monochrome or 2-tone logos), testimonial or two, optional compliance badges.
4. **FAQ** (optional) — 3-5 questions in a simple list.
5. **Footer CTA** — Full-width section with H2 and CTA.

Layout principles:
- Generous vertical rhythm: `py-16` mobile / `py-24` desktop
- Tiers at md+ sit side-by-side; mobile stacks
- Pricing format: `$XX` or `$XX/mo` with `/mo` smaller and lower
- Tier lists use `.badge` or simple bullets; keep one consistent style

## Common pitfalls

- Don't mix daisyUI components with raw Tailwind utilities that override the same properties (e.g., `rounded-xl` overriding `.btn`'s default 8px)
- Don't introduce outside accent colors. Pick from daisyUI's theme palette.
- Don't use heavy 2-4px borders. daisyUI's default is hairline 1-2px borders.
- Don't center everything. Center the hero copy; tier cards should be left-aligned inside their card frame.
- Don't balloon to `.btn-lg` (64px) for hero CTAs — `.btn-md` (48px) is the right scale
