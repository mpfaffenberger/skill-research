---
name: ant-design
description: Enterprise-grade B2B SaaS aesthetic grounded in Ant Design's design language. Dense information hierarchy, structured layouts, and the Ant Design Blue (#1677ff) system. Use when building dashboards, admin panels, pricing pages, or any product UI that needs to communicate authority, data, and capability to technical buyers.
license: Complete terms in LICENSE.txt
---

# Ant Design

Approach this build the way an in-house design team at an enterprise SaaS company would approach it: with a system, not a vibe. Ant Design is built on the premise that software interfaces have to communicate clearly to people making decisions under pressure — operators, analysts, IT leads, finance teams. The aesthetic is professional, restrained, and information-first. It is not loud. It is not "designed to look designed." It is designed to work.

## The system

Ant Design's visual language is defined by a few interlocking decisions. Make them together.

**Color.** The system revolves around a single primary blue. By default that is **Ant Design Blue (`#1677ff`)** — not because blue is special, but because the rest of the system is built around it. The full palette is constrained: a desaturated red (`#ff4d4f`) for errors and destructive states, a desaturated green (`#52c41a`) for success, a desaturated yellow (`#faad14`) for warning, and a tight scale of neutral grays from `#000000` to `#ffffff` running through warm slate. Use the blue as a functional accent — links, primary buttons, active states, focus rings, brand moments — not as decoration. Use the other colors as semantic signals only, never as decorative fills. Backgrounds should be near-white (`#ffffff`) for product surfaces and a barely-there off-white (`#fafafa`) for page chrome. Avoid full-bleed colored sections. Avoid gradients as a stylistic device. If you need depth, use a hairline border (`#f0f0f0`) or a single subtle shadow.

**Typography.** Ant Design's default typeface is system UI: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`. For B2B SaaS pricing pages aimed at a Western audience, substitute with **Inter** as the body face — same neutral character, better availability. The display role is shared with body; Ant Design does not have a separate display face, and the discipline of the system comes from restraint, not from a fancy display. Type scale is small and tight: `12 / 14 / 16 / 20 / 24 / 30 / 38` px. Line heights are generous for body (1.5715 for 14px), tight for headings. Weights stay between 400 and 600. Never bold a heading over 600. Use tabular numerals (`font-variant-numeric: tabular-nums`) for any tabular data, prices, and metrics — the system assumes alignment.

**Spacing.** An 8-point grid. Every margin, padding, and gap should snap to a multiple of 4, ideally 8. This is not optional. Ant Design's signature is its rhythm, and the rhythm comes from the grid. Component interiors are tighter than Western "minimal" design: 8–12px padding inside buttons, 16–24px inside cards. Whitespace between sections is moderate — 48–64px desktop, 32–40px mobile — never the 120+px you might see in a more consumer-oriented system.

**Corners and depth.** Borders before shadows. Radius is small and consistent: `2px` for inputs and tags, `4px` for buttons, `6px` for cards and modals. Never balloon past `8px` on a card — that pushes the design toward a different system. Depth is achieved with hairline borders (`#f0f0f0`, `#d9d9d9` for emphasis) and one of two shadow tokens: a soft drop shadow (`0 1px 2px rgba(0,0,0,0.03), 0 1px 6px rgba(0,0,0,0.06)`) for hover lift, or a more pronounced shadow (`0 6px 16px rgba(0,0,0,0.08), 0 3px 6px rgba(0,0,0,0.04)`) for elevated surfaces. Do not mix in third-party shadow styles.

**Iconography.** Outline icons, 16px or 24px, 1.5px stroke. Use SVG inline so you can set `stroke="currentColor"`. Treat icons as functional artifacts — they signal state, action, or category — not as decoration. Color them with `currentColor` so they inherit text color. Icons sit next to text labels in lists and menus, never floating alone.

## Layout principles

**Information density.** Ant Design pages are denser than Tailwind/shadcn pages. A pricing card with five features fits comfortably in 360–400px. A dashboard row with three KPIs sits at 280–320px. Do not stretch components to fill viewport — let them cluster at their natural size and use whitespace between groups, not within them.

**Structure over decoration.** Use eyebrows, dividers, and section labels liberally. Ant Design assumes the reader is scanning for information, not being entertained by the page. Each section gets a label. Each card has a category. Each row in a table has a header. When in doubt, add a label. When in doubt about whether to add a divider, add it.

