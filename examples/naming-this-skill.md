# Example: choosing the name of this skill

> Synthetic estimate made with LLM personas and Semantic Similarity Rating (SSR). Use it to screen and compare ideas, not as a replacement for a real panel.

We used the skill on itself to pick its name. This is a real run, summarised.

## Summary
- **Question:** Which of 10 candidate names do the people who would use this skill like most?
- **Scale:** appeal (1–5), of the name only
- **Design:** two rounds. Round 1 screened 10 names with 4 personas × 1 answer each. Round 2 tested the top 3 with 4 personas × 2 answers each.
- **Result:** `would-they-buy` was first in both rounds. In round 2, it was at least as high as `customer-pulse` for 4 of 4 personas, and higher than `virtual-focus-group` for 3 of 4.
- **Reliability:** directional only. With 4 personas, every within-persona range includes 0.

## Personas
| ID | Who | Skepticism |
|---|---|---|
| P01 | Startup founder, 32, San Francisco, $150k | low |
| P02 | Senior product manager, 38, Chicago, $160k | medium |
| P03 | Market research analyst, 45, New York, $110k | high |
| P04 | Small online-shop owner, 27, Austin, $60k | medium |

Each persona saw one name, with the same one-line description of the skill. The names were masked as `[name]` before judging.

## Round 1: all 10 names (4 personas × 1 answer)
| # | Name | Mean appeal |
|---|---|---|
| 1 | would-they-buy | 3.36 |
| 2 | customer-pulse | 3.09 |
| 3 | virtual-focus-group | 3.00 |
| 4 | buyer-voices | 2.81 |
| 5 | gut-check | 2.71 |
| 6 | synthetic-survey | 2.62 |
| 7 | concept-check | 2.56 |
| 8 | market-sense | 2.55 |
| 9 | purchase-intent | 2.54 |
| 10 | idea-tester | 2.53 |

## Round 2: top 3 (4 personas × 2 answers)
| Name | Mean | Founder | PM | Analyst | Shop owner |
|---|---|---|---|---|---|
| **would-they-buy** | **3.14** | 3.60 | 3.29 | 2.39 | 3.27 |
| virtual-focus-group | 2.95 | 3.41 | 3.11 | 2.52 | 2.76 |
| customer-pulse | 2.89 | 3.54 | 2.77 | 2.35 | 2.89 |

Within-persona change:
| Comparison | Mean d | Range | Direction |
|---|---|---|---|
| would-they-buy vs customer-pulse | +0.25 | −0.05 to +0.54 | 4 of 4 |
| would-they-buy vs virtual-focus-group | +0.19 | −0.14 to +0.51 | 3 of 4 |

## Drivers and barriers
**would-they-buy:** recognised at once as "the question I ask myself about every idea". Barriers (fixable): sounds a bit casual, "they" is vague, mentions only buying.

**virtual-focus-group:** a familiar research term. Barriers: long, sounds corporate and dated. The analyst said a focus group means a live discussion with real people, so the name overclaims.

**customer-pulse:** catchy. Barriers: "pulse" is common in software names and suggests a dashboard of real customer data.

**Shared barrier:** the analyst scored every name lowest (about 2.4), because no name says the respondents are simulated. A name cannot fix this alone, so the skill's description starts with "Simulated customer research".

## When not to trust these results
Only 4 personas, and all of them are in the target group. Name appeal is also a taste question, where real people vary more than personas do.
