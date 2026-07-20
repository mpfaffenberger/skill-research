---
name: flowbite
description: Flowbite — a popular open-source Tailwind component library with 400+ components. Built on Tailwind utility classes but ships component classes like `.btn`, `.card`, `.navbar`. The aesthetic is "Tailwind but more enterprise" — slightly larger radii than shadcn-ui, more opinionated defaults, and a focus on dashboard-style product UIs. Use when you want Tailwind's utility-first approach but with pre-built component templates, or when building admin panels and B2B SaaS apps that need comprehensive form/table/modal patterns.
license: Complete terms in LICENSE.txt
---

# Flowbite Design System

Flowbite is a Tailwind-based component library that ships both utility classes and pre-styled component classes (`.btn`, `.card`, `.navbar`). It's positioned between shadcn-ui (copy-paste components) and daisyUI (CSS-variable theming) — opinionated defaults without the runtime theme switcher.

## The system

**Color.** Tailwind palette with a focus on blue/cyan.

Flowbite uses Tailwind's named color scales (slate, gray, zinc, neutral, stone, red, orange, amber, yellow, lime, green, emerald, teal, cyan, sky, blue, indigo, violet, purple, fuchsia, pink, rose). Default focus is on `blue` and `cyan`.

- Default primary: `blue-700` (#1d4ed8) — slightly darker than shadcn's indigo-600
- Body text: `gray-900` (#111827)
- Muted text: `gray-500` (#6b7280)
- Background: `white` (#FFFFFF) light, `gray-900` dark
- Borders: `gray-200` (#e5e7eb) default hairlines
- Hover state: `blue-800` (#1e40af)

Flowbite's signature is the slightly more saturated blues than shadcn-ui (which uses indigo) and the use of Tailwind's full `gray-*` scale instead of `zinc-*`.

**Typography.** Inter (default), Tailwind font stack.

- Default: `font-sans` — Inter, ui-sans-serif, system-ui, sans-serif
- Display weight: 700 (font-bold)
- Body weight: 400 (normal)
- Line height: 1.5 default, 1.25 on headings
- Scale: Tailwind's `text-xs` through `text-7xl` (12 → 72px)

Flowbite doesn't ship a display face. Use Tailwind's default sans and consider a mono (`font-mono` = JetBrains Mono) for tabular numerals if needed.

**Spacing.** Tailwind base, slightly more generous.

- Container padding: `px-4` mobile, `px-6` desktop
- Section padding: `py-8` (32px) mobile / `py-16` (64px) desktop
- Card padding: `p-6` (24px) standard, `p-8` (32px) generous
- Stack gap: `gap-4` (16px) within, `gap-8` (32px) between sections

Flowbite's spacing is closer to Tailwind defaults than daisyUI's more generous scale.

**Corners.** Slightly larger than shadcn, more "enterprise premium."

- Buttons: `rounded-lg` (8px) default — slightly larger than shadcn's 6px
- Cards: `rounded-lg` (8px) default, `rounded-xl` (12px) for premium tiers
- Inputs: `rounded-lg` (8px)
- Badges: `rounded-full` (pill)
- Avatars, status pills: `rounded-full`

Flowbite's signature is the consistent 8px radii — reads "enterprise B2B SaaS" without being too playful.

**Shadows.** Soft, color-aware.

- Card: `shadow-sm` default, `shadow-lg` on hover
- Modal: `shadow-xl` with backdrop
- Hover lift: `hover:shadow-lg` + `hover:-translate-y-1`

Use color-tinted shadows sparingly. Flowbite's defaults are grayscale.

## The Flowbite personality

Flowbite reads **enterprise premium**. It's slightly more "professional tool" than shadcn-ui (which leans "dev tool") and slightly more "SaaS" than Bootstrap. Some signature moves:

- **Blue/cyan focus** — `blue-700` and `cyan-500` show up more than other Tailwind blues
- **8px radii as standard** — slightly larger than shadcn's 6px, reads "B2B SaaS" not "minimal"
- **Component-rich** — Flowbite ships 400+ components including tables, modals, datepickers, dropdowns
- **Tailwind-native** — every Flowbite class is just Tailwind utilities composed into a class
- **Dark mode built-in** — Flowbite has explicit dark variants (`dark:bg-gray-800`, etc.)

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- Wrap the featured card in a `border-blue-700` or use `ring-2 ring-blue-700`
- Add a "Most popular" badge (`bg-blue-700 text-white rounded-full`) above or at the top
- Optionally add `shadow-xl` and `scale-105` to the featured tier only
- The CTA on the recommended tier should be `bg-blue-700 hover:bg-blue-800`; others get `bg-white text-blue-700 border border-blue-700`

Don't add extra icons or illustrations to the recommended tier alone. The badge + accent border + lift is enough.

## Buttons and CTAs

Three variants, restrained:

- **Solid** (`bg-blue-700 hover:bg-blue-800`) — primary CTA, recommended-tier CTA
- **Outline** (`bg-white text-blue-700 border border-blue-700 hover:bg-gray-50`) — secondary, non-recommended tier CTAs
- **Ghost** (`text-blue-700 hover:bg-blue-50`) — tertiary, navigation actions

Buttons should use `rounded-lg` (8px) and standard sizes (`px-4 py-2` for sm, `px-5 py-2.5` for md, `px-6 py-3` for lg). For a pricing page, default size (no size modifier) is appropriate — don't balloon to `py-4` for hero CTAs.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Centered. Eyebrow ("PRICING"), H1 (`text-4xl` to `text-6xl`), supporting paragraph (`text-lg`), primary CTA + secondary CTA.
2. **Tier cards** — Use `grid grid-cols-1 md:grid-cols-3 gap-6` and a div for each card. Recommended tier gets `border-blue-700` + "Most popular" badge. Each card has tier name, display price, description, feature list, and CTA.
3. **Trust section** — Logo bar with `grid grid-cols-2 md:grid-cols-6 gap-8`. Testimonial with `blockquote` styling. Compliance badges with `rounded-full bg-gray-100 px-3 py-1`.
4. **FAQ** (optional) — Use `divide-y divide-gray-200` for a simple list, or build an accordion.
5. **Footer CTA** — Full-width section with `bg-gray-50` or `bg-blue-700` and CTA.

Layout principles:
- Vertical rhythm: `py-12` mobile / `py-20` desktop
- Tiers at md+ sit side-by-side; mobile stacks
- Pricing format: `$XX` or `$XX/mo` with `/mo` smaller and lower
- Tier lists use `<ul>` with checkmarks; keep one consistent style

## Common pitfalls

- Don't mix Flowbite classes with raw Tailwind utilities that override the same properties
- Don't introduce outside accent colors — pick from Tailwind's named palette
- Don't use heavy 2-4px borders. Flowbite's default is hairline 1px borders.
- Don't center everything. Center the hero copy; tier cards should be left-aligned inside their card frame.
- Don't balloon to `py-4` buttons for hero CTAs — default sizing reads more premium
