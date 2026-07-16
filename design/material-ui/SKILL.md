---
name: material-ui
description: Google's Material Design 3 system adapted for web. Strong opinionated language of elevation, surfaces, and state layers. Use for B2B SaaS products targeting enterprise buyers, data-heavy apps, or any context where users need predictable, scannable, accessible UI.
license: Complete terms in LICENSE.txt
---

# Material UI (Material Design 3)

Material Design 3 (M3) is Google's expressive evolution of Material. It is opinionated about elevation, surface tinting, state layers, and shape. It uses Roboto as the default typeface and a primary-color-tinted neutral palette. For B2B SaaS products targeting enterprise, data-density, and predictability, Material is a defensible default — but it reads "Google" first and "your product" second.

## The system

**Color.** Primary-tinted neutrals with a defined accent.

Material 3 uses a "primary palette" (e.g., `indigo` or `blue`) and derives all neutrals from a tonal palette. For web:
- Surface: `#FEFBFF` (light) or `#1C1B1F` (dark) — base background
- Surface container: `#F3EDF7` (light) or `#211F26` (dark) — slightly elevated surfaces
- Surface container high: `#ECE6F0` (light) or `#2B2930` (dark) — cards
- Surface container highest: `#E6E0E9` (light) or `#36343B` (dark) — highest elevation
- On-surface: `#1C1B1F` (light) or `#E6E1E5` (dark) — body text
- On-surface variant: `#49454F` (light) or `#CAC4D0` (dark) — muted text
- Outline: `#79747E` (light) or `#938F99` (dark) — borders and dividers
- Outline variant: `#CAC4D0` (light) or `#44474F` (dark) — hairline borders
- Primary: `#6750A4` (default Indigo) or `#1565C0` (a B2B-friendly Blue)
- On-primary: `#FFFFFF`
- Primary container: `#EADDFF` (light) or `#4F378B` (dark) — accent backgrounds, badges
- Tertiary: `#7D5260` — secondary accent (use sparingly)
- Error: `#B3261E` (light) / `#F2B8B5` (dark) — error states

Choose a single primary. For B2B SaaS, a desaturated professional blue (`#1565C0` or `#0B57D0`) reads enterprise without reading Google.

**Typography.** Roboto + a display variant.

- Default: **Roboto** (or system fallback: `-apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif`)
- Display: **Roboto Flex** (variable) or **Roboto** with optical sizing
- Weights: 400 (regular), 500 (medium), 700 (bold)
- Tracking: default, slightly negative (`-0.5px`) on Display Large/Medium
- Type scale (Material 3):
  - Display Large: 57px / 64 line-height / 400 weight
  - Display Medium: 45px / 52 line-height / 400 weight
  - Display Small: 36px / 44 line-height / 400 weight
  - Headline Large: 32px / 40 line-height / 400 weight
  - Headline Medium: 28px / 36 line-height / 400 weight
  - Headline Small: 24px / 32 line-height / 400 weight
  - Title Large: 22px / 28 line-height / 400 weight (medium 500 on smaller)
  - Title Medium: 16px / 24 line-height / 500 weight / 0.15 tracking
  - Title Small: 14px / 20 line-height / 500 weight / 0.1 tracking
  - Body Large: 16px / 24 line-height / 400 weight / 0.5 tracking
  - Body Medium: 14px / 20 line-height / 400 weight / 0.25 tracking
  - Body Small: 12px / 16 line-height / 400 weight / 0.4 tracking
  - Label Large: 14px / 20 line-height / 500 weight
  - Label Medium: 12px / 16 line-height / 500 weight / 0.5 tracking
  - Label Small: 11px / 16 line-height / 500 weight / 0.5 tracking

The scale is detailed by design. Use it — don't invent your own.

**Spacing.** 4dp grid.

- All spacing in multiples of 4px (`4dp`): 4, 8, 12, 16, 20, 24, 32, 40, 48, 64
- Component padding: 16dp default, 24dp for cards, 8dp for chips
- Page padding: 16dp mobile, 24dp tablet, 32-48dp desktop
- Section gap: 32-48dp vertical

**Elevation.** Defined levels, not freeform shadows.

Material 3 reduced shadow emphasis but kept tone-on-tone elevation. Five levels:
- Level 0: flat surface (no shadow, no tint)
- Level 1: card resting (no shadow, +5% primary tint on background)
- Level 2: card hover / dropdown (1dp shadow `0 1px 2px rgba(0,0,0,0.3), 0 1px 3px 1px rgba(0,0,0,0.15)`, +8% primary tint)
- Level 3: menu / FAB (4dp shadow `0 4px 8px 3px rgba(0,0,0,0.15), 0 1px 3px rgba(0,0,0,0.3)`, +11% tint)
- Level 4: modal (8dp shadow, +12% tint)
- Level 5: dialog (12dp shadow, +14% tint)

In light mode, elevation is achieved primarily through surface tinting (primary color mixed into the surface background) and minimal shadows. In dark mode, elevation is achieved through lighter surface colors (a higher tone means higher elevation).

**Shape.** Defined corner scales.

