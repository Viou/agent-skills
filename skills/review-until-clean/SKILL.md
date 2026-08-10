---
name: review-until-clean
description: Iteratively runs three independent Thermos review agents and adversarial-review remediation until no actionable issues remain. Use with /goal when the user asks to loop review, fix, and re-review a branch or diff until clean.
---

<objective>
Drive a bounded review-remediation loop over a scoped branch, PR, or diff. Each cycle applies the `thermos` review methodology through three parallel single-pass reviewer subagents, synthesizes their findings, validates each actionable finding as a claim via `address-adversarial-review`, fixes only validated claims, verifies, and repeats until a fresh three-reviewer pass finds nothing actionable.

Roles are fixed: the orchestrator (you) owns scope, synthesis, claim validation, edits, and verification. Reviewer subagents only review — each runs one rubric pass and returns `CLEAN` or numbered findings. Reviewers never edit code.
</objective>

<quick_start>
Typical invocation with `/goal`:

```text
/goal Use $review-until-clean on the current branch, max 10 cycles.
```
</quick_start>

<reviewers>
Launch all three in parallel each cycle. This table is the single definition of the reviewers; do not redefine their lenses elsewhere.

| Reviewer | subagent_type | Lens |
|---|---|---|
| correctness | `thermo-nuclear-review-subagent` | Bugs, regressions, security, authorization, data exposure, devex breakage, feature-gate leaks |
| quality | `thermo-nuclear-code-quality-review-subagent` | Structure, maintainability, abstraction quality, branching complexity, file growth, boundary cleanliness, simplification opportunities |
| integration | `thermo-nuclear-review-subagent` | Cross-file interactions, edge cases, test coverage, rollout safety |

Each reviewer runs exactly one rubric pass — `thermos`'s correctness/security rubric (its `REVIEW-RUBRIC.md`) or its code-quality rubric (its `CODE-QUALITY-RUBRIC.md`). Do not instruct a subagent to run `thermos` end-to-end: subagents cannot launch subagents, and pairing the passes plus synthesizing them is the orchestrator's job. Never use `generalPurpose` or `explore` as reviewers; they traverse the codebase without converging.

Give every reviewer the same bounds:

- Stay within changed files unless the diff directly references a call site.
- Report only actionable findings grounded in changed code, with file/line evidence.
- Return `CLEAN` or numbered findings. If roughly 10 tool calls pass without new evidence, return what you have.

Pass every reviewer the same scope package:

- The diff or PR patch inline, plus `git diff --stat`. Reviewers must not rediscover scope.
- Full contents of changed files; call sites only where the diff references them.
- User intent, constraints, and the active domain-skill list.

For cycle 2+, also pass:

- Dispositions from prior cycles: fixed, rejected, needs user decision.
- An explicit do-not-reinvestigate list for rejected claims.

If the named subagent types are unavailable, follow the dispatch fallbacks in `thermos` (generic subagents with rubric files pasted in, or sequential self-review), keeping notes separate until synthesis.
</reviewers>

<domain_skills>
Load domain skills that match the changed files and include them in the reviewer scope package as lenses, not as license to refactor. Domain-skill findings must still be grounded in changed code and pass claim validation.

For Rails applications, always include `rails-best-practices-core`, and add when the diff touches their domain:

- `rails-security-multitenancy`: authentication, authorization, tenant scoping, public endpoints, data exposure.
- `rails-testing`: tests, fixtures, coverage changes.
- `rails-hotwire-realtime`: Turbo, Stimulus, ActionCable, broadcasts.
- `rails-migrations`: schema, indexes, constraints, backfills.
- `rails-jobs`: Active Job, queues, retries, recurring work.
- `rails-webhooks`: inbound or outbound webhooks, delivery, signing.
</domain_skills>

<loop_policy>
Default cap: 10 cycles unless the user sets another.

Stop cleanly only when all of the following hold:

- A fresh three-reviewer pass run after the last edit reports no actionable findings.
- Verification for the touched behavior passes, or any skipped verification is explicitly justified.
- No claims are pending a user decision.

Pause for user input when any of the following occurs:

- A claim requires product, policy, UX, or risk-tradeoff judgment that cannot be inferred from the repo.
- The same or an equivalent finding recurs after two attempted fixes.
- A fix would require scope expansion beyond the user's stated target.
- The cycle cap is reached with actionable issues remaining.

Every edit must trace to a validated claim from the latest pass or to a regression introduced by a prior loop fix. The loop is not permission to refactor broadly.
</loop_policy>

<workflow>
1. **Establish scope.** Identify the target: current branch, staged diff, PR, or explicit files. Run `git status --short`, record the baseline changed files, and preserve unrelated in-flight work.
2. **Review.** Launch the three reviewers in parallel with the scope package. Synthesize their returns: dedupe across reviewers, weight overlapping findings more heavily, and discard findings that are unsupported or outside the scope.
3. **Stop check.** If synthesis yields nothing actionable, run final verification and stop. If any finding needs a user decision, ask before editing.
4. **Convert and address.** Number each remaining finding as an adversarial claim — alleged problem, affected area, evidence, risk — then apply `address-adversarial-review`. Fix only claims marked agreed or partially agreed.
5. **Verify.** Run the narrowest tests covering the fixed behavior; broaden only when a fix touches shared contracts. Record commands and results.
6. **Repeat.** Increment the cycle count and re-review the updated diff, passing prior dispositions forward.
</workflow>

<output_format>
Keep a compact ledger during the loop:

```markdown
Cycle N:

- Reviewers: [3 clean | findings per reviewer]
- Synthesized findings: [count and short labels]
- Claims fixed / rejected / deferred: [counts and short labels]
- Verification: [commands and results]
- Next: [re-review | user decision | stop]
```

Final response:

```markdown
Review loop complete.

Result: [Clean | Blocked | Cycle cap reached]

Cycles:

- Cycle 1: [summary]
- Cycle 2: [summary]

Changed:

- [files/behaviors changed]

Verification:

- [command]: [result]

Remaining:

- [none | user decisions | residual risks | skipped checks]
```
</output_format>

<anti_patterns>

- Do not declare the scope clean without a fresh three-reviewer pass after the last edit.
- Do not fix a finding that has not passed adversarial-review validation.
- Do not hide rejected or recurring claims in vague summaries.
- Do not let the quality reviewer's findings turn into cosmetic nitpicking.
- Do not revert or touch unrelated user work while iterating.
  </anti_patterns>

<success_criteria>
The skill succeeds when the scope and cycle cap are explicit, every cycle ran three bounded reviewers whose findings each received a claim disposition, validated claims were fixed and verified, and either a fresh three-reviewer pass found nothing actionable or the blocker is clearly reported.
</success_criteria>
