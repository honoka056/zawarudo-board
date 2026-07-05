# GOV-GIT-01 Git Governance Readiness Audit

Status: READ-ONLY AUDIT - AWAITING REVIEWER GATE
Date: 2026-07-05
Patch: GOV-GIT-01
Scope: evaluate whether current governance material is suitable for Git
version control.

## 1. Authorization And Boundary

Reviewer authorized:

```text
START GOV-GIT-01 Git 治理導入可行性審查
```

Current Active Patch:

```text
GOV-GIT-01
```

Allowed in this session:

```text
read-only local repository checks
read-only directory inventory
read-only file type inventory
documentation report under .ai
```

Not performed:

```text
git init
git config write
remote add/change
GitHub repository creation
SSH key creation
SSH key inspection
git push
git pull
production change
NAS change
VPS change
```

## 2. Commands Run

Commands were read-only:

```bash
git rev-parse --show-toplevel
git status --short --branch
git remote -v
git config --get-regexp '^remote\..*\.url$|^user\.|^core\.sshCommand$'
find projects/zawarudo-board -maxdepth 3 -type d | sort
rg --files projects/zawarudo-board
find projects/zawarudo-board -maxdepth 4 -type f ...
```

No SSH authentication test was performed because the audit explicitly forbids
SSH key work. The report therefore does not claim SSH verification is complete.

## 3. Current State Analysis

### 3.1 Is The Current Project A Git Repository?

Result:

```text
No.
```

Observed from `/home/linne056/codex-test`:

```text
fatal: not a git repository (or any of the parent directories): .git
```

Observed from `/home/linne056/codex-test/projects/zawarudo-board`:

```text
fatal: not a git repository (or any of the parent directories): .git
```

Interpretation:

```text
Neither the workspace root nor projects/zawarudo-board is currently initialized
as a Git repository.
```

### 3.2 Current Git Status

Because the directory is not a Git repository, `git status` cannot report a
branch or tracked/untracked changes.

Observed:

```text
fatal: not a git repository (or any of the parent directories): .git
```

Effective status:

```text
Git status: NOT AVAILABLE
Tracking state: NONE
Current branch: NONE
Current index: NONE
```

### 3.3 Current Remotes

Because the directory is not a Git repository, no Git remote is configured for
this project.

Observed:

```text
fatal: not a git repository (or any of the parent directories): .git
```

Effective remote status:

```text
origin: absent
other remotes: absent
```

### 3.4 SSH Verification Status

SSH verification is not complete from this audit.

Reason:

```text
The task forbids SSH key work. This audit did not inspect private keys, create
keys, edit SSH config, or run a GitHub SSH authentication probe.
```

Conclusion:

```text
GitHub SSH readiness: UNKNOWN
```

### 3.5 Current Governance Material Inventory

Current top-level governance directories under `projects/zawarudo-board`:

```text
.ai/
staging/
```

Not currently present at top level:

```text
runbooks/
architecture/
scripts/
```

Observed file type distribution:

```text
26 .md
19 .sh
3 .tsv
1 .before
1 .after
```

Notable existing content classes:

```text
.ai/*.md                                governance, architecture, audits, plans
.ai/phase3b-planning-*/                 planning manifests and reports
staging/*/PACKAGE_README.md             operational package docs
staging/*/OBSERVATION_CHECKLIST.md      runbook/checklist material
staging/*/CTS_VERIFICATION_RUNBOOK.md   verification runbooks
staging/**/*.sh                         prepared operator scripts
staging/**/*.tsv                        batch manifests
staging/nas-s01-*/majeur.zawarudo.*     reviewed nginx config snapshots
```

Filename-level sensitive pattern scan found only:

```text
projects/zawarudo-board/.ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md
```

This is a governance document about secret placement, not itself evidence that
secrets are committed. Content-level secret scanning was not performed in this
audit to avoid displaying accidental secrets. A later gated step should use a
secret scanner that reports file/path/rule without printing secret values.

## 4. Risk Analysis

### 4.1 Risks If Git Is Not Introduced

```text
No immutable change history for governance decisions.
No easy diff between plan revisions.
No reliable branch/PR review workflow for dangerous operational scripts.
No clean way to sync .ai/staging/runbooks across VPS, NAS, and workstations.
Manual copies can diverge silently.
Incident follow-up can overwrite earlier evidence unless discipline is perfect.
```

### 4.2 Risks If Git Is Introduced Carelessly

```text
Secrets or credentials could be committed accidentally.
Production config snapshots may contain host-specific sensitive values.
Runtime logs, media, caches, or large files could bloat the repository.
Operators may mistake repository scripts for authorized production rollout.
Multiple hosts can create conflicting edits without a branch policy.
A private personal repo can become a single-account availability risk.
```

### 4.3 Sensitive Material Risk

Material that must be excluded:

```text
production secrets
private keys
credentials
.env and environment dumps
FTP/SFTP passwords
tokens
complete connection strings containing credentials
runtime logs
media files
cache directories
database dumps
host-local backups
```

Governance documents may reference secret paths or redacted descriptors, but
must not contain secret values.

### 4.4 Operational Safety Risk

