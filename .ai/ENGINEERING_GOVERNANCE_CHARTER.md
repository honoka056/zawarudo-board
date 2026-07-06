# Engineering Governance Charter

Version 1.1
A Living Governance Standard

Status: GOVERNANCE CHARTER v1.1
Original Draft Date: 2026-07-05 (v1.0, not committed to the governance repository)
Effective Date: 2026-07-06 (v1.1, first committed)
Amendment: GOV-INIT-01 introduces two-tier session initialization.
Scope: Zawarudo Board repository governance and all attached operational
artifacts.

## 1. Purpose

This charter defines the top-level governance rules for the Zawarudo Board
project.

Its purpose is to ensure that engineering work is:

- traceable
- reviewable
- recoverable
- auditable
- version-controlled

This charter applies to governance artifacts, operational runbooks, architecture
notes, incident records, staging materials, and the decision trail that supports
production work.

It does not replace operational procedures. It defines the governance framework
those procedures must follow.

## 2. Engineering Governance Principles

The project follows these principles:

1. GitHub is the Engineering Governance Source of Truth.
2. Governance precedes production.
3. Every production change requires evidence, rollback, and verification.
4. History is never rewritten.
5. Incidents become governance knowledge.
6. Review precedes production.
7. Governance artifacts are version-controlled.
8. Evidence must remain accessible after the work is complete.
9. Unclear changes are not promoted to production.
10. Operational discipline is part of engineering quality.
11. Governance evolves through practice.

## 3. Host Roles

### GitHub

GitHub is the canonical governance repository.

Responsibilities:

- store the authoritative history
- preserve reviewed changes
- host governance branches and tags
- expose branch and commit lineage for audit
- act as the baseline for future comparisons

### VPS

The VPS is the active operational environment and historical source of local
work.

Responsibilities:

- host current working state until migration or cutover is complete
- preserve local operational evidence
- maintain continuity for existing production-facing work
- keep uncommitted work visible until it is intentionally captured

### NAS

The NAS is the storage and serving destination for designated operational data.

Responsibilities:

- host mirrored or migrated storage where approved
- preserve archive-serving and media-serving data
- support persistence-oriented operational workloads
- provide evidence for storage and serving cutovers

### Future Workstations

Future workstations are approved operator environments that may participate in
governance work.

Responsibilities:

- read governance state before acting
- use the repository as the coordination layer
- avoid ad hoc local-only decisions
- follow the same review and evidence rules as current hosts

## 4. Repository Roles

### `.ai/`

Primary governance and decision area.

Use for:

- status reports
- audits
- decisions
- handoffs
- plans
- review notes
- incident writeups
- governance charters

### `staging/`

Operational staging and verification area.

Use for:

- deployment rehearsal materials
- rollback scripts
- verification scripts
- temporary cutover packages
- evidence captured during preparation or validation

### `runbooks/`

Operational instruction area for repeatable procedures.

Use for:

- step-by-step operator workflows
- maintenance procedures
- validation procedures
- recovery procedures

### `architecture/`

Design and system-definition area.

Use for:

- architecture reviews
- design decisions
- interface definitions
- migration plans
- structural analysis

### `scripts/`

Automation and helper execution area.

Use for:

- repeatable shell scripts
- validation helpers
- migration helpers
- operational tooling

## 5. Branch Lifecycle Policy

The repository uses branches as governance state, not as throwaway copies.

### `main`

The formal governance baseline.

Rules:

- contains reviewed and verified governance history
- receives only approved changes
- acts as the source for future validation

### `feature/*`

For isolated implementation or drafting work.

Rules:

- used for bounded work that is not yet governance-approved
- must still preserve evidence and review context
- must not bypass review requirements

### `review/*`

For review-ready work under formal inspection.

Rules:

- used when work is ready for reviewer evaluation
- must remain stable during review
- should not absorb unrelated changes

### `incident/*`

For incident analysis, mitigation, and evidence capture.

Rules:

- used to preserve incident context
- must retain rollback and verification evidence
- must not rewrite the incident record

### `archive/*`

For historical preservation and frozen baselines.

Rules:

- used for immutable or near-immutable historical state
- should not be repurposed for active implementation
- must preserve provenance

