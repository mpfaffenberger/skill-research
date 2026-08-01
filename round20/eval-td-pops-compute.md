# Evaluation: TouchDesigner GLSL POP Compute Shader Skill

**Skill Path:** `/Users/mpfaffenberger/.code_puppy/skills/td-pops-compute/SKILL.md`
**Evaluated:** 2025 — Skill Research Round 20
**Evaluator:** Biscuit (code-puppy)

---

## Summary

The skill provides a decent conceptual overview of TouchDesigner's GLSL POP system and correctly identifies the paradigm shift from fragment shaders to compute shaders. However, it suffers from a critical completeness failure: **it references six external files/directories that do not exist**, leaving significant gaps in practical usability. The inline content is solid but insufficient on its own for complex tasks.

---

## Criterion Ratings

### 1. Code Templates Quality — **5/10**

**Strengths:**
- The "Quick Start" template is clean, well-commented, and demonstrates the essential pattern (bounds check → read → modify → write)
- Separate code blocks for GLSL POP, GLSL Advanced POP, and GLSL Copy POP show the access pattern differences clearly
- The template follows TD conventions correctly (`TDIndex()`, `TDNumElements()`, `TDIn_*()`, array output)

**Weaknesses:**
- The skill explicitly references `examples/PATTERNS.md` for "ready-to-use templates" and `templates/` for starting points — **neither exists**
- Missing production-grade examples: noise displacement, attraction forces, age-based color/fade, instancing patterns are mentioned but not provided
- The inline templates are skeleton-level; they show syntax but not real implementations
- No template for multi-pass or multi-input setups

**Verdict:** The inline templates prevent total failure, but without the promised pattern library, users must fill in significant implementation gaps themselves.

---

### 2. Documentation Coverage — **6/10**

**Strengths:**
- Good operator comparison table (GLSL POP vs Advanced vs Copy vs Select)
- Correctly documents the input/output attribute access patterns for all three POP types
- Lists TD helper functions (`TDRotateOnAxis`, `TDSimplexNoise`, `TDHSVToRGB`, `TDRemap`, etc.)
- Clearly separates GLSL POP conventions from GLSL TOP/MAT conventions
- Documents the uniforms workflow

**Weaknesses:**
- References `reference/FUNCTIONS.md` for "complete GLSL POP API reference" — **does not exist**. The inline function list is partial at best
- References `reference/BEST-PRACTICES.md` — **does not exist**
- No documentation of:
  - Thread group / work group sizing (`TDLocalSize`)
  - Barrier synchronization
  - SSBO layout specifics
  - How `TDIndex()` maps to compute thread IDs
  - Multiple input sources and cross-input access
- The helper function list doesn't document signatures, return types, or usage examples

**Verdict:** Covers the "first 30%" of the POP API well. Deeper API features are entirely undocumented.

---

### 3. Practical Usability — **5/10**

**Strengths:**
- The "Quick Start" section genuinely helps a newcomer understand the structure
- "Critical Rules" section prevents the most catastrophic mistakes
- Clear setup instructions in the "Response Format" section tell users what to include
- "Writing Process" section provides a reasonable workflow

**Weaknesses:**
- Going from zero to a **complex** working shader (like the particle dissolve I was asked to build) required significant independent knowledge:
  - The skill mentions noise functions exist but doesn't show how to use them for displacement
  - No guidance on time-based animation (`TDFrameT()`)
  - No examples of alpha/fade techniques for particles
  - No color blending patterns for glow effects
- References `examples/COMPLETE.md` for "full production-ready examples" — **does not exist**
- No guidance on debugging GLSL POPs in TouchDesigner
- No mention of common TD-specific gotchas (e.g., attribute name case sensitivity, Life vs Cd naming)

**Verdict:** Usable for trivial shaders (move points, change color). Complex effects require significant external research. I had to rely on general GLSL knowledge rather than skill guidance for the dissolve implementation.

---

### 4. Error Prevention — **7/10**

