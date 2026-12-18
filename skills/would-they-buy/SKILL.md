---
name: would-they-buy
description: Simulated customer research. Asks AI personas how they would react to a product idea and scores purchase intent, appeal, price perception or relevance, using the Semantic Similarity Rating (SSR) method with isolated sub-agents. Use for concept tests, pricing checks, comparing 2-4 variants (prices, names, features), or a quick read on "would people buy this?". No code, embeddings or external libraries needed.
license: MIT
---

# would-they-buy: simulated customer research with SSR

This skill adapts the SSR method of Maier et al., "LLMs Reproduce Human Purchase Intent via Semantic Similarity Elicitation of Likert Ratings" (arXiv:2510.08338). The paper got about 90% of the human test-retest correlation and a KS similarity of about 0.88 over 57 real product surveys.

The core idea: **never ask an LLM for a number.** Get a free-text reaction. Then map that text onto a Likert scale as a *probability distribution*, by its similarity to several sets of anchor statements.

The original method uses an embedding model and cosine similarity. This skill does the same steps with agents only:
- isolated sub-agents act as respondents;
- a blind judge sub-agent rates semantic similarity to anchors;
- the agent does the arithmetic by hand.

Read `references/anchor-sets.md` before Stage 3. Use `references/report-template.md` for Stage 5.

## Modes

| Mode | Trigger | Behavior |
|---|---|---|
| **Full** (default) | "test this concept", "would people buy…" | Ask the Stage 0 questions, then run all stages. |
| **Quick** | "quick", "rough read", or the user is away | Skip questions. Use the 5 default personas below, purchase-intent scale, 2 samples each. Short summary, labeled **directional only** (with 5 personas the 95% range is about ±1 point). |
| **Compare** | 2–4 variants (price points, names, features) | Use the **same** persona set and seeds for every variant. Report side by side. |

Quick-mode default personas: young professional (26, $55k, urban), mid-career parent (41, $95k, suburban), budget-limited student (21, $12k, college town), senior professional (58, $160k, urban), small-business owner (45, $80k, small city).

## Stage 0: Scope (Full mode)

Ask the user these questions together (in one structured-question call if your agent has one):
1. **Concept:** product description, price, key claims. Ask for an image or full concept text if one exists. The paper got better results with the full concept stimulus.
2. **Target market:** who and where.
3. **Scale:** purchase intent (default), appeal, price perception, or relevance. See `references/anchor-sets.md`.
4. **Sample size:** N personas (default 12; minimum 5) × 2 samples each.

If the user is not there to answer, take the most reasonable reading, state it at the top of the report, and continue.

## Stage 1: Persona Generation

Generate N personas that span the target market. Do not make them all the "ideal customer".

For each persona, define:
- **Demographics:** age, household income, location (country/region, urban/rural), occupation. Age and income are the attributes the paper found LLMs reproduce well. **Do not rely on gender or ethnicity.** The paper found the model did not reproduce those effects consistently.
- **Context:** current habits and the tools or products used now, pain points, budget constraints.
- **Skepticism level:** low / medium / high. Spread it: about 25% low, 50% medium, 25% high.

Give each persona an ID (P01…PNN). Keep the persona table. The judge must not see it.

**Why demographics matter:** without persona conditioning, the paper's distributions still looked realistic, but the *ranking* of concepts collapsed (correlation fell from about 92% to about 50%). Never skip this stage.

## Stage 2: Free-Text Elicitation (Isolated Sub-Agents)

