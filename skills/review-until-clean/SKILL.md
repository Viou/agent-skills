---
name: review-until-clean
description: Iteratively runs three independent Thermos review agents and adversarial-review remediation until no actionable issues remain. Use with /goal when the user asks to loop review, fix, and re-review a branch or diff until clean.
---

<objective>
Drive a bounded review-remediation loop over a scoped branch, PR, or diff. Each cycle runs three independent agents that each use `thermos` to find issues, treats every finding as an adversarial-review claim, fixes only validated claims through `address-adversarial-review`, verifies the fixes, and repeats until a fresh three-agent Thermos pass finds no actionable issues.
</objective>

<quick_start>
Use this skill with `/goal` for prompts like:

```text
/goal Use $review-until-clean on the current branch. Loop three independent $thermos agents and $address-adversarial-review until no issues are found, max 10 cycles.
```

Default loop: run three independent Thermos agents, validate actionable findings through `address-adversarial-review`, fix agreed or partially agreed claims, verify, and repeat against the updated diff until clean or blocked.
   </quick_start>

<loop_policy>
**Default maximum cycles:** 10 review-remediation cycles unless the user sets a different cap.

**Stop cleanly when:**

- A fresh three-agent Thermos pass reports no actionable findings.
- Verification for the current scope passes or any skipped verification is explicitly justified.
- No unresolved `needs user decision` claims remain.

**Stop for user input when:**

- A claim requires product, policy, UX, or risk tradeoff judgment that cannot be inferred from the repo.
- The same or equivalent finding recurs after two attempted fixes.
- Fixing a finding would require broad scope expansion beyond the user's stated target.
- The cycle cap is reached with remaining actionable issues.

**Do not treat the loop as permission to refactor broadly.** Every edit must trace back to a specific validated finding from the latest three-agent Thermos pass or a regression introduced by a previous loop fix.
</loop_policy>

<subagent_guidance>
Use subagents when available because this skill is explicitly intended for delegated review work.

Load only the domain skills relevant to the changed files, user request, or prior findings, and pass them to reviewers as lenses rather than permission for broad refactors. Any domain-skill finding must be grounded in the changed code and must still pass adversarial-review validation before it is fixed.

For Rails applications, include the imported 37signals Rails skills when their domains apply:

- Always apply `rails-best-practices-core` as the Rails baseline for architecture, naming, routing, authorization, maintainability, and Rails convention checks.
- Add `rails-security-multitenancy` when the diff touches authentication, authorization, tenant/account scoping, public endpoints, webhooks, file/network input, or data exposure risks.
- Add `rails-testing` when evaluating or adding tests, fixtures, controller/integration coverage, Turbo assertions, or regression coverage.
- Add `rails-hotwire-realtime` when the diff touches Turbo Streams/Frames, Stimulus controllers, ActionCable, broadcasts, realtime UI updates, or morph/page-cache behavior.
- Add `rails-migrations` when the diff touches schema, indexes, constraints, data migrations, or backfills.
- Add `rails-jobs` when the diff touches Active Job, queues, retries, recurring work, or asynchronous orchestration.
- Add `rails-webhooks` when the diff touches inbound or outbound webhook endpoints, delivery, retries, signing, observability, or admin tooling.

For each Thermos cycle, run three independent review subagents. Each subagent must use the `thermos` skill end-to-end, including its paired correctness/security and code-quality review passes, before returning findings.

Map each Thermos agent to an explicit `subagent_type`. Do not use `generalPurpose` or `explore` for review agents — they tend toward unbounded codebase traversal and can loop without converging.

- `thermos-agent-1` → `thermo-nuclear-review-subagent`
  (correctness, security, authorization, data exposure, regression, devex, feature-gate, workflow risks)
- `thermos-agent-2` → `thermo-nuclear-code-quality-review-subagent`
  (structure, maintainability, abstraction quality, branching complexity, file growth, boundary cleanliness, simplification opportunities)
- `thermos-agent-3` → `thermo-nuclear-review-subagent`
  (integration risk, edge cases, tests, rollout safety, cross-file interactions)

Agent 3 reuses the correctness/review subagent with a different prompt lens — not a general explorer.

Use three separate agents with distinct review pressure:

