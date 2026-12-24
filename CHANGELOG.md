# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Interactive API docs** — Swagger UI at `/api-docs` and an OpenAPI 3 spec at
  `/api-docs/v1/swagger.yaml` (#95).
- **Reference site** on GitHub Pages: https://icalialabs.github.io/sepomex/ (#94).
- **Rate limiting** — 300 requests per 5 minutes per IP by default, tunable with
  `RATE_LIMIT` and `RATE_LIMIT_PERIOD` (#92).
- **HTTP caching** — cache headers and conditional GETs, tunable with
  `HTTP_CACHE_TTL` (#92).
- **Consistent JSON errors** — `{ error, message, status }` (#95), including `429`
  responses (#172).
- **Self-contained data refresh** — `rake data:refresh` downloads the latest
  official SEPOMEX export and regenerates `lib/sepomex_db.csv`; a monthly workflow
  opens a PR when the data changes (#88, #113).
- **Hosted community instance** at https://sepomex.kurenn.dev (#113).
- CI on every pull request: tests, security scan and lint (#90), with coverage
  reporting (#97).

### Changed
- **Search uses SQLite FTS5** (#96). State, city and colony filters now match the
  start of words, no longer any part of a word. They still ignore accents and
  case. The schema moved from `db/schema.rb` to `db/structure.sql`.
- Refreshed the catalog from the official export (#114, #118, #154): now 159,591
  settlements.
- Upgraded Ruby from 3.4.7 to 3.4.13 (#129, #162) and Rails to 8.1.4.1 (#119,
  #133, #143).

### Fixed
- The MCP `search_cities` tool ignores accents: `leon` now finds "León" (#174).
- Browsers on other origins can read the `Link`, `X-Total-Pages`, `X-Total-Count`
  and `Retry-After` headers (#172).
- Docs, API spec and MCP descriptions now match the API's real data, search
  behaviour and limits (#171, #173).

### Removed
- The stale `lib/sepomex_db.csv.old` snapshot (~14 MB).

### Security
- `config/master.key` is no longer tracked; production reads `SECRET_KEY_BASE`
  from the environment (#99).
- Upgraded gems and Ruby for published advisories (#130, #131, #141, #156, #157,
  #161, #162, #170).

## [1.0.0] - 2026-07-17

First tagged release — modernizes the stack and adds an MCP server. The public
REST API contract is unchanged.

### Added
- **MCP (Model Context Protocol) server** exposing the postal-code catalog as
  agentic tools, over Streamable HTTP at `/mcp` and stdio via `bin/mcp`. Tools:
  `lookup_zip_code`, `search_zip_codes`, `list_states`, `state_municipalities`,
  `search_cities`.
- `GET /up` health-check endpoint.
- Project `CLAUDE.md` documenting architecture, commands and conventions.

### Changed
- Upgraded to **Rails 8.1** (from 6.1) and **Ruby 3.4.7** (from 3.0.7); Puma 8,
  `sqlite3` 2.x, `config.load_defaults 8.1`.
- Replaced the `pager_api` gem with an internal `Paginatable` concern that keeps
  the exact `meta.pagination` + `Link` / `X-Total-*` response contract.
- Dockerfile base image → `ruby:3.4.7-slim-bookworm` (added `libyaml-dev`).
- Rewrote `bin/dev-entrypoint` without the `on_container` gem.
- Refreshed the README (local + Docker setup, MCP section).

### Removed
- Dropped unmaintained/unused gems: `pager_api`, `pagy`, `byebug`, `debase`,
  `ruby-debug-ide`, `spring`, `on_container`, `google-cloud-secret_manager`.
- Deleted the abandoned `workflows.gcp/` (GCP Cloud Run) pipeline.

### Fixed
- `Time#to_s(:db)` → `to_fs(:db)` in the CSV loader (removed in Rails 8).
- Leftover PostgreSQL-isms on SQLite: `Municipality` `ILIKE` → `LIKE`; removed
  the dead `ZipCode.unaccent`.
- RSpec `fixture_path` → `fixture_paths`; repaired stale factories.

[Unreleased]: https://github.com/IcaliaLabs/sepomex/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/IcaliaLabs/sepomex/releases/tag/v1.0.0