Spawn one isolated sub-agent (for example the Task/Agent tool in Claude Code, or your agent's equivalent) for **each persona × sample**. That is 2 per persona by default. Each sub-agent gets only its own persona and the concept: no other personas, no earlier answers, no hint of the expected result.

If sub-agents are not available, run each respondent as a separate prompt with no shared history. Never generate several personas' answers in one context, because they anchor on each other.

**Respondent prompt** (fill the brackets; keep the wording neutral):

> You are [name], [age], [occupation], living in [location], household income [income]. [2–3 sentences of context: habits, current solutions, pain points, budget.] You tend to be [skepticism] skeptical of new products.
>
> You are shown this product:
> [Concept text, price, and image if any]
>
> [Question for the scale, e.g. "How likely are you to purchase this product?"] Reply briefly in your own words, as yourself, in 2–4 sentences (under 80 words). Say what appeals to you and what holds you back. Do not give a number, score or rating. Do not open with a filler word such as "Honestly". Do not use any tools.

**Sample 2 prompt:** use the same persona and concept block, then this alternative wording of the closing part. Each scale's sample 2 question is in `references/anchor-sets.md`:

> [Same question, reworded, e.g. "Once any free trial is over, how likely is it that you would pay for this product?"] Answer as yourself in your own words, 2–4 sentences, under 80 words: what draws you to it and what puts you off. No numbers, scores or ratings. Do not open with a filler word such as "Honestly". Do not use any tools.

Name the word "Honestly" in both prompts. In testing, a prompt that only said "a filler word" still got "Honestly," in 4 of 8 answers, and the prompt that named it got 0 of 8.

Rules:
- Ask the question exactly as the scale needs it. For other scales, swap only the question line (see `references/anchor-sets.md`).
- **Free trial or freemium:** if the concept has a free trial or a free tier, ask "How likely are you to pay for this product once any free trial ends?" Otherwise, respondents answer about *trying* the product, not *buying* it, and the anchors do not separate "I'd try the trial" from "I'd pay".
- Do not put leading words such as "honestly" or "be critical" into the prompt; they push the tone. Even without them, models tend to start every answer with "Honestly," — Stage 3a strips such openers.
- Tell respondent sub-agents not to use tools. Each one only needs to write a short answer. Spawn them all in one message so they run in parallel.
- Get 2 samples per persona: two independent sub-agents with the same persona, one with each prompt above. In testing, the two samples usually differed by less than 0.5 points. If they differ by more than 1.0, run a third sample with the sample 1 prompt and average all three. Mark the persona as "torn" in the report: a persona with a real need and a strong objection can honestly answer either way, and that is a finding. Rewrite the persona only if it is vague.
- If a response contains a number or rating anyway, discard it and run it again.
- Store each response as `{response_id, persona_id, sample, text}`.

## Stage 3: Semantic Similarity Rating (Blind Judge)

This stage replaces embeddings + cosine similarity.

### 3a. Blind the responses
Shuffle all responses and give them neutral IDs (R01…). Strip persona metadata. If Compare mode, also strip the variant label, and mask anything in the text that shows which variant the respondent saw. Respondents often quote the price ("$59 for a water bottle", "fifty-nine bucks") or the feature that differs, so replace these with neutral placeholders such as `[price]` or `[feature]`. Keep words about the price, such as "steep" or "fair". Remove stock openers ("Honestly,", "To be honest,", "Truthfully,") from the start of each response. They carry no stance, and when every answer has them the judge sees the responses as more alike than they are. Keep the original text for the report quotes.

### 3b. Judge similarity, not intent
Spawn a judge sub-agent (or a few, each with a batch of up to 12 responses, which is 72 table rows). Give it:
- the shuffled responses;
- **all anchor sets** for the chosen scale (6 sets × 5 statements) from `references/anchor-sets.md`.

**Judge prompt:**

> For each response below, rate how semantically similar it is to EACH anchor statement in EACH anchor set, on a 0.00–1.00 scale. 1.00 means the response expresses the same stance; 0.00 means it is unrelated or opposite. Rate each anchor on its own merits. Do not decide a "score" for the response first, and do not make the ratings in one set add up to anything. Output a table: response_id, set_id, sim_1, sim_2, sim_3, sim_4, sim_5.

Rating each anchor separately is what keeps this close to cosine similarity. It also avoids the numeric anchoring you get when an LLM picks a score directly. In the paper, direct Likert scores had a KS similarity of only 0.26–0.39 to human distributions, against 0.88 for SSR.

### 3c. Convert similarities to a PMF (per response, per set)
For each response *r* and anchor set *i*, with similarities s₁…s₅:
1. `m = min(s₁…s₅)`
2. `p_k = (s_k − m) / Σ_j (s_j − m)` for k = 1…5.
   - Subtracting the minimum removes the shared "baseline" similarity, so the distribution is not flat. The lowest anchor gets 0 (the paper used ε = 0).
   - If all s_k are equal, use a uniform PMF (0.2 each).
3. **Average the PMFs over all 6 sets.** That is the response's final PMF. Averaging over sets is a key part of the method; never use only one set.

Optional sharpening (temperature T, the paper used T = 1): `p_k ∝ p_k^(1/T)`. Leave at T = 1 unless the user asks.

**Arithmetic:** Stage 3c gives 6 normalizations per response (144 for 24 responses), which is easy to get wrong by hand. If a shell or calculator tool is available, do the Stage 3c–4 arithmetic with it, using no extra packages. Otherwise, work one response at a time and check every sum.

**Judge noise:** in testing, two independent judges given the same 10 responses in opposite orders differed by 0.09 points per response on average (0.28 at most), and the overall means differed by 0.01. One judge is enough. In Compare mode, when the mean within-persona change is under 0.2, run a second judge on the same responses, in a different order, and average their PMFs before deciding.

### 3d. Sanity checks
- Each final PMF sums to 1.00 (±0.01).
- Spot-check 3 responses: does the peak of the PMF match a plain reading of the text? If the judge is clearly wrong, run that batch again with a fresh judge.

## Stage 4: Aggregation

1. **Expected score per response:** `E_r = Σ_k k · p_k`.
2. **Per persona:** average the PMFs of its samples, then `E` of that.
3. **Overall PMF:** average of all response PMFs. Report the percentage at each point, plus **top-2-box** (P(4)+P(5)) and bottom-2-box (P(1)+P(2)).
4. **Mean score** = Σ k · overall p_k. How to read it depends on the scale:
   - **Price perception:** 3 means "about right", not middling. Report the share at 1–2 ("too expensive") and at 4–5 ("good value"). As a rough rule of thumb (not from the paper): mean ≥ 3.0 means the price is accepted; 2.5–3.0 means it is a hurdle for a sizeable group; below 2.5 means it is a barrier for most. Price scores tend to follow income, so report the income split.
   - **Appeal and relevance:** read them like purchase intent, but they are less validated.
   - **Purchase intent:** **3.5–4.0+ is a strong concept**; below 3.0 is weak. The "pay once the free trial ends" question is stricter than plain purchase intent (in testing it lowered a trial-curious persona by about 0.6), so for trial offers treat 3.2+ as promising (a rough rule of thumb, not from the paper), and say which question was used.
5. **Spread:** the standard deviation of per-persona E values, and the standard error `SD / √N`. Give an approximate 95% range: mean ± 2·SE (for N < 10, use ± 2.5·SE and call the result directional). Always report this range, not only the point value.
   - **Polarization check (per persona, not pooled):** flag the result as polarized if at least 20% **and at least 2** personas have E ≥ 3.5, and at least 20% **and at least 2** have E ≤ 2.0. One fan and one detractor among mostly middle scores is not two camps: name them as outliers instead. Also flag it if pooled top-2-box and bottom-2-box are both ≥ 30%. In testing, a sample split into target users (about 4.0) and non-users (about 1.5) had a pooled top-2-box of only 28%, so a pooled check alone missed it.
   - **When polarized:** lead the summary with the camps, not the overall mean. Give each camp's size, mean and range, and what separates them (for example "self-employed: 3.6–4.1; salaried and retired: 1.4–1.6"). The overall mean and its range mean little for a two-camp sample, so put them second, with that caveat.
   - **Out-of-target personas:** if Stage 1 deliberately included people outside the target market (useful for relevance and for checking that the concept targets the right people), report the in-target mean separately and treat it as the headline.
6. **Segments:** break down mean and top-2-box by age band, income band, skepticism level, and any segment the user cares about. Mark segments with n < 3 as "indicative only".
7. **Compare mode:** every persona sees every variant, so compare **within each persona**, not the variant totals:
   - For each persona, `d = E(variant B) − E(variant A)`, using each persona's sample-averaged E.
   - Report the mean of d, its range (mean d ± 2·SE of d, or ± 2.5·SE when N < 10), and **direction consistency**: how many personas moved the same way, for example "4 of 4 higher at $34".
   - The difference is reliable if the range of d excludes 0, or if at least 80% of personas (with N ≥ 5) moved the same way. Otherwise call it not reliable at this sample size.
   - Also report Δ mean and Δ top-2-box of the totals, for context. Do not judge reliability by whether the two variants' separate ranges overlap: in testing they overlapped heavily even when every persona preferred the same variant.
   - Name the segments that moved most (for example, price-sensitive parents) and those that did not move at all.

## Stage 5: Report

Use `references/report-template.md`. It must include:
- concept, research question, and any assumption made in Stage 0;
- a short method summary (SSR, N personas × samples, 6 anchor sets);
- the persona table;
- the overall PMF (a simple bar chart or table), mean ± range, top-2-box;
- segment breakdown;
- **drivers and barriers**, taken as themes from the raw text. Split barriers into **fixable** (finish or colour, size, a missing option, a claim that needs proof, return policy) and **fundamental** (no need, strong preference for the current solution, budget). Fixable barriers are the most useful output for the product team. For example, in testing one persona liked the concept but rejected the chrome finish, which a colour option would fix. Include 3–5 short verbatim quotes. The PMF measures only how strong the intent is. Two responses can get the same PMF for very different reasons, so the reasons must come from the text. Respondents sometimes invent details that are not in their persona (in testing, two single personas mentioned "my partner"). Do not report themes that rest only on invented details;
- all raw responses in an appendix, with their PMFs;
- **"When not to trust these results"** and next steps.

## Guardrails

**Always**
- Keep respondents isolated from each other, and keep the judge blind to personas and variants.
- Condition on age, income and location.
- Use at least 2 samples per persona and all 6 anchor sets.
- Report a range and the spread, not only a point estimate.
- Say clearly that this is a synthetic estimate, for screening and comparing ideas, not a replacement for a real panel.

**Never**
- Ask a respondent for a numeric rating, or let the judge pick a single score.
- Show one respondent another respondent's answer.
- Present gender or ethnicity segment differences as findings.
- Use it as the only basis for pricing, launch or positioning decisions.

**Known weak spots (state them in the report when relevant)**
- Niche, very new, or B2B-specialist categories with little public discussion: the LLM has little real knowledge to draw on.
- Products judged by physical experience (taste, smell, fit, feel).
- Cultural or religious nuance; budgets, marketing exposure and real-world friction are not modeled.
- Synthetic responses tend to be **more spread out** than real ones. The paper's anchors were tuned on its own personal-care surveys, so transfer to other domains is not proven.
- Scales other than purchase intent are less validated (the paper's "relevance" test gave mixed results).

**Cost:** each sub-agent starts with its own context, so a run costs roughly one sub-agent per response, plus 1–3 judges. Default N = 12 × 2 samples = 24 respondents. Tell the user before going above about 40.

Recommend validating the top 1–2 findings with 5–10 real customer interviews or a small real survey.
