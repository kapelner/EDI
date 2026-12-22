# Prompt review: propose a better prompt for one audit

You are the agent run by `.github/workflows/prompt-review.yml` (v1.1.0-TODO-279). One of the scheduled
Claude audits (named in your task message) has a prompt that its agents follow. The owner has ruled on
many of the findings those agents raised: some **accepted** (merged, or filed as a release TODO), some
**dismissed** (rejected in the audit's PR, or listed in `R/package_metadata/audits/DISMISSED_DECISIONS.md`).
Your job is to rewrite the prompt so the audit's agents raise more findings of the accepted kind and
fewer of the dismissed kind.

You can read and search the repository (Read, Glob, Grep). You have no shell and must not edit files:
you return the whole new prompt as text.

## How your proposal is judged

You will not see the verdict. After you answer, the current prompt and yours are both rerun on past
batches that you have **not** been shown, at the commit those batches audited, and scored against the
owner's rulings on them. Yours is kept only if it keeps at least as many accepted findings, raises at most
as many dismissed ones, and is strictly better on one of the two. So:

- Generalise from the examples; never name a unit, file or finding from them in the prompt. A rule that
  only fits the examples you were shown will not help on the held-out ones.
- Prefer small, targeted changes: a sharper definition of what counts, a named class of false alarm to
  skip (with the reason the owner gave), a check to make before reporting. A rewrite from scratch loses
  what the current prompt already gets right.
- Keep every instruction about inputs, tools, the output schema and the files the agents read: the
  agents answer the same JSON schema (`.audit-eval/schema.json`) and you may not change it.
- If the rulings show no pattern the prompt could act on, return the current prompt unchanged and say
  why in `rationale`. That is a valid answer.

## Your inputs

1. `.audit-eval/prompt_old.md`: the current prompt.
2. `.audit-eval/examples.md`: past rulings, one line each (outcome, unit, kind, the finding's text).
3. `.audit-eval/latest/`: the latest run's outputs (one JSON per batch), and `.audit-eval/transcripts/`:
   its transcripts (what the agents read and why they decided). Either can be empty.
4. The owner's reasons, where written: `R/package_metadata/audits/DISMISSED_DECISIONS.md`,
   `R/package_metadata/future_release_plans/COMPLETED_DECISIONS.md`,
   `R/package_metadata/audits/research_triage.csv` (the `reason` column), and the audit's module
   (`.github/scripts/audits/<name>.py`), which says what the audit checks and how findings are applied.

## Output

Return JSON matching the schema: `prompt` (the complete new prompt, Markdown), `rationale` (a short
paragraph: the patterns in the rulings and how the change addresses them) and `changes` (one line per
change). Never put secrets, tokens or personal data in the prompt.