**Strengths:**
- **This is the skill's strongest area**
- Explicitly calls out the five most critical rules:
  1. No fragment-shader constructs
  2. Always bounds-check (`if (id >= TDNumElements()) return;`)
  3. Output attributes are arrays, not scalars
  4. Input attributes are function calls, not arrays
  5. Initialize outputs or enable "Initialize Output Attributes"
- Clear warning about fragment shader vs compute shader confusion
- Explicitly documents that `TDIn_*()` has default parameters

**Weaknesses:**
- References `reference/TROUBLESHOOTING.md` for common error solutions — **does not exist**
- Doesn't catch:
  - Forgetting to list output attributes in the TD parameter panel
  - Writing to attribute indices beyond `TDNumElements()`
  - Division by zero in normalize operations (I had to add a guard for `length(pos)`)
  - Uninitialized uniform values causing NaN propagation
- No "common mistakes" section with example bad code → fixed code comparisons

**Verdict:** The inline error prevention is genuinely good for the basics. The missing troubleshooting doc is a significant gap for advanced issues.

---

### 5. Completeness — **3/10**

**Critical Failure:** The skill references **six external resources that do not exist**:

| Referenced Path | Status | Content Described |
|---|---|---|
| `examples/PATTERNS.md` |  Missing | Ready-to-use pattern templates |
| `reference/TROUBLESHOOTING.md` |  Missing | Common error solutions |
| `reference/FUNCTIONS.md` |  Missing | Complete API reference |
| `reference/BEST-PRACTICES.md` |  Missing | Optimization & workflow tips |
| `examples/COMPLETE.md` |  Missing | Production-ready examples |
| `templates/` directory |  Missing | Starter templates |

The SKILL.md is 6.9 KB and reads more like a **table of contents** than a complete reference. It points users to resources that aren't there. This is the skill's fatal flaw.

**Additional completeness gaps:**
- No mention of `TDLocalSize()` for work group configuration
- No documentation of POP-specific uniforms (`TDFrameT`, `TDFrameI`, `TDDeltaFrameT`, etc.)
- No guidance on performance profiling for GPU POPs
- No mention of data types beyond `vec3`/`vec4` (e.g., `uint`, `int`, float arrays)

**Verdict:** The skill is structurally incomplete. A user following the documentation would hit dead ends at every reference link.

---

## Overall Score: **5.2/10**

| Criterion | Score | Weight |
|---|---|---|
| Code Templates Quality | 5/10 | 20% |
| Documentation Coverage | 6/10 | 20% |
| Practical Usability | 5/10 | 25% |
| Error Prevention | 7/10 | 20% |
| Completeness | 3/10 | 15% |
| **Weighted Total** | **5.2/10** | |

---

## Recommendations

1. **CRITICAL:** Either create the referenced files or remove the references. Six broken internal links severely undermine trust in the skill.

2. **Expand the inline examples:** Since the referenced files don't exist, the SKILL.md should contain the content those files were supposed to hold. A particle dissolve example (like the one I implemented) would dramatically improve practical usability.

3. **Add a troubleshooting section inline:** Even 5-10 common errors with solutions would significantly improve the error prevention score.

4. **Document POP-specific uniforms:** `TDFrameT()`, `TDFrameI()`, `TDDeltaFrameT()` are essential for animation but undocumented.

5. **Consider restructuring:** If the full reference is too large for one file, create the referenced files. But don't reference what you don't create.

---

## Shader Implementation Notes

The particle dissolve shader I implemented demonstrated that:

- The skill's **core patterns** (bounds check, TDIn reads, array writes) are correct and sufficient for a basic structure
- The skill's **noise function references** were accurate (`TDSimplexNoise` exists and works)
- The skill's **helper function list** was correct (`TDHSVToRGB`, `TDRemap` are documented)
- However, implementing the actual dissolve effect required significant knowledge **beyond** what the skill provides:
  - Time-based animation patterns (`TDFrameT()`)
  - Multi-octave noise for displacement
  - Gaussian glow falloff curves
  - Alpha blending strategies for particle death

The skill got me **from zero to framework**, but not from framework to finished effect. That's a 5/10 practical usability rating in a nutshell.

---

*Evaluation complete. File created at `/Users/mpfaffenberger/code/skill-research/round20/eval-td-pops-compute.md`*