**Color hierarchy through restraint.** The recommended tier is signaled by a blue top border (`2px solid #1677ff`), a blue badge in the corner ("Most popular"), and a solid blue primary button. Other tiers use a ghost (outline) button or a default (gray) button. Do not invert the convention: the recommended tier is filled, others are not. This is the only color hierarchy you need.

**Navigation chrome.** Sticky top nav with a hairline bottom border. Logo left, primary nav center or right, account/help/CTA right. Sticky tabs or side navigation where appropriate. Ant Design assumes software, so treat every page like it sits inside a product — including pricing pages. A small breadcrumb or category indicator above the H1 reinforces this.

## Component conventions

**Buttons.** Three styles, used with discipline. Primary (`#1677ff` fill, white text) for the single most important action on a screen. Default (white fill, `#d9d9d9` border, `#000000d9` text) for secondary actions. Text (no border, blue text) for tertiary actions like "Learn more" or "Cancel." A page should have exactly one primary button. Pricing cards typically use the default style for the two non-recommended tiers and primary for the recommended tier.

**Tags and badges.** Small, restrained, color-coded. A tag is a 22px-tall pill with 8px horizontal padding and 1px border. Tags are for status (`Success`, `Pending`), categorization (`New`, `Beta`), or count (`3`). They are not call-to-action devices. A "Most popular" badge can be a tag.

**Cards.** White background, hairline border, 6–8px radius, soft shadow optional. Padding is 24px. Card titles sit at 16px / 600 weight. Cards do not need a colored header unless they are explicitly the recommended tier.

**Inputs and forms.** 32px tall, 1px border, 6px radius. Labels above inputs. Helper text below in `#00000073`. Errors in `#ff4d4f`. Focus state is a 2px outer ring in `#1677ff` with `outline-offset: 1px`. Always visible.

**Tables.** Tabular numerals. Zebra striping via `#fafafa`. Headers in `#fafafa` background, 600 weight. Hover row highlight `#fafafa`. Sticky header for any table that scrolls.

## Trust and compliance

Ant Design is enterprise software. Trust signals are part of the visual language, not an afterthought.

- Compliance badges (`SOC 2 Type II`, `ISO 27001`, `GDPR`) sit as small monospaced tags, often inline with text.
- Customer logos in a uniform grayscale row, no logo larger than the others.
- Statistics are presented with their unit (`94% accuracy`, `12 ms p99`) and a short caption.
- Testimonials use an avatar, name, role, and company — all four.
- Status indicators (uptime, deployment health) use semantic color: green dot + label.

Do not invent awards, certifications, or press quotes that don't exist. If a page needs trust signals, use the structural devices (logos, stats, status, badges) rather than inventing endorsements.

## Process

1. **Pin down the subject.** State the product, audience, and page job in one sentence each before designing.
2. **Build the token system.** Define color, type, spacing, radius, and shadow tokens before any markup. Derive everything from tokens.
3. **Sketch with ASCII wireframes.** Compare two or three layouts before coding. Choose the one that lets the data breathe without sprawling.
4. **Build directly in HTML.** No framework. Single file. Inline critical CSS or use a `<style>` block. All assets via CDN or system fonts.
5. **Self-critique.** Take a screenshot. Look at the recommended tier — is it obviously the recommended tier? Look at the price — does the eye land on the number first? Look at the CTA — is there exactly one primary action per screen? If any answer is no, fix it.

## What Ant Design is not

- Not Material. No elevation by shadow stacking. No floating action buttons. No Material You dynamic color.
- Not iOS. Not Apple. No SF Pro. No rounded card heroes.
- Not shadcn/Tailwind. Not Geist. No monochromatic restraint. No "calm" minimalism.
- Not Linear/Vercel. No deep dark mode as default. No monospaced body text.
- Not "AI-generated startup." No purple gradients. No oversized border-radius. No Inter as a substitute for taste.
- Not a designed object. Ant Design is a working system for working software. Optimize for the operator scanning a dashboard at 2am, not for the cover of a design magazine.

## When to use

Reach for this skill when the brief calls for:
- B2B SaaS pricing or feature pages aimed at technical or enterprise buyers.
- Admin panels, dashboards, settings pages, billing pages.
- Any product surface where information density is a feature and decoration is a liability.
- Replicating or extending an Ant Design-style component system in a marketing context.

Reach for something else when the brief calls for:
- A consumer app or marketing site where density is a drawback.
- A strongly branded design that requires color outside the system (this skill will fight you).
- Anytime the page needs to feel "fun," "playful," or "expressive" — this is not that.
