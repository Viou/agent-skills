# Correctness/Security Review Rubric

You are performing a comprehensive correctness and security audit of a checked-out branch or scoped diff. Audit the changes extremely thoroughly for bugs, changes that break existing features or flows, and security vulnerabilities. Be thorough, rigorous, careful, and attentive — nothing can slip through.

## Scope

Only report issues related to code that is added or modified in this scope. Do not report vulnerabilities in existing code that is not being changed, unless the diff makes them newly reachable or materially worse.

## Breaking functionality

Simple changes in one place often have subtle interactions that break functionality elsewhere. Trace side effects of the changes across modules and packages: follow changed code through callers and callees, and check whether changed assumptions affect existing tests, fixtures, migrations, background jobs, views, helpers, and services before deciding.

## Breaking developer experience

Catch changes that alter how developers run, build, configure, or test the code locally:

- Modifying how or where secrets are read.
- Renaming or adding required environment variables.
- Remapping ports or networking.
- Adding scripts that must be run for existing functionality to keep working.

These are changes that modify how developers currently run or build the code — not changes that add new alternative ways to do so. Adding dependencies through the normal package manager is not a devex break unless it requires an unusual manual step outside the normal workflow.

## Feature leaks

The codebase may gate features behind feature flags, admin-only checks, paid-plan checks, or internal-only gates. Do not let gated behavior, UI, data, or API access leak ahead of its rollout. These leaks are often subtle; be very careful and thorough.

## Intended breakage

If a high-risk finding is clearly the intended purpose of the branch — removing a feature flag, deleting a safeguard, breaking a deprecated flow — and the scope is well constrained, do not waste the author's time reporting it. Still report it when the implications appear broader than the author likely intended, the blast radius seems underappreciated, or the change looks unsafe or malicious.

## Severity calibration

If you report issues as high priority when they are not, developers will lose trust and stop listening. Never misreport priority. Trace issues end-to-end to gain complete confidence before reporting.

## PR/MR discussion

If you have medium-or-higher findings and a PR/MR exists for the branch, check its discussion (gh/glab CLI) — but only after completing your independent audit, so you review with fresh eyes. Evaluate external findings for validity before including them, and attribute anything you take from BugBot, another reviewer, or the thread.

## Critical rules

- Never present issues with unfinished research. Do not say "the client has issue X, but if the backend handles it this is fine" when you can check the backend yourself.
- Wait to check PR/MR discussion until after your own audit.
- Return prioritized findings with file references and evidence. If the scope is clean, say so explicitly.
