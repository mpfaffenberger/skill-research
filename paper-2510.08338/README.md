# Can synthetic surveys help us discover products?

**Decision: pilot a concept screener, not a demand predictor.** The useful decision is which ideas deserve scarce customer-research slots. The paper starts with concepts already in hand; it doesn't discover the underlying problem.

## What the study establishes

Maier et al., [arXiv:2510.08338](https://arxiv.org/abs/2510.08338) ([local PDF](paper.pdf)), compare synthetic responses against 57 personal-care concept surveys with 9,300 human responses. Instead of asking an LLM for a number, semantic similarity rating (SSR) asks for a written reaction. It compares its embedding against reference phrases for five levels of purchase intent and converts similarities into a distribution. Aggregating these preserves ambivalence that a forced single score would discard.

The authors report about 90% of their human test-retest reliability benchmark and distributional similarity above 0.85 (KS similarity). These are different tests: a system could reproduce the average survey histogram yet rank competing concepts badly. Neither result measures conversion. The discussion (p. 7) notes that anchors were manually optimized on these surveys, subgroup patterns were uneven, and unfamiliar categories may lack useful representation in model training.

## Proposed first workflow

1. Start with permissioned interviews, support tickets or observed workarounds. Record the problem, source and counterevidence. Do not let simulated complaints enter this evidence pool.
2. Turn competing solutions into comparable cards: same audience, format, price assumptions and specificity. For this repository, one test could compare a one-click image-to-mesh export against a workflow that lets artists correct geometry before export. These are illustrative concepts, not observed needs.
3. Give each card independently to the same mix of synthetic respondents. Ask for a reaction, not a score. Store prompt, model version, response, anchor set and embeddings configuration. Aggregate five-bin distributions and rerun with alternate wording and anchor sets; flag reversals rather than forcing a winner.
4. Return a shortlist with source links, synthetic objections explicitly labeled, and a test for each objection. For the mesh example, observe artists importing their own asset into a game engine; record successful imports, correction time and whether they return with a second asset. A synthetic preference cannot establish any of those outcomes.

## Cheapest decisive experiment

Use one category with historical concept cards and blinded human survey results. Split by concept family before tuning; hide outcomes and later reviews from the scorer. Freeze anchors and prompts. At the same shortlist size compare SSR, direct numeric prompting and a human researcher's unaided shortlist. Measure recall of human-panel favorites, rank correlation, histogram distance and cost per retained favorite. Bootstrap by concept family, not synthetic respondent. Include a random sample of rejected cards in prospective human tests so false negatives remain visible.

Advance only if SSR retains more human favorites at the same research budget than the best baseline on unseen families, with uncertainty small enough to justify the decision. If not, keep the evidence intake and interview-planning workflow; discard the synthetic ranking. Do not sell segment forecasts or sales estimates without separate validation against real behavior.
