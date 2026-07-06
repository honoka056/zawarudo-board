---
Charter: v1.1
Slot: PROJECT_MAP (Charter §6)
---

# Project Map

## §6 Snapshot (2026-07-06)

Governance layout after GOV-INIT-01 and GOV-GIT-07A:

- **Charter**: `.ai/ENGINEERING_GOVERNANCE_CHARTER.md` (v1.1).
- **Charter §6 baseline slots**: `.ai/CURRENT_STATUS.md`,
  `.ai/PROJECT_MAP.md` (this file), `.ai/DECISIONS.md`,
  `.ai/NEXT_ACTIONS.md`, `.ai/SESSION_LOG.md`.
- **Canonical index**: `.ai/GOVERNANCE_INDEX.md` — pointer file naming
  every §6 slot, patch document, handoff, and programme record.
- **Governance patches**: `GOV_GIT_*.md`, `GOV_INIT_*.md` under `.ai/`.
- **Programme documents** (non-governance but referenced by governance):
  `PHASE3*`, `ARCHIVE_*`, `NAS_*`, `HANDOFF_*` under `.ai/`.

Repository ground truth:

- Remote: `git@github.com:honoka056/zawarudo-board.git`
- Baseline branch: `main`
- Preservation refs: `origin/vps/master`, `origin/vps/wip`
- Integration record: `origin/integrate-vps`
- Working directories on this workstation:
  `/home/linne056/codex-test/projects/zawarudo-board` (primary),
  `/tmp/zawarudo-board-integrate` (secondary worktree used during
  GOV-GIT-05 merge; still checked out at `integrate-vps`).

Material below this section is legacy planning-era content from the
pre-Charter handoff package. It remains valid as historical context and
as the current inventory of programme documents, but §6 slot semantics
are governed by the snapshot above.

## Handoff Package

`~/codex-test/projects/zawarudo-board/.ai/`

Required files:

- `PROJECT_OVERVIEW.md`: high-level purpose, project lines, and safety rules.
- `CURRENT_STATUS.md`: current observed state and API findings.
- `PROJECT_MAP.md`: map of handoff files and source-system paths.
- `DECISIONS.md`: decisions already made.
- `OPEN_QUESTIONS.md`: unresolved questions and audit targets.
- `NEXT_ACTIONS.md`: recommended next steps.
- `SESSION_LOG.md`: chronological work log.
- `PIXMICAT_LONG_TERM_BLUEPRINT.md` (repo root `~/codex-test/`): top-level engineering blueprint and living document; defines long-term objectives A–H. Major decisions must update `PROJECT_VISION.md`, `TECHNICAL_DEBT.md`, `ROADMAP.md`, `DECISIONS.md`.
- `PROJECT_VISION.md`: modernization-charter deliverable — long-term goals, principles, architecture/UX/moderation philosophy (OUTLINE).
- `TECHNICAL_DEBT.md`: modernization-charter deliverable — debt register D1–D15 ranked by Severity/Complexity/Risk/Effort (OUTLINE).
- `ROADMAP.md`: modernization-charter deliverable — phased roadmap (Phase 1–4) mapped to the debt register (OUTLINE).
- `PROJECT_HEALTH_REPORT.md`: overall health assessment + priority review (no new planning). Estimates modernization progress (~22% implementation / ~65% planning), flags remaining risks against D1–D15, reviews whether the existing P0–P3 ordering is reasonable, and re-sequences the next-year items (key deltas: pull D8 forward, demote P0-3, set a deadline for the API-schema decision). Recommendations only; existing plans unchanged pending approval.
- `ENGINEERING_PLAN.md`: Pixmicat Modernization Engineering Plan v1 — tactical 6–12 month execution plan sitting between `PROJECT_VISION.md` and `ROADMAP.md`; covers priorities P0–P3, dependency graph, Next-90-Days plan, deferred work, success metrics, and Now/Next/Later/Future execution order. References (does not duplicate) vision/debt/handoff.
- `BAZUKACHAN_NOTES.md`: notes specific to Zawarudo Board / Bazukachan.
- `PIXMICAT_NOTES.md`: notes specific to Pixmicat!-PIO / Konomi.
- `KONOMI_HOMEPAGE_TOMARI_GURUGURU_ANALYSIS.md`: read-only analysis of `/var/www/konomi` homepage structure and Tomari Guruguru integration options.
- `TOMARI_CHARACTER_REQUIREMENTS.md`: requirements for replacing Tomari assets with an original site mascot character.
- `STORAGE_MIGRATION_AUDIT.md`: read-only VPS storage audit for `/` and `/mnt/debian3`, including active references and migration candidates.
- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`: read-only assessment of moving `/srv/majeur/virtuelles/archive/src` to a home Debian 13 NAS using `rsync`, nginx proxy/redirect, or archive logic changes.
- `ARCHIVE_RSYNC_MIRROR_PLAN.md`: read-only implementation plan for mirroring `/mnt/debian3/virtuelles/archive/src` to a home Debian 13 NAS with `rsync`.
- `NAS_INFRASTRUCTURE_ASSESSMENT.md`: read-only NAS infrastructure assessment covering archive mirror/origin/proxy/R2 suitability, storage capacity, bandwidth requirements, and risks.
- `ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`: read-only option comparison for replacing Linode Block Storage archive media with NAS mirror, NAS origin through nginx proxy, Cloudflare R2, or NAS+R2 hybrid architecture.
- `ARCHIVE_STORAGE_ARCHITECTURE_SUMMARY_20260629.md`: final Phase 2C archive storage architecture summary; documents VPS local-first + NAS fallback, rollback, completed verification, and Phase 3 backlog.
- `ARCHIVE_DEPENDENCY_VALIDATION_STANDARD_v1_PROPOSED.md`: ADVS v1.0 Proposed governance standard for archive serving dependency changes. Status `Proposed`; Technical Review `PASS`; Document Review `PASS`; Draft -> Proposed `COMPLETE`; Approved `DEFERRED` pending Phase 3C reference implementation operational validation.
- `PHASE3C1_EXECUTION_APPROVAL_GATE.md`: Phase 3C-1 Volume Dependency Test execution approval gate package. Status `CONDITIONAL_GO`; defines objective, scope, preconditions, configuration fingerprint checklist, operator procedure, verification plan, latency/repeated request requirements, revised rollback plan `P3C1-ROLLBACK-v2`, freeze plan, and approval boundary.
- `PHASE3C1_EVIDENCE_PACKAGE_TEMPLATE.md`: ADVS-aligned Phase 3C-1 evidence package template. Status `TEMPLATE`; defines immutable evidence structure for HTTP/SHA256/Range/cache-busting/latency/repeated request/log/freeze/sign-off evidence.
- `PHASE3C1_EVIDENCE_PACKAGE_v1_EXECUTION_PENDING.md`: Phase 3C-1 evidence package instance (filename retains the `EXECUTION_PENDING` suffix). Status now `GO — ACCEPTED_FOR_FREEZE — PHASE 3C-1 EXECUTION PASS`; records Operator, Reviewer, Production Configuration ID `CFG-P3C1-20260701-001`, Configuration Fingerprint `CFGFP-P3C1-20260701-001`, execution record (symlink rename + auto-created empty `src` dir), `P3C1-ROLLBACK-v2` adoption, and PASS verification addenda (HTTP/SHA256/Range/cache-busting/latency/repeated request/NAS+VPS logs). Evidence immutable from `EXECUTION_ACCEPTANCE_FOR_FREEZE`; corrections via addenda only. Freeze Observation Log and Freeze Final Review remain `NOT_STARTED`.
- `PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md`: Phase 3C-1A writer-path / new archive output sync strategy. Status `DESIGN GATE GO — ARTIFACTS PREPARED — NOT EXECUTED`; records the Freeze Entry blocker that production archive generation still writes new output to `/srv/majeur/virtuelles/archive/src` local directory, recommends `P3C1A-SYNC-v1` new archive output sync rule, and explicitly excludes PHP writer changes, cleanup, rollback, Freeze entry, Phase 3C-2, Batch03, cron creation, and any rsync execution.
- `phase3c1a-sync-20260702/`: Phase 3C-1A sync-rule artifact bundle. Contains `P3C1A-SYNC-v1_RUNBOOK.md`, templates for local source manifest, NAS pre-sync missing report, dry-run evidence, post-sync verification evidence, fingerprint addendum, and rollback-boundary addendum, plus collected dry-run evidence. Dry-run collection `P3C1A-DRYRUN-20260702-001` found 67 local source files, all 67 missing on NAS, zero same-name mismatch/type conflict, and a clean refined rsync dry-run with `--omit-dir-times` listing exactly 67 file candidates. Real Sync Gate Review is `PASS`, meaning `GO to Real Sync Execution Approval`; Real Sync Execution Approval is `READY — NOT YET APPROVED`; Real Sync Execution remains `NOT_STARTED`; Freeze Re-entry remains `HOLD`. Also contains the Execution Engineering Planning layer (see next entries).
- `phase3c1a-sync-20260702/EXECUTION_ENGINEERING_PLAN.md`: Phase 3C-1A Real Sync Execution Engineering Plan (P3C1A-EXEC-ENGINEERING-PLAN-v1), sections A–I: readiness assessment, approval validity, execution-time governance, execution workflow, failure workflow, evidence chain audit (two gaps closed), remaining risks, readiness score 90/100 (engineering side complete; remaining items operator-only). `READY_FOR_EXECUTION: NO` by definition (approval not yet issued).
- `phase3c1a-sync-20260702/approval-validity-policy.md`: P3C1A-APPROVAL-VALIDITY-v1 rev 1.1. Baseline anchor (counts/bytes/mtime window/evidence hashes/command hash), validity conditions V1–V11, invalidation events I1–I13 with re-entry points, single-use rule, §7 Execution Window Validity (Clock A/B; W1 same-session, W2 6h baseline re-check, W3 24h hard expiry, W4 start-bound), §8 Approval Consumption state machine (UNUSED → CONSUMED → ARCHIVED; terminal EXPIRED/VOID/WITHDRAWN).
- `phase3c1a-sync-20260702/execution-time-checklist.md`: P3C1A-EXEC-CHECKLIST-v1. Six responsibility-separated stages: Evidence (E1–E8), Reviewer (R1–R5), Operator statements (O1–O3), Approval (A1–A5), Execution (X0–X6), Post-Execution Evidence (P1–P5).
- `phase3c1a-sync-20260702/real-sync-execution-package.md`: P3C1A-EXEC-PACKAGE-v1, the execution entry document. Execution metadata, expected outcome (exit 0; exactly 67 files; 80168019 bytes verified via post-sync NAS sizes), expected evidence file names, abort criteria, Failure Matrix F1–F9 (each with Stop Point / Evidence / Restart Point), rollback trigger analysis, post-verification checklist summary.
- `phase3c1a-sync-20260702/approved-real-sync-command.txt`: immutable reviewed real-sync command reference; SHA256 `7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d`; command-shape drift detection anchor.
- `phase3c1a-sync-20260702/real-sync-execution-record.template.md`: execution attempt record template (one attempt = one record) with pre-check results, window verification, approval state transitions, output metrics, outcome, and handoff pointer. Evidence chain gap 1 closed.
- `phase3c1a-sync-20260702/freeze-reentry-review.template.md`: Phase 3C-1 Freeze Re-entry Review template with chain-input checklist, freeze precondition re-check (including new-output-during-Freeze rule selection), and observation window definition. Evidence chain gap 2 closed.
- `phase3c1a-sync-20260702/real-sync-execution-approval-review-plan.md`: Real Sync Execution Approval Review Plan (P3C1A-REAL-SYNC-APPROVAL-REVIEW-PLAN-20260702-001) with recorded evidence baseline SHA256 values; its addendum notes which sections are superseded by the newer governance artifacts.
- `phase3c1a-sync-20260702/NEXT_SESSION_INSTRUCTION_execution-kickoff-review.md`: adopted next-session instruction (P3C1A-NEXT-SESSION-KICKOFF-REVIEW-v1). Next session performs Execution Kickoff Review only: Stage 1 (E1–E8, fresh Clock A anchor) + Stage 2 (R1–R5), single decision GO/HOLD/NO-GO, review record file required; kickoff GO does not carry baseline freshness; approval + execution must share one session (W1). This file is the current safe resume point.
- `PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ANALYSIS_20260703.md`: read-only analysis that freezes the old Phase 3C-1A sync track for now (`P3C1A-SYNC-v1` = `FROZEN / HOLD`) and shifts investigation to Phase 3C-1B Archive Writer Externalization. Documents `Archive::archiveThread()` generation flow, automatic/manual archive entry points, current write points (`archive/res`, `archive/src`, `archive/thumb`), existing NAS public archive tree `/srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}`, why the existing `remote://` abstraction is insufficient, and candidate architectures (NAS mount, PHP storage backend, local staging + verified publish). No production PHP/NAS/nginx/Docker change performed.
- `ARCHITECTURE_PIVOT_NOTICE_PHASE3C1B_20260703.md`: adopted Architecture Pivot Notice. Formally marks the Phase 3C / `P3C1A-SYNC-v1` route as `FROZEN / SUPERSEDED CANDIDATE`, preserving all existing sync artifacts as historical baseline while shifting the active workstream to Phase 3C-1B Archive Writer Externalization. Defines the re-entry rule for the old sync route and required next architecture-plan sections.
- `NEXT_SESSION_INSTRUCTION_phase3c1b_architecture_plan.md`: adopted next-session instruction for Phase 3C-1B Architecture Plan. Requires Current State, Target Architecture, Gap/Risk analysis, Migration/Rollback/Verification/Cutover plans, and comparison of candidate options (Direct NAS Public Archive Tree write, Archive Storage Backend abstraction, Local Staging + Verified Publish, plus any discovered alternative). Explicitly forbids sync/dry-run execution, production edits, nginx/Docker/NAS changes, Freeze, rollback, cleanup, Phase 3C-2, and Batch03.
- `PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md`: Phase 3C-1B Architecture Plan. Compares Option A Direct write to NAS Public Archive Tree, Option B Archive Storage Backend abstraction, Option C Local Staging + Verified Publish, and Option D Queue Worker / Asynchronous Publish. Recommendation: continue Phase 3C-1B with Option C, designed with a small publish interface so it can evolve toward Option B. Addendum `Verified Publish Flow First` clarifies that the first milestone is not path replacement; sequence is C1 Verified Publish Flow on the current/local boundary, then C2 NAS Public Archive Tree backend, then C3 cutover/compatibility/cleanup planning. Confirms old `P3C1A-SYNC-v1` remains frozen as historical baseline and emergency fallback candidate; no implementation, dry-run, production PHP, NAS, nginx, Docker, approval, or cutover authorized.
- `PHASE3C1B_ARCHIVE_REWRITE_DRAFT_REVIEW_20260703.md`: review of `/home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php`. Result: include as C1 planning input, not as a drop-in implementation. Positive: decomposes `archiveThread()` into build/publish/verify/insert and keeps filesystem backend for C1. Blockers: callers still ignore `archiveThread()` false before deleting live threads, draft is direct final-path publish rather than staging, cleanup can delete pre-existing artifacts, verification is v0, byte-count/hash/evidence need strengthening, auto-feature and featured/mod_archive behavior need scope decisions.
- `PHASE3C1B_C1_IMPLEMENTATION_PLAN_20260703.md`: Phase 3C-1B-C1 Implementation Planning document. Defines C1a Strict local archive publish boundary, C1b Local staging + per-thread manifest, and C1c Failure evidence and cleanup policy. Priority 1 blocker: `clean()` and `mod_archive_thread()` must treat `Archive::archiveThread() !== true` as hard failure and must not call `deletePostPermanent()` / `mod_delete()` after failed archive. No implementation authorized.
- `NEXT_SESSION_INSTRUCTION_phase3c1b_c1_patch_scope.md`: adopted next-session instruction for C1 patch scope. Requires exact patch files/functions, caller failure behavior, helper list, staging directory shape, manifest schema, failure evidence shape, verification checklist, and code rollback plan. Explicitly forbids production PHP edits, dry-run/rsync, NAS/nginx/Docker operations, approval/cutover, Freeze/rollback/cleanup, Phase 3C-2, and Batch03 unless a new user instruction explicitly requests implementation.
- `PHASE3C1B_C1_PATCH_SCOPE_20260703.md`: completed C1 patch-scope artifact. Defines exact production files/functions to patch (`archive.php`, `functions.php::clean()`, `mod/pages.php::mod_archive_thread()`), caller hard-failure behavior, archive helper list, local staging directory shape, TSV manifest schema, failure evidence fields, verification checklist, and code rollback plan. Recommends C1a first: caller hard-failure handling + `archiveThread()` strict return contract. Implementation not started and not authorized by this document.
- `PHASE3C1B_C1A_POST_IMPLEMENTATION_OBSERVATION.md`: C1a post-implementation observation checklist. Documents observation-only checks for Archive Success, Archive Failure, Archive Overflow, Moderator Archive, Archive Purge, Archive Index, Featured Thread, JSON, Images, Thumbs, and source-search follow-up. Explicitly forbids archive.php changes, staging/manifest implementation, NAS/rsync/nginx/Docker changes, and production behavior changes.
- `PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md`: formal C1b Archive Writer Specification. Defines archive artifact requirements, archive success/failure contracts, JSON manifest schema recommendation, verification policy, Stage -> Publish -> Verify -> Commit -> Finalize lifecycle, cleanup/rollback boundaries, and future compatibility with C2 transaction-engine concepts. Specification only; no implementation authorized.
- `PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md`: Phase 3C-2 Architecture Review (architecture stage only; no implementation authorized). Designs Storage Backend Externalization on top of the verified Phase 3C-1B boundary: ArchiveStorageBackend interface (engine/backend split), config-driven selection defaulting to LocalFilesystemBackend, candidate backends B1 local / B2 NAS mount / B3 SSH push / B4 dual-write mode / B5 object storage. Recommends interface extraction first, dual-write (local authoritative + optional external replica) as first externalization mode, B3-leaning transport. Records the local-consumer constraint (purge/feature/index/nginx read local tree), risks K1-K5, open questions Q1-Q8, and decision gate D1-D3. Next artifact: Phase 3C-2 Frozen Specification.
- `RI_IMPLEMENTATION_HISTORY.md`: Phase 3C-1B-RI ledger. One entry per RI patch recording status, boundary, specification version, implementation evidence, compatibility, rollback artifact, and the reviewer gate decision. RI-01 ArchivePublisher Wrapper: PASS (2026-07-03). Quick-reference companion to `SESSION_LOG.md` for RI evolution history.
- `PHASE3C1B_C2_ARCHIVE_TRANSACTION_ENGINE_CONCEPT_20260703.md`: future C2 concept note, explicitly not for implementation yet. Defines Archive Transaction Engine direction (`ArchiveTransaction -> Stage -> Publish -> Verify -> Commit -> Finalize`) with states such as `PENDING`, `STAGED`, `PUBLISHED`, `VERIFIED`, `COMMITTED`, `COMPLETED`, and failure states like `FAILED_PUBLISH` / `FAILED_VERIFY`. Captures backend-boundary idea so NAS, SSHFS, NFS, S3/object storage, or `archive.zawarudo.org` become publish backends while transaction semantics stay stable. Current active work remains C1 patch scope.
- `PHASE3C1A_PROGRESS_BRIEF_20260702.md`: executive progress brief for Phase 3C-1A. Covers Problem Discovery, Root Cause, Why Freeze was blocked, Sync Strategy, Dry Run Results, Real Sync Readiness, Current Risks, and Recommended Next Session. Status `READY_FOR_EXECUTION_APPROVAL`; no real sync or Freeze authorized.
- Phase3C1A Root Cause Investigation: recorded across `PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md`, `phase3c1a-sync-20260702/dry-run-evidence.md`, `PHASE3C1A_PROGRESS_BRIEF_20260702.md`, and `milestone_2026-07-02_phase3c1a_session_close.md`. Conclusion: production archive writer still writes new archive output into `/srv/majeur/virtuelles/archive/src` local directory, creating the Freeze Entry blocker.
- Phase3C1A Sync Strategy: `PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md` and `phase3c1a-sync-20260702/P3C1A-SYNC-v1_RUNBOOK.md`; recommends new archive output sync rule rather than PHP writer-path change or cleanup.
- Phase3C1A Dry Run Evidence: `phase3c1a-sync-20260702/dry-run-evidence.md`, `local-new-archive-files-source-manifest.tsv`, `nas-pre-sync-missing-report.tsv`, and rsync dry-run raw outputs. Result `PASS`: 67 files, 0 NAS mismatch, 0 type conflict, 0 delete, 0 `src/src`.
- Phase3C1A Real Sync Gate Review: `phase3c1a-sync-20260702/real-sync-execution-approval-gate.md`; review result `PASS`, meaning `GO FOR EXECUTION APPROVAL`, not execution approval. Refined command includes `--omit-dir-times`.
- Phase3C1A Session Close: `milestone_2026-07-02_phase3c1a_session_close.md`; current phase `Phase 3C-1A`, current gate `Real Sync Execution Approval`, current status `READY_FOR_EXECUTION_APPROVAL`, next required action `Real Sync Execution Approval Review`.
- `EXECUTIVE_PROGRESS_BRIEF_20260701.md`: sponsor-facing executive progress brief for the archive storage migration as of 2026-07-01. Summarizes architecture (VPS local-first + NAS fallback), phase status table (Phase 0 through Phase 3C-1 execution PASS), the Phase 3C-1 Volume Dependency Test result, current production test topology (local symlink disabled, NAS fallback live, not rolled back), the Cloudflare `MANUAL_REQUIRED` caveat, and the single pending decision: operator approval to enter the Phase 3C-1 Freeze / Observation Window.
- `PHASE3B_BULK_CUTOVER_DESIGN_20260629.md`: design-only Phase 3B bulk cutover proposal with batch model, preflight, verification, rollback, and stop conditions. No implementation.
- `PHASE3B_MONITORING_FRAMEWORK.md`: reusable Phase 3B monitoring framework for Batch01, Batch02, Batch03+, maintenance, CTS integration, and future storage migration. Defines monitoring checklist, observation timeline, metrics, acceptance promotion rule, rollback triggers, escalation flow, and Batch02 gate.
- `phase3b-planning-20260629/batch01-manifest.tsv`: Phase 3B Batch 0001 read-only manifest. Contains 100 image-only archive/src candidates with VPS/NAS size and SHA256 already verified.
- `phase3b-planning-20260629/batch01-observation-report.md`: Phase 3B-1 Batch 0001 post-cutover observation report. Records local absent/quarantine present checks, rollback manifest check, HTTP fallback sample PASS, and manual log checklist.
- `phase3b-planning-20260629/batch01-t0-monitoring-report.md`: Phase 3B Batch01 T+0 request-aware monitoring report. Current result `MANUAL_REQUIRED` because VPS logs are root-only and NAS logs are not readable from the current host.
- `phase3b-planning-20260629/batch02-manifest.tsv`: Phase 3B Batch02 planning-only manifest. Contains 100 image-only archive/src candidates with VPS/NAS size and SHA256 verified; no cutover/rollback scripts created.
- `phase3b-planning-20260629/batch02-planning-report.md`: Phase 3B Batch02 planning report. Records candidate policy, manifest checksum, VPS/NAS verification result, limits, and next gate requirement.
- `phase3b-planning-20260629/batch02-observation-report.md`: Phase 3B Batch02 post-cutover observation report. Records local absent/quarantine present checks, rollback manifest check, HTTP fallback sample PASS, and operator-provided VPS/NAS manual evidence PASS.
- `CTS/`: Canonical Test Suite minimal implementation. Contains `canonical-assets.json`, `verify.sh`, `verify-lib.sh`, reports, and reusable local/fallback/range verification entrypoint. CTS verifies state only and does not perform cutover/rollback.
- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`: read-only investigation of archived MP4/WebM player links that still point at `/virtuelles/src/` instead of `/virtuelles/archive/src/`, including root cause and minimal future-generation fix shape.
- `ARCHIVE_MIGRATION_MASTER_PLAN.md`: formal migration master plan integrating all archive storage documents; includes current-state summary, architecture diagram, archive flow, known blockers, option comparison, cost analysis, risk register, rollback plans, Phase 1–N roadmap, acceptance criteria, open questions, and Claude's assessment of the migration direction.
- `ARCHIVE_TRAFFIC_AND_VIDEO_IMPACT_ASSESSMENT.md`: read-only assessment of archive traffic measurement methods, data requirements for NAS vs R2 decision, archive video player bug impact analysis (scope, affected types, migration risk), risk register, and minimum-cost traffic measurement plan.
- `ARCHIVE_VIDEO_PLAYER_FIX_PLAN.md`: detailed fix plan for the archive video player bug (player.php?v= rewrite missing from Archive::archiveThread()); covers minimal fix location, two implementation options, staging test approach, batch repair dry-run commands, verification steps, rollback procedures, risk register, and featureThread() companion risk check.
- `GIT_MIGRATION_PLAN.md`: planning-only source repository migration plan for creating a clean `zawarudo-bazukachan` repository from the Bazukachan/Zawarudo Board line; covers pre-repository inventory, `.gitignore`, `docs/`, fork workflow, and first patch series split.
- `THUMBNAIL_HIDE_MODE_PLAN.md`: first-phase Pixmicat/Konomi front-end plan for Thumbnail Hide Mode; covers file list, tpl load points, standalone JS/CSS architecture, AutoPager/AJAX compatibility, localStorage design, and risk assessment. Planning only; no production files were modified.
- `CATALOG_MODE_PHASE1_DESIGN.md`: read-only Catalog Mode investigation and Phase 1 design for Konomi Pixmicat; covers legacy `mod_catalog`, thumbnail grid behavior, Thumbnail Hide Mode compatibility, mobile layout, file impact, cache handling, and risks.

Legacy files from the earlier local setup may also exist in `.ai/`:

- `PROJECT_CONTEXT.md`
- `CURRENT_TASK.md`
- `API_PLAN_BAZUKACHAN.md`
- `API_PLAN_PIXMICAT.md`

They are inside the allowed project directory and can be treated as supplemental notes.

## Milestones

- `milestone_2026-06-28_phase1_archive_src_nas_migration.md`: Phase 1 first full VPS-to-NAS archive/src migration and verification complete.
- `milestone_2026-06-29_phase2b_archive_origin_ready.md`: Phase 2B NAS archive-origin ready and verified.
- `milestone_2026-06-29_phase2c_nginx_local_first_fallback.md`: Phase 2C VPS nginx local-first + NAS fallback complete and functionally verified.
- `milestone_2026-06-29_phase3a_single_file_cutover.md`: Phase 3A canonical single-file fallback 200 test complete and rolled back.
- `milestone_2026-06-29_phase3b_batch0001_prepared.md`: Phase 3B-1 Batch 0001 milestone. Preparation complete, operator cutover completed, post-cutover sample verification PASS, log checks MANUAL_REQUIRED.
- `milestone_2026-06-29_phase3b_batch0001_acceptance.md`: Phase 3B Batch01 engineering acceptance review. Final status `ACCEPTED` after VPS and NAS manual evidence PASS; Batch02 remains blocked pending explicit approval.
- `milestone_2026-06-30_phase3b_batch0002_planning.md`: Phase 3B Batch02 planning milestone. Manifest and VPS/NAS size/SHA256 verification complete; ready for cutover gate review, not ready for cutover.
- `milestone_2026-06-30_phase3b_batch0002_acceptance_review.md`: Phase 3B Batch02 acceptance review. Final status `ACCEPTED` after T+24 elapsed using the conservative review-bound timeline and existing operator-provided VPS/NAS evidence remained PASS.
- `milestone_2026-06-30_phase3b_batch0002_session_close.md`: Phase 3B Batch02 session close. Records all 2026-06-30 Batch02 work, original stop point `ACCEPTED_WITH_MONITORING_CANDIDATE`, current gate `T+24 Observation Acceptance Gate`, artifact completeness, and final promotion pointer.
- `milestone_2026-07-01_phase3b_batch0002_final_acceptance.md`: Phase 3B Batch02 final acceptance promotion. Status `ACCEPTED`; records artifact check, existing evidence basis, satisfied T+24 window, and confirms no monitoring/cutover/rollback/production modification/Batch03 work was performed.
- `milestone_2026-07-01_advs_v1_draft_governance.md`: ADVS v1.0 Draft governance document milestone. Records that the standard document was created as `Draft` and Phase 3C execution/cleanup/Batch03 were not started; later points to Proposed promotion.
- `milestone_2026-07-01_advs_v1_proposed_promotion.md`: ADVS v1.0 Proposed promotion milestone. Records Document Review `PASS`, Draft -> Proposed `COMPLETE`, Phase 3C adoption of ADVS v1.0 Proposed as reference standard, Approved `DEFERRED`, and confirms no Phase 3C execution/cleanup/Batch03/production change was performed.
- `milestone_2026-07-01_phase3c1_execution_approval_prepared.md`: Phase 3C-1 execution approval preparation milestone. Records gate/evidence template creation, current result `READY_FOR_REVIEW`, and confirms no Phase 3C execution/symlink rename/cleanup/Batch03/production change was performed.
- `milestone_2026-07-01_phase3c1_execution_approval_review.md`: Phase 3C-1 execution approval review milestone. Records reviewer `CONDITIONAL GO` for Phase 3C-1 Volume Dependency Test only, execution-time metadata requirements, approval boundary, and confirms no execution/symlink rename/cleanup/Batch03/production change was performed.
- `milestone_2026-07-01_phase3c1_execution_metadata_partial.md`: Phase 3C-1 execution-time metadata partial collection milestone. Records Operator/Reviewer, Production Configuration ID, pre-execution Configuration Fingerprint, Evidence Package instance/version, and remaining execution-start requirements; confirms no execution/symlink rename/cleanup/Batch03/production change was performed.
- `milestone_2026-07-01_phase3c1_execution_hold_rollback_ambiguity.md`: Phase 3C-1 execution verification hold milestone. Records operator-reported symlink rename, read-only observation that `/srv/majeur/virtuelles/archive/src` exists as an empty directory while the disabled symlink points to `/mnt/debian3/virtuelles/archive/src`, triggering rollback path ambiguity; verification stopped before HTTP/Range/latency/log checks and no rollback/cleanup/Batch03/production modification was performed by Codex.
- `milestone_2026-07-01_phase3c1_execution_hold_rollback_ambiguity_recheck.md`: Phase 3C-1 execution hold recheck milestone. Records operator report that the empty directory was preserved elsewhere, but read-only recheck again observed `/srv/majeur/virtuelles/archive/src` as an empty directory, so rollback ambiguity remains and verification stays stopped.
- `milestone_2026-07-01_phase3c1_revised_rollback_plan_adopted.md`: Phase 3C-1 revised rollback plan adoption milestone. Records `P3C1-ROLLBACK-v2`, which handles absent `src`, auto-created empty directory evidence preservation, and HOLD for non-empty/unexpected paths; concludes verification may continue after current filesystem state is rechecked under the revised plan. No rollback/verification/cleanup/Phase 3C-2/Batch03/production change was performed by Codex.
- `milestone_2026-07-01_phase3c1_verification_hold_vps_logs_manual_required.md`: Phase 3C-1 verification hold milestone. Records `P3C1-ROLLBACK-v2` precondition PASS, HTTP/cache-busting/SHA256/Range/latency/repeated request PASS, NAS log PASS, and VPS access/error log `MANUAL_REQUIRED`; final decision `HOLD`, Freeze not started.
- `milestone_2026-07-01_phase3c1_final_acceptance_review_go_for_freeze.md`: Phase 3C-1 final acceptance review milestone. Records that operator-provided revised VPS log evidence returned `RESULT: PASS`, resolving the last blocker; reviewer decision `GO` with resulting state `ACCEPTED_FOR_FREEZE`; authorizes only progression to the Phase 3C-1 Freeze / Observation Window; does not authorize rollback, Phase 3C-2, cleanup, Batch03, ADVS Approved promotion, or production configuration change.
- `milestone_2026-07-01_phase3c1_session_close.md`: Phase 3C-1 documentation session close. Records the completed execution + acceptance chain, current state `ACCEPTED_FOR_FREEZE` (execution decision `GO`), current gate `Phase 3C-1 Freeze / Observation Window (NOT STARTED, held pending operator approval)`, the status naming convention (Decision vs State kept separate), current production test topology (local `src` empty dir, disabled symlink preserved, NAS fallback live, not rolled back), artifact inventory, next-session Freeze task, and safe resume point. Confirms no Freeze/rollback/Phase 3C-2/cleanup/Batch03/production change was performed.
- `milestone_2026-07-02_phase3c1a_session_close.md`: Phase 3C-1A session close. Records root cause investigation, new archive output sync strategy, dry-run evidence PASS, refined command with `--omit-dir-times`, Real Sync Gate Review PASS, current status `READY_FOR_EXECUTION_APPROVAL`, risks, safe resume point, and next required action `Real Sync Execution Approval Review`. Confirms no real rsync/cron/production modification/rollback/cleanup/Freeze/Phase 3C-2/Batch03 was performed.

## Staging Artifacts (non-production, this project)

- `staging/catalog_sample.htm`: standalone front-end art mockup for the thread-card Catalog
  redesign (fake data; inherits live theme via `/common/css/mainstyle.css`; 4chan-density v3).
  Preview only — no board/module logic. View from a same-origin URL (file:// renders colorless).
- `staging/deploy_catalog_sample.sh`: one-click deploy of the mockup to `/var/www/konomi/` with a
  timestamped filename (never overwrites), `sudo cp -n` + chown www-data + chmod 644, prints URL.
  Run by the requester (web root not writable by linne056). See SESSION_LOG 2026-06-23 for the
  full read-only catalog audit and the v1→v2→v3 mockup diff.
- `staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-cutover-vps.sh`: manual VPS Production sudo script for Batch 0001 cutover. Moves the 100 manifest files from local archive/src into quarantine; does not delete, rsync, reload, or modify nginx.
- `staging/archive-origin-phase3b-20260629/batch01/batch01-manifest.tsv`: operational staging copy of the Batch01 manifest. Same SHA256 as the `.ai` engineering source; makes the staging package self-contained.
- `staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-rollback-vps.sh`: manual VPS Production sudo script for Batch 0001 rollback. Restores files from quarantine using the rollback manifest.
- `staging/archive-origin-phase3b-20260629/batch01/OBSERVATION_CHECKLIST.md`: Batch 0001 post-cutover observation checklist.
- `staging/archive-origin-phase3b-20260629/batch01/CTS_VERIFICATION_RUNBOOK.md`: Batch 0001 verification runbook using CTS status semantics and the batch manifest as source of truth.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh`: read-only VPS access log helper. Uses request-aware states (`REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, `ERROR`); prints `MANUAL_REQUIRED` if the log is not readable; does not sudo or modify files.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-error-log.sh`: read-only VPS error log helper. Prints `MANUAL_REQUIRED` if the log is not readable; does not sudo or modify files.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh`: read-only NAS archive-origin access log helper. Uses request-aware states (`REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, `ERROR`); intended for NAS or a readable NAS log path; does not sudo or modify files.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-error-log.sh`: read-only NAS archive-origin error log helper. Intended for NAS or a readable NAS log path; does not sudo or modify files.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh`: manual sudo read-only VPS Production evidence collection script. Reads VPS access/error logs and outputs request-aware metrics; error-log evaluation is archive-specific and ignores unrelated PHP/FastCGI/application errors; no writes, reloads, rollback, or production modification.
- `staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-nas-evidence-sudo.sh`: manual sudo read-only NAS evidence collection script. Reads NAS archive-origin access/error logs and outputs request-aware metrics; error-log evaluation is archive-origin specific; no writes, reloads, rollback, or production modification.
- `staging/archive-origin-phase3b-20260629/monitoring/MANUAL_EVIDENCE_COLLECTION.md`: operator runbook for completing monitoring when non-sudo scripts return `MANUAL_REQUIRED`.
- `staging/archive-origin-phase3b-20260629/PACKAGE_README.md`: self-contained staging bundle overview, including manifest checksum and default VPS/NAS commands.
- `staging/archive-origin-phase3b-20260630/batch02/`: self-contained Batch02 cutover package containing manifest, cutover/rollback scripts, observation checklist, CTS verification runbook, and package README.
- `staging/archive-origin-phase3b-20260630/monitoring/`: Batch02 monitoring/evidence package copied from the validated Batch01 framework, with default manifest updated to `../batch02/batch02-manifest.tsv`; not executed by Codex during acceptance review.