- `thermos-agent-1`: correctness, security, authorization, data exposure, regression, devex, feature-gate, and workflow risks.
- `thermos-agent-2`: structure, maintainability, abstraction quality, branching complexity, file growth, boundary cleanliness, and simplification opportunities.
- `thermos-agent-3`: integration risk, edge cases, tests, rollout safety, cross-file interactions, and missed simplifications.

Pass all three Thermos agents the same scope:

- The current diff or PR patch (include `git diff --stat` or the patch inline — do not make agents rediscover scope).
- Relevant full changed files and call sites only when referenced by the diff.
- User intent, constraints, and previous cycle fixes.
- The instruction to report only actionable findings grounded in changed code.

For cycle 2+, also pass:

- Claims fixed, rejected, or marked `needs user decision` in prior cycles.
- An explicit **do not re-investigate** list for rejected claims.

For `thermos-agent-3` specifically, add prompt bounds:

- Stay within changed files unless the diff directly references a call site.
- Do not trace full server save/generate paths unless a changed file calls them.
- Cap exploration at roughly 8 tool calls, then return `CLEAN` or numbered findings.

After all three Thermos agents return:

Synthesize and dedupe findings, discard unsupported or out-of-scope issues, then convert remaining findings into numbered adversarial-review claims.

If subagents are unavailable, perform three separate Thermos reviews sequentially and keep their notes separate until synthesis.
</subagent_guidance>

<workflow>
1. **Establish scope**
   - Read the user's target: current branch, staged diff, PR, explicit files, or named behavior.
   - Check `git status --short` before edits and preserve unrelated work.
   - Record the baseline changed files and any user constraints.

2. **Run Thermos cycle**
   - Apply the `thermos` skill to the current scope.
   - Read and apply domain skills whose domains match the changed files or prior findings.
   - Include the active domain skill list in the Thermos reviewer prompt/context.
   - Use three independent Thermos subagents when available.
   - Synthesize only actionable, evidence-backed findings from changed code.

3. **Decide whether to stop**
   - If all three Thermos agents report no actionable findings, run final verification and stop.
   - If all findings are unsupported or out of scope, explain why and stop after verification.
   - If findings need user decisions, ask for those decisions before editing.

4. **Convert findings to adversarial claims**
   - Number each actionable finding as a claim with alleged problem, affected area, evidence, and risk.

5. **Address claims**
   - Apply `address-adversarial-review`.
   - Validate claims against the active domain skills and repo conventions.
   - Fix only claims marked agreed or partially agreed.

6. **Verify current cycle**
   - Run focused tests for behavior touched by the fixes.
   - Run broader checks only when the fix touches shared behavior or cross-cutting contracts.
   - Record commands and results.

7. **Repeat**
   - Increment the cycle count.
   - Re-run Thermos on the updated scope.
   - Include previous cycle findings in context so recurring issues can be detected.
   - Stop when clean, blocked, or the cycle cap is reached.
     </workflow>

<output_format>
During the loop, keep a compact cycle ledger:

```markdown
Cycle 1:

- Thermos agents: [3 clean | findings by agent]
- Thermos findings: [deduped count and short labels]
- Claims fixed: [count and short labels]
- Claims rejected: [count and short labels]
- Verification: [commands/results]
- Next: [re-review | user decision | stop]
```

Final response:

```markdown
Review loop complete.

Result:

- [Clean | Blocked | Cycle cap reached]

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

- Do not claim the branch is clean without a fresh three-agent Thermos pass after the last fix.
- Do not blindly implement Thermos findings without adversarial-review validation.
- Do not keep looping indefinitely; honor the cycle cap.
- Do not allow code-quality review to become cosmetic nitpicking.
- Do not hide disagreed claims or recurring findings.
- Do not revert unrelated user work while iterating.
- Do not launch Thermos review agents with `generalPurpose` or `explore` subagent types.
  </anti_patterns>

<success_criteria>
The skill succeeds when:

- The loop scope and cycle cap are explicit.
- Each Thermos cycle has three independent agents that each use `thermos`, with correctness/security and code-quality review pressure represented in the synthesis.
- Each actionable finding becomes an adversarial-review claim with a disposition.
- Valid claims are fixed and verified.
- A final fresh three-agent Thermos pass finds no actionable issues, or the remaining blocker is clearly reported.
  </success_criteria>
