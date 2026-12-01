### 2026-12-01 — A red Security job on a PR is usually main, not the PR

**Context:** `bundle-audit check --update` fetches the advisory DB on every run.
#141 (b9a3fce) fixed sqlite3/rack/addressable advisories that "was failing the
Security job on every PR"; #130 (d554140) and #131 (115eb23) did the same
earlier. On 2026-11-30 the push run for b8dedde (#143) failed the same way on
`main` (puma 8.0.2, websocket-driver 0.8.2, msgpack 1.8.3) while Tests and Lint
passed.
**Tags:** ci, security, bundler-audit, advisory, ghsa, dependabot, lockfile, red pr
**Affected paths:** Gemfile.lock, Gemfile, .github/workflows/ci.yml
**Learning:** A Security failure that appears on several unrelated PRs at once
comes from a newly published advisory against a gem already locked on `main`.
The PR diff is innocent, and rebasing or re-running does not help.
**How to apply:** Check whether `main`'s latest `ci.yml` run fails Security too.
If it does, fix it once on `main` with a conservative bump of only the flagged
gems (see the decisions entry "Gem security advisories are fixed on main"), then
`@dependabot rebase` the open PRs. Don't patch each PR.