The repository should clearly distinguish:

```text
planning documents
staging artifacts
operator scripts
production-installed state
evidence collected after execution
```

Scripts in Git must not imply authorization to run. Each state-changing script
should carry:

```text
execution host
requires sudo or not
modifies production or not
rollback path
required reviewer gate
```

## 5. HTTPS vs SSH Recommendation

Recommendation:

```text
Use HTTPS for initial GitHub access.
Consider SSH later only after a separate SSH key governance patch.
```

Reason:

```text
This project already has strict secret-handling concerns. HTTPS with GitHub
credential manager or short-lived token handling can be introduced without
creating host-level SSH deploy keys during the first Git governance step.
HTTPS is easier to audit because no persistent host private key is required as
part of initial repository setup.
```

When SSH becomes appropriate:

```text
Use SSH only after a separate reviewer gate defines:
- key owner
- key path
- passphrase policy
- host scope
- revocation procedure
- whether deploy key or user key is allowed
- which hosts may hold the key
```

SSH may be preferable later for automated NAS/VPS read-only sync if a dedicated
deploy key with least privilege is approved.

## 6. Recommended Directories To Track

Recommended to include immediately:

```text
.ai/
staging/
```

Recommended to create and include in a later gated patch:

```text
runbooks/
architecture/
scripts/
```

Rationale:

```text
.ai contains the governance source of truth, phase records, audits, and plans.
staging contains reviewed operational packages and rollback/verification scripts.
runbooks should hold stable operator procedures promoted out of staging.
architecture should hold durable diagrams and architecture decisions.
scripts should hold reusable non-secret helper scripts and validators.
```

Recommended to exclude:

```text
production secrets
private keys
credentials
.env
runtime logs
media
cache
database files
temporary downloads
generated evidence with secrets
host-local backup files
```

## 7. Repository Structure Recommendation

Recommended repository root:

```text
zawarudo-governance/
```

Recommended structure:

```text
README.md
.gitignore
.gitattributes
.ai/
  active/
  archive/
  decisions/
  incidents/
  phases/
architecture/
  archive-serving/
  storage-migration/
runbooks/
  archive-origin/
  konomi/
  volume-migration/
staging/
  archive-origin-phase3b-20260629/
  archive-origin-phase3b-20260630/
  nas-s01-20260704/
scripts/
  audit/
  verify/
  validators/
templates/
  evidence/
  decision-records/
```

Migration note:

```text
The existing .ai filenames are already valuable historical records. Do not
rename them in the first Git introduction patch. Add structure gradually after
the initial import is stable.
```

## 8. .gitignore Recommendation

Recommended initial `.gitignore`:

```gitignore
# Secrets and credentials
.env
.env.*
*.pem
*.key
*.p12
*.pfx
*.crt
*.csr
id_rsa
id_ed25519
known_hosts
*secret*
*credentials*
*credential*
*password*
*token*

# Runtime logs and evidence dumps that may contain sensitive data
*.log
logs/
log/
*.out
*.err
journal/

# Media and large runtime artifacts
*.jpg
*.jpeg
*.png
*.gif
*.webp
*.mp4
*.webm
*.mov
*.zip
*.tar
*.tar.gz
*.tgz
*.7z

# Databases and dumps
*.db
*.sqlite
*.sqlite3
*.sql
*.dump

# Runtime/cache/temp
cache/
.cache/
tmp/
temp/
*.tmp
*.swp
*.swo

# Host-local backups
*.bak
*.backup
*.orig
*.old
```

Important caveat:

```text
The broad *secret* ignore rule would ignore governance documents whose filename
contains "SECRET", such as PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md.
If the project wants to keep such docs tracked, use a narrower pattern or add
explicit unignore rules.
```

Alternative safer rule:

```gitignore
# Avoid broad document exclusions; prefer scanner enforcement.
secrets/
credentials/
private/
*.pem
*.key
.env
.env.*
```

Recommended final approach:

```text
Use narrow .gitignore patterns plus a secret scanner in pre-commit/CI.
Do not rely on filename ignore patterns alone for secret safety.
```

## 9. Synchronization Flow Recommendation

### 9.1 Baseline Flow

Recommended model:

```text
GitHub private repository is the source of truth.
VPS, NAS, and workstations are working copies.
Changes move through branch -> review -> merge -> pull/fetch on hosts.
```

### 9.2 VPS Workflow

Recommended:

```text
VPS may create governance docs and staging artifacts.
VPS commits to a feature branch.
No production rollout is implied by merge.
Production changes still require separate reviewer gate.
```

### 9.3 NAS Workflow

Recommended:

```text
NAS should normally be read-only consumer of approved runbooks/scripts.
NAS should not be the primary editing environment unless necessary.
NAS local runtime output should not be committed directly.
```

### 9.4 Other Workstations

Recommended:

```text
Use branches for edits.
Use pull requests for review.
Use protected main branch.
Use signed or at least attributable commits if feasible.
```

### 9.5 Evidence Handling

Recommended:

```text
Small redacted evidence summaries can be committed.
Large logs, raw runtime dumps, and sensitive outputs should stay outside Git.
Evidence packages that must be immutable can be versioned as redacted Markdown
or stored as release artifacts after secret review.
```

