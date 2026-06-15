---
name: thermos
description: Launches paired thermo-nuclear review passes, then synthesizes findings. Use for thermos, double thermo review, thermonuclear review, or combined bug/security and code-quality branch audits.
---

<objective>
Run two independent review passes over a scoped branch, PR, or diff:

1. A correctness/security/devex pass that looks for bugs, regressions, vulnerabilities, feature-gate leaks, and breaking developer workflow changes.
2. A code-quality pass that looks for structural regressions, spaghetti growth, file sprawl, weak abstractions, boundary leaks, and missed simplification opportunities.

Then synthesize the results into one findings-first review.
</objective>

<scope_rules>

- Review only code that is added or modified in the current scope.
- Do not report pre-existing issues in untouched code unless the diff makes those issues newly reachable or materially worse.
- Trace changed behavior through call sites, controllers, services, jobs, views, models, tests, and configuration before reporting.
- Never present a finding with unfinished research when the repository contains the code needed to verify it.
- Calibrate severity honestly. Do not inflate low-risk issues.
  </scope_rules>

<workflow>
1. Determine the review scope from the user's request, current branch, PR, changed files, or an explicit diff.
2. Gather the diff and enough surrounding file context for reviewers to evaluate behavior without guessing.
3. Run two independent passes over the same scoped context:
   - **Thermo-nuclear review:** bugs, regressions, security, devex breakage, feature-gate leaks.
   - **Thermo-nuclear code-quality review:** maintainability, structure, abstraction quality, file size, spaghetti, code-judo opportunities.
4. Prefer parallel subagents when the environment supports them. If multi-agent tools are unavailable, perform the two passes yourself in sequence while keeping their notes independent until synthesis.
5. If medium-or-higher findings exist and there is a PR/MR for the branch, inspect the PR/MR discussion after the independent audit. Validate, dedupe, and attribute any external findings you include.
6. Synthesize findings first, deduplicated across passes. Weight overlap between passes more heavily, resolve disagreements with your own judgment, and keep summary secondary.
</workflow>

<parallel_agent_guidance>
When Task/subagent tools are available, launch both review passes against the same prompt and context in parallel:

- `thermo-nuclear-review-subagent`: correctness, security, devex, feature flags, branch audit risks.
- `thermo-nuclear-code-quality-review-subagent`: maintainability, structure, file-size growth, abstraction quality, spaghetti growth.

Pass each reviewer:

- The exact diff or PR patch.
- Full contents of changed files when feasible.
- Relevant surrounding code and call sites.
- Any user-stated intent or constraints.

If those named subagents are unavailable, use the rubrics below directly.
</parallel_agent_guidance>

<thermo_nuclear_review_rubric>
Use this pass for a comprehensive security and correctness audit of the checked-out branch or requested diff.

Primary concerns:

- Bugs in added or modified code.
- Changes that break existing features or flows.
- Security vulnerabilities.
- Authorization, authentication, data exposure, input handling, and unsafe external interaction issues.
- Developer experience regressions.
- Feature-gate or internal-only leaks.

Breaking functionality:

- Trace side effects across modules and packages.
- Follow changed code through callers and callees before deciding.
- Check whether changed assumptions affect existing tests, fixtures, migrations, background jobs, views, helpers, and services.

Breaking developer experience:

- Flag changes that alter how developers run, build, configure, or test the app.
- Examples include renamed environment variables, new required secrets, changed ports, changed networking, required manual setup, and scripts that must now be run for existing workflows to function.
- Adding dependencies with the normal package manager is not a devex break unless it requires an unusual new manual step.

Feature leaks:

- Look for features meant to stay behind feature flags, admin-only checks, paid-plan checks, internal-only gates, or rollout controls.
- Treat leaks as high risk when they expose behavior, UI, data, or API access earlier than intended.

Intended breakage:

- Do not waste the author's time reporting a risk that is clearly the intended purpose of the branch and is tightly scoped.
- Still report it if the implications appear broader than the author likely intended, the blast radius is underappreciated, or the change looks unsafe or malicious.

Critical rules:

- Do not report "maybe" issues when repository evidence can answer the question.
- Finish the independent audit before reading PR/MR discussion.
- If you include a finding from BugBot, another reviewer, or a PR/MR thread, attribute it.
  </thermo_nuclear_review_rubric>

<code_quality_review_rubric>
Use this pass for an unusually strict review focused on implementation quality, maintainability, abstraction quality, and codebase health.

