---
name: heroui
description: A modern React UI library formerly known as NextUI. Built on Tailwind CSS, ships its own design tokens, focuses on beautiful defaults with strong accessibility. The aesthetic is "modern playful" — soft shadows, generous radii, vibrant accents (default purple/blue), and a slightly more expressive feel than Mantine or Radix. Use for consumer-leaning SaaS, fintech, and product UIs that want polish with personality.
license: Complete terms in LICENSE.txt
---

# HeroUI Design System (formerly NextUI)

HeroUI is a Tailwind-based React component library with strong accessibility defaults, beautiful built-in animations, and a "modern playful" aesthetic. It ships design tokens for color, typography, and spacing, and supports light/dark mode out of the box.

## The system

**Color.** White surface, bold accent, expressive tints.

- Base background: `white` (#FFFFFF) or `background` (semantic)
- Body text: `foreground` (semantic, near-black)
- Muted text: `default-500` or `default-600`
- Borders/dividers: `default-200` hairlines
- Default accent: HeroUI's signature — uses `default` (gray) + a colored accent. The HeroUI docs show blue (`#006FEE`) and purple (`#7828C8`) most often.
- Recommended accents: `blue` (#006FEE), `purple` (#7828C8), `green` (#17C964), `pink` (#F31260)
- Accent foreground: `white` (#FFFFFF) on filled buttons

HeroUI uses Tailwind config + semantic color tokens. Stay inside the palette; don't introduce outside hex values.

**Typography.** Inter or system stack, expressive scale.

- Default: Inter, or the system stack: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`
- Display: weight 700, tracking -0.02em
- Body: weight 400-500
- Scale: 12, 14, 16, 18, 20, 24, 30, 36, 48, 60
- Line height: 1.45 default for body, 1.15 for headings

HeroUI doesn't ship its own display face. Pair with a serif (Lora, Source Serif) or mono (JetBrains Mono) sparingly for editorial flavor.

**Spacing.** Tailwind base with HeroUI's tweaks.

- xs: 8px, sm: 12px, md: 16px, lg: 24px, xl: 32px
- Section padding: `lg` (24px) mobile, `xl` (32px) tablet, custom 48-72 desktop
- Card padding: `md` (16px) standard, `lg` (24px) generous
- Stack gap: `md` (16px) within card, `xl` (32px) between sections

Generous but not lavish. HeroUI's defaults are slightly more spacious than Mantine.

**Corners.** HeroUI defaults to `md` (8px) and `lg` (16px).

- Buttons, inputs, badges: `md` (8px)
- Cards: `lg` (16px) — HeroUI's signature is generous radii
- Modals, large surfaces: `xl` (20px) or `2xl` (24px)
- Avatars, status pills: `full`

HeroUI leans larger than Mantine. Use `lg` (16px) confidently on cards — it reads "playful premium."

**Shadows.** Soft, slight tint, more pronounced than Radix.

- Card: default (subtle shadow) or `md` (slightly more lift)
- Hover lift: `lg` with a subtle accent tint (purple/blue) at low opacity
- Modal: `xl` with backdrop dim

Avoid hard drop shadows. HeroUI's defaults use colored shadows at low opacity — keep that restraint.

## The HeroUI personality

HeroUI reads **playful but professional**. It's slightly more expressive than Mantine and less austere than Radix. Some signature moves:

- **Generous radii** — `lg` (16px) on cards reads "playful premium." Lean into this.
- **Subtle shadow tints** — purple/blue shadows at low opacity create a soft "glow" feel.
- **Built-in animations** — HeroUI ships with `framer-motion` transitions. Hover scales, focus rings, and entrance animations are part of the language.
- **Vibrant accent restraint** — one bold accent (purple or blue) on CTAs and the recommended tier. Everywhere else is neutral.
- **Soft surface tints** — `default-50` (#FAFAFA) or `default-100` (#F4F4F5) on cards reads "app" not "marketing page."

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- 1px border in the accent color (e.g., `purple` or `blue`)
- A "Most popular" badge — solid accent with white text, positioned at top-center or above the card
- Subtle shadow lift OR a slight scale-up on hover
- The CTA on the recommended tier should be solid accent; others get outline or `default` (gray) treatment

Don't add extra icons or illustrations to the recommended tier alone. The badge + accent border + lift is enough.

## Buttons and CTAs

Three variants, expressive but restrained:

- **Solid** (filled accent on white) — primary CTA, recommended-tier CTA
- **Bordered** (transparent bg, accent border + text) — secondary, non-recommended tier CTAs
- **Light / Flat** (subtle accent tint bg with accent text) — tertiary

Buttons should be `md` (8px) corners, weight 500-600, and use `sm` (32px) or `md` (40px) size. Never balloon to 56px+ on a pricing page.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Centered or asymmetric. Eyebrow ("PRICING"), H1 (40-60px), supporting paragraph, primary CTA + secondary.
2. **Tier cards** — 3 cards in a row. Recommended tier gets accent border + "Most popular" badge. Each card has tier name, price, short description, bullet list, and CTA button.
3. **Trust section** — Logo bar (5-6 monochrome or 2-tone logos), testimonial or two, optional compliance badges.
4. **FAQ** (optional) — 3-5 questions in an accordion or simple list.
5. **Footer CTA** — Full-width section with H2 and CTA.

Layout principles:
- Generous vertical rhythm: `py-16` mobile / `py-24` desktop
- Tiers at md+ sit side-by-side; mobile stacks
- Pricing format: `$XX` or `$XX/mo` with `/mo` smaller and lower. Tabular numerals.
- Bullet list uses small accent dots or icons; keep one consistent style

## Common pitfalls

- Don't use HeroUI's components inside Tailwind utility classes that conflict (e.g., `rounded-xl` overriding HeroUI's defaults). Let the components manage their own styling.
- Don't introduce outside accent colors. Pick from HeroUI's named palette.
- Don't mix `rounded-md` and `rounded-2xl` on the same component family.
- Don't use heavy 2-4px borders. HeroUI's restraint is hairline 1px borders.
- Don't center everything. Center the hero copy; tier cards should be left-aligned inside their frame.
- Don't use sans + serif + mono without reason. Pick one and commit.
