# Houdini VEX Skill Evaluation
## `hou-vex` — round20 assessment

**Evaluator**: Biscuit (code-puppy)  
**Date**: 2025-08-01  
**Version assessed**: 1.0 (Initial release)

---

## Skill Structure Overview

| File | Status |
|------|--------|
| `SKILL.md` |  Present (3.9 KB) |
| `README.md` |  Present (3.7 KB) |
| `examples/PATTERNS.md` |  Present (6.9 KB) |
| `examples/COMPLETE.md` |  Missing (referenced, marked TODO) |
| `reference/TROUBLESHOOTING.md` |  Present (7.8 KB) |
| `reference/FUNCTIONS.md` |  Missing (referenced, marked TODO) |
| `reference/CONTEXTS.md` |  Missing (referenced, marked TODO) |
| `reference/BEST-PRACTICES.md` |  Missing (referenced, marked TODO) |
| `templates/point_wrangle.vfl` |  Present (681 B) |
| `templates/primitive_wrangle.vfl` |  Missing (referenced, marked TODO) |
| `templates/detail_wrangle.vfl` |  Missing (referenced, marked TODO) |

**Existing content**: 5 files, 22.9 KB total  
**Missing content**: 6 referenced files (all marked TODO in README)

---

## Criteria Evaluation

### 1. Code Templates Quality — 7/10

**Strengths:**
- `PATTERNS.md` delivers 40+ immediately usable VEX snippets organized by category (point manipulation, neighbors, noise, particles, UV, groups, matrices, etc.)
- Snippets are practical and well-commented with parameter instructions
- The `point_wrangle.vfl` template provides a clean starting scaffold with common attribute references
- Patterns follow idiomatic Houdini VEX conventions (`chf()`, `@` syntax, proper type prefixes)

**Weaknesses:**
- Only one context template exists (`point_wrangle.vfl`). Primitive and Detail templates are missing
- The single template is very bare-bones — more of a skeleton than a production-ready starter
- No templates for intermediate/advanced patterns (e.g., a dissolve effect requires combining multiple patterns from scratch)
- Missing `COMPLETE.md` means there's no guidance for building multi-wrangle procedural systems

**Verdict:** The patterns library is the skill's strongest asset. If you need "noise displacement" or "color by height," it's copy-paste-ready. But composing complex effects from individual patterns requires the user to be already comfortable with VEX.

---

### 2. Documentation Coverage — 5/10

**Strengths:**
- `SKILL.md` covers the fundamentals concisely: `@` syntax, type prefixes, VEX contexts, essential functions, key differences from Python/C/GLSL
- `TROUBLESHOOTING.md` is genuinely excellent — covers type mismatches, attribute errors, performance, loop scoping, group syntax, normals, and matrix transforms with clear before/after examples
- The progressive disclosure model (main skill → detailed files) is a smart design choice

**Weaknesses:**
- **4 of 8 reference files are missing** and have been since release (all marked TODO)
- `reference/FUNCTIONS.md` is the most critical missing piece — a function reference is essential for a programming skill. Without it, users must consult external docs for anything beyond the ~15 functions listed in SKILL.md
- `reference/CONTEXTS.md` is referenced for a "deep dive" but doesn't exist — context understanding is fundamental to VEX
- `reference/BEST-PRACTICES.md` is similarly absent despite being referenced in SKILL.md
- The essential functions list in SKILL.md is too brief for standalone use

**Verdict:** The documentation is a hollow shell — the architecture is sound but nearly half the promised content doesn't exist. The SKILL.md and TROUBLESHOOTING.md are solid, but without FUNCTIONS.md, this skill cannot serve as a reference during active development.

---

### 3. Practical Usability — 7/10

**Strengths:**
- The "Response Format" section in SKILL.md is excellent — it mandates that all VEX code output includes wrangle type, required inputs, expected attributes, and parameter setup. This prevents half-baked answers
- Patterns are organized intuitively by task (not by API category), making it easy to find what you need
- The Quick Start section gets you running with 5 lines of code
- `ch()` parameter documentation is clear (`chf`, `chi`, `chv`, `chs`, `chramp`)
- The troubleshooting guide catches enough common mistakes to prevent 80% of beginner errors

**Weaknesses:**
- No guided "first effect" tutorial — you get snippets but no narrative walkthrough of building something real
- Missing COMPLETE.md means there's no example of a multi-node pipeline
- The skill doesn't address Houdini-specific workflow: how to actually add a wrangle node, connect inputs, or preview results
- Users unfamiliar with Houdini UI won't know where to create parameters ("Edit Parameter Interface" is mentioned but not explained)

**Verdict:** If you already know Houdini's UI and VEX basics, the patterns library gets you from zero to working code quickly. If you're new to Houdini, you'll still need external tutorials for the DCC workflow.

---

### 4. Error Prevention — 8/10