## 10. Governance Mode Comparison

### 10.1 Option A: VPS As Primary Maintainer

Pros:

```text
Matches current workflow where many plans originate on VPS.
Low setup complexity.
Easy to keep staging scripts near the operational environment.
Works even before GitHub access is finalized.
```

Cons:

```text
VPS remains a single operational source of truth.
Host failure or disk migration can threaten governance history.
NAS/workstation sync remains ad hoc unless remotes are added later.
Review workflow is weaker without GitHub PRs.
Harder to separate production host state from governance source.
```

Assessment:

```text
Good as a transitional bootstrap only.
Not recommended as the long-term governance model.
```

### 10.2 Option B: GitHub As Single Source Of Truth

Pros:

```text
Clear central history and backup.
Branch and pull request review support.
Works across VPS, NAS, and future workstations.
Easier to protect main branch and review operational scripts.
Reduces risk that production host filesystem becomes the only record.
```

Cons:

```text
Requires GitHub access governance.
Requires secret scanning and private repository discipline.
Requires clear policy for which hosts can push.
Requires network access to sync.
```

Assessment:

```text
Best long-term fit for this project.
```

### 10.3 Recommendation

Recommended mode:

```text
Option B: GitHub as the source of truth.
```

Recommended transition:

```text
1. Create a private GitHub repository.
2. Import the current governance tree.
3. Protect main.
4. Use VPS as a normal working copy, not the source of truth.
5. Treat NAS as read-only consumer unless a specific operator workflow needs
   write access.
```

## 11. GitHub Account And Repository Recommendation

### 11.1 Existing GitHub Account

Recommendation:

```text
Use the existing GitHub account if it is controlled by the project operator and
has acceptable 2FA/recovery hygiene.
```

Reason:

```text
Creating a special account adds credential lifecycle overhead. A normal user
account with 2FA and private repository access is sufficient for a small
governance repository.
```

### 11.2 New Repository

Recommendation:

```text
Create a new private repository.
```

Suggested name:

```text
zawarudo-governance
```

Reason:

```text
This material is governance, runbooks, staging scripts, and architecture. It
should not be mixed with production application source unless the production
codebase is intentionally brought under the same repository later.
```

### 11.3 GitHub Organization

Recommendation:

```text
Optional, not required for first adoption.
```

Create an organization if:

```text
multiple maintainers need role separation
the project needs shared ownership independent of one personal account
separate repos will exist for app source, governance, infrastructure, and docs
```

Otherwise:

```text
a private repo under the existing operator account is acceptable for first
adoption.
```

### 11.4 Dedicated GitHub Account

Recommendation:

```text
Do not create a dedicated GitHub user account for this repository.
```

Reason:

```text
Dedicated user accounts often become shared credentials, which is worse for
auditability. Use a real user account for human commits. If automation is
needed later, use deploy keys, GitHub Apps, or fine-scoped tokens under a
separate reviewed credential policy.
```

## 12. Recommended Patch Plan

### GOV-GIT-02 Repository Boundary And Ignore Spec

Goal:

```text
Freeze repository root, initial directory inclusion list, .gitignore, and
secret-scanning policy.
```

Output:

```text
Git import specification only.
No git init yet unless separately authorized.
```

### GOV-GIT-03 Initial Local Git Init

Goal:

```text
Initialize local Git repository and commit governance material.
```

Allowed only after reviewer gate:

```text
git init
git add reviewed paths
git commit
```

Forbidden:

```text
remote add
push
GitHub setup
SSH key creation
```

### GOV-GIT-04 GitHub Repository Creation Plan

Goal:

```text
Choose existing account vs organization, repository name, visibility, branch
protection, and access policy.
```

### GOV-GIT-05 Remote Setup And First Push

Goal:

```text
Add HTTPS remote and push initial repository after GitHub repo exists.
```

Recommended access:

```text
HTTPS first.
SSH later only after SSH key governance.
```

### GOV-GIT-06 Host Sync Policy

Goal:

```text
Define VPS/NAS/workstation clone locations, read/write permissions, pull/fetch
workflow, and emergency offline procedure.
```

### GOV-GIT-07 Secret Scanner And CI

Goal:

```text
Add secret scanner and lightweight checks for shell syntax, Markdown links,
and forbidden file types.
```

## 13. Final Recommendation

This governance tree is suitable for Git, with caution.

Recommended path:

```text
Use a new private GitHub repository as source of truth.
Import .ai/ and staging/ first.
Add runbooks/, architecture/, and scripts/ as stable top-level directories in a
later organizing patch.
Use HTTPS for initial GitHub access.
Do not create a dedicated GitHub account.
Consider a GitHub Organization later only if multi-maintainer ownership or
repo separation becomes necessary.
```

Current verdict:

```text
GOV-GIT-01 READ-ONLY AUDIT: COMPLETE
Implementation: NOT STARTED
Repository creation: NOT STARTED
GitHub setup: NOT STARTED
Remote setup: NOT STARTED
SSH verification: NOT PERFORMED
Await Reviewer Gate.
```
