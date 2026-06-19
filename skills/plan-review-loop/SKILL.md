---
name: plan-review-loop
description: Turn a detailed user brief into an implementation plan, run three independent high-rigor subagent reviews of that plan, then present the plan plus key agent-made decisions for iterative user review. Use when the user wants to provide broad context and have the agent make a plan, review it with subagents, surface assumptions/decisions, and repeat after user modifications until complete.
---

<objective>
Convert the user's detailed brief into a concrete plan, stress-test it with three independent reviewers, and iterate until the user accepts the plan.
</objective>

<workflow>

1. Gather the user's brief and any relevant local context.
   - If the user already provided enough detail to make a defensible plan, do not interview them first.
   - If a question can be answered by inspecting the codebase, inspect the codebase instead of asking.
   - Ask a blocking question only when a missing answer would make the plan materially unsafe or likely wrong.

2. Draft the plan.
   - Make reasonable decisions on the user's behalf.
   - Prefer the current codebase's patterns, architecture, tooling, and vocabulary.
   - Make the plan executable by another capable agent without requiring hidden context.
   - Include verification, rollout, and risk handling when relevant.

3. Run three independent high-rigor plan reviews.
   - Use subagents when the environment provides them.
   - Request the highest available reasoning effort, such as xhigh thinking mode, when the subagent interface supports it.
   - Run the reviews in parallel when possible.
   - Keep reviewer outputs independent until all three have completed.
   - If subagents are unavailable, perform three separate self-review passes using the same reviewer roles and state that fallback clearly.

4. Reviewer roles:
   - **Correctness reviewer:** checks whether the plan satisfies the brief, handles edge cases, sequences work safely, and avoids hidden behavioral regressions.
   - **Architecture reviewer:** checks whether the plan fits the existing system, preserves clean boundaries, avoids needless abstractions, and identifies simpler structures.
   - **Execution reviewer:** checks whether the plan is implementable, testable, appropriately scoped, and clear enough for another agent to execute.

5. Synthesize the reviews.
   - Deduplicate overlapping comments.
   - Incorporate reviewer feedback you agree with into the revised plan.
   - Preserve material disagreements or unresolved tradeoffs as explicit decisions or open questions.
   - Do not paste raw subagent transcripts unless the user asks for them.

6. Present the result in two primary sections:
   - **Plan:** the revised plan after review.
   - **Key Decisions For You To Review:** the important assumptions, defaults, tradeoffs, and judgment calls the agent made on the user's behalf.

7. Iterate.
   - When the user modifies, rejects, or clarifies part of the plan, revise the plan and repeat the three-review synthesis step.
   - Track changed decisions across iterations so the user can see what moved.
   - Continue until the user says the plan is complete, approved, ready, or asks to proceed with execution.

</workflow>

<subagent_prompt_template>

You are reviewing a proposed plan before implementation.

Reasoning effort: use the highest available setting, such as xhigh.

Review role: {{role}}

User brief:
{{brief}}

Relevant context:
{{context}}

Proposed plan:
{{plan}}

Return:
- Critical issues that must change before execution.
- Missing decisions or hidden assumptions.
- Concrete improvements to the plan.
- Any parts of the plan that are over-scoped, under-scoped, or unnecessarily risky.

Do not rewrite the entire plan. Focus on review findings and actionable corrections.

</subagent_prompt_template>

<output_format>

Use this shape after each reviewed plan iteration:

## Plan

Provide the revised plan in clear phases or steps.

## Review Synthesis

Summarize only the high-signal reviewer feedback that changed the plan or remains relevant.

## Key Decisions For You To Review

List the meaningful decisions made on the user's behalf. Include recommended defaults, rejected alternatives when important, and any assumptions that need user validation.

## Open Questions

Include only questions that block confidence or execution. Omit this section when there are none.

</output_format>

<quality_bar>

- Do not ask a long sequence of up-front questions.
- Do not hide assumptions inside the plan.
- Do not treat reviewer agreement as proof; synthesize with judgment.
- Do not include vague steps like "update the code" or "add tests" without naming the likely files, behavior, and verification path when knowable.
- Do not use this skill as an implementation mode unless the user explicitly asks to proceed after approving the plan.
- Keep each iteration concise enough for the user to review, but detailed enough that another agent could execute it.

</quality_bar>
