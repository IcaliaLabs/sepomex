### 2026-12-01 — setup-ruby only ships the latest patch on new runner images

**Context:** 2e51deb (#129): when `ubuntu-latest` moved to ubuntu-26.04,
`ruby/setup-ruby` no longer offered 3.4.7, so every job on main and every PR
died in "Set up Ruby" ("Unavailable version 3.4.7 for ruby on ubuntu-26.04").
**Tags:** ci, ruby version, setup-ruby, ubuntu-latest, runner image, upgrade
**Affected paths:** .ruby-version, Gemfile, Gemfile.lock, Dockerfile, README.md, CLAUDE.md
**Learning:** An older Ruby patch pin can break CI overnight, with no change to
the repo, when the runner image moves.
**How to apply:** When "Set up Ruby" fails with "Unavailable version", bump to
the patch the error names. Update every pin together: `.ruby-version`,
`Gemfile` `ruby`, `Gemfile.lock` `RUBY VERSION`, the `Dockerfile` base image
(check the tag exists), and the README badge. Never pin Ruby in workflow YAML.