- None: 0dp (sharp, e.g., banners)
- Extra small: 4dp (chips, small buttons)
- Small: 8dp (cards, dialogs)
- Medium: 12dp (cards, FAB rest)
- Large: 16dp (FAB pressed, large cards)
- Extra large: 28dp (modals, sheets)

Don't mix shapes arbitrarily. Pick a level and stick to it for the context.

**State layers.** Defined opacity per state.

Material 3 formalizes state layers — colored overlays that signal interactive state:
- Hover: 8% primary opacity overlay
- Focus: 12% primary opacity overlay + 3px outline
- Pressed: 12% primary opacity overlay
- Dragged: 16% primary opacity overlay

Implement via `::before` pseudo-elements with `opacity` transitions, or use Tailwind's `hover:bg-{color}/{opacity}` shorthand.

## Layout principles

**Hierarchy through elevation, not color.**

The recommended (middle) tier is signaled by:
1. **Filled tonal button** (`background: var(--md-sys-color-primary); color: var(--md-sys-color-on-primary)`) — the strongest visual cue
2. **Elevated surface** (Level 2 or 3) — recommended tier sits one level higher
3. **Primary-tinted border** (`outline: 2px solid var(--md-sys-color-primary)` or `border: 2px solid`)
4. **"Recommended" label** above the tier name in primary container color

Other tiers use:
- Level 1 surface
- Outline or text buttons (ghost)
- No tinted border

**Container width.** Max-width 1200px or `container` (Tailwind). Pricing grids usually 3 cards × 360-400px with `gap-4` (16px).

**Centered hero.** Material often defaults to a centered hero for marketing. Asymmetric is possible but unusual in this system. If you go asymmetric, justify it (e.g., product mockup next to copy).

**Information density.** Material can be dense. Pricing cards fit 5-8 features comfortably in 360-400px. Tables can have many rows. Use this density — it's a feature.

## Component conventions

**Buttons.** Five types, used deliberately.

- Filled (Primary): solid primary fill, white text. Single most important action.
- Filled Tonal: secondary container background, on-secondary-container text. Default secondary.
- Outlined: 1px outline border, primary text. Secondary actions.
- Text (Ghost): no border, primary text. Tertiary, "Learn more" links.
- FAB: floating action button, primary container, round

Height: 40px standard, 56px hero/CTA. Radius: `rounded-full` (pill) by default in M3. Font: Label Large (14px / 500).

**Inputs.** Filled text field style.

- Height: 56px (filled) or 40-48px (outlined)
- Border: 1px outline resting, 2px on focus (primary color)
- Radius: 4dp top corners (filled) or `rounded-sm` (8px outlined)
- Padding: 16dp horizontal
- Label above (always visible in M3 outlined, or floating in filled)

**Cards.** Three variants.

- Elevated: surface + Level 1 elevation, 1dp shadow, +5% primary tint
- Filled: surface container color, no shadow
- Outlined: 1px outline variant border, no shadow

Padding: 16dp standard. Title uses Title Medium (16px / 500). Body uses Body Medium (14px / 400).

**Chips and badges.**

- Assist chips: outlined (`AssistChip`)
- Filter chips: filled tonal when selected
- Input chips: avatar + remove icon
- Suggestion chips: outlined, single action

Height: 32px. Padding: 8dp horizontal. Radius: 8dp (small shape). Font: Label Large (14px / 500).

A "Most popular" badge is a chip in `background: var(--md-sys-color-primary-container); color: var(--md-sys-color-on-primary-container)` placed above the card name.

**Navigation.** Top app bar with optional navigation rail.

- Top app bar: 64px tall, surface background, hairline bottom border or Level 4 elevation
- Logo left, nav center or right, account/help/CTA right
- Navigation rail (when persistent): 80dp wide, surface container background
- Active state: secondary container pill behind the nav item

**Tables.** Dense and predictable.

- Row height: 52px (default) or 36px (dense)
- Header: surface variant background, Title Small (14px / 500)
- Dividers: 1px outline variant between rows
- Hover: 8% on-surface overlay
- Selection: 16% primary overlay

Sticky header for scrollable tables.

## Trust and compliance

Material's information density and predictability are themselves trust signals. Reinforce with:
- Logo bar of 5-6 customer logos (grayscale)
- Stat strip with 3-4 metrics, tabular numerals
- Compliance badges: surface container pills with outline border
- Status indicator: green dot + "All systems operational" in label-small on-surface-variant

## What NOT to do

- Don't use Roboto Slab or Roboto Mono as a "display" face — Roboto Flex or system is enough
- Don't break the elevation scale (no Level 4 cards on a flat page, no Level 1 modals)
- Don't use more than one primary tint in a single surface
- Don't add drop shadows outside the elevation scale
- Don't mix shape scales arbitrarily (no rounded-xl pill on a rounded-md card)
- Don't use emoji as icons
- Don't center everything — Material supports asymmetric when justified
- Don't animate everything. One orchestrated moment at most.

## Tone

Plain, direct, descriptive. Material UI copy follows the "Material voice": concise, neutral, never marketing-fluff. Buttons say "Save," "Continue," "Get started." Errors explain what went wrong and how to fix it. Empty states invite action.
