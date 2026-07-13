---
name: context-review-loop
description: >-
  Drafts or revises CONTEXT.md from the codebase and plan without interview
  questions, then regenerates it from user nits in a loop until approved. Use
  when the user wants a doc-first domain glossary review, context review loop,
  CONTEXT.md until clean, or a grill-with-docs variant that skips Q&A.
---

<objective>

Produce a reviewable `CONTEXT.md` (glossary only), then iterate on user nits until they accept it. Do not run a grilling interview.

</objective>

<what-to-do>

1. Gather context without interviewing.
   - Read the user's plan or brief if provided.
   - Explore the codebase for domain language, boundaries, and how concepts actually behave.
   - Read existing `CONTEXT.md` / `CONTEXT-MAP.md` when present (see domain awareness below).
   - If something can be answered by exploring the codebase, explore instead of asking.
   - Ask a blocking question only when a missing answer would make the glossary materially wrong. Prefer a documented assumption in the draft over a question.

2. Draft or revise `CONTEXT.md` on disk.
   - Make reasonable terminology decisions on the user's behalf.
   - Prefer the project's existing language when it is already consistent.
   - When language is fuzzy, overloaded, or conflicts with code, pick a precise canonical term, list aliases to avoid, and record the conflict under Flagged ambiguities.
   - Follow the format in [CONTEXT-FORMAT.md](./CONTEXT-FORMAT.md).
   - `CONTEXT.md` must stay a glossary only — no implementation details, specs, or scratch notes.
   - Do not create ADRs in this skill.
   - Create files lazily: write `CONTEXT.md` (and `CONTEXT-MAP.md` only if the repo clearly has multiple contexts) when you have content to put there.

3. Present the doc for review.
   - Point the user at the file path(s) just written or updated.
   - Briefly list the important terminology calls and assumptions you made so they can nitpick.
   - Do not ask a sequence of design questions. Wait for nits, corrections, or approval.

4. Iterate.
   - When the user nitpicks, rejects, or clarifies anything, update `CONTEXT.md` (and the map if needed) to match.
   - Re-check the codebase when a nit implies a factual claim about behavior.
   - Present the regenerated doc the same way: path + short delta of what changed.
   - Continue until the user says the context is good, approved, complete, or ready.

</what-to-do>

<supporting-info>

## Domain awareness

### File structure

Most repos have a single context:

```
/
├── CONTEXT.md
├── docs/
└── src/
```

If a `CONTEXT-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```
/
├── CONTEXT-MAP.md
├── src/
│   ├── ordering/
│   │   └── CONTEXT.md
│   └── billing/
│       └── CONTEXT.md
```

Infer which structure applies:

- If `CONTEXT-MAP.md` exists, read it to find contexts
- If only a root `CONTEXT.md` exists, single context
- If neither exists, create a root `CONTEXT.md` when drafting

When multiple contexts exist, infer which one the current topic relates to. If still unclear after exploration, document the ambiguity in the draft or ask one blocking question.

### While drafting

### Challenge against the glossary

When the plan or code uses a term that conflicts with existing `CONTEXT.md` language, resolve it in the draft and call out the conflict under Flagged ambiguities.

### Sharpen fuzzy language

Replace vague or overloaded terms with precise canonical names. Put rejected aliases under `_Avoid_`.

### Stress-test with scenarios

Use concrete scenarios mentally (and in the Example dialogue section) to probe boundaries between concepts. Encode the sharpened boundaries in Language and Relationships — do not turn them into a Q&A session.

### Cross-reference with code

When the draft claims how something works, check whether the code agrees. If they disagree, pick the interpretation that best matches the intended domain language, note the mismatch under Flagged ambiguities, and let the user nitpick which side wins.

</supporting-info>

<output_format>

After each draft or revision:

## CONTEXT.md

Confirm the path(s) updated. Optionally quote only the sections that changed if the file is large; otherwise rely on the file on disk as the source of truth.

## Decisions / assumptions to nitpick

Bullet the meaningful terminology calls, conflict resolutions, and assumptions made on the user's behalf this iteration.

## What changed

On revision iterations only: short list of what moved in response to their nits. Omit on the first draft.

</output_format>

<quality_bar>

- Do not interview the user one question at a time.
- Do not hide unresolved conflicts — put them in Flagged ambiguities or Decisions / assumptions to nitpick.
- Do not put implementation details in `CONTEXT.md`.
- Do not create ADRs.
- Do not treat approval of the chat summary as enough — the file on disk is the deliverable.
- Keep iterating until the user explicitly accepts the context.

</quality_bar>
