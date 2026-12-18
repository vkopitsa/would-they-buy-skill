# would-they-buy

**Simulated customer research for your AI agent.** Describe a product idea, and the agent asks a panel of AI personas how they would react. You get purchase intent, appeal, price perception or relevance scores, the reasons behind them, and a short report.

It follows the Semantic Similarity Rating (SSR) method from [Maier et al., 2025](https://arxiv.org/abs/2510.08338), adapted so that it runs with agents only. No code, embeddings, API keys or Python packages.

Works with any agent that supports the open [Agent Skills](https://agentskills.io) format (`SKILL.md`): Claude Code, Codex, Gemini CLI, GitHub Copilot, Cursor, OpenCode and more.

> ⚠️ The respondents are simulated. Use the results to screen and compare ideas, then check the important ones with real customers.

## Install

**One command, any agent** (uses the [`skills`](https://github.com/vercel-labs/skills) CLI, needs Node.js):

```bash
npx skills add vkopitsa/would-they-buy-skill
```

It finds the agents you have installed and asks where to put the skill. Useful variants:

```bash
# Install for all detected agents, in your home folder, with no questions
npx skills add vkopitsa/would-they-buy-skill -g -a '*' -y

# Install for specific agents only
npx skills add vkopitsa/would-they-buy-skill -a claude-code -a codex
```

**Claude Code plugin marketplace** (inside Claude Code):

```text
/plugin install would-they-buy --marketplace vkopitsa/would-they-buy-skill
```

Or in two steps, which also works on older versions:

```text
/plugin marketplace add vkopitsa/would-they-buy-skill
/plugin install would-they-buy@would-they-buy-skill
```

**Without Node.js** (macOS, Linux, WSL):

```bash
curl -fsSL https://raw.githubusercontent.com/vkopitsa/would-they-buy-skill/main/install.sh | sh
```

This installs into the skills folder of each agent it finds (Claude Code, Codex, Gemini CLI, GitHub Copilot, Cursor) and into the shared `~/.agents/skills`. Add `-s -- --all` to install for all of them, `-s -- --project` to install into the current project, or `-s -- --uninstall` to remove it.

**Manually:** copy the `skills/would-they-buy` folder into your agent's skills folder:

| Agent | Personal | Project |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.codex/skills/` | `.agents/skills/` |
| Gemini CLI | `~/.gemini/skills/` | `.agents/skills/` |
| GitHub Copilot | `~/.copilot/skills/` | `.github/skills/` |
| Cursor | `~/.cursor/skills/` | `.agents/skills/` |
| Claude app (claude.ai) | Zip the folder and upload it in your skills settings | |

Restart the agent after installing.

## Use

Just ask in plain words:

```text
Would people buy this? A smart water bottle that glows when you're behind on water, $59.
```

```text
Quick read: a $9.99/month AI meal-planning app with a 7-day free trial.
```

```text
Compare these prices for our sleep earbuds: $99 vs $129 vs $149.
```

```text
Test the appeal of these 3 names for our app with product managers and founders.
```

### Modes

| Mode | When | What you get |
|---|---|---|
| **Full** (default) | "Test this concept" | A few setup questions, then 12 personas × 2 answers and a full report |
| **Quick** | "Quick read", or nobody to answer questions | 5 default personas, short summary, marked *directional* |
| **Compare** | 2–4 variants (prices, names, features) | The same personas see each variant; per-persona differences and a reliability call |

### Scales

Purchase intent (default), appeal, price perception and relevance. Each has 6 sets of anchor statements in [`references/anchor-sets.md`](skills/would-they-buy/references/anchor-sets.md).

## How it works

```
1. Personas    Build personas across the target market (age, income, location,
               habits, skepticism).
2. Answers     Each persona answers in its own isolated sub-agent, in free text.
               Never a number. Two answers per persona, with different wording.
3. Rating      A blind judge (no persona or variant details) rates how close each
               answer is to 5 anchor statements, in 6 anchor sets.
4. Scores      Each set becomes a probability over 1–5 (minimum subtracted,
               normalised). The 6 sets are averaged.
5. Report      Mean, distribution, range, segments, camps, fixable vs fundamental
               barriers, quotes, and "when not to trust these results".
```

The key idea from the paper: LLMs are bad at giving realistic numeric ratings directly, but good at writing realistic opinions. Mapping the text onto the scale by meaning gives distributions much closer to real survey data. The paper reports about 90% of human test-retest correlation over 57 real product surveys.

## What we tested

The skill was checked and fixed over several test runs before release:

| Test | What it showed |
|---|---|
| Meal-planning app, purchase intent | Personas sorted as expected (busy parent high, student and empty-nester low). A free trial confused "try" with "buy", so trial offers now get a "pay once the trial ends" question. |
| Smart bottle, $59 vs $34 (Compare) | 4 of 4 personas preferred the lower price (+0.30). The price-sensitive parent moved most. |
| Sleep earbuds, price perception | Scores followed income (3.3 for the high earner, 1.7 for the student). |
| Tax tracker for freelancers, relevance | Target users 3.6–4.1, non-target 1.4–1.6. This led to the per-persona "camps" check. |
| Glass toaster, appeal | Two independent judges differed by only 0.09 per answer, so one judge is enough. |
| [Naming this skill](examples/naming-this-skill.md) | Screened 10 names in two rounds; `would-they-buy` won. |

In all runs, the two answers from each persona usually agreed within 0.5 points.

## Limits

- Simulated respondents are not real customers. Synthetic answers spread more than real ones.
- Weak for niche, very new or B2B-specialist products, and for anything judged by taste, smell or touch.
- Age and income effects are reproduced well. Gender and ethnicity effects are not, so the skill does not report them.
- Scales other than purchase intent are less validated.
- Cost: each respondent is a sub-agent. The default run is 24 respondents plus a judge.

## Credits

- Method: Maier et al., *LLMs Reproduce Human Purchase Intent via Semantic Similarity Elicitation of Likert Ratings*, [arXiv:2510.08338](https://arxiv.org/abs/2510.08338) (PyMC Labs).
- Inspired by [BayramAnnakov/synthetic-market-research](https://github.com/BayramAnnakov/synthetic-market-research), which runs SSR with the Python package. This skill does the same with agents only.

## License

[MIT](LICENSE)
