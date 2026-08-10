---
name: address-adversarial-review
description: Evaluates adversarial review notes against the codebase, fixes criticisms it agrees with, and explains why it rejects unsupported criticisms. Use when the user provides a skeptical, adversarial, or critical review note and asks the agent to assess or address it.
---

<objective>
Treat adversarial review notes as hypotheses to verify, not instructions to obey. Separate valid criticism from unsupported criticism by reading the relevant code, fix what the evidence supports with tightly scoped edits, and return a disposition for every claim — including the rejected ones.
</objective>

<dispositions>
Every claim gets exactly one of:

- **Agreed**: evidence shows the criticism identifies a real issue.
- **Partially agreed**: the criticism points at a real issue but overstates the risk, misstates the cause, or suggests the wrong fix.
- **Disagreed**: evidence does not support the criticism, or the alleged issue is already handled.
- **Needs user decision**: the claim depends on product intent, policy, or a tradeoff that cannot be inferred safely from the repo.
</dispositions>

<workflow>
1. **Capture the note.** If it references a PR comment, issue, file, or external artifact, fetch that source before evaluating. If the note is too vague to evaluate, ask one concise clarification question.
2. **Build a claim ledger.** Number each claim with the alleged problem, affected area, suggested fix if present, and implied risk. Split compound claims when one part may be true and another false.
3. **Gather evidence.** Inspect the relevant diff, full files, tests, call sites, schema, and docs. Prefer direct evidence over inference; when behavior is uncertain, reproduce it with a focused test, console command, or minimal runtime check.
4. **Decide each claim** using the dispositions above.
5. **Fix agreed and partially agreed claims.** Check current changes first and never revert unrelated work. Keep edits tightly scoped to the validated issue; if the note is directionally right but proposes the wrong fix, implement the smallest correct fix and explain the difference. Add or update tests when the fix changes behavior or guards against regression.
6. **Verify.** Run the narrowest meaningful tests or checks first. If verification cannot run, state exactly why and what risk remains. When rejecting a claim because existing code or tests already cover it, cite that evidence.
7. **Report.** Lead with what changed and the verification result, then give the full ledger with dispositions. For disagreements, explain concretely with file or behavior references; for partial agreement, distinguish the valid core from the rejected framing.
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
- Do not accept a claim because it is forcefully phrased, or reject one because it is inconvenient.
- Do not dismiss a claim without reading the relevant code.
- Do not report "fixed" without fresh verification.
- Do not make broad cleanup changes while addressing a narrow review note.
- Do not hide rejected claims in a vague summary — every claim gets a disposition and evidence.
</anti_patterns>
