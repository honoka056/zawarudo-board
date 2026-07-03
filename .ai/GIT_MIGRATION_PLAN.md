# Git Migration Plan: Zawarudo Board / Bazukachan Source Repository

Status: Planning only

Target line: Zawarudo Board / Bazukachan

Production path for reference only: `/srv/majeur`

Proposed clean source repository name: `zawarudo-bazukachan`

This plan is for creating a clean source repository from the existing Bazukachan deployment lineage. It must not initialize Git inside `/srv/majeur`, must not modify production files, and must not treat generated runtime state as source code.

## Local GitHub Tooling Readiness

Read-only check date: 2026-06-20

Current system findings:

- `git` is installed at `/usr/bin/git`.
  - Current version: `git version 2.47.3`.
- `gh` is installed at `/usr/bin/gh`.
  - Current version: `gh version 2.46.0 (2025-01-13 Debian 2.46.0-3)`.
  - `apt-cache policy gh` shows this is the Debian `trixie/main` package, not the official GitHub CLI apt repository package.
- `ssh` is installed at `/usr/bin/ssh`.
  - Current version: `OpenSSH_10.0p2 Debian-7+deb13u2, OpenSSL 3.5.6 7 Apr 2026`.
- `ssh-agent` is installed at `/usr/bin/ssh-agent`.
  - In the Codex sandbox, `ssh-agent -s` failed to bind a socket under `/tmp`.
  - Outside the sandbox, `ssh-agent -s` started successfully, so the agent binary is usable on the host.
  - `SSH_AUTH_SOCK` was not set in the checked shell, so no already-active agent session was available there.
- `~/.ssh` exists with mode `700`.
  - Key-like private files observed: `debian9_migration`, `konomi_sftp`.
  - Public keys observed: `debian9_migration.pub`, `konomi_sftp.pub`.
  - `authorized_keys`, `known_hosts`, and `known_hosts.old` are also present.

### Debian 13 GitHub CLI Recommendation

For Debian 13, prefer the official GitHub CLI apt repository from `cli.github.com` over the Debian community package when GitHub operations such as `gh auth login`, repository creation, pull requests, or CI checks will be part of the workflow.

Reason:

- The installed Debian package is `gh 2.46.0-3`.
- GitHub CLI's official Linux installation document recommends official Debian packages and notes that Debian community-distributed `2.45.x` / `2.46.x` versions are broken due to deprecated GitHub APIs as of November 2025.

Do not run installation or repository-reconfiguration commands without explicit confirmation.

Suggested install/replace sequence, pending approval:

```sh
sudo apt update
sudo apt install -y wget gpg
sudo mkdir -p -m 755 /etc/apt/keyrings
wget -nv -O /tmp/githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg
gpg --show-keys /tmp/githubcli-archive-keyring.gpg
sudo install -m 644 /tmp/githubcli-archive-keyring.gpg /etc/apt/keyrings/githubcli-archive-keyring.gpg
sudo mkdir -p -m 755 /etc/apt/sources.list.d
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list
sudo apt update
sudo apt install gh
gh --version
```

Expected official PGP key fingerprints to verify before installing:

- `2C6106201985B60E6C7AC87323F3D4EA75716059`
- `7F38BBB59D064DBCB3D84D725612B36462313325`

If only Git itself is needed for the local source-boundary inventory and first local baseline draft, the existing `git` installation is sufficient. Updating `gh` becomes important before authenticating with GitHub, creating a remote repository, opening pull requests, or managing GitHub Actions.

## Goals

1. Create a clean, maintainable source repository for Zawarudo Board / Bazukachan.
2. Separate source code, docs, templates, and static assets from generated board data, cache, uploads, logs, secrets, and local runtime state.
3. Preserve enough deployment knowledge that future patches can be reviewed and replayed safely.
4. Prepare the project for a fork-based workflow and small patch series.

## Non-Goals

- Do not modify `/srv/majeur`.
- Do not deploy from the new repository yet.
- Do not rewrite production file ownership, permissions, symlinks, generated JSON, or board media.
- Do not migrate Pixmicat/Konomi into this repository.
- Do not expose secrets, private keys, salts, API tokens, database credentials, moderation logs, IP logs, or uploaded user media.

