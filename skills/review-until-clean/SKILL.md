---
name: review-until-clean
description: Iteratively runs three independent Thermos review agents and adversarial-review remediation until no actionable issues remain. Use with /goal when the user asks to loop review, fix, and re-review a branch or diff until clean.
---

<objective>
Drive a bounded review-remediation loop over a scoped branch, PR, or diff. Each cycle runs three independent agents that each use `thermos` to find issues, treats every finding as an adversarial-review claim, fixes only validated claims through `address-adversarial-review`, verifies the fixes, and repeats until a fresh three-agent Thermos pass finds no actionable issues.
</objective>

<communication>
Use the `caveman` skill for internal loop control and user-facing output unless the user explicitly asks for normal mode.

Apply caveman compression to:

- Subagent prompts and review instructions.
- Cycle ledgers, finding synthesis, and claim lists.
- Adversarial-review handoff notes.
- Verification notes and final output.

Keep exact code, commands, errors, file paths, and quoted findings uncompressed.
</communication>

<quick_start>
Use this skill with `/goal` for prompts like:

```text
/goal Use $review-until-clean on the current branch. Loop three independent $thermos agents and $address-adversarial-review until no issues are found, max 10 cycles.
```

Default loop policy:

1. Run three independent agents that each use `thermos` on the current diff or explicit scope.
2. If all Thermos agents report no findings, run one final verification check and stop.
3. If any Thermos agent reports findings, synthesize and feed them into `address-adversarial-review`.
4. Implement agreed and partially agreed fixes only.
5. Verify the fixes.
6. Repeat from step 1 against the updated diff.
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

For Rails applications, include the imported 37signals Rails skills in the review context:

- Always apply `rails-best-practices-core` as the Rails baseline for architecture, naming, routing, authorization, maintainability, and Rails convention checks.
- Add `rails-security-multitenancy` when the diff touches authentication, authorization, tenant/account scoping, public endpoints, webhooks, file/network input, or data exposure risks.
- Add `rails-testing` when evaluating or adding tests, fixtures, controller/integration coverage, Turbo assertions, or regression coverage.
- Add `rails-hotwire-realtime` when the diff touches Turbo Streams/Frames, Stimulus controllers, ActionCable, broadcasts, realtime UI updates, or morph/page-cache behavior.
- Add `rails-migrations` when the diff touches schema, indexes, constraints, data migrations, or backfills.
- Add `rails-jobs` when the diff touches Active Job, queues, retries, recurring work, or asynchronous orchestration.
- Add `rails-webhooks` when the diff touches inbound or outbound webhook endpoints, delivery, retries, signing, observability, or admin tooling.

When passing context to reviewers, name the Rails skills that apply and tell reviewers to use them as review lenses, not as permission for broad refactors. Any Rails-skill finding must still be grounded in the changed code and must still pass adversarial-review validation before it is fixed.

For each Thermos cycle, run three independent review subagents. Each subagent must use the `thermos` skill end-to-end, including its paired correctness/security and code-quality review passes, before returning findings.

Use three separate agents with distinct review pressure:

- `thermos-agent-1`: correctness, security, authorization, data exposure, regression, devex, feature-gate, and workflow risks.
- `thermos-agent-2`: structure, maintainability, abstraction quality, branching complexity, file growth, boundary cleanliness, and simplification opportunities.
- `thermos-agent-3`: integration risk, edge cases, tests, rollout safety, cross-file interactions, and missed simplifications.

Pass all three Thermos agents the same scope:

- The current diff or PR patch.
- Relevant full changed files and call sites.
- User intent, constraints, and previous cycle fixes.
- The instruction to report only actionable findings grounded in changed code.
- The instruction to use `caveman` for internal notes, findings, and summaries while preserving exact code, paths, commands, and error text.

After all three Thermos agents return:

1. Synthesize and dedupe findings.
2. Discard unsupported, cosmetic, or pre-existing untouched-code issues.
3. Convert remaining findings into numbered adversarial-review claims.
4. Use `address-adversarial-review` to validate each claim before fixing it.

If subagents are unavailable, perform three separate Thermos reviews sequentially and keep their notes separate until synthesis.
</subagent_guidance>

<workflow>
1. **Establish scope**
   - Read the user's target: current branch, staged diff, PR, explicit files, or named behavior.
   - Check `git status --short` before edits and preserve unrelated work.
   - Record the baseline changed files and any user constraints.

2. **Run Thermos cycle**
   - Apply the `thermos` skill to the current scope.
   - For Rails scopes, read and apply `rails-best-practices-core`; read any additional Rails skills whose domains match the changed files or prior findings.
   - Include the active Rails skill list in the Thermos reviewer prompt/context.
   - Use three independent Thermos subagents when available.
   - Produce a findings-first synthesis with severity, file/line evidence, and residual uncertainty.

3. **Decide whether to stop**
   - If all three Thermos agents report no actionable findings, run final verification and stop.
   - If all findings are unsupported or out of scope, explain why and stop after verification.
   - If findings need user decisions, ask for those decisions before editing.

4. **Convert findings to adversarial claims**
   - Number each actionable finding as a claim.
   - Include alleged problem, affected area, suggested fix if any, evidence, and risk.
   - Preserve severity, but verify the claim independently before implementing.

5. **Address claims**
   - Apply `address-adversarial-review`.
   - For Rails claims, validate the claim against the active Rails skills and the repo's local conventions before deciding whether to fix it.
   - Mark every claim as agreed, partially agreed, disagreed, or needs user decision.
   - Fix agreed and partially agreed claims with the smallest maintainable change.
   - Do not fix disagreed claims.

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
  </anti_patterns>

<success_criteria>
The skill succeeds when:

- The loop scope and cycle cap are explicit.
- Each Thermos cycle has three independent agents that each use `thermos`, with correctness/security and code-quality review pressure represented in the synthesis.
- Each actionable finding becomes an adversarial-review claim with a disposition.
- Valid claims are fixed and verified.
- A final fresh three-agent Thermos pass finds no actionable issues, or the remaining blocker is clearly reported.
  </success_criteria>
