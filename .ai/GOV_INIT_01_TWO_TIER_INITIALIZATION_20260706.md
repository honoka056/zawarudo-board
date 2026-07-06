# GOV-INIT-01 Two-Tier Session Initialization

Status: IMPLEMENTATION
Date: 2026-07-06
Patch: GOV-INIT-01
Charter Version Effect: v1.0 (draft, uncommitted) -> v1.1 (first committed)

## 1. Purpose

Amend Charter §6 to introduce a Fast Path and a Full Bootstrap for agent
session initialization. Preserve the goal of Charter §6 (agents start with
governance context) while reducing the ordinary-case cost from tens of
minutes to under one minute.

## 2. Motivation

The pre-amendment §6 required every session to read at least six baseline
documents before doing any engineering work. In practice this makes routine
work operationally expensive and creates a temptation to bypass governance
in favor of ad-hoc local editing. GOV-INIT-01 targets the cost, not the
principle: GitHub remains the Engineering Governance Source of Truth
(Charter §2 rule 1); what changes is the shape of the entry contract.

## 3. Design

### 3.1 Fast Path

All of the following must hold. If any fails, escalate to Full Bootstrap.

1. Working tree clean: no modified files and no untracked files.
2. HEAD is on a branch that has a tracked upstream and is not detached.
3. After `git fetch`, the current branch is not behind its upstream.
4. `LastVerifiedCommit` in `.ai/CURRENT_STATUS.md` matches either
   `git rev-parse HEAD` or `git rev-parse HEAD^` (the "HEAD^ tolerance",
   explained in §5).
5. No `incident/*` branch is open on this machine.

Fast Path actions:

- `git fetch --prune`
- read `.ai/CURRENT_STATUS.md`
- report phase, gate, and next recommended action
- begin work

Target time: under 60 seconds.

### 3.2 Full Bootstrap

Any Fast Path condition failing triggers Full Bootstrap. In addition, any of
the following triggers Full Bootstrap directly:

- new machine or new operator
- recovery from data loss, host failure, or repository re-clone
- prior session ended in incident, aborted state, or unresolved gate
- a reviewer has just passed a gate and the follow-up session must verify it
- merge, release, tag, or branch cutover has just occurred
- detected inconsistency between local, remote, or preserved evidence
- operator or reviewer explicit request

Full Bootstrap actions (the pre-amendment §6 flow):

- read `ENGINEERING_GOVERNANCE_CHARTER.md`
- read `CURRENT_STATUS`, `PROJECT_MAP`, `DECISIONS`, `NEXT_ACTIONS`,
  `SESSION_LOG`
- read the relevant `HANDOFF` documents
- read relevant audit or validation documents when applicable
- report state and await reviewer decision if a gate is pending

## 4. LastVerifiedCommit Field

Location: YAML front-matter of `.ai/CURRENT_STATUS.md`.

Semantic: the SHA of the last content-changing commit whose governance state
has been formally verified by a reviewer.

Update rule: whenever a reviewer passes a gate, the reviewer or the
gate-implementing agent adds a final commit that sets `LastVerifiedCommit`
to the SHA of the previous commit (the last content-changing commit that
was verified).

Companion fields (optional, informational):

- `LastVerifiedBy` — reviewer identifier or session marker.
- `LastVerifiedAt` — ISO date; informational, not used by the Fast Path
  check.

## 5. HEAD^ Tolerance Rationale

`LastVerifiedCommit` cannot refer to its own containing commit's SHA: a Git
commit cannot know its own SHA before it is created. The fingerprint-bump
commit therefore points to its parent. The Fast Path check accepts either
`HEAD == LVC` or `HEAD^ == LVC`, so a fingerprint-bump commit does not
trigger Full Bootstrap unnecessarily. Any commit landed after the
fingerprint bump breaks the tolerance and correctly triggers Full Bootstrap.

## 6. Known Caveat: Non-Fast-Forward Merges

The HEAD^ tolerance covers fast-forward merges cleanly. A non-fast-forward
merge creates a merge commit whose first parent is the previous main tip,
not the fingerprint-bump commit. In that case, on the next session, the
Fast Path check will read `HEAD` = merge commit, `HEAD^` = previous main
tip, and `LVC` = the fingerprint-bump target. If those do not align, Fast
Path fails and Full Bootstrap runs. This is a conservative default that
treats merge-commit transitions as verification-worthy events.

Two future refinements are available if operational experience justifies
them:

- Require gated PRs to fast-forward. Non-FF merges are not accepted at
  reviewer gate. Simple, matches the small-PR pattern this repository
  already uses.
- Extend the Fast Path check to walk backwards past merge commits when
  looking for the fingerprint. More permissive; adds complexity.

Current recommendation: prefer fast-forward merges for gated PRs. Document
the caveat here and revisit only if operational experience justifies the
change.

## 7. Bootstrap For This Amendment

This amendment lands on `feature/gov-init-01-and-07a` as two commits:

- Commit 1: this document plus Charter v1.1 plus GOV-GIT-06 status update.
- Commit 2: GOV-GIT-07A baseline wrap; sets `LastVerifiedCommit` in
  `.ai/CURRENT_STATUS.md` to the SHA of Commit 1.

After merge to `main`:

- `HEAD` = Commit 2 SHA.
- `HEAD^` = Commit 1 SHA = `LastVerifiedCommit`.
- Fast Path HEAD^ tolerance holds; next session may attempt Fast Path.

## 8. Rollback

If this amendment must be reverted:

- Revert the Charter v1.1 file to the v1.0 draft (see the amendment history
  section at the end of the Charter file).
- Remove the `LastVerifiedCommit` field from `.ai/CURRENT_STATUS.md`.
- Retain this document as a historical record of the attempted amendment.
- No cross-host state changes; no operational rollback required.

## 9. Verification

- Charter §6 has been rewritten to describe Fast Path and Full Bootstrap.
- Charter §9 records the v1.0 → v1.1 amendment.
- This document names the exact conditions, actions, and caveats.
- `.ai/CURRENT_STATUS.md` carries the `LastVerifiedCommit` field with a real
  SHA (set by GOV-GIT-07A).

## 10. Next

- Reviewer merges the feature branch into `main`.
- After merge, a fresh session on this workstation should be able to
  proceed on Fast Path.
- Then proceed with GOV-GIT-07B: NAS + VPS pull verification of the
  baseline.
