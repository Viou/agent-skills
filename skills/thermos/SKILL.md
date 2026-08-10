---
name: thermos
description: Launches paired thermo-nuclear review passes, then synthesizes findings. Use for thermos, double thermo review, thermonuclear review, or combined bug/security and code-quality branch audits.
---

<objective>
Run two independent review passes over a scoped branch, PR, or diff, then synthesize them into one findings-first review:

1. A correctness/security pass: bugs, regressions, vulnerabilities, authorization and data-exposure issues, devex breakage, feature-gate leaks.
2. A code-quality pass: structural regressions, spaghetti growth, file sprawl, weak abstractions, boundary leaks, missed simplification opportunities.

The orchestrator (you) owns scope, dispatch, and synthesis. Each reviewer owns exactly one pass, and the passes stay independent until synthesis.
</objective>

<dispatch>
The two passes are defined by rubric files next to this skill:

- [REVIEW-RUBRIC.md](REVIEW-RUBRIC.md) — the correctness/security pass.
- [CODE-QUALITY-RUBRIC.md](CODE-QUALITY-RUBRIC.md) — the code-quality pass.

Choose the first available option:

1. **Named subagent types available** (`thermo-nuclear-review-subagent` and `thermo-nuclear-code-quality-review-subagent`): launch one of each in parallel. They load their own rubrics; do not paste the rubric files into their prompts.
2. **Only generic subagents available**: launch two in parallel, pasting one rubric file into each prompt.
3. **No subagents**: read both rubric files and run the two passes yourself in sequence, keeping their notes separate until synthesis.

In every mode, pass each reviewer the same scope package: the exact diff or PR patch, full contents of changed files when feasible, surrounding code and call sites the diff references, and any user-stated intent or constraints. Ask for prioritized findings with file references and evidence.
</dispatch>

<scope_rules>
Include these constraints in every reviewer prompt, and apply them yourself when reviewing directly:

- Review only code added or modified in the current scope.
- Do not report pre-existing issues in untouched code unless the diff makes them newly reachable or materially worse.
- Trace changed behavior through call sites, services, jobs, views, models, tests, and configuration before reporting.
- Never present a finding with unfinished research when the repository contains the code needed to verify it.
- Calibrate severity honestly; do not inflate low-risk issues.
</scope_rules>

<workflow>
1. Determine the review scope from the user's request, current branch, PR, changed files, or an explicit diff.
2. Gather the diff and enough surrounding context that reviewers can evaluate behavior without guessing.
3. Dispatch both passes per the rules above.
4. Synthesize: deduplicate across passes, weight findings both passes flagged more heavily, resolve disagreements with your own judgment, and attribute any finding taken from a PR/MR discussion or another reviewer.
</workflow>

<output_expectations>
- Lead with findings, ordered by severity and grounded in file/line references.
- Keep the summary brief and secondary.
- List open questions or assumptions after the findings.
- Do not restate individual reviewer summaries wholesale when the user can already see them; surface the unified verdict and highest-signal findings.
- If no issues are found, say so clearly and note any remaining test gaps or residual risk.
</output_expectations>

<anti_patterns>
- Do not flood the review with cosmetic nits when structural or behavioral issues exist.
- Do not stop at "the client might handle this" or "the backend may validate this" when you can check.
- Do not approve merely because behavior appears correct — the code-quality pass exists to apply design pressure.
- Do not let the passes contaminate each other before synthesis.
</anti_patterns>
