### 2026-12-01 — A dev-tool bump can pull in json 3 and break rswag validations

**Context:** f93f54d (#137): rubocop 1.92 relaxed its `json` constraint, so the
lockfile resolved json 3.1.0. json 3 dropped the `quirks_mode` option that
json-schema 6.2.0 passes to `JSON.parse`, which broke every rswag response
validation. Fixed by bumping json-schema to 6.2.1 in the same PR.
**Tags:** json, json-schema, rswag, rubocop, dependabot, transitive dependency, swagger, request specs
**Affected paths:** Gemfile.lock, spec/requests, swagger/v1/swagger.yaml
**Learning:** A lint-only Dependabot bump can change a runtime-shared
transitive gem (`json`) and fail the request specs, not lint.
**How to apply:** When a Dependabot PR fails Tests with rswag/json-schema
errors, diff `Gemfile.lock` for transitive changes (`json` first) before
blaming the bumped gem. Fix the incompatible consumer in the same PR.
