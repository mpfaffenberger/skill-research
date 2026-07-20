---
name: radix-themes
description: A modern, accessible design system from the Radix team. Uses CSS variables, supports light/dark mode, ships styled primitives. The aesthetic is "modern minimalism" — compact spacing, restrained palette, sharp typography. Use for product UIs, dashboards, dev tools, and B2B SaaS that need polish without bloat.
license: Complete terms in LICENSE.txt
---

# Radix Themes Design System

Radix Themes is a complete design system built on top of the Radix Primitives. It uses CSS variables for theming, ships a small set of styled components, and emphasizes **compact density, accessibility, and a slightly technical feel**. It reads "modern dev tool" more than "marketing site."

## The system

**Color.** Multiple built-in accent palettes, all balanced.

Radix ships 8 named accent colors (gray, gold, bronze, brown, yellow, amber, orange, tomato, ruby, crimson, pink, plum, purple, violet, iris, indigo, blue, cyan, teal, jade, green, grass, lime, mint). Pick ONE for the whole site.

- Base background: `white` (#FFFFFF) or accent scale-1 (e.g., `var(--indigo-1)`)
- Body text: accent scale-12 (e.g., `var(--indigo-12)`) — near-black on light
- Muted text: accent scale-11 (e.g., `var(--indigo-11)`)
- Borders/dividers: accent scale-6 (e.g., `var(--indigo-6)`) at low opacity, or use a separate neutral
- Default accent: `indigo` (#4F46E5) or `violet` (#7C3AED) or `blue` (#0091FF)
- Accent foreground: `white` (#FFFFFF) on filled buttons

The palette is small. One accent + the gray/white surface + 3-4 text shades = restraint. This is not a place for rainbow accents.

**Typography.** Inter or system stack, denser scale.

- Default: Inter, or the system stack: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`
- Display: weight 600, tracking -0.01em
- Body: weight 400
- Scale (Radix's `size` prop): 1 (12px), 2 (14px), 3 (16px), 4 (18px), 5 (20px), 6 (25px), 7 (35px), 8 (45px), 9 (60px)
- Line height: 1.4 default for body, 1.15 for headings

Radix Themes uses `size` props (1-9) for typography rather than named heading levels. Pick a sensible scale and stick to it.

**Spacing.** Compact, slightly tighter than Tailwind defaults.

- xs: 4px, sm: 8px, md: 12px, lg: 16px, xl: 24px
- Section padding: `lg` (16px) mobile, `xl` (24px) tablet, custom 48-64 desktop
- Card padding: `md` (12px) standard, `lg` (16px) generous
- Stack gap: `md` (12px) within, `xl` (24px) between sections

Tighter than Mantine. Use this restraint intentionally — Radix reads "compact, professional."

**Corners.** Default `medium` (6px) — sharper than Mantine.

- Buttons, inputs, badges: `medium` (6px)
- Cards: `medium` (6px) or `large` (8px) — rarely larger
- Modals, large surfaces: `large` (8px) or `xlarge` (12px)
- Avatars, status pills: `full` or `xlarge` (12px)

**Shadows.** Minimal, almost flat.

- Card: subtle 1px shadow with low opacity (`rgba(0, 0, 0, 0.05)`)
- Hover lift: subtle scale + shadow, not a dramatic lift
- Modal: minimal shadow + backdrop dim

Avoid heavy drop shadows. Radix's restraint is "almost flat" — let borders and color carry the weight.

## The Radix personality

Radix Themes reads **modern, technical, restrained**. It's slightly more compact than shadcn-ui and more uniform. Some signature moves:

- **Compact density** — less padding, tighter gaps. The page reads "professional tool" not "marketing fluff."
- **Single accent restraint** — one color carries the brand; everything else is neutral.
- **Sharp corners (6-8px)** — slightly more "tech" feel than Mantine's 8-12px defaults.
- **Minimal shadows** — let the border (`var(--gray-a5)` at low opacity) carry depth, not shadow.
- **Built-in dark mode** — Radix is built for light/dark toggle. If you ship dark mode, this is your skill.
- **Status colors via scale** — red-9, green-9, etc. for destructive/success states.

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- 1px border in accent scale-8 or -9 (e.g., `var(--indigo-9)` or `#4F46E5`)
- A small "Most popular" badge — accent solid with white text, positioned above the card
- Subtle shadow lift OR a slight scale-up, but not both
- The CTA on the recommended tier should be solid accent; others get high-contrast or outline

Don't add multiple visual signals (badge + scale + shadow + color) — pick 2 max.

## Buttons and CTAs

Three variants, restrained:

- **Solid** (filled accent) — primary CTA, recommended-tier CTA
- **Soft** (subtle accent bg with stronger accent text) — secondary CTA, alternative pricing tier
- **Outline** (transparent bg, accent border + text) — tertiary

Buttons should be `medium` (6px) corners, weight 500, and use `size-2` (32px) or `size-3` (36px). Never balloon to 48px+ on a pricing page.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Centered. Eyebrow ("PRICING"), H1 (35-45px), supporting paragraph, primary CTA + secondary.
2. **Tier cards** — 3 cards in a row. Recommended tier gets accent border + "Most popular" badge. Each card has tier name, price, short description, bullet list, and CTA button.
3. **Trust section** — Logo bar (5-6 monochrome logos), testimonial or two.
4. **FAQ** (optional) — 3-5 questions in an accordion or simple list.
5. **Footer CTA** — Full-width section with H2 and CTA.

Layout principles:
- Compact section padding: `py-12` mobile / `py-20` desktop (smaller than Mantine/shadcn)
- Tiers at md+ sit side-by-side; mobile stacks
- Pricing format: `$XX` or `$XX/mo` with `/mo` smaller and lower
- Bullet list uses small accent dots or icons; keep one consistent style

## Common pitfalls

- Don't use Tailwind classes with Radix Themes. Use the `size`, `color`, `variant` props.
- Don't introduce outside accent colors. Pick from Radix's 24 named scales.
- Don't mix `radius-medium` and `radius-full` on the same component family.
- Don't use heavy borders. Radix's restraint is hairline borders.
- Don't center everything. Center the hero copy; tier cards should be left-aligned inside their frame.
- Don't use sans + serif + mono without reason. Pick one and commit.
