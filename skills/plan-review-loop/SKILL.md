---
name: plan-review-loop
description: >-
  Turn a user brief into an uncommitted ADR-style plan draft on disk, run three
  independent high-rigor subagent reviews of that draft, then present the draft
  path plus key agent-made decisions for iterative user review until approved.
  Use when the user wants a plan made and stress-tested, a doc-first review
  loop, ADR context for review, or a context/plan review loop.
---

<objective>

Convert the user's brief into a concrete, reviewable plan captured as an uncommitted ADR-style draft on disk, stress-test it with three independent reviewers, and iterate on user nits until the user accepts it. Do not run a grilling interview. Do not write the project glossary (`CONTEXT.md`).

</objective>

<workflow>

1. Gather context without interviewing.
   - Read the user's brief or plan if provided.
   - Explore the codebase for domain language, boundaries, existing patterns, architecture, and tooling.
   - Read existing `CONTEXT.md` / `CONTEXT-MAP.md` and ADRs when present — as input only (see domain awareness below).
   - If a question can be answered by inspecting the codebase, inspect the codebase instead of asking.
   - Ask a blocking question only when a missing answer would make the plan materially unsafe or likely wrong. Prefer a documented assumption in the draft over a question.

2. Draft the plan as an uncommitted ADR-style doc on disk.
   - Path: `docs/adr/DRAFT-<slug>.md` (create `docs/adr/` lazily if needed). If `docs/adr/` already uses a different layout, keep the same directory and still use the `DRAFT-` prefix.
   - This file is for review only. Leave it uncommitted — never `git add`, commit, or stage it as part of this skill.
   - Do not create, overwrite, or "promote" `CONTEXT.md` / `CONTEXT-MAP.md` in this skill. Those are the living glossary; this draft is separate.
   - Do not renumber or finalize into `000N-slug.md` unless the user explicitly asks to promote the draft after approval.
   - Capture decision context in ADR style (see [ADR-FORMAT.md](./ADR-FORMAT.md)): what is going on, what we decided, and why — plus trade-offs, assumptions, and open conflicts worth nitpicking.
   - Include the implementation plan: concrete steps naming the likely files and behavior, verification, rollout, and risk handling when relevant. Make it executable by another capable agent without hidden context.
   - Make reasonable decisions on the user's behalf; surface them clearly in the draft so the user can nitpick.
   - Prefer the project's existing glossary language when it is already consistent. When the plan conflicts with `CONTEXT.md` or code, call that out in the draft.

3. Run three independent high-rigor reviews of the draft.
   - Use subagents when the environment provides them.
   - Request the highest available reasoning effort, such as xhigh thinking mode, when the subagent interface supports it.
   - Run the reviews in parallel when possible.
   - Keep reviewer outputs independent until all three have completed.
   - If subagents are unavailable, perform three separate self-review passes using the same reviewer roles and state that fallback clearly.

4. Reviewer roles:
   - **Correctness reviewer:** checks whether the draft satisfies the brief, handles edge cases, sequences work safely, and avoids hidden behavioral regressions.
   - **Architecture reviewer:** checks whether the draft fits the existing system, preserves clean boundaries, avoids needless abstractions, and identifies simpler structures.
   - **Execution reviewer:** checks whether the draft is implementable, testable, appropriately scoped, and clear enough for another agent to execute.

5. Synthesize the reviews into the draft.
   - Deduplicate overlapping comments.
   - Incorporate reviewer feedback you agree with by revising the draft file.
   - Preserve material disagreements or unresolved tradeoffs in the draft as explicit decisions or open questions.
   - Do not paste raw subagent transcripts unless the user asks for them.

6. Present the draft for review.
   - Point the user at the draft path just written or updated.
   - Note that it is intentionally uncommitted review material.
   - Summarize the high-signal reviewer feedback that changed the draft or remains relevant.
   - List the important calls, defaults, tradeoffs, and assumptions made on the user's behalf so they can nitpick.
   - Do not ask a sequence of design questions. Wait for nits, corrections, or approval.