## 1. Repository Preparation Before Creation

### 1.1 Establish Source Boundary

Before creating the repository, classify every production path into one of these groups:

- Source: PHP application files, templates, route/controller code, reusable libraries, public static JavaScript/CSS/images that are part of the application.
- Documentation: local architecture notes, endpoint contracts, migration notes, deployment runbooks, changelog.
- Config example: sanitized sample configuration files that document required keys without real secrets.
- Runtime generated state: board pages, thread JSON, catalog JSON, cache, search indexes, thumbnails, uploaded source files, archive media, logs.
- Private state: database files/dumps, moderation records, IP logs, sessions, salts, credentials, keys, backups.

Only the first three groups should enter the initial source repository.

### 1.2 Inventory Candidate Files

Prepare a read-only inventory from `/srv/majeur` into a local planning artifact before copying anything into the future repo:

- List top-level files and directories.
- Record symlinks and their targets.
- Record file owners, groups, and executable bits for source-like files.
- Identify generated board directories and media paths.
- Identify configuration files that contain secrets and need example replacements.
- Identify any vendored third-party libraries and their licenses.

Recommended local artifact name:

`projects/zawarudo-board/.ai/git-migration-inventory-YYYYMMDD.md`

### 1.3 Create a Temporary Staging Copy

Use a non-production temporary workspace for the first repository draft, for example:

`~/codex-test/projects/zawarudo-board/source-draft/zawarudo-bazukachan/`

The staging copy should be made from an allowlist or from a full copy followed by strict removal, with the final contents audited before `git init`.

Safer preferred approach:

1. Create an empty staging directory.
2. Copy only classified source/doc/example-config paths.
3. Add `.gitignore` before `git init`.
4. Run secret scans and file inventory checks.
5. Only then initialize Git.

### 1.4 Sanitize Configuration

Real production config must not be committed.

For every required config file:

- Commit `*.example.php`, `*.sample.php`, or a documented template.
- Replace credentials, salts, board-private values, hostnames, and local paths with placeholders.
- Document required local overrides in `docs/configuration.md`.
- Decide whether the application should load `inc/instance-config.php`, `.env`, or an existing local override mechanism.

### 1.5 Preserve Permissions Intentionally

Before first commit:

- Normalize PHP, CSS, JS, template, and Markdown files to non-executable unless the file is an actual CLI script.
- Keep executable bits only for intended scripts.
- Document required runtime-writable directories in `docs/deployment.md`; do not encode writable state into Git.

### 1.6 Validate the Draft Tree

Before publishing or treating the repo as canonical:

- `find` review: confirm no `src/`, `thumb/`, archive media, cache, generated JSON, generated HTML, logs, sessions, backups, or DB dumps are present.
- Secret scan: search for passwords, tokens, private keys, salts, database DSNs, admin credentials, IP logs, and session files.
- Syntax checks: run `php -l` over PHP source files in the draft.
- Dependency/license check: document bundled dependencies and licenses.
- Diff check: compare source files in the draft against production source paths by checksum so the origin of the first import is clear.

## 2. Proposed `.gitignore`

Create `.gitignore` before `git init`.

Initial proposed content:

```gitignore
# OS/editor noise
.DS_Store
Thumbs.db
*~
*.swp
*.swo
.idea/
.vscode/

# Local environment and secrets
.env
.env.*
!.env.example
*.local
*.secret
*.key
*.pem
*.crt
*.csr
id_rsa*
id_ed25519*

# Project-local private config
inc/instance-config.php
inc/secrets.php
inc/config.local.php
config.local.php
local_config.php
settings.local.php

# Databases and dumps
*.sql
*.sql.gz
*.sqlite
*.sqlite3
*.db
*.db3
*.dump

# Logs, sessions, temporary files
logs/
log/
*.log
tmp/
temp/
sessions/
session/
*.pid

# Generated/cache files
cache/
templates_c/
compiled/
*.cache

# Generated board output
*/index.html
*/index.htm
*/[0-9].html
*/[0-9].htm
*/[0-9][0-9].html
*/[0-9][0-9].htm
*/catalog.json
*/threads.json
*/[0-9].json
*/[0-9][0-9].json
*/res/*.json

# Uploaded/generated media
*/src/
*/thumb/
*/archive/src/
*/archive/thumb/

# Backups and migration scratch
backup/
backups/
*.bak
*.bak-*
*.orig
*.rej
*.patch
*.diff

# Local tooling output
coverage/
node_modules/
vendor/
```

