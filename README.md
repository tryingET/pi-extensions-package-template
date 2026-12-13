---
summary: "pi-extensions-template overview and template usage."
read_when:
  - "Orienting to pi-extensions-template or generated extension package templates."
type: "reference"
---

# pi extension package template

Canonical source checkout: `~/ai-society/softwareco/owned/pi-extensions-template`

Published successor identity: `@tryinget/pi-extensions-package-template`
GitHub successor identity: `tryingET/pi-extensions-package-template`

Archived predecessor identity:
- npm: `@tryinget/pi-extensions-template_copier`
- GitHub: `tryingET/pi-extensions-template_copier`

Copier-first template for creating production-ready pi extension packages inside a monorepo.

> This same README is intended for npm (`@tryinget/pi-extensions-package-template`).

## Acknowledgements

- [Copier](https://github.com/copier-org/copier) — templating engine used for scaffold generation.

## Quickstart (recommended: npm CLI)

Run directly without global install:

```bash
npm exec --yes --package @tryinget/pi-extensions-package-template -- \
  new-pi-extension-repo <repo-name> [command-name] \
  [--target-dir <path>] \
  [--github-maintainer <handle>] \
  [--mode <simple-package|standalone-repo|monorepo-package>] \
  [--workspace-path <packages/<repo-name>>] \
  [--release-component <key>] \
  [--release-config-mode <component|none>] \
  [--monorepo-repo <pi-extensions>]
```

Default scaffold mode is `simple-package`.
`monorepo-package` remains a compatibility alias for the same one-package monorepo scaffold.
For `simple-package`/`monorepo-package`, release config mode defaults to `component`; omit `--release-config-mode` for root-managed component release metadata. Use `--release-config-mode none` only as an explicit opt-out when the monorepo root deliberately manages releases another way.

## Terminology clarification

Preferred topology language in this template is now:

- `simple-package` — one package root such as `packages/prompt-template-accelerator`
- `package-group` — one logical capability split into multiple interlinked packages such as `packages/pi-interaction/`

Current implementation status:

- `simple-package` is the preferred live mode
- `monorepo-package` is kept as a compatibility alias for `simple-package`
- `standalone-repo` remains legacy/opt-in
- `package-group` is the intended next explicit topology mode, but is not scaffolded yet

See:
- [package-first lineage](docs/decisions/package-first-lineage.md)
- [package topology modes](docs/decisions/package-topology-modes.md)

Simple-package mode example:

```bash
npm exec --yes --package @tryinget/pi-extensions-package-template -- \
  new-pi-extension-repo pi-input-triggers input-triggers \
  --mode simple-package \
  --target-dir ~/ai-society/softwareco/owned/pi-extensions/packages/pi-input-triggers \
  --workspace-path packages/pi-input-triggers \
  --release-component pi-input-triggers \
  --monorepo-repo pi-extensions
```

Install once, then run:

```bash
npm install -g @tryinget/pi-extensions-package-template
new-pi-extension-repo <repo-name> [command-name] \
  [--target-dir <path>] \
  [--github-maintainer <handle>]
```

## Preferred usage (Copier directly)

```bash
copier copy --trust --vcs-ref HEAD ~/ai-society/softwareco/owned/pi-extensions-template ~/ai-society/softwareco/owned/pi-extensions/packages/<repo-name> \
  -d scaffold_mode=simple-package \
  -d repo_name=<repo-name> \
  -d command_name=<command-name> \
  -d github_maintainer=<github-handle>
```

Generated package identity is deliberately split:

- npm package name: `@<npm_org>/<repo-name>` (default `@tryinget/<repo-name>`)
- release component key/tag stem: `<repo-name>` (for example `<repo-name>-vX.Y.Z`)
- release config mode: `component` by default for root-managed component release metadata

If you publish under a different npm scope/name, set `npm_org` during generation and keep `release_component_key` unscoped unless you intentionally want a different release-please component identity.

## Bootstrap npm publish helper (all packages)

This package also ships `npm-bootstrap-publish` for first-time package publishes.
It creates a temporary `.npmrc`, runs publish, waits for registry propagation (30s default), retries verification, then cleans up credentials.

```bash
# token from 1Password CLI
npm-bootstrap-publish --project ~/ai-society/softwareco/owned/pi-extensions/packages/pi-vault-client --op op://dev/npm-publish/token

# token from env var
NPM_TOKEN=... npm-bootstrap-publish --project ~/ai-society/softwareco/owned/pi-extensions/packages/pi-vault-client
```

You can run it without global install too:

```bash
npm exec --yes --package @tryinget/pi-extensions-package-template -- \
  npm-bootstrap-publish --project ~/ai-society/softwareco/owned/pi-extensions/packages/pi-vault-client --op op://dev/npm-publish/token
```

## Local shell shortcut (maintainer convenience)

A local wrapper function is installed at:

- `~/.bashrc.d/functions/npmbp.bash`

`npmbp` delegates to `npm-bootstrap-publish` (global binary if installed, otherwise this repo's `bin/npm-bootstrap-publish.mjs`) and defaults `--project` to your current directory.

`npmbp-dry` is the same wrapper but forces `--dry-run` unless you already passed it.

```bash
# from inside a package repo
npmbp --op op://dev/npm-publish/token

# safer preflight (dry-run)
npmbp-dry --op op://dev/npm-publish/token

# explicit project path
npmbp ~/ai-society/softwareco/owned/pi-extensions/packages/pi-vault-client --op op://dev/npm-publish/token
```

## Compatibility wrapper

If you want the old command shape, use:

```bash
bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

The wrapper is intentionally thin: argument validation + `copier copy` invocation.

Defaults in this repo are package-first (`simple-package`, with `monorepo-package` kept as a compatibility alias).
Use standalone mode only when explicitly needed for legacy compatibility.

When run from this template git checkout, it defaults to `--vcs-ref HEAD` so local changes are included.
For reproducible generation, pin a tag/commit explicitly:

```bash
PI_TEMPLATE_REF=v0.1.0 \
  bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

Set a maintainer handle at generation time (optional):

```bash
PI_GITHUB_MAINTAINER=tryingET \
  bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

Generate in simple-package mode (default, release config mode `component`):

```bash
PI_SCAFFOLD_MODE=simple-package \
PI_WORKSPACE_PATH=packages/<repo-name> \
PI_RELEASE_COMPONENT=<repo-name> \
PI_MONOREPO_REPO_NAME=pi-extensions \
  bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

Force standalone mode (legacy/opt-in):

```bash
PI_SCAFFOLD_MODE=standalone-repo \
  bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

The wrapper refuses to generate from a dirty template repo by default.
Override only for local experiments:

```bash
ALLOW_DIRTY_TEMPLATE=1 \
  bash ~/ai-society/softwareco/owned/pi-extensions-template/new-pi-extension-repo.sh <repo-name> [command-name]
```

## What is templated

Template files live under:

- [copier-template-monorepo-package/](copier-template-monorepo-package/) for `simple-package` mode (**default**) and `monorepo-package` compatibility alias
- [copier-template/](copier-template/) for `standalone-repo` mode (legacy/opt-in)

Both are configured via [copier.yml](copier.yml).

Generated scaffold includes (mode-dependent):

- package extension entrypoint in `extensions/<command-name>.ts`
- governance docs + `system4d` frontmatter
- unified quality gate lane
  - monorepo package output delegates to the root-owned package gate in `pi-extensions`
  - generated monorepo package `scripts/quality-gate.sh` is a thin wrapper only
  - for isolated validation outside the monorepo tree, it can be pointed at the canonical root gate via `PACKAGE_QUALITY_GATE_SCRIPT`
  - see [package topology modes](docs/decisions/package-topology-modes.md)
  - Biome baseline: `biome.jsonc` + `.vscode/settings.json` + pinned `@biomejs/biome`
  - `scripts/quality-gate.sh` stages: `pre-commit`, `pre-push`, `ci`
  - hooks: `.githooks/pre-commit`, `.githooks/pre-push`
  - npm scripts: `fix`, `quality:pre-commit`, `quality:pre-push`, `quality:ci`
- repo-local commit prompt:
  - `.pi/prompts/commit.md`
- docs placement baseline:
  - `docs/project/` for contributor guides, dated RFCs, runbooks, and evidence/progress notes
  - `docs/adr/` reserved for adopted architecture decisions
  - generated monorepo packages document use of the ancestor repo-root `scripts/ak.sh` wrapper for AK task/work-item operations
- canonical docs discovery:
  - direct owner implementation: `node ~/ai-society/core/agent-scripts/scripts/docs-list.mjs`
  - npm scripts: `docs:list`, `docs:list:workspace`, `docs:list:json`
  - no generated repo- or package-local wrapper
- release + security baseline:
  - `.github/workflows/ci.yml`
  - `.github/workflows/release-check.yml`
  - `.github/workflows/release-please.yml`
  - `.github/workflows/publish.yml`
  - `scripts/release-check.sh`
  - `.release-please-config.json`, `.release-please-manifest.json`
  - `.github/dependabot.yml`, `.github/CODEOWNERS`
  - `SECURITY.md`, `LICENSE`
- community intake baseline:
  - `.github/ISSUE_TEMPLATE/{bug-report,feature-request,docs,config}.yml`
  - `.github/pull_request_template.md`
  - `CODE_OF_CONDUCT.md`, `SUPPORT.md`, `CONTRIBUTING.md`
- vouch trust gate baseline:
  - `.github/VOUCHED.td` (seeded from `github_maintainer`; defaults to the current GitHub user when detectable)
  - `.github/workflows/vouch-check-pr.yml`
  - `.github/workflows/vouch-manage.yml`

TypeScript lane reference (for generated repos):
- `uv tool -n run --from ~/ai-society/core/engineering-core engineering-core show pi-ts`
- pinned lane metadata: `policy/engineering-lane.json`
- optional companions when a package genuinely benefits:
  - `fast-check` for parser/rendering/selection invariants
  - `@cucumber/cucumber` for executable Gherkin/operator workflows
  - `nunjucks` for reusable text/config/prompt/file templates
  - `engineering-pi-ts.ts-quality.md` when the package explicitly adopts deterministic screening with `ts-quality`
- when a generated package adopts `ts-quality`, prefer repo-local rollout truth in `docs/project/ts-quality-current-vs-target.md` and keep the detailed adoption doctrine upstream in `~/ai-society/softwareco/owned/ts-quality/docs/adoption/`

## Template-source guardrails (this repo)

This repository is the **Copier template source**, not a generated extension repo.

- Treat `copier-template/` as the source of truth for scaffolded files.
- Edit template behavior via `copier-template/**`, `copier.yml`, and wrapper scripts.
- Do **not** run `copier copy ... .` into this repo root.
- Keep root `.copier-answers.yml` committed: it carries L2 -> L3 lineage metadata from `tpl-project-repo`.
- For scope + lineage rationale, see [docs/decisions/package-first-lineage.md](docs/decisions/package-first-lineage.md).

Install local pre-commit guardrails once:

```bash
bash ./scripts/install-hooks.sh
```

Smoke-test template changes by generating to a temp directory:

```bash
# standalone-repo mode (default)
bash ./scripts/smoke-test-template.sh

# simple-package mode
SCAFFOLD_MODE=simple-package bash ./scripts/smoke-test-template.sh
```

Generated repo contract check (required include/exclude paths + placeholder leak scan):

```bash
# standalone-repo mode (default)
bash ./scripts/generated-contract-test.sh

# simple-package mode
SCAFFOLD_MODE=simple-package bash ./scripts/generated-contract-test.sh
```

Contract rules live in `contract/generated-repo.contract.json` (versioned in git).

Run with custom names to test edge inputs:

```bash
CONTRACT_REPO_NAME=template.contract \
CONTRACT_COMMAND_NAME=feature-alpha \
  bash ./scripts/generated-contract-test.sh
```

Generated repo idempotency check (`copier update` fallback `recopy`):

```bash
# standalone-repo mode (default)
bash ./scripts/idempotency-test-template.sh

# simple-package mode
SCAFFOLD_MODE=simple-package bash ./scripts/idempotency-test-template.sh
```

Code metadata discovery (top-level comments in programming files):

```bash
node ./scripts/code-list.mjs
node ./scripts/code-list.mjs --json
node ./scripts/code-list.mjs --strict
```

Expected top-level comment keys:
- `summary:` one-line purpose
- `read_when:` list of hints for when to read that file

Manual invariant check:

```bash
bash ./scripts/template-guardrails.sh
```

CI guardrails in this repo run invariant checks, smoke generation,
generated-contract assertions across name-variant matrix cases, and
idempotency verification. On failures, CI uploads forensics artifacts
(logs + generated temp repo) for debugging.

## Template package release automation (this repo)

Template-source npm publishing uses:

- `.github/workflows/release-check.yml`
- `.github/workflows/release-please.yml`
- `.github/workflows/publish.yml`
- `.release-please-config.json`, `.release-please-manifest.json`
- `scripts/release-check-template.sh`

Local preflight:

```bash
npm run check:full
npm run release:check
# quick artifact-only mode:
npm run release:check:quick
```

Trusted-publishing learnings captured in this template:

- release-please uses `vX.Y.Z` tags (`include-component-in-tag: false`) so publish trigger logic stays consistent.
- release-please workflow uses `googleapis/release-please-action` v4.4.0 (SHA pinned) and no deprecated `command` input.
- publish workflow and release-check workflow both upgrade npm (`>=11.5.1`) for consistent trusted publishing behavior.
- setup-node uses `package-manager-cache: false` to avoid implicit caching behavior changes from setup-node v5+.
- setup-node v6 / setup-python v6 / upload-artifact v6 require Actions Runner `>=2.327.1` on self-hosted runners (GitHub-hosted runners already satisfy this).
- release-check script tolerates npm publish dry-run registry version guards (already-published and local-version-behind cases) for post-release idempotency.
- package metadata must include `repository.url` matching the GitHub repo for npm provenance verification.
- for GitHub repos using this template, ensure Actions policy allows external actions and workflow permissions are `Read and write` with PR creation enabled.
- first-time npm package bootstrap may still require one token-based publish before configuring npm trusted publisher on package settings.

## Copier update policy

Generated repos include `.copier-answers.yml` and should commit it.

- Run from a clean destination repo (commit or stash pending changes first).
- Use `copier update --trust` when `.copier-answers.yml` includes `_commit` and update is supported.
- In non-interactive shells/CI, append `--defaults` to update/recopy.
- Use `copier recopy --trust` when update is unavailable (for example local non-VCS source) or cannot reconcile cleanly.
- After recopy, re-apply local deltas intentionally.
- After update/recopy, run `npm run check`.

### Batch update for generated repos

The `scripts/update-generated-repos.sh` script updates all generated repos under a root directory:

```bash
# Preview changes (dry-run)
bash ./scripts/update-generated-repos.sh --ref v0.3.0 --dry-run

# Update all repos with pre/post commits
bash ./scripts/update-generated-repos.sh --ref v0.3.0 --pre-commit --post-commit

# Parallel processing (requires GNU parallel)
bash ./scripts/update-generated-repos.sh --ref v0.3.0 --pre-commit --post-commit --parallel 4
```

Options:

- `--ref <tag|HEAD>` — template version to apply (required)
- `--root <dir>` — directory containing generated repos (default: `~/programming/pi-extensions`)
- `--check-cmd <cmd>` — validation command (default: `npm run check`)
- `--pre-commit` — commit dirty state before update
- `--post-commit` — commit changes after successful update
- `--dry-run` — preview without making changes
- `--parallel <N>` — process N repos concurrently (requires GNU parallel)

The script tries `copier update` first, then falls back to `copier recopy` if update fails. It stops on first failure and prints a summary table.

Using `just`:

```bash
just update-dry v0.3.0      # dry-run
just update v0.3.0          # with pre/post commits
just update-parallel v0.3.0 4  # parallel
```

## Template release checklist (maintainers)

1. Ensure template repo is clean (`git status`).
2. Run local preflight:
   - `npm run check:full`
   - `npm run release:check`
3. Confirm GitHub Actions repo settings:
   - workflow permissions: `Read and write`
   - allow GitHub Actions to create/approve PRs
   - allowed actions policy permits marketplace actions used by workflows
4. Commit template changes with Conventional Commit messages.
5. Push to `main` and let release-please open/update the release PR.
6. Merge the release PR, then publish from the GitHub Release (`vX.Y.Z`) via workflow.
7. If this is a brand-new npm package, do one bootstrap token publish, then configure npm trusted publisher.
8. Prefer `PI_TEMPLATE_REF=vX.Y.Z` in automation for deterministic generation.

## Notes

- `copier` must be installed (`pipx install copier`, `uv tool install copier`, or `pip install copier`).
- Post-copy tasks in `copier.yml` set executable bits, run `git init`, and configure git hook path.