7. Iterate.
   - When the user nitpicks, rejects, or clarifies anything, update the same draft file to match.
   - Re-check the codebase when a nit implies a factual claim about behavior.
   - Repeat the three-review synthesis step when the change is material; skip it for trivial edits such as wording fixes.
   - Track changed decisions across iterations so the user can see what moved.
   - Continue until the user says the draft is complete, approved, ready, or asks to proceed with execution.
   - Only after explicit approval, if they ask to promote it: rename/number into a normal ADR (`000N-slug.md`) per [ADR-FORMAT.md](./ADR-FORMAT.md). Still do not touch `CONTEXT.md` unless they separately ask.

</workflow>

<subagent_prompt_template>

You are reviewing a proposed plan before implementation.

Reasoning effort: use the highest available setting, such as xhigh.

Review role: {{role}}

User brief:
{{brief}}

Relevant context:
{{context}}

Proposed plan draft (ADR-style, at {{draft_path}}):
{{draft}}

Return:
- Critical issues that must change before execution.
- Missing decisions or hidden assumptions.
- Concrete improvements to the plan.
- Any parts of the plan that are over-scoped, under-scoped, or unnecessarily risky.

Do not rewrite the entire draft. Focus on review findings and actionable corrections.

</subagent_prompt_template>

<supporting-info>

## What the draft is (and is not)

- **Is:** a disposable, uncommitted ADR-style draft combining decision context and the implementation plan.
- **Is not:** the project glossary. `CONTEXT.md` stays a glossary of terms; do not use this skill to rewrite it.
- **Is not:** a committed ADR until the user explicitly asks to promote the draft.

## Domain awareness

### File structure

Most repos have a single context glossary:

```
/
├── CONTEXT.md          ← read-only input for this skill
├── docs/
│   └── adr/
│       └── DRAFT-*.md  ← this skill writes here (uncommitted)
└── src/
```

If a `CONTEXT-MAP.md` exists at the root, the repo has multiple contexts. Read the map to find the right glossary; still write the review draft under the relevant `docs/adr/` (or root `docs/adr/` for system-wide decisions).

### While drafting

### Challenge against the glossary

When the plan or code uses a term that conflicts with existing `CONTEXT.md` language, resolve it in the draft and call out the conflict so the user can nitpick which side wins.

### Sharpen fuzzy language

Replace vague or overloaded terms with precise names in the draft. Note aliases you rejected.

### Stress-test with scenarios

Use concrete scenarios to probe boundaries between concepts. Encode sharpened boundaries in the draft — do not turn them into a Q&A session.

### Cross-reference with code

When the draft claims how something works, check whether the code agrees. If they disagree, pick an interpretation, note the mismatch, and let the user nitpick which side wins.

</supporting-info>

<output_format>

Use this shape after each reviewed draft iteration:

## Review doc

Confirm the draft path written or updated. Remind that it is uncommitted review material. Optionally quote only the sections that changed if the file is large; otherwise rely on the file on disk as the source of truth.

## Review Synthesis

Summarize only the high-signal reviewer feedback that changed the draft or remains relevant. Omit when reviews were skipped for a trivial edit.

## Key Decisions For You To Review

List the meaningful decisions made on the user's behalf. Include recommended defaults, rejected alternatives when important, conflict resolutions, and any assumptions that need user validation.

## What changed

On revision iterations only: short list of what moved in response to the user's nits. Omit on the first draft.

## Open Questions

Include only questions that block confidence or execution. Omit this section when there are none.

</output_format>

<quality_bar>

- Do not ask a long sequence of up-front questions or interview the user one question at a time.
- Do not write or overwrite `CONTEXT.md` / `CONTEXT-MAP.md`.
- Do not commit, stage, or treat the draft as finalized ADR output.
- Do not hide assumptions or unresolved conflicts — put them in the draft and in Key Decisions For You To Review.
- Do not treat reviewer agreement as proof; synthesize with judgment.
- Do not treat approval of the chat summary as enough — the file on disk is the deliverable.
- Do not include vague steps like "update the code" or "add tests" without naming the likely files, behavior, and verification path when knowable.
- Do not use this skill as an implementation mode unless the user explicitly asks to proceed after approving the draft.
- Keep each iteration concise enough for the user to review, but detailed enough that another agent could execute it.

</quality_bar>