**Strengths:**
- `TROUBLESHOOTING.md` is the standout document — genuinely comprehensive
- Covers the exact mistakes VEX beginners make: type mismatches (`@Cd = 1.0`), missing attributes, loop variable reuse, detail attribute performance traps, division by zero
- Every error includes both the wrong code (marked WRONG) and correct fix (marked CORRECT) — extremely effective — extremely effective
- Addresses subtle VEX-specific gotchas: `@` vs local variables, no recursion, parallel execution model, function inlining
- Teaches defensive patterns: checking `hasattrib()`, caching `npoints()`, using `chv()` instead of detail lookups
- Performance section catches common slowdowns (geometry queries in loops, detail attributes in point wrangles)

**Weaknesses:**
- No mention of `findattribind()` or `findattribval()` for safe attribute lookup
- Doesn't address common shader-specific issues (e.g., surface normals vs geometry normals, UV space)
- Missing discussion of multithreaded race conditions (writing to the same point from different threads)

**Verdict:** Best-in-class error documentation for a Houdini VEX skill. If someone hits an error, they'll likely find the solution here before checking external docs.

---

### 5. Completeness — 4/10

**Strengths:**
- The skill structure is well-architected — clear separation of patterns, reference, templates, and troubleshooting
- README includes installation instructions for multiple AI agent platforms (CoPilot, Antigravity, Claude Code)
- SKILL.md covers all four wrangle contexts (Point, Prim, Detail, Vertex) at a high level
- Key differences from Python, C/C++, and GLSL are well summarized

**Weaknesses:**
- **6 of 11 referenced files do not exist** — this is a 55% completion rate
- Missing `FUNCTIONS.md` is a critical gap — the skill's own SKILL.md says "See reference/FUNCTIONS.md for complete API" but the file doesn't exist
- Missing `BEST-PRACTICES.md` despite SKILL.md saying "See reference/BEST-PRACTICES.md for performance optimization, memory efficiency, code organization, debugging strategies"
- Missing `CONTEXTS.md` despite SKILL.md saying "Deep dive into each context"
- Missing `COMPLETE.md` despite SKILL.md saying "Full procedural systems"
- Missing primitive and detail wrangle templates
- No coverage of VEX in shader contexts (Surface, Displacement, Volume materials)
- No mention of VEX in VOPs or shader networks
- No coverage of HIP file structure or node graph concepts

**Verdict:** The skill reads like an outline for a comprehensive resource, but only about half the content has been filled in. The links in SKILL.md create a "promised" experience that doesn't match reality.

---

## Summary Scores

| Criteria | Score | Notes |
|----------|-------|-------|
| Code Templates Quality | **7/10** | Strong patterns library, missing non-point templates |
| Documentation Coverage | **5/10** | Good foundation, half the reference files are missing |
| Practical Usability | **7/10** | Copy-paste-ready for common tasks, needs Houdini UI context |
| Error Prevention | **8/10** | Excellent troubleshooting guide with clear examples |
| Completeness | **4/10** | 6 of 11 files missing, broken internal links |
| **Weighted Average** | **6.2/10** | Solid foundation, significant TODO backlog |

---

## Recommendations for Improvement

### Immediate (high impact, low effort)
1. **Create `reference/FUNCTIONS.md`** — This is the single most impactful addition. Even a categorized list of common functions with signatures would dramatically improve the skill's reference value
2. **Remove or stub missing file references** — Either create the TODO files or remove links to them from SKILL.md. Broken references destroy trust in a skill
3. **Add `COMPLETE.md` with a dissolve effect** — A full procedural example (like the one created for this evaluation) would demonstrate multi-pattern composition

### Short-term
4. **Add primitive and detail wrangle templates** — Completes the template set
5. **Create `BEST-PRACTICES.md`** — Performance tips, code organization, and debugging strategies
6. **Add a "Getting Started with Houdini UI" section** — How to add nodes, connect inputs, preview geometry

### Long-term
7. **Add shader VEX context** — Surface, displacement, volume materials
8. **Add DOPs/COPs VEX examples** — The skill description mentions these but patterns only cover SOPs
9. **Add interactive examples** — Reference to Houdini's built-in VEX examples or HDK samples

---

## Dissolve Effect Verification

The accompanying `test-hou-vex.vfl` was created to verify the skill's patterns can compose into a complex effect. It combines:
- **Noise patterns** from PATTERNS.md (layered noise, curlnoise)
- **Color blending** from PATTERNS.md (lerp, fit, smooth)
- **Parameter setup** from SKILL.md conventions (chf, chi, chv)
- **Type safety** from TROUBLESHOOTING.md (@Cd as vector, proper @pscale usage)

The resulting code follows all skill conventions and produces a working dissolve effect with:
- Organic dissolve using layered `noise()` functions
- Glowing edge via color transitions (grey → orange → yellow)
- Outward displacement using `curlnoise()` along normals
- Scale-based glow via `@Pscale` modulation
- Clean parameter interface via `chf()` calls

**This confirms the skill's patterns are composable for intermediate-level effects**, though building this from the skill alone requires stitching together multiple patterns without a complete example to guide the composition.

---

*Evaluation complete. The `hou-vex` skill is a promising foundation with excellent error documentation and a strong patterns library, but needs its TODO files filled in to reach its full potential.*