Baseline:

- Rethink the structure of the branch's changes without changing behavior.
- Search for "code judo" moves: restructurings that preserve behavior while making the implementation dramatically simpler, smaller, more direct, and easier to reason about.
- Do not settle for local cleanup if a clearer design would remove whole branches, helpers, flags, modes, or layers.

Non-negotiable standards:

1. Be ambitious about structural simplification.
   - Prefer deleting complexity over rearranging it.
   - Push for a design that feels inevitable in hindsight when one is visible.

2. Do not let a PR push a file from under 1000 lines to over 1000 lines without a strong reason.
   - Treat this as a serious code-quality smell by default.
   - Prefer extracting helpers, components, modules, policies, services, or focused abstractions.

3. Do not allow random spaghetti growth.
   - Be suspicious of new ad-hoc conditionals, one-off branches, nullable modes, or scattered special cases.
   - Prefer moving logic into a dedicated abstraction, helper, state machine, policy, or canonical module.

4. Bias toward cleaning the design, not merely accepting working code.
   - Passing tests is not enough if the codebase becomes harder to understand.
   - Prefer simplifications that remove moving parts altogether.

5. Prefer direct, boring, maintainable code over hacky or magical code.
   - Flag brittle generic handling, thin wrappers, identity abstractions, and hidden data-shape assumptions.

6. Push hard on type and boundary cleanliness when it affects maintainability.
   - Question unnecessary optionality, casts, loose object shapes, `any`, `unknown`, or silent fallbacks.
   - Prefer explicit models and contracts.

7. Keep logic in the canonical layer and reuse existing helpers.
   - Call out feature logic leaking into shared paths.
   - Prefer existing utilities and local Rails conventions over bespoke one-offs.

8. Treat unnecessary sequential orchestration and non-atomic updates as design smells when a cleaner structure is obvious.
   - Flag independent work serialized for no reason.
   - Push related updates toward atomicity when partial state would be brittle.
     </code_quality_review_rubric>

<code_quality_questions>
Ask these for every meaningful change:

- Is there a code-judo move that makes this dramatically simpler?
- Can the change be reframed so fewer concepts, branches, helpers, or layers are needed?
- Does this improve or worsen the local architecture?
- Did the diff add branching complexity where a better abstraction should exist?
- Did a cohesive module become more coupled, stateful, or harder to scan?
- Is this logic in the right file and layer?
- Did the change enlarge a file or component past a healthy size boundary?
- Are repeated conditionals signaling a missing model or helper?
- Is the implementation direct, or is it built around special cases and incidental control flow?
- Is the abstraction earning its keep?
- Did the diff introduce casts, optionality, or ad-hoc object shapes that obscure the real invariant?
- Is this orchestration more sequential or less atomic than it needs to be?
  </code_quality_questions>

<output_expectations>
Lead with findings, ordered by severity and grounded in file/line references.

Prioritize code-quality findings in this order:

1. Structural code-quality regressions.
2. Missed opportunities for dramatic simplification.
3. Spaghetti or branching complexity increases.
4. Boundary, abstraction, or type-contract problems.
5. File-size and decomposition concerns.
6. Modularity and abstraction issues.
7. Legibility and maintainability concerns.

For the final synthesized review:

- Deduplicate overlap between the two passes.
- Escalate findings only when evidence supports the severity.
- Include open questions or assumptions after findings.
- Keep summaries brief and secondary.
- If no issues are found, say so clearly and mention any remaining test gaps or residual risk.
  </output_expectations>

<anti_patterns>

- Do not flood the review with cosmetic nits when structural or behavioral issues exist.
- Do not report pre-existing untouched-code problems as branch findings.
- Do not stop at "the client might handle this" or "the backend may validate this" when you can check.
- Do not approve merely because behavior appears correct.
- Do not restate individual subagent summaries wholesale when the user can already see them.
- Do not let the code-quality pass become a style review. It is about structure, maintainability, and design pressure.
  </anti_patterns>

<success_criteria>
The thermos review is complete when:

- Both independent review perspectives were applied to the same scoped diff.
- Findings are evidence-backed and deduplicated.
- Medium-or-higher findings have been checked against PR/MR discussion when available.
- The final response is findings-first, severity-calibrated, and concise.
- Remaining uncertainty is explicit instead of hidden.
  </success_criteria>
