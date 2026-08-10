---
name: context-review-loop
description: >-
  Drafts an uncommitted ADR-style review doc from the codebase and plan without
  interview questions, then regenerates it from user nits in a loop until
  approved. Use when the user wants a doc-first review loop, ADR context for
  review, context review loop, or a grill-with-docs variant that skips Q&A.
---

<objective>

Produce a reviewable, uncommitted ADR-style context doc for the plan under discussion, then iterate on user nits until they accept it. Do not run a grilling interview. Do not write the project glossary (`CONTEXT.md`).

</objective>

<what-to-do>

1. Gather context without interviewing.
   - Read the user's plan or brief if provided.
   - Explore the codebase for domain language, boundaries, and how concepts actually behave.
   - Read existing `CONTEXT.md` / `CONTEXT-MAP.md` and ADRs when present — as input only (see domain awareness below).
   - If something can be answered by exploring the codebase, explore instead of asking.
   - Ask a blocking question only when a missing answer would make the review doc materially wrong. Prefer a documented assumption in the draft over a question.

2. Draft or revise an uncommitted review doc on disk.
   - Path: `docs/adr/DRAFT-<slug>.md` (create `docs/adr/` lazily if needed). If `docs/adr/` already uses a different layout, keep the same directory and still use the `DRAFT-` prefix.
   - This file is for review only. Leave it uncommitted — never `git add`, commit, or stage it as part of this skill.
   - Do not create, overwrite, or "promote" `CONTEXT.md` / `CONTEXT-MAP.md` in this skill. Those are the living glossary; this draft is separate.
   - Do not renumber or finalize into `000N-slug.md` unless the user explicitly asks to promote the draft after approval.
   - Capture decision context in ADR style (see [ADR-FORMAT.md](./ADR-FORMAT.md)): what is going on, what we propose to decide, and why — plus trade-offs, assumptions, and open conflicts worth nitpicking.
   - Make reasonable decisions on the user's behalf; surface them clearly in the doc so they can nitpick.
   - Prefer the project's existing glossary language when it is already consistent. When the plan conflicts with `CONTEXT.md` or code, call that out in the draft.

3. Present the doc for review.
   - Point the user at the draft path just written or updated.
   - Note that it is intentionally uncommitted review material.
   - Briefly list the important calls and assumptions you made so they can nitpick.
   - Do not ask a sequence of design questions. Wait for nits, corrections, or approval.

4. Iterate.
   - When the user nitpicks, rejects, or clarifies anything, update the same draft file to match.
   - Re-check the codebase when a nit implies a factual claim about behavior.
   - Present the regenerated doc the same way: path + short delta of what changed.
   - Continue until the user says the doc is good, approved, complete, or ready.
   - Only after explicit approval, if they ask to promote it: rename/number into a normal ADR (`000N-slug.md`) per [ADR-FORMAT.md](./ADR-FORMAT.md). Still do not touch `CONTEXT.md` unless they separately ask.

</what-to-do>

<supporting-info>

## What this doc is (and is not)

- **Is:** a disposable, uncommitted ADR-context draft for reviewing a plan or decision.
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

After each draft or revision:

## Review doc

Confirm the draft path updated. Remind that it is uncommitted review material. Optionally quote only the sections that changed if the file is large; otherwise rely on the file on disk as the source of truth.

## Decisions / assumptions to nitpick

Bullet the meaningful calls, conflict resolutions, and assumptions made on the user's behalf this iteration.

## What changed

On revision iterations only: short list of what moved in response to their nits. Omit on the first draft.

</output_format>

<quality_bar>

- Do not interview the user one question at a time.
- Do not write or overwrite `CONTEXT.md` / `CONTEXT-MAP.md`.
- Do not commit, stage, or treat the draft as finalized ADR output.
- Do not hide unresolved conflicts — put them in the draft and in Decisions / assumptions to nitpick.
- Do not treat approval of the chat summary as enough — the file on disk is the deliverable.
- Keep iterating until the user explicitly accepts the draft.

</quality_bar>
