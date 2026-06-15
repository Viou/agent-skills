---
name: review-until-clean
description: Iteratively runs Thermos review and adversarial-review remediation until no actionable issues remain. Use with /goal when the user asks to loop review, fix, and re-review a branch or diff until clean.
---

<objective>
Drive a bounded review-remediation loop over a scoped branch, PR, or diff. Each cycle runs `thermos` to find issues, treats every finding as an adversarial-review claim, fixes only validated claims through `address-adversarial-review`, verifies the fixes, and repeats until a fresh Thermos pass finds no actionable issues.
</objective>

<quick_start>
Use this skill with `/goal` for prompts like:

```text
/goal Use $review-until-clean on the current branch. Loop $thermos and $address-adversarial-review with subagents until no issues are found, max 5 cycles.
```

Default loop policy:

1. Run `thermos` on the current diff or explicit scope.
2. If Thermos reports no findings, run one final verification check and stop.
3. If Thermos reports findings, feed them into `address-adversarial-review`.
4. Implement agreed and partially agreed fixes only.
5. Verify the fixes.
6. Repeat from step 1 against the updated diff.
   </quick_start>

<loop_policy>
**Default maximum cycles:** 5 review-remediation cycles unless the user sets a different cap.

**Stop cleanly when:**

- A fresh Thermos pass reports no actionable findings.
- Verification for the current scope passes or any skipped verification is explicitly justified.
- No unresolved `needs user decision` claims remain.

**Stop for user input when:**

- A claim requires product, policy, UX, or risk tradeoff judgment that cannot be inferred from the repo.
- The same or equivalent finding recurs after two attempted fixes.
- Fixing a finding would require broad scope expansion beyond the user's stated target.
- The cycle cap is reached with remaining actionable issues.

**Do not treat the loop as permission to refactor broadly.** Every edit must trace back to a specific validated finding from the latest Thermos pass or a regression introduced by a previous loop fix.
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

For each Thermos cycle, prefer two independent review subagents:

- `thermo-nuclear-review-subagent`: correctness, security, authorization, data exposure, regression, devex, feature-gate, and workflow risks.
- `thermo-nuclear-code-quality-review-subagent`: structure, maintainability, abstraction quality, branching complexity, file growth, boundary cleanliness, and simplification opportunities.

Pass both reviewers the same scope:

- The current diff or PR patch.
- Relevant full changed files and call sites.
- User intent, constraints, and previous cycle fixes.
- The instruction to report only actionable findings grounded in changed code.

After reviewers return:

1. Synthesize and dedupe findings.
2. Discard unsupported, cosmetic, or pre-existing untouched-code issues.
3. Convert remaining findings into numbered adversarial-review claims.
4. Use `address-adversarial-review` to validate each claim before fixing it.

If subagents are unavailable, perform the two Thermos passes sequentially and keep their notes separate until synthesis.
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
   - Use subagents for the two independent passes when available.
   - Produce a findings-first synthesis with severity, file/line evidence, and residual uncertainty.

3. **Decide whether to stop**
   - If there are no actionable findings, run final verification and stop.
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

- Thermos findings: [count and short labels]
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

- Do not claim the branch is clean without a fresh Thermos pass after the last fix.
- Do not blindly implement Thermos findings without adversarial-review validation.
- Do not keep looping indefinitely; honor the cycle cap.
- Do not allow code-quality review to become cosmetic nitpicking.
- Do not hide disagreed claims or recurring findings.
- Do not revert unrelated user work while iterating.
  </anti_patterns>

<success_criteria>
The skill succeeds when:

- The loop scope and cycle cap are explicit.
- Each Thermos cycle has independent correctness/security and code-quality review pressure.
- Each actionable finding becomes an adversarial-review claim with a disposition.
- Valid claims are fixed and verified.
- A final fresh Thermos pass finds no actionable issues, or the remaining blocker is clearly reported.
  </success_criteria>
