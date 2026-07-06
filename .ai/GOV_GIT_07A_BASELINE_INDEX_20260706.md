# GOV-GIT-07A Baseline Governance Index

Status: IMPLEMENTATION
Date: 2026-07-06
Patch: GOV-GIT-07A
Scope: preserve the five existing Charter §6 baseline files, add a small
Charter §6 status block to the top of each, add YAML front-matter, set the
`LastVerifiedCommit` fingerprint on `.ai/CURRENT_STATUS.md`, and introduce
`.ai/GOVERNANCE_INDEX.md` as the canonical pointer file.

## 1. Authorization

Reviewer authorized on 2026-07-06 in the current session:

- Complete GOV-GIT-06 Reviewer Gate.
- Introduce GOV-INIT-01 (Charter §6 two-tier initialization; Charter v1.1).
- Execute this patch, GOV-GIT-07A.
- Then proceed to NAS + VPS sync verification (GOV-GIT-07B, separate
  future patch).

## 2. Motivation

Charter §6 names five baseline files. `origin/main` already contains them,
but as legacy project-side documents predating Charter v1.0. Rewriting
their historical content would destroy engineering context that has
independent value.

This patch does not rewrite historical content. It adds:

- A YAML front-matter status header at the top of each of the five files.
- A short `§6 Snapshot` section immediately after each file's heading.
- The `LastVerifiedCommit` fingerprint field in `.ai/CURRENT_STATUS.md`
  (exercising the mechanism introduced by GOV-INIT-01).
- A new `.ai/GOVERNANCE_INDEX.md` as the canonical pointer to all
  governance artifacts.

Historical content is preserved verbatim beneath each snapshot section
and clearly marked as legacy.

## 3. Scope

Modified files:

- `.ai/CURRENT_STATUS.md` — YAML front-matter with `LastVerifiedCommit`
  set to the SHA of Commit 1 of this feature branch; `§6 Snapshot`
  section; historical content preserved below.
- `.ai/PROJECT_MAP.md` — lighter YAML front-matter; `§6 Snapshot`
  section; historical content preserved.
- `.ai/DECISIONS.md` — lighter YAML front-matter; `§6 Snapshot`
  section with three new dated decision entries appended (GOV-GIT-06
  gate passed, GOV-INIT-01, GOV-GIT-07A); historical content preserved.
- `.ai/NEXT_ACTIONS.md` — lighter YAML front-matter; `§6 Snapshot`
  section with immediate / near-term / deferred queues; historical
  content preserved.
- `.ai/SESSION_LOG.md` — lighter YAML front-matter; `§6 Snapshot`
  section with the current session entry appended; historical content
  preserved.

Added files:

- `.ai/GOVERNANCE_INDEX.md` — canonical pointer to Charter, §6 slot
  files, patches, handoffs, and programme documents.
- `.ai/GOV_GIT_07A_BASELINE_INDEX_20260706.md` — this document.

Not touched:

- The historical body content of any of the five baseline files (only
  headers and appended sections).
- Any other `.ai/` document.
- `staging/` tree beyond the earlier one-off duplicate-content cleanup
  (recorded in `SESSION_LOG.md`).
- Production, runtime, Docker, Nginx, NAS, VPS, database schema, or any
  archive/media content.
- `.gitignore`.
- Branch protection or remote configuration.

## 4. LastVerifiedCommit Bootstrap

This patch lands as two commits on `feature/gov-init-01-and-07a`:

- Commit 1 — Charter v1.1 + GOV-GIT-06 gate passed + GOV-INIT-01
  amendment document. SHA `9355813e6909bb46eefff8d7cfb4d07c84b5e69f`.
- Commit 2 — this patch (GOV-GIT-07A) plus its supporting file edits.

Commit 2 sets `LastVerifiedCommit = <Commit 1 SHA>` in
`.ai/CURRENT_STATUS.md`. Post-merge to `main`:

- `HEAD` = Commit 2 SHA
- `HEAD^` = Commit 1 SHA = `LastVerifiedCommit`

The Fast Path `HEAD^` tolerance (Charter §6.1 rule 4) therefore accepts
this state, and a fresh session on this workstation should be able to
attempt Fast Path if all other Fast Path conditions hold.

## 5. Verification

- Each of the five baseline files opens with YAML front-matter and a
  `§6 Snapshot` section immediately after the first heading.
- Only `.ai/CURRENT_STATUS.md` carries the `LastVerifiedCommit` field;
  Fast Path readers consult that file only.
- `.ai/GOVERNANCE_INDEX.md` links to real files under `.ai/`.
- The diff against `origin/main` contains only additions under `.ai/`;
  no file outside `.ai/` is modified.

## 6. Rollback

If this patch must be reverted:

- Revert Commit 2. Commit 1 (Charter v1.1 + GOV-INIT-01) remains valid
  independently.
- The five baseline files return to their pre-patch content on
  `origin/main`.
- `.ai/GOVERNANCE_INDEX.md` and this document are removed.
- No cross-host state was changed; no operational rollback required.

If Charter v1.1 must also be reverted, revert Commit 1 as well; the
project returns to the pre-Charter state on `origin/main` (`5b51b66`).

## 7. Next

- Reviewer merges the feature branch into `main` (preferably
  fast-forward per GOV-INIT-01 §6 recommendation).
- After merge, verify Fast Path succeeds on a fresh session on this
  workstation.
- Open GOV-GIT-07B: NAS + VPS pull verification of the baseline.

Await Reviewer Gate.