Notes:

- If `vendor/` is intentionally committed because the legacy app has no package manager, remove `vendor/` from `.gitignore` and document the vendoring policy.
- If any static source directory is genuinely named `src/`, do not use the broad `*/src/` rule. Replace it with board-specific media paths after inventory.
- Generated board output rules should be reviewed against real board directory names before the first commit.

## 3. Proposed `docs/` Structure

Create `docs/` in the clean repository during the first import.

Recommended initial files:

- `docs/README.md`: repository purpose, project lineage, what is and is not included.
- `docs/source-boundary.md`: source vs generated/runtime/private-state classification.
- `docs/configuration.md`: required config files, example config workflow, secret handling.
- `docs/deployment.md`: current production layout, writable directories, permissions, symlinks, cache rebuild notes, rollback notes.
- `docs/api.md`: existing 4chan-compatible JSON API surface and known gaps.
- `docs/routing.md`: route/controller overview, including board page JSON, `threads.json`, `catalog.json`, and thread JSON.
- `docs/archive-media.md`: archive/media path model, symlinks, and current storage assumptions.
- `docs/maintenance.md`: syntax checks, cache rebuilds, generated JSON rebuilds, and operational cautions.
- `docs/security.md`: private data rules, secret scanning checklist, public exposure risks.
- `docs/fork-workflow.md`: fork model, branch naming, patch review, and backport rules.
- `docs/patch-series.md`: first patch series plan and acceptance criteria.

The `.ai/` handoff package remains planning context. The new repository's `docs/` should contain durable maintainer-facing documentation that can travel with the source repository.

## 4. Fork Workflow

### 4.1 Repository Roles

Recommended roles:

- `upstream`: canonical clean source repository, `zawarudo-bazukachan`.
- `origin`: maintainer or contributor fork.
- production deployment path: still `/srv/majeur`, not a Git remote during the planning phase.

Do not make `/srv/majeur` the working Git repository for early migration.

### 4.2 Branch Model

Recommended long-lived branches:

- `main`: clean imported baseline plus reviewed changes only.
- `develop` or `integration`: optional staging branch if multiple patch series are active.

Recommended short-lived branch names:

- `docs/git-migration-source-boundary`
- `import/clean-baseline`
- `chore/sanitize-config-examples`
- `docs/api-baseline`
- `fix/archive-player-path`
- `feature/api-boards`

### 4.3 Contributor Flow

1. Fork `upstream/zawarudo-bazukachan`.
2. Clone the fork locally.
3. Add `upstream` remote.
4. Create a focused topic branch from current `upstream/main`.
5. Make one logical patch series only.
6. Run required checks.
7. Open a pull request against `upstream/main` or the approved integration branch.
8. Include:
   - Summary
   - Scope
   - Production impact
   - Tests/checks
   - Rollback notes, if relevant
   - Any generated files intentionally excluded

### 4.4 Review Rules

- Keep production-impacting changes separate from documentation-only changes.
- Keep mechanical import/sanitization commits separate from behavior changes.
- Require a reviewer to check that no secrets or runtime media are included.
- Require explicit mention when a patch changes generated-output behavior.
- Do not merge a patch that requires production deployment steps unless `docs/deployment.md` and rollback notes are updated.

### 4.5 Production Sync Rule

Until a deployment workflow is explicitly designed and accepted:

- Git history is the source repository history.
- `/srv/majeur` remains production runtime.
- Production changes must be deployed by a separate approved procedure.
- Any emergency production hotfix must later be re-imported or replayed into Git as a reviewed patch.

## 5. First Patch Series Split

