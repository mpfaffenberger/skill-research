# UX Skill Rankings — AI B2B SaaS Pricing Page Test

Test: Build a pricing page for a "generic AI B2B SaaS product" with 3 pricing tier cards, using each skill's guidance.
Evaluator: Biscuit (Code Puppy), via agent-browser screenshots at 1440×900 desktop and 390×844 mobile.

---

## Rankings Summary

| Rank | Skill | Total | Verdict |
|---|---|---|---|
| 1 | frontend-design | **89/100** | Best overall — deliberate, distinctive, premium |
| 2 | web-artifacts-builder | **88/100** | Excellent component-based execution |
| 3 | theme-factory | **84/100** | Solid theme-driven result, but reads "typical" |
| 4 | brand-guidelines | **76/100** | Constrained by strict palette, less dynamic |

---

## 1. frontend-design (Cortex) — 89/100

Distinctive, opinionated, restrained. Uses deep ink (#0E1626) + warm paper (#F2ECDC) with amber (#E8B14A) as a data/signal accent and rust (#C8543C) reserved only for the recommended tier. Avoids all three AI-default looks the skill explicitly warns against. Telemetry chart in hero is the signature element.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Visual Hierarchy | 9/10 | Eye flows: hero chart → tier-2 with rust border + "Most adopted" badge → label-on-label stat callouts. Restrained but unmistakable. |
| 2 | Typography | 10/10 | **Fraunces** with opsz/SOFT/WONK axes (display), Inter (body), JetBrains Mono (eyebrows/data). Three voices doing distinct jobs. Italic "forecasts" in headline is memorable. |
| 3 | Color & Contrast | 9/10 | Ink/paper/amber/rust. Avoids all three AI defaults (no cream+terracotta, no near-black+acid-green, no broadsheet). Strong WCAG. |
| 4 | Spacing & Rhythm | 9/10 | Generous, consistent vertical rhythm. Logo bar wraps 4→2 cleanly. White space used as a feature. |
| 5 | Layout & Composition | 9/10 | Asymmetric hero (text + chart), 3-col pricing grid, asymmetric testimonial w/ stat callouts. Varied border-radius (md for buttons, xl for cards). |
| 6 | IA | 9/10 | Pricing reads instantly: eyebrow → tier name → description → price + cadence → features → CTA. Footer sitemap is useful. |
| 7 | CTA Effectiveness | 7/10 | Only the Professional tier has a solid orange CTA — others are outline-only. Compelling copy ("Start free", "Talk to sales"), but could be more aggressive on non-recommended tiers. |
| 8 | Responsiveness | 8/10 | Mobile stacks well. Recommended tier reorders to top. Logo bar reflows. Hero chart adapts. |
| 9 | Trust Signals | 9/10 | 11 brand logos, "SOC 2 II" badge in header, Audit-ready / GDPR / SOC 2 / CCPA badges in stat callout. Testimonial with avatar + role + company. |
| 10 | Overall Polish | 10/10 | Signature element (live telemetry forecast chart), restrained, deliberate. Reads "premium B2B SaaS" not "AI-generated template." |

**Wins:**
- Strongest typography pairing — Fraunces variable axes are a real aesthetic risk
- Signature element (telemetry chart) actually encodes the product story
- Color usage is restrained — rust appears once and only once

**Misses:**
- CTA hierarchy could push harder (only 1 of 3 cards has a solid button)
- Logo bar wraps awkwardly to odd grids on mobile

---

## 2. web-artifacts-builder (Helix) — 88/100

The component-library approach done right. White/cream + zinc neutrals + warm orange (#F97316) accent. Geist font + JetBrains Mono for numerals. Asymmetric hero with product UI mockup. Varied border-radii (md→xl→2xl→3xl) intentionally avoids uniform rounding. Explicitly avoids "AI slop" patterns.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Visual Hierarchy | 9/10 | Asymmetric hero with product mockup pulls eye. Orange ring on Pro tier + dark CTA strip at bottom signals premium. |
| 2 | Typography | 8/10 | **Geist** (display) + JetBrains Mono (numerals, eyebrows). Italic "the rest" in headline is a nice touch. Tight tracking (-0.035em) reads premium. |
| 3 | Color & Contrast | 9/10 | Cream + zinc + orange. No purple gradients. Warm grays. Strong WCAG. The right restraint for "modern B2B SaaS." |
| 4 | Spacing & Rhythm | 9/10 | Most generous white space of the four. Clean grid. Excellent. |
| 5 | Layout & Composition | 9/10 | Asymmetric hero with mockup, varied corner-radii (md/xl/2xl/3xl), dark CTA strip. Bold and balanced. |
| 6 | IA | 9/10 | Eyebrow + headline + body + CTA + secondary CTA pattern. Pricing reads with bill detail (inc tax, billed annually). |
| 7 | CTA Effectiveness | 8/10 | Solid orange on recommended, dark on others, dark CTA strip at bottom. "Start free trial" + "Watch 5-min demo" as primary + secondary in hero. |
| 8 | Responsiveness | 9/10 | Mobile stacks cleanly. Featured tier reordered. |
| 9 | Trust Signals | 9/10 | 6 brand logos (Linewise, Strata, Northwind, PARALLAX, Anchor, SIR Labs), 94% accuracy, 6.2h saved, 2,400 teams, 99.99% uptime, compliance badge microcopy. |
| 10 | Overall Polish | 9/10 | Reads like a real B2B SaaS product. shadcn/ui aesthetic fully realized. Almost no "AI slop." |

**Wins:**
- Asymmetric hero with product UI mockup — distinct from centered layouts
- Varied border-radii are a subtle but powerful restraint signal
- Dark CTA strip at bottom creates a strong visual punctuation

**Misses:**
- Orange CTA on tier 1 + tier 3 + bottom strip creates a slight overload of orange
- Trust signal section feels slightly cluttered with badge microcopy

---

## 3. theme-factory (Pulse.ai) — 84/100

Theme-driven approach using "Tech Innovation." Deep cosmic navy (#060818) backdrop with electric blue (#0066FF) primary, neon cyan (#00D4FF), and violet (#7C3AED) for gradients. Space Grotesk + Inter + JetBrains Mono. Reads as polished B2B SaaS but lacks the distinctive signature of #1.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Visual Hierarchy | 9/10 | "Most popular" badge floats above Scale tier + gradient bg + glow halo. Hero stats (94%, 12+, 500+, SOC 2) frame the headline nicely. |
| 2 | Typography | 7/10 | Space Grotesk (display) + Inter (body) + JetBrains Mono (eyebrows). Solid tech-stack pairing but no real personality risk. |
| 3 | Color & Contrast | 8/10 | Navy + electric blue + cyan + violet gradient depth. Cohesive. Strong WCAG on light text. |
| 4 | Spacing & Rhythm | 8/10 | Generous, consistent. Reads as a polished SaaS page. |
| 5 | Layout & Composition | 8/10 | Mostly centered. Hero is text-only. Trust section uses paired (testimonial + compliance) which is nice. |
| 6 | IA | 9/10 | Pricing reads with eyebrow, name, description, price, cadence, features, CTA. Clean. |
| 7 | CTA Effectiveness | 9/10 | Solid filled CTA on all tiers (gradient on recommended). Strongest CTA execution of the four. |
| 8 | Responsiveness | 9/10 | Mobile-first stacking. Recommended tier reordered. Hero stats reflow. |
| 9 | Trust Signals | 9/10 | SOC 2 Type II audited 2024, GDPR & HIPAA ready, 99.99% uptime SLA. Strong compliance narrative. |
| 10 | Overall Polish | 8/10 | Polished. Reads as a real B2B SaaS — but familiar. Lacks the signature element of #1. |

**Wins:**
- Strongest CTA execution (solid on all, gradient on recommended)
- Compliance narrative is more substantive than the others
- Tech Innovation theme is contextually appropriate for AI B2B

**Misses:**
- No signature element — no live data viz, no product mockup, no asymmetry
- Centered approach is competent but not distinctive
- Tier names (Launch/Scale/Command) are cute but feel forced

---

## 4. brand-guidelines (Pulse) — 76/100

Strict adherence to Anthropic's brand identity: cream (#faf9f5) background, orange (#d97757) accent, Poppins + Lora typography. The skill is constrained by its mission (apply a specific brand identity), so it can't take aesthetic risks. Reads more "Anthropic corporate" than "modern B2B SaaS."

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Visual Hierarchy | 8/10 | "faster" emphasis in hero, "Most popular" badge on Pro tier. Solid but less dynamic than the others. |
| 2 | Typography | 7/10 | Poppins (display) + Lora (body). Brand-aligned. Reads "editorial" not "tech product." |
| 3 | Color & Contrast | 7/10 | Strict adherence to Anthropic palette (7 hexes). Cream + orange is one of the AI defaults the skill warns against. |
| 4 | Spacing & Rhythm | 8/10 | Clean rhythm, slightly less generous than #2 and #3. |
| 5 | Layout & Composition | 7/10 | Centered approach. Less dynamic than #1 or #2. |
| 6 | IA | 9/10 | Pricing reads instantly with eyebrow + name + price + features + CTA. |
| 7 | CTA Effectiveness | 7/10 | Black CTA on recommended, orange on others. Orange bottom CTA. Mix of styles is slightly inconsistent. |
| 8 | Responsiveness | 8/10 | Mobile stacks cleanly. |
| 9 | Trust Signals | 7/10 | SOC 2 Type II, GDPR ready, 99.99% uptime, Maya Kessler testimonial. Adequate but lighter than #3. |
| 10 | Overall Polish | 8/10 | Polished and brand-consistent. Reads more "Anthropic corporate" than "modern B2B SaaS." |

**Wins:**
- Strict brand consistency is the point of this skill
- Poppins + Lora pairing is a documented editorial combination

**Misses:**
- Brand constraint means no aesthetic risk-taking
- Cream + orange background is one of the AI defaults the design skill warns against
- No signature element or product mockup
- Logo bar is too sparse compared to others

---

## Methodology Notes

- All four skills were given identical briefs: a generic AI B2B SaaS pricing page with 3 tier cards
- Each sub-agent read its SKILL.md and built a single self-contained HTML file
- agent-browser at 1440×900 desktop + 390×844 mobile took both viewport and full-page screenshots
- Scoring was calibrated against the explicit guidance in each skill (e.g., "avoid AI slop" was weighted for #3, "avoid three AI defaults" was weighted for #1)
- The key differentiator was signature element + aesthetic risk: #1 and #2 both found a way to encode the product (telemetry chart, product mockup). #3 and #4 relied on polish over distinctiveness.
