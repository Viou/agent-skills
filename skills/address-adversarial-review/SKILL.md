---
name: address-adversarial-review
description: Evaluates adversarial review notes against the codebase, fixes criticisms it agrees with, and explains why it rejects unsupported criticisms. Use when the user provides a skeptical, adversarial, or critical review note and asks the agent to assess or address it.
---

<objective>
Evaluate adversarial review notes as claims to verify, not instructions to blindly obey. The skill separates valid criticism from unsupported criticism by reading the relevant code, gathering evidence, making agreed fixes, and returning a clear disposition for every point.
</objective>

<quick_start>
When the user provides an adversarial review note:

1. Parse the note into distinct claims.
2. For each claim, identify the files, behavior, tests, docs, or runtime evidence needed to evaluate it.
3. Inspect the codebase before deciding.
4. Mark each claim as **agreed**, **partially agreed**, **disagreed**, or **needs user decision**.
5. Fix claims that are agreed or partially agreed, keeping changes scoped.
6. Run focused verification for the fixes.
7. Report every claim with evidence, action taken, and remaining risk.
   </quick_start>

<core_principles>
**Adversarial notes are hypotheses.** Do not accept criticism because it is forcefully phrased. Do not reject it because it is inconvenient. Verify the claim against code and behavior.

**Every claim needs a disposition.** The final response must account for each criticism, including criticisms that are rejected.

**Fix only what is justified.** If the note is directionally right but proposes the wrong fix, implement the smallest correct fix and explain the difference.

**Preserve local work.** Before edits, check current changes. Do not revert user changes or unrelated work.
</core_principles>

<workflow>
1. **Capture the review note**
   - If the note is embedded in the prompt, quote or summarize its distinct claims.
   - If the note references a PR comment, issue, file, or external artifact, fetch or read that source before evaluating it.
   - If the note is too vague to evaluate, ask one concise clarification question.

2. **Create a claim ledger**
   - Number each claim.
   - Record the alleged problem, affected area, suggested fix if present, and implied risk.
   - Split compound claims when one part may be true and another false.

3. **Gather evidence**
   - Inspect the relevant diff, full files, tests, logs, schema, docs, and call sites.
   - Prefer direct evidence over inference.
   - When behavior is uncertain, reproduce it with a focused test, console command, or minimal runtime check.

4. **Decide each claim**
   - **Agreed**: evidence shows the criticism identifies a real issue.
   - **Partially agreed**: the criticism points at a real issue, but overstates the risk, misstates the cause, or suggests the wrong fix.
   - **Disagreed**: evidence does not support the criticism, or the alleged issue is already handled.
   - **Needs user decision**: the claim depends on product intent, policy, or tradeoff that cannot be inferred safely.

5. **Implement agreed fixes**
   - Announce the intended edit before changing files.
   - Keep changes tightly scoped to validated issues.
   - Add or update tests when the fix changes behavior or protects against regression.
   - Do not refactor unrelated code while addressing the note.

6. **Verify**
   - Run the narrowest meaningful tests or checks first.
   - If tests cannot be run, state exactly why and what risk remains.
   - If a claim is rejected because existing tests or code already cover it, cite that evidence.

7. **Report outcome**
   - Lead with what changed and verification result.
   - Include the claim ledger with final dispositions.
   - For disagreements, explain the reasoning concretely, with file or behavior references.
   - For partial agreement, distinguish the valid core from the rejected framing.
     </workflow>

<output_format>
Use this structure for the final response:

```markdown
Handled the adversarial review note.

Changed:

- [file or behavior changed]

Verification:

- [command]: [result]

Claim dispositions:

- Claim 1: Agreed. [Evidence]. [Fix made].
- Claim 2: Partially agreed. [Valid part]. [Rejected part]. [Fix made or reason not fixed].
- Claim 3: Disagreed. [Evidence-based reason].
- Claim 4: Needs user decision. [Decision needed].
```

If no fixes were made, say so directly and still provide dispositions for every claim.
</output_format>

<anti_patterns>

- Do not treat the review note as authoritative.
- Do not dismiss a claim without reading the relevant code.
- Do not report "fixed" without fresh verification.
- Do not make broad cleanup changes while addressing a narrow review note.
- Do not hide rejected claims in a vague summary.
  </anti_patterns>

<success_criteria>
The skill succeeds when:

- Each adversarial criticism is split into a concrete claim.
- Each claim has a disposition and evidence.
- Valid issues are fixed with scoped edits.
- Verification is run or a concrete blocker is reported.
- Rejected criticisms include a specific reason for disagreement.
  </success_criteria>
