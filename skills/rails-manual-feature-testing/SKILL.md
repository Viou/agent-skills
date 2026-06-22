---
name: rails-manual-feature-testing
description: Manually validate a newly implemented Rails feature with Cuprite by default, cover every meaningful behavior path, and save screenshots for review under tmp/screenshots/<feature-name>. Use after implementing a Rails UI feature or when asked to create manual tests with screenshots.
allowed-tools: Bash(bin/rails:*), Bash(bundle:*), Bash(npm:*), Bash(yarn:*), Bash(pnpm:*), Bash(agent-browser:*), Bash(npx agent-browser:*)
---

# Rails Manual Feature Testing

Use after a Rails feature has been implemented and needs hands-on browser validation. This complements automated tests; it does not replace them.

## Objective

Create and execute a manual browser test pass that validates the feature's visible behavior and leaves review artifacts in:

```text
tmp/screenshots/<feature-name>/
```

Every meaningful path gets at least one screenshot. Use a short, filesystem-safe feature name such as `team-invitations`, `project-archive`, or `billing-settings`.

## Setup

- Read the feature diff and the touched controllers, views, routes, Stimulus controllers, models, and tests before driving the UI.
- Identify the entry URL, required users/roles, fixtures/seeds, and any background jobs or realtime behavior involved.
- Default to Cuprite/Capybara for browser execution. Use the app's existing system-test setup when available so sessions, fixtures, routes, hosts, and authentication helpers match the Rails app.
- Start a separate Rails server only when the feature depends on the development Procfile, external services, or assets that the Capybara server cannot provide. Prefer the app's existing command (`bin/dev`, `bin/rails server`, or documented Procfile flow).
- Create the manual test and artifact directories before testing:

```bash
mkdir -p test/manual
mkdir -p tmp/screenshots/<feature-name>
```

- If authentication is required, use the app's existing test/development login helpers, seeded users, or a saved browser session. Do not expose real credentials in screenshots or notes.

## Path Planning

Cover behavior paths users and reviewers would reasonably care about:

- Primary happy path from the natural entry point through successful completion.
- Validation errors and empty/blank states.
- Permission boundaries: unauthorized, wrong role, wrong tenant/account, signed-out access, or read-only states where applicable.
- Alternate formats or interaction modes the feature supports: HTML, Turbo Frames/Streams, modal flow, full-page fallback, mobile viewport, or keyboard-only path.
- State transitions: before, during, after, undo/cancel/delete/retry where supported.
- Realtime or async updates: background job completion, broadcasts, loading states, stale page refreshes, or second-session visibility where applicable.
- Boundary cases: long names, missing optional data, already-completed state, duplicate submissions, and pagination/filter/search interactions when relevant.

Do not invent paths unrelated to the implemented feature. Keep the pass comprehensive but finite.

## Screenshot Rules

- Save screenshots directly under `tmp/screenshots/<feature-name>/`.
- Use numbered, descriptive filenames so review order is obvious:

```text
01-entry.png
02-success.png
03-validation-error.png
04-unauthorized.png
```

- Take screenshots at every path outcome, not just the happy path.
- Include enough page context to prove the state. Use full-page screenshots when the important content is below the fold.
- Capture both desktop and mobile only when responsive behavior is part of the feature or the UI is likely to change materially.
- Avoid screenshots containing secrets, tokens, private production data, or credentials.
- If a path cannot be screenshotted because it is API-only or redirects immediately, capture the visible result page and record the response/status in the notes.

## Browser Execution

Default to a small Cuprite-backed manual runner, Rails console script, or temporary system test that drives the browser and saves screenshots. Save the test file under `test/manual/` unless the app already has a manual-test convention.

```bash
bin/rails runner test/manual/<feature-name>_manual_test.rb
```

When creating a runner from scratch, use this shape and adapt it to the app's helpers:

```ruby
require "capybara/cuprite"

artifact_dir = Rails.root.join("tmp/screenshots/<feature-name>")
FileUtils.mkdir_p(artifact_dir)

Capybara.register_driver(:manual_cuprite) do |app|
  Capybara::Cuprite::Driver.new(
    app,
    window_size: [1440, 1000],
    browser_options: { "no-sandbox": nil }
  )
end

session = Capybara::Session.new(:manual_cuprite, Rails.application)

session.visit("/path")
session.save_screenshot(artifact_dir.join("01-entry.png"), full: true)
session.click_on("Save")
session.assert_text("Saved")
session.save_screenshot(artifact_dir.join("02-success.png"), full: true)
```

Prefer Capybara interactions (`visit`, `click_on`, `fill_in`, `choose`, `select`, `assert_text`, `assert_selector`) over low-level DOM scripting. Use stable accessible labels and visible text first; use CSS selectors only when the UI has no accessible hook.

For Turbo, Stimulus, and async behavior, assert the visible state before taking the screenshot so captures are not racing DOM updates. Use Capybara waiting assertions rather than sleeps.

Use `agent-browser` only as a fallback or supplement when Cuprite is unavailable, when inspecting an already-running development server is materially easier, or when interactive discovery is needed before encoding the path in Cuprite:

```bash
agent-browser open http://127.0.0.1:3000/path
agent-browser wait --load networkidle
agent-browser snapshot -i
agent-browser screenshot --full tmp/screenshots/<feature-name>/fallback-inspection.png
```

For multi-user or realtime behavior, use separate browser contexts or sessions when the toolchain supports it. If separate sessions are unavailable, validate the server-side state and document the limitation.

## Notes File

Create `tmp/screenshots/<feature-name>/MANUAL_TESTS.md` with:

- Feature name and date.
- App branch or commit if available.
- Server command and URL used.
- Test data/users used, without secrets.
- Each path tested, expected behavior, actual result, and screenshot filename.
- Any skipped path and the concrete reason.
- Bugs found, with reproduction steps and screenshot references.

Keep the notes factual. A reviewer should be able to replay the pass from the file.

## Completion Criteria

Before calling the manual test pass complete:

- Every planned path has a result: pass, fail, or explicitly skipped with a reason.
- Every visible path has a screenshot in `tmp/screenshots/<feature-name>/`.
- `MANUAL_TESTS.md` maps paths to screenshots.
- Any bug found is either fixed and re-tested, or clearly reported as remaining risk.
- Automated tests relevant to the feature have been run when practical; if not, say why.

## Red Flags

- Only testing the happy path.
- Screenshot filenames like `screenshot.png` or `final.png` that do not show path order.
- Relying on implementation inspection without driving the browser.
- Ignoring signed-out, unauthorized, or cross-tenant cases for tenant-aware features.
- Treating a screenshot folder as complete without notes explaining what each image proves.
- Leaving the Rails server, watcher, or browser daemon running unintentionally after the pass.