The first series should avoid behavior changes. Its purpose is to create a clean, reviewable baseline.

### Series 0: Read-Only Inventory and Source Boundary

Purpose: produce the migration inventory before any repository import.

Expected outputs:

- File classification report.
- Symlink report.
- Secret/config candidates list.
- Generated/runtime/private exclusions list.
- Proposed final `.gitignore` adjusted to real paths.

Acceptance criteria:

- No production writes.
- Clear allowlist for initial import.
- Clear denylist for media, generated output, logs, caches, backups, and secrets.

### Series 1: Clean Baseline Import

Purpose: create the first Git commit from sanitized source files only.

Expected commits:

1. Add `.gitignore`.
2. Import application source, templates, public static source assets, and license files.
3. Add sanitized example config files.
4. Add initial `docs/` skeleton.

Acceptance criteria:

- No real secrets.
- No user uploads or generated board output.
- PHP syntax check passes.
- Import checksums are recorded in documentation or an import manifest.

### Series 2: Documentation Baseline

Purpose: make the imported code understandable before behavior patches.

Expected commits:

1. Document source boundary and excluded runtime paths.
2. Document configuration and deployment assumptions.
3. Document current 4chan-compatible API endpoints.
4. Document route/controller overview.
5. Document archive/media path assumptions.

Acceptance criteria:

- A new maintainer can identify source vs runtime state.
- Existing API behavior is described before new API work starts.
- Production deployment is still not automated or changed.

### Series 3: Test and Check Harness

Purpose: add low-risk checks that make later patches safer.

Expected commits:

1. Add a PHP syntax-check script.
2. Add a secret-scan checklist or script.
3. Add lightweight route/API fixture documentation or sample validation commands.
4. Add CI configuration only if the target hosting platform is known.

Acceptance criteria:

- Checks run locally without production access.
- Checks do not require private config.
- CI does not publish artifacts containing private state.

### Series 4: Config Separation Hardening

Purpose: reduce risk that future source patches depend on production-only config.

Expected commits:

1. Convert real config assumptions into documented example config.
2. Add local override loading only if the existing application pattern supports it.
3. Document required writable directories and permissions.

Acceptance criteria:

- No real production config committed.
- Application config expectations are explicit.
- Any code change is minimal and reviewed separately from import commits.

### Series 5: Existing API Documentation and Compatibility Fixtures

Purpose: prepare for future API improvements without changing API behavior.

Expected commits:

1. Add endpoint contract notes for `catalog.json`, `threads.json`, `res/{thread_id}.json`, and board page JSON.
2. Add sample redacted JSON fixtures if safe and legally/operationally acceptable.
3. Document missing or unconfirmed endpoints such as `boards.json`, public search JSON, and standalone post lookup.

Acceptance criteria:

- Current API surface is captured.
- Future API proposals have a baseline to compare against.
- No private post metadata, IP data, or moderation-only fields are exposed.

### Series 6: First Behavior Patch Candidate

Purpose: only after Series 0-5 are accepted, start the first small behavior patch.

Recommended candidate:

- Archive video player path fix in `Archive::archiveThread()`, if still approved and validated in staging.

Reason:

- It is already documented as a minimal, targeted fix.
- It can be separated from broad Git migration mechanics.

Acceptance criteria:

- Staging validation completed.
- Future-generation behavior verified.
- Existing archive repair remains a separate patch series.
- Rollback notes are documented.

## Open Questions Before Repository Creation

- Which exact `/srv/majeur` directories are board runtime directories and should be excluded?
- Does Bazukachan use a package manager or is `vendor/` intentionally part of source?
- Which config file is the canonical production config, and what is the safest example-file pattern?
- Are there third-party bundled assets or libraries with license files missing from the deployment tree?
- Should the canonical repository be private at first until secret/media scans are independently reviewed?
- Which hosting platform is intended for the canonical repository?
- Should generated JSON fixtures be committed if they are redacted, or should docs use schema-only examples?

## Immediate Next Step

Run a read-only source-boundary inventory for `/srv/majeur` and write the result into the handoff package. Do not create the Git repository until the inventory has been reviewed.