## Source-System Map

### `/srv/majeur`

Zawarudo Board / Bazukachan deployment path.

Observed relevant files:

- `/srv/majeur/inc/api.php`: 4chan-compatible JSON translation class.
- `/srv/majeur/inc/route.php`: routes for board JSON, `threads.json`, and `catalog.json`.
- `/srv/majeur/inc/controller.php`: API controller functions including `sb_api_board` and `sb_api`.
- `/srv/majeur/inc/functions.php`: generation code for board pages, catalog JSON, thread JSON.
- `/srv/majeur/post.php`: posting endpoint with partial `json_response` support.
- `/srv/majeur/search.php`: public search page, not confirmed as a JSON API.

Observed generated JSON examples:

- `catalog.json`
- `threads.json`
- `res/{thread_id}.json`
- `{page_number}.json`

### `/var/www/konomi/00`

Pixmicat!-PIO / Konomi deployment path.

Observed relevant directories:

- `/var/www/konomi/00/lib`
- `/var/www/konomi/00/module`
- `/var/www/konomi/00/src`
- `/var/www/konomi/00/thumb`
- `/var/www/konomi/00/cache`

Observed relevant files:

- `/var/www/konomi/00/module/mod_ajax.php`
- `/var/www/konomi/00/module/mod_catalog.php`
- `/var/www/konomi/00/module/mod_threadlist.php`

Planned but not observed in this read-only pass:

- `/var/www/konomi/00/module/mod_api.php`
