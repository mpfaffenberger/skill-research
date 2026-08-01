---
name: mantine
description: A comprehensive React component library built with TypeScript. Includes 100+ customizable components, native CSS-in-JS styling, dark mode support, and a "gentle" aesthetic with blue accents, rounded corners, and approachable defaults. Use for full-stack React apps, dashboards, admin panels, and product UIs that need a polished, friendly-but-professional look.
license: Complete terms in LICENSE.txt
---

# Mantine Design System

Mantine is a full-featured React component library that ships its own styling system (no Tailwind, no styled-components needed). The aesthetic is **approachable, polished, and slightly soft** — light surfaces, generous radii, a default blue accent, and clear emphasis on usability over pure minimalism. It reads "modern SaaS app" more than "marketing site."

## The system

**Color.** White surface, blue accent, neutral grays.

- Base background: `white` (#FFFFFF) or `gray-0` (#F8F9FA) for app surfaces
- Body text: `gray-9` (#212529) or `dark` (#1A1B1E)
- Muted text: `gray-6` (#868E96) or `gray-7` (#495057)
- Borders/dividers: `gray-3` (#DEE2E6) hairlines, `gray-2` (#E9ECEF) lighter
- Default accent: Mantine's signature blue — use `blue.6` (#1C7ED6) as primary, `blue.7` (#1971C2) for hover
- Recommended accent variants: `indigo.6` (#4263EB), `grape.6` (#AE3EC9), `teal.6` (#0CA678), `violet.6` (#7C3AED)
- Accent foreground: `white` (#FFFFFF) on filled buttons

Mantine's color palette uses an 11-step shade scale per hue (0–9), with `light` variants for backgrounds and `dark` variants for text. Stay inside the system; don't introduce outside hex values.

**Typography.** Inter or system stack, scaled cleanly.

- Default: Inter, or the system stack: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif`
- Display: weight 700, tracking -0.02em
- Body: weight 400-500
- Scale: 12, 14, 16, 18, 20, 24, 30, 36, 48, 60 (Mantine's h1 is 34px desktop, h2 26px, etc.)
- Line height: 1.45 default for body, 1.2 for headings

Mantine doesn't ship its own display face; pair with a serif (Lora, Source Serif) or mono (JetBrains Mono) sparingly if you need flavor.

**Spacing.** Consistent 8px grid with Mantine's spacing vars.

- xs: 10px, sm: 12px, md: 16px, lg: 20px, xl: 32px
- Section padding: `lg` (20px) mobile, `xl` (32px) tablet, custom 48-64 desktop
- Card padding: `md` (16px) standard, `lg` (20px) generous
- Stack gap: `md` (16px) within card, `xl` (32px) between sections

**Corners.** Mantine defaults to `md` (8px) but is flexible.

- Buttons, inputs, badges: `md` (8px)
- Cards: `md` (8px) or `lg` (12px) — never more than `xl` (16px) unless it's a hero image
- Modals, large surfaces: `lg` (12px)
- Avatars, status pills: `xl` (20px) or full

**Shadows.** Subtle, blue-tinted feel.

- Card: `xs` (subtle 1px shadow) or `sm` (default card shadow)
- Hover lift: `md` with a subtle blue-grey tint
- Modal: `xl` with backdrop dim

Avoid hard drop shadows. Mantine's defaults use `rgba(0, 0, 0, 0.1)` — keep that restraint.

## The Mantine personality

Mantine reads **friendly and polished**. It's not minimalist like shadcn, not editorial like brand-guidelines — it sits in between as a "modern professional app." Some signature moves:

- **Generous spacing** — slightly more padding and gaps than Tailwind-based systems. The page should breathe.
- **Soft, rounded corners** — `md` (8px) on everything creates a cohesive, approachable feel. Don't mix `sm` and `xl` on the same component.
- **Blue accent restraint** — the accent shows up on primary CTAs, focused inputs, and recommended-tier badges. Everywhere else should be neutral.
- **Subtle background tints** — `gray-0` (#F8F9FA) on cards or sections reads more "app" than pure white.
- **Status colors built-in** — Mantine ships red/green/yellow/teal/violet as named colors. Use `red.6` for destructive, `teal.6` or `green.6` for success, `yellow.6` for warning.

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- 1px border in the accent color (e.g., `blue.6` #1C7ED6), not a heavy 2-4px outline
- A "Most popular" badge or pill — solid accent with white text, positioned at top-center or above the card
- A subtle shadow lift (`md` shadow) on the recommended tier only
- Optional: scale 1.02-1.05 on hover, or slightly more padding
- The CTA on the recommended tier should be the solid accent; others get outlined or ghost variants

Don't add extra icons, illustrations, or color blocks to the recommended tier alone — the badge + accent border is enough.

## Buttons and CTAs

Three variants, used deliberately:

- **Filled** (solid accent on white) — primary CTA on the recommended tier, hero CTA
- **Outline** (transparent bg, accent border + text) — secondary CTA, tier CTAs on non-recommended
- **Subtle / ghost** (transparent bg, hover bg light) — tertiary, in-card actions

Buttons should always be `md` (8px) corners, weight 500-600, and use `sm` size (32px) or `md` (36px) — never balloon to 48px+ on a pricing page unless it's the hero CTA.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Centered, simple. Eyebrow ("PRICING"), H1 (40-48px), supporting paragraph (1-2 lines), primary CTA + secondary.
2. **Tier cards** — 3 cards in a row. Recommended tier gets the accent border + "Most popular" badge above. Each card has tier name, price, short description, bullet list of features, and a CTA button.
3. **Trust section** — Logo bar (5-6 monochrome logos), testimonial or two, optional compliance badges.
4. **FAQ** (optional) — 3-5 questions in an accordion or simple list.
5. **Footer CTA** — Full-width section with H2 and CTA.

Layout principles:
- Generous vertical rhythm: `py-16` mobile / `py-24` desktop (Mantine's `xl` or custom)
- Tiers at md+ should sit side-by-side; mobile stacks
- Pricing format: `$XX` or `$XX/mo` with the `/mo` smaller and lower. Tabular numerals.
- Bullet list uses small accent dots or icons; keep one consistent style

## Common pitfalls

- Don't use Tailwind classes with Mantine. Mantine has its own CSS-in-JS system.
- Don't introduce outside accent colors — pick from Mantine's palette.
- Don't mix `rounded-sm` and `rounded-2xl` on the same component family. Choose one radius per context.
- Don't use heavy 2-4px borders. Mantine's restraint is hairline 1px borders (`gray.3`).
- Don't center everything. Center the hero copy, but tier cards should be left-aligned inside their card frame.
- Don't use sans + serif + mono without reason. Pick one and commit.
