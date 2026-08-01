---
name: bootstrap
description: Bootstrap 5 — the most widely-used CSS framework in the world. Ships pre-styled components (.btn, .card, .navbar, .container), a 12-column grid system, and utility classes for spacing, typography, and color. The aesthetic is "utilitarian, accessible, slightly dated" — rounded corners, subtle gradients, and a focus on getting things done quickly. Use when you need maximum browser support, when building admin panels or internal tools, or when you want a familiar B2B aesthetic without depending on Tailwind.
license: Complete terms in LICENSE.txt
---

# Bootstrap 5 Design System

Bootstrap is the original CSS framework and the most widely-deployed design system on the web. Bootstrap 5 dropped jQuery, added CSS custom properties, and ships with a utility-first API alongside the component classes. The aesthetic is **utilitarian and accessible**, not aspirational.

## The system

**Color.** Functional palette + neutrals.

Bootstrap uses semantic color names (primary, secondary, success, danger, warning, info, light, dark) and a 12-step gray scale (`gray-100` through `gray-900`).

- Primary: `#0d6efd` (Bootstrap Blue — bright, slightly more vibrant than Material)
- Secondary: `#6c757d` (gray)
- Success: `#198754`, Danger: `#dc3545`, Warning: `#ffc107`, Info: `#0dcaf0`
- Body text: `#212529` (near-black)
- Muted text: `#6c757d` (gray-600)
- Background: `#ffffff` light, `#212529` dark
- Borders: `#dee2e6` (gray-300) — slightly heavier than shadcn

The palette is functional, not editorial. Bootstrap's signature is the slightly heavier borders and brighter primary compared to Material/Ant.

**Typography.** System stack with serif/sans/mono options.

- Default: System font stack (`-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, ...`)
- Optional `font-family-monospace`: SFM Mono, Menlo, monospace
- Display weight: 700 (bold)
- Body weight: 400
- Line height: 1.5 default, 1.2 on headings

Bootstrap ships `$font-family-sans-serif`, `$font-family-serif`, and `$font-family-monospace` Sass variables. Use `Reboot` to normalize cross-browser rendering.

**Spacing.** Spacing utilities (`.p-{0-5}`, `.m-{0-5}`, `.gap-{0-5}`).

- `.p-1` = 4px, `.p-2` = 8px, `.p-3` = 16px, `.p-4` = 24px, `.p-5` = 48px
- Section padding: `py-5` (48px) mobile, `py-5` (48px) desktop — Bootstrap stays consistent
- Card padding: `.card-body` defaults to 20px (`p-4`)

Bootstrap's spacing scale is tighter than Tailwind's but follows the same 4px rhythm. Less generous than shadcn's `py-24` desktop defaults.

**Corners.** `border-radius` utility.

- Default `border-radius`: 6px (`.rounded` = 4px, `.rounded-2` = 8px, `.rounded-3` = 12px, `.rounded-circle`, `.rounded-pill`)
- Buttons default to `.rounded` (4px) — slightly sharper than shadcn
- Cards: `.rounded` or no explicit radius
- Inputs: 4px default

Bootstrap's default radii are sharper than daisyUI/Tailwind. This is one of its dated tells.

**Shadows.** Subtle shadows, `.shadow-sm` through `.shadow-lg`.

- `.shadow-sm`: `0 .125rem .25rem rgba(0,0,0,.075)`
- `.shadow`: `0 .5rem 1rem rgba(0,0,0,.15)` — slightly more pronounced than Tailwind defaults
- `.shadow-lg`: `0 1rem 3rem rgba(0,0,0,.175)`

Avoid using too many shadow utilities — Bootstrap's defaults are already prominent.

## The Bootstrap personality

Bootstrap reads **utilitarian and instantly recognizable**. It's not premium B2B SaaS — it's "this is software that works on every browser since 2010." Some signature moves:

- **12-column grid** — `.container`, `.row`, `.col-md-6`, etc. — fluid and familiar
- **Functional color palette** — `.text-primary`, `.bg-success`, `.border-danger` — semantic, not aspirational
- **Heavier borders and brighter primaries** — Bootstrap Blue (#0d6efd) is more vivid than shadcn's indigo-600
- **Accessibility-first** — every interactive element has visible focus styles, ARIA roles, and `.visually-hidden` utilities
- **Utility-first utilities** — `.mt-3`, `.px-4`, `.d-flex` — alongside the component classes

## Recommended tier visual language

The "popular" tier should stand out without screaming:

- Wrap the featured card in a `.border-primary` class or use `.card.border-primary`
- Add a `.badge .bg-primary` "Most popular" above or at the top of the card
- Optionally add `.shadow-lg` to the featured tier only
- The CTA on the recommended tier should be `.btn-primary`; others get `.btn-outline-primary` or `.btn-light`

Don't add extra icons or illustrations to the recommended tier alone. The badge + accent border + lift is enough.

## Buttons and CTAs

Eight variants, but stick to three for pricing pages:

- **Solid** (`.btn-primary`) — primary CTA, recommended-tier CTA
- **Outline** (`.btn-outline-primary`) — secondary, non-recommended tier CTAs
- **Light/neutral** (`.btn-light` or `.btn-secondary`) — tertiary

Buttons should default to 4px radius, weight 400 (not bold), and standard size 40px tall (`.btn` default). Add `.btn-lg` (48px) for hero CTAs only.

## Building a pricing page

For an AI B2B SaaS pricing page with 3 tier cards:

1. **Hero** — Use `.container .py-5` and `.text-center`. Eyebrow ("PRICING"), H1 (`display-3` or `display-4`), supporting paragraph (`lead`), primary CTA + secondary CTA.
2. **Tier cards** — Use `.row .row-cols-1 .row-cols-md-3 .g-4` and `.card` for each tier. Recommended tier gets `.border-primary` + "Most popular" badge. Each card has `.card-title` (tier name), display price, `.card-text` (description), feature list (`<ul>`), and `.btn`.
3. **Trust section** — Logo bar with `.row` and `.col-md-2`. Testimonial in `.blockquote`. Compliance badges via `.badge`.
4. **FAQ** (optional) — Use `.accordion` and `.accordion-item`.
5. **Footer CTA** — Full-width `.bg-primary .text-white` section with H2 and CTA.

Layout principles:
- `py-5` (48px) section padding — Bootstrap is tighter than Tailwind defaults
- `.container` defaults to `max-width: 1320px`
- Mobile-first: cards stack with `.row-cols-1`, side-by-side at `.row-cols-md-3`
- Pricing format: `$XX` or `$XX/mo` with `/mo` smaller

## Common pitfalls

- Don't mix Bootstrap utility classes with raw CSS that override the same properties
- Don't introduce outside accent colors — pick from Bootstrap's named palette
- Don't use heavy borders (`.border-5`). Bootstrap's defaults are 1px.
- Don't center everything. Center the hero copy; tier cards should be left-aligned inside their card frame.
- Don't rely on `.btn-block` (deprecated) — use `.d-grid .gap-2` or grid utilities
