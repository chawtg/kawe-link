# Contributing / working agreement

Even as a solo project, KaweLink is developed the way a team would: every change starts with an issue and
reaches `main` through a reviewed, green pull request.

## Rules
- **No work without an issue. No change reaches `main` without a pull request.**
- A PR merges only when **CI is green** and its **acceptance criteria are ticked**.
- Small branches (one story or part of a story), **squash-merged** with a Conventional Commit title.
- Business rules are written as **failing unit tests first**.
- Every increment ends **deployed, tested and tagged**.

## Branches
`feat/us-04-instant-quote`, `fix/gst-rounding`, `ci/deploy-pipeline`, `docs/adr-0003`

## Commits (Conventional Commits)
`feat:` `fix:` `test:` `refactor:` `ci:` `docs:` `chore:`  e.g. `feat(pricing): add same day cutoff rule`

## Pull requests
- Title in Conventional Commit form, `Closes #<issue>` in the body, squash merge.
- Fill in the PR template (summary, criteria, test evidence, screenshots, deployment notes).

## Releases
One tag per increment (`v0.1.0` ... `v0.6.0`), then `v1.0.0` at go-live, each with release notes.

## Definition of done
Acceptance criteria pass, tests are green, change reviewed (self-review checklist), deployed, documented.

## Code conventions
- C# conventions are enforced by `.editorconfig` and `dotnet format --verify-no-changes` in CI.
- File-scoped namespaces, `_camelCase` private fields, nullable reference types on.
- Domain has **no** dependencies; Application depends on Domain; Infrastructure on Application; Web on both.
- Read configuration lazily (inside factories), never while registering services.
- Money is `decimal`; times are stored in UTC and rules are applied in `Pacific/Auckland`.
- Never log personal data.
