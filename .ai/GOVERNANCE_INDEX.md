---
Charter: v1.1
Role: canonical pointer to all governance artifacts
---

# Governance Index

Canonical pointer to every governance artifact in this repository. This
file is stable-name — links here should always be current. Legacy or
superseded documents are marked as such rather than removed.

## Charter

- `.ai/ENGINEERING_GOVERNANCE_CHARTER.md` — currently at v1.1 (amended by
  GOV-INIT-01).

## Charter §6 Baseline Slots

Read by every Full Bootstrap; Fast Path reads only `CURRENT_STATUS.md`.

- CURRENT_STATUS: `.ai/CURRENT_STATUS.md` — holds `LastVerifiedCommit`
  fingerprint.
- PROJECT_MAP: `.ai/PROJECT_MAP.md`
- DECISIONS: `.ai/DECISIONS.md`
- NEXT_ACTIONS: `.ai/NEXT_ACTIONS.md`
- SESSION_LOG: `.ai/SESSION_LOG.md`

## Governance Patches (dated)

- GOV-GIT-01 (2026-07-05, complete) — readiness audit:
  `.ai/GOV_GIT_READINESS_AUDIT_20260705.md`
- GOV-GIT-03 (2026-07-05, complete) — initial local Git init and first
  push: `.ai/GOV_GIT_03_INITIALIZATION_REPORT_20260705.md`
- GOV-GIT-06 (2026-07-05 draft, gate passed 2026-07-06) — post-migration
  validation baseline:
  `.ai/GOV_GIT_06_POST_MIGRATION_VALIDATION_AND_BASELINE.md`
- GOV-INIT-01 (2026-07-06, implementation): Charter §6 two-tier
  initialization amendment:
  `.ai/GOV_INIT_01_TWO_TIER_INITIALIZATION_20260706.md`
- GOV-GIT-07A (2026-07-06, implementation): baseline preserve + wrap:
  `.ai/GOV_GIT_07A_BASELINE_INDEX_20260706.md`

## Handoffs

- `.ai/HANDOFF_STORAGE_VOLUME_KONOMI_20260704.md` — Konomi storage volume
  handoff.

## Programme Documents (non-governance)

Preserved but grouped by topic. Governance work must not depend on these
without an explicit reference in a patch document.

Archive / storage:

- `.ai/ARCHIVE_MIGRATION_MASTER_PLAN.md`
- `.ai/ARCHIVE_RSYNC_MIRROR_PLAN.md`
- `.ai/ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`
- `.ai/ARCHIVE_STORAGE_ARCHITECTURE_SUMMARY_20260629.md`
- `.ai/ARCHIVE_DEPENDENCY_VALIDATION_STANDARD_v1_PROPOSED.md`

NAS operational:

- `.ai/NAS_M01_ARCHIVE_MEDIA_BACKFILL_20260704.md`
- `.ai/NAS_R01_ARCHIVE_ORIGIN_BOOT_PERSISTENCE_PLAN_20260705.md`
- `.ai/NAS_S01_ARCHIVE_ORIGIN_502_INCIDENT_20260705.md`
- `.ai/NAS_S01_ARCHIVE_SERVING_CUTOVER_20260704.md`

Phase 3B / 3C / 3D:

- `.ai/phase3b-planning-20260629/`
- `.ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md`
- `.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md`
- `.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md`
- `.ai/PHASE3D_G1_READINESS_AUDIT_20260703.md`
- `.ai/PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md`
- `.ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md`

## Repository Ground Truth

- Remote: `git@github.com:honoka056/zawarudo-board.git`
- Baseline branch: `main`
- Preservation refs: `origin/vps/master`, `origin/vps/wip`
- Integration record: `origin/integrate-vps`
- Existing tag: `phase3c1b-complete`

## Working Directories

- `/home/linne056/codex-test/projects/zawarudo-board` — primary
  workstation checkout.
- `/tmp/zawarudo-board-integrate` — secondary worktree used during
  GOV-GIT-05 merge; still exists.

## LastVerifiedCommit Location

Front-matter of `.ai/CURRENT_STATUS.md`. Fast Path readers consult that
value; see Charter §6.1 and `GOV_INIT_01_TWO_TIER_INITIALIZATION_20260706.md`
for the check procedure.
