# Decisions

Dated, evidenced decision log. One entry per decision that shaped this repo
in a way future work — human or agent — needs to know before changing the
same area. Not a changelog: routine implementation detail doesn't belong
here.

Each entry cites its evidence so a later reader can verify it still holds.
Promote an entry only with an explicit rationale in its source, or at least
two independent corroborating signals. Keep entries short and greppable.

## Entry format

```
## YYYY-MM-DD — <short decision title>

- **Decision:** <what was decided, one or two sentences>
- **Why:** <the rationale — constraint, incident, tradeoff>
- **Scope:** <files/paths/subsystems this applies to>
- **Evidence:** <commit sha, PR #, or two independent signals>
- **Status:** active | superseded by <link/date>
```

## 2026-07-17 — Search uses SQLite FTS5; schema is managed as SQL

- **Decision:** Zip-code search runs FTS5 `MATCH` against the `fts_zip_codes`
  virtual table (`unicode61 remove_diacritics 2` tokenizer). Because `schema.rb`
  can't represent a virtual table, `schema_format = :sql` and
  `db/structure.sql` replaced `db/schema.rb`.
- **Why:** Fast, ranked, accent-insensitive search on SQLite. Accepted
  tradeoff: matching is token/prefix, no longer substring.
- **Scope:** `app/models/zip_code.rb`, `app/models/fts_zip_code.rb`,
  `db/structure.sql`, `config/application.rb`, `config/brakeman.ignore`.
  Consequences: prepare DBs with `db:prepare`, not `db:test:prepare`; the
  Docker image needs the `sqlite3` CLI to load the SQL schema.
- **Evidence:** 45d5d42 (#96); 12ffbcc (#98); 3ca5905. `build_indexes` is a
  reviewed, documented Brakeman ignore (FTS5 can't use `insert_all`; every
  value goes through `connection.quote`).
- **Status:** active

## 2026-07-17 — Internal pagination concern replaces pager_api; its output is the public contract

- **Decision:** `pager_api` was dropped. `Paginatable#paginate` reproduces its
  exact `meta.pagination` body and `Link` / `X-Total-*` headers.
- **Why:** Unmaintained dependency in the Rails 8.1 upgrade; the REST contract
  had to stay byte-compatible for existing clients.
- **Scope:** `app/controllers/concerns/paginatable.rb`, `spec/requests`.
- **Evidence:** f76c10e (#87), commit body states the contract is preserved.
- **Status:** active

## 2026-07-17 — No master key in the repo or image; production reads SECRET_KEY_BASE from env

- **Decision:** `config/master.key` is untracked and excluded from the image.
  Production gets `SECRET_KEY_BASE` from the environment; the release build
  uses a throwaway value for its build-time `db:migrate` / `data:load`.
- **Why:** The key had been force-added despite being gitignored.
- **Scope:** `.gitignore`, `.dockerignore`, `Dockerfile` (release target).
- **Evidence:** f553eb8 (#99).
- **Status:** active

## 2026-07-23 — The dataset refresh downloads the official export itself

- **Decision:** `rake data:refresh` (`FetchSepomexExport`) replays the
  Correos de México `CodigoPostal_Exportar.aspx` WebForms postback and inflates
  `CPdescarga.xml` in-process (stdlib Zlib, no extra gem or binary). There is
  no mirror URL to provision; a manual `xml_url` input still overrides it.
- **Why:** The workflow was gated on a `SEPOMEX_XML_URL` variable that was
  never set, so the monthly cron never ran (issue #57). The export has no
  stable direct-download URL.
- **Scope:** `.github/workflows/data-refresh.yml`, `lib/tasks/data.rake`,
  `app/services`.
- **Evidence:** 0af73ae (#113).
- **Status:** active

## 2026-10-29 — Bot-opened dataset PRs get CI through workflow_dispatch, not a PAT

- **Decision:** `ci.yml` accepts `workflow_dispatch`; `data-refresh.yml`
  dispatches it on `chore/refresh-dataset` after creating or updating the PR.
  Lint diffs against `origin/main` on dispatched runs.
- **Why:** Pushes made with `GITHUB_TOKEN` don't trigger other workflows, so
  #118 landed with no checks. `workflow_dispatch` is the documented exception
  and needs no extra secret.
- **Scope:** `.github/workflows/ci.yml`, `.github/workflows/data-refresh.yml`.
- **Evidence:** 18b01fb (#132).
- **Status:** active

## 2026-11-02 — Gem security advisories are fixed on main by upgrading, never ignored

- **Decision:** When bundler-audit flags a gem, open one dedicated PR against
  `main` that upgrades just the affected gems with
  `bundle update --conservative <gems>` (loosening a Gemfile constraint only
  when no fixed version fits it). Merge it, then `@dependabot rebase` the open
  PRs. No advisory has ever been added to an ignore list; `--ignore` is not
  used.
- **Why:** The Security job pulls the advisory DB fresh on every run, so a new
  advisory fails every open PR at once, regardless of its diff. Fixing it on
  each Dependabot PR would duplicate the fix N times and conflict.
- **Scope:** `Gemfile`, `Gemfile.lock`, the Security job in
  `.github/workflows/ci.yml`.
- **Evidence:** 3 independent signals: d554140 (#130), 115eb23 (#131),
  b9a3fce (#141, "this was failing the Security job on every PR").
- **Status:** active