## 6. Agent Governance Rules

All agents, including Codex, Claude, ChatGPT, and future models, must follow
the same governance entry and exit rules.

### 6.1 Two-Tier Session Initialization

An agent starting a session must first determine whether the Fast Path is
available or whether a Full Bootstrap is required. GOV-INIT-01 records the
rationale and the exact decision procedure.

#### Fast Path

Fast Path applies only when all of the following hold:

1. The working tree is clean: no modified files and no untracked files.
2. HEAD is on a branch with a tracked upstream and is not detached.
3. After `git fetch`, the current branch is not behind its upstream.
4. `.ai/CURRENT_STATUS.md` carries a `LastVerifiedCommit` fingerprint whose
   value matches either the current `HEAD` SHA or its immediate parent
   `HEAD^`.
5. No `incident/*` branch is open on this machine.

Fast Path actions:

- run `git fetch --prune`
- read `.ai/CURRENT_STATUS.md`
- report current phase, gate, and next recommended action
- begin work

Target time: under one minute.

#### Full Bootstrap

Full Bootstrap runs whenever any Fast Path condition fails, and additionally
when any of the following triggers apply:

- new machine or new operator
- recovery from data loss, host failure, or repository re-clone
- prior session ended in incident, aborted state, or unresolved gate
- a reviewer has just passed a gate and the follow-up session must verify it
- merge, release, tag, or branch cutover has just occurred
- detected inconsistency between local, remote, or preserved evidence
- the operator or reviewer explicitly requests it

Full Bootstrap actions (this is the pre-v1.1 default flow):

Before starting work, the agent reads the current governance state, at minimum:

- `ENGINEERING_GOVERNANCE_CHARTER.md`
- `CURRENT_STATUS`
- `PROJECT_MAP`
- `DECISIONS`
- `NEXT_ACTIONS`
- `SESSION_LOG`
- the relevant `HANDOFF` documents

If the work concerns migration, incident response, or a live operational change,
the agent must also read the relevant audit or validation documents before
acting.

### 6.2 In-Session Rules

During work, the agent must:

- preserve evidence
- avoid unauthorized production changes
- keep the governance record aligned with what was actually done
- stop and escalate when the scope changes materially

### 6.3 Post-Session Rules

After work is completed, the agent must update the appropriate governance
artifacts so the repository remains the durable memory of the project.

When a reviewer passes a gate, the reviewer or the gate-implementing agent
must update `.ai/CURRENT_STATUS.md` so that `LastVerifiedCommit` reflects the
state that has just been verified. This keeps the Fast Path viable for the
next session.

Governance belongs to the repository, not to any single model.

## 7. Governance Release Policy

Important governance milestones are released with Git tags.

Rules:

- create a tag when a governance baseline is materially complete
- tag names should use the `vYYYY.MM.DD` pattern unless a reviewed exception
  exists
- tags mark a reference point for future audits, rollback comparisons, and
  release history

Example:

- `v2026.07.05`

## 8. Review & Approval Policy

The required governance flow is:

Audit

Review

Approval

Implementation

Verification

Evidence Preservation

Rules:

- audit comes before implementation
- reviewer decision comes before approval
- approval comes before implementation
- implementation must be verified
- evidence must be preserved after verification

This sequence may not be skipped for production-facing work.

## 9. Future Evolution

This charter is currently at Governance v1.1.

It may be revised as the project grows, but major changes must themselves be
reviewed as governance decisions.

Rules for future revisions:

- changes to this charter must be documented
- major governance revisions require Reviewer Decision
- the repository history must retain the evolution of the charter
- superseded versions must remain accessible for audit

The charter may evolve, but the governance standard must remain explicit,
reviewed, and versioned.

### Amendment History

- v1.0 (2026-07-05): drafted; never committed to the governance repository.
- v1.1 (2026-07-06): first committed version; introduces two-tier session
  initialization in §6 (see `GOV_INIT_01_TWO_TIER_INITIALIZATION_20260706.md`).

## 10. Governance Evolves Through Practice

Engineering governance is derived from practical engineering experience.

The charter is not immutable. It evolves through validated engineering
practice, review, incident analysis, and production experience.

Every major governance evolution must preserve traceability, review history,
and documented rationale.
