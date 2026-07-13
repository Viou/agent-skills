---
name: completion-review
description: Reviews a branch, diff, or completed task and produces a clear summary of what was completed, what verification was run, and what tradeoffs or risks remain. Use when the user asks to review changes, summarize completed work, prepare a handoff, explain tradeoffs, or assess whether a task is ready to ship.
---

<objective>
Review the scoped changes as a completion and handoff pass. The skill identifies what was actually implemented, verifies that the implementation matches the user's intent, calls out material tradeoffs or residual risks, and returns a concise summary that another engineer or stakeholder can trust.
</objective>

<quick_start>
Use this skill when the user asks questions like:

- "Review my changes and summarize what was completed."
- "What did we finish, and what tradeoffs did we make?"
- "Give me a handoff summary for this branch."
- "Is this ready, and what risks remain?"
- "Summarize the work in this diff."

Default flow:

1. Determine the review scope: current diff, staged changes, branch versus base, PR, explicit files, or the user's named task.
2. Inspect `git status --short`, the diff, and enough surrounding code to understand behavior.
3. Map changed files to user-visible outcomes, data/model changes, tests, and operational impact.
4. Gate on testing: resolve and run (or confirm) the project's pre-push checks before calling the work ready.
5. Produce a completion summary with completed work, verification, tradeoffs, risks, and suggested next steps.
   </quick_start>

<scope_rules>

- Review only the requested scope. If the user does not specify a scope, use the current working-tree diff.
- Preserve unrelated local work. Do not revert, overwrite, or reformat unrelated changes.
- Distinguish implemented behavior from inferred intent. If intent is uncertain, say what the diff proves and what remains an assumption.
- Do not turn this into a deep bug hunt unless the user asks for one. Surface obvious correctness, security, migration, or UX risks found during inspection.
- If the task should receive strict review pressure, recommend or invoke `thermos` separately rather than silently expanding this skill's scope.
  </scope_rules>

<workflow>
1. **Establish scope**
   - Read the user's request and identify the intended deliverable.
   - Check `git status --short`.
   - Inspect the scoped diff with `git diff` or the explicit files/commit/PR the user named.
   - If there are unrelated changes mixed in, separate them in the summary instead of claiming all changes as part of the completed task.

2. **Understand the work**
   - Group changed files by behavior: models/data, controllers/routes, services/jobs, UI/components/views, tests, migrations, docs, configuration.
   - Read surrounding code and call sites when needed to avoid summarizing from filenames alone.
   - Identify whether behavior is user-facing, admin/internal, data-shape, workflow, or developer tooling.

3. **Check completion against intent**
   - Compare the observed diff to the user's stated goal.
   - Mark work as complete, partially complete, out of scope, or unclear.
   - Note any TODOs, skipped branches, fallback behavior, migration concerns, or missing follow-through.

4. **Evaluate tradeoffs**
   - Look for intentional compromises: simplified implementation, deferred edge cases, test scope limits, migration sequencing, compatibility choices, performance tradeoffs, UX constraints, or operational assumptions.
   - Do not invent tradeoffs. If no material tradeoffs are visible, say so.
   - Separate acceptable tradeoffs from risks that need follow-up.

5. **Verify (testing gate)**
   - Readiness is gated on testing. Do not mark **Ready** unless the project's pre-push checks have passed for the scoped work (or an equivalent run already in this conversation is current and green).
   - Resolve what to run from the project's pre-push hook. Look in common locations such as `.git/hooks/pre-push`, `.husky/pre-push`, `scripts/pre-push*`, Lefthook/Overcommit/pre-commit config that defines `pre-push`, and any AGENTS.md / README pointer to the same.
   - Treat that hook (and docs it invokes) as the source of truth for lint, typecheck, test, and related push gates — do not invent a weaker substitute.
   - Prefer running the same commands the hook runs. If the hook is a thin wrapper, run what it calls.
   - If verification was already run in the conversation, include command, result, and recency; re-run when the diff changed since then.
   - If the pre-push hook is missing or cannot be run, state that explicitly, report any focused checks you did run, and cap readiness at **Mostly ready** or **Not ready** (never **Ready**).

6. **Report**
   - Lead with readiness: ready, mostly ready with caveats, not ready, or unclear — subject to the testing gate above.
   - Summarize completed work in behavior terms, not just file lists.
   - Include verification results, naming the pre-push-derived commands when used.
   - List tradeoffs and residual risks separately.
   - Provide next steps only when they are actionable and tied to observed gaps.
     </workflow>

<review_questions>

- What user or admin workflow changed?
- What persisted data, schema, or migration behavior changed?
- What services, callbacks, or side effects now behave differently?
- Are there compatibility or rollout concerns?
- What pre-push (or equivalent) checks prove the change works, and did they pass?
- Were important edge cases intentionally deferred?
- Did the implementation choose simplicity over completeness, or completeness over simplicity?
- Is any risk created by sequencing, partial state, refunds/payments, permissions, or background work?
- Is the remaining uncertainty product intent, technical behavior, or test coverage?
  </review_questions>

<output_format>
Use this structure for final responses unless the user requested a different format:

```markdown
Readiness: [Ready | Mostly ready | Not ready | Unclear]

Completed:

- [Behavior or deliverable completed]
- [Behavior or deliverable completed]

Verification:

- pre-push source: [path or "not found"]
- [command/check from pre-push]: [result]
- [not run / skipped]: [reason and risk; blocks Ready]

Tradeoffs:

- [None found | tradeoff and why it appears acceptable or risky]

Risks / follow-ups:

- [None | concrete remaining risk or next action]
```

Keep the final summary concise. Use file references only where they clarify evidence or a risk.
</output_format>

<anti_patterns>

- Do not summarize file names without explaining behavior.
- Do not claim work is complete when the diff only partially supports it.
- Do not bury unverified assumptions in confident language.
- Do not inflate minor implementation choices into tradeoffs.
- Do not mark **Ready** when pre-push testing was skipped, failed, stale relative to the diff, or could not be resolved.
- Do not invent ad-hoc test commands when the project defines pre-push checks — follow that hook for specifics.
- Do not use this skill as a substitute for a full security or code-quality review when the user asked for a strict review.
  </anti_patterns>

<success_criteria>
The skill succeeds when:

- The reviewed scope is explicit.
- Completed work is described in user-facing or system-behavior terms.
- Testing is gated on the project's pre-push checks (or an explicit inability to run them is reported and readiness is capped accordingly).
- Verification is clearly reported.
- Tradeoffs are real, specific, and separated from residual risks.
- The user can tell what is done, what remains uncertain, and what should happen next.
  </success_criteria>
