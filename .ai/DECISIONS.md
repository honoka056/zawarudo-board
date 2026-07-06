---
Charter: v1.1
Slot: DECISIONS (Charter §6)
---

# Decisions

## §6 Snapshot (2026-07-06)

Governance decisions since Charter adoption. Append-only. Pre-Charter
engineering decisions are preserved below unchanged.

### 2026-07-06 · GOV-GIT-06 · Reviewer Gate PASSED

Post-migration baseline validated and accepted. `origin/main` = `5b51b66`
before this patch series. See
`GOV_GIT_06_POST_MIGRATION_VALIDATION_AND_BASELINE.md`.

### 2026-07-06 · GOV-INIT-01 · Charter v1.1 — two-tier initialization

Amend Charter §6 to introduce Fast Path and Full Bootstrap. Reduces
routine per-session governance startup from tens of minutes to under one
minute when the working state is verifiably in sync. `LastVerifiedCommit`
fingerprint mechanism introduced; `HEAD^` tolerance accepted; non-FF
merge caveat documented. See
`GOV_INIT_01_TWO_TIER_INITIALIZATION_20260706.md`.

### 2026-07-06 · GOV-GIT-07A · Baseline preserve + wrap

Add YAML front-matter with `LastVerifiedCommit` to
`.ai/CURRENT_STATUS.md`; add lighter front-matter and a short §6 Snapshot
section to the other four Charter §6 slot files; introduce
`.ai/GOVERNANCE_INDEX.md`. Historical content preserved verbatim beneath
each snapshot. See `GOV_GIT_07A_BASELINE_INDEX_20260706.md`.

## Legacy (pre-Charter) Decisions

## 2026-07-03

### Phase 3C-1B Closed: Implementation Verified

Decision:

```text
Phase 3C-1B

CLOSED

Status

IMPLEMENTATION VERIFIED

Summary

The frozen Archive Writer Specification has been fully validated through
the RI-01 ~ RI-04 reference implementation series.

No Implementation Evidence requiring Specification changes was discovered.

Future work (C2 and beyond) shall be treated as new engineering work,
not continuation of Phase 3C-1B.
```

Final reviewer declaration:

```text
Phase 3C-1B Status: COMPLETE
Architecture: COMPLETE
Specification: IMPLEMENTATION VERIFIED
Reference Implementation: RI-01 PASS / RI-02 PASS / RI-03 PASS / RI-04 PASS
Final Verification: PASS
Current Active Patch: None
Phase Status: CLOSED
Next Engineering Phase: C2 - Storage Backend Externalization
```

Reason:

- Every step from architecture through specification, RI-01 through RI-04,
  and Final Verification carried a gate, a rollback artifact, a review, a
  ledger entry, and a session log entry.
- The Final Verification Review confirmed conformance to the frozen
  specification; findings F1-F7 are Future Work, not specification
  failures, and none blocks closure.
- C2 (Storage Backend Externalization: replacing the ArchivePublisher
  backend's local filesystem with a NAS backend) starts as new engineering
  work with its own governance, not as a continuation of this phase.

### Phase 3C-1B Specification Approved And Frozen

Decision:

```text
Specification Approved
Status: FROZEN
Next Stage: Reference Implementation
Rule: No further architecture expansion unless implementation reveals a blocker.
```

Phase 3C-1B has moved from architecture/planning/specification into
contract-driven reference implementation. The frozen specification is:

```text
.ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md
```

Specification changes require implementation evidence. Implementation
difficulty alone is not sufficient reason to modify the specification.

Acceptable evidence for reopening the specification includes:

```text
contract contradiction
PHP runtime incompatibility
existing archive DB schema incompatibility
inability to preserve the Compatibility Contract
previously unknown production behavior that violates a frozen assumption
```

Reason:

- Architecture review, implementation planning, C1a safety patch, C1a review,
  and C1b specification are complete enough to support coding.
- Continuing to add architecture/specification documents would create
  Documentation Creep without improving the first implementation patch.
- The next validation step is implementation testing the architecture, not
  architecture expanding ahead of implementation.

### Adopt Phase 3C-1B-RI Reference Implementation Patch Series

Decision: The next stage should be named Phase 3C-1B-RI, with the following
reference implementation sequence:

```text
RI-01 ArchivePublisher Wrapper
RI-02 Strict Verification
RI-03 Manifest
RI-04 Failure Evidence
```

Reference Implementation is not Production Rollout. RI patches must remain
small, reviewable, independently rollbackable, and independently verifiable.

RI-01 must target zero functional change:

```text
@copy(...)              -> ArchivePublisher::copy(...)  -> copy(...)
@file_put_contents(...) -> ArchivePublisher::write(...) -> file_put_contents(...)
```

RI-01 establishes the Publisher Boundary only. It must preserve current local
filesystem behavior and avoid broader `archiveThread()` restructuring unless
the smallest boundary extraction requires it.

Reason:

- Publisher Boundary enables later verification, manifest, failure evidence,
  NAS backend, and transaction-engine work without repeatedly reshaping
  `archiveThread()`.
- A zero-functional-change wrapper patch is easier to code review, roll back,
  syntax-check, and regression-test.
- The RI sequence aligns with ADVS-style small, reversible, evidence-producing
  changes.

### Freeze Governance Document Set For Phase 3C-1B-RI

Decision: No new governance document types may be added during Phase 3C-1B-RI.
The governance set is closed at:

```text
DECISIONS.md
PROJECT_MAP.md
SESSION_LOG.md
RI_IMPLEMENTATION_HISTORY.md
```

Routing rule:

```text
RI progress and gate decisions -> RI_IMPLEMENTATION_HISTORY.md
Decision changes               -> DECISIONS.md
Detailed process               -> SESSION_LOG.md
```

Exception: a new major phase (for example, an actual entry into Phase
3C-1B-C2) may introduce new document types, subject to its own review.

Reason:

- The current document set already covers ledger, decisions, index, and
  chronological detail without overlap.
- Adding further document types would recreate the Documentation Creep the
  2026-07-03 specification freeze was designed to stop.

## 2026-06-23

### Catalog Modernization Frontend Principle: CSS-first, minimal vanilla JS, no heavy frameworks

Decision: Catalog Modernization (and, by extension, Pixmicat frontend modernization) must deliver
UX improvements primarily with CSS plus a minimal amount of vanilla JavaScript. No heavyweight
frontend framework (React/Vue/etc.) may be introduced. All effects must be:

- **Low resource cost** — prefer GPU-friendly CSS (`opacity`/`transform`), `IntersectionObserver`
  with `unobserve` after use; no scroll/resize loops, no `setInterval`, no third-party libraries,
  no extra network requests.
- **Toggleable (可關閉)** — effects must be disableable. Honor `prefers-reduced-motion`, and the
  real implementation should also expose a user-facing off switch (or a stored setting).
- **Progressive enhancement** — base content/layout must work with CSS only; JS only enhances.
  If JS is blocked/unsupported, the page must remain fully usable (e.g. cards stay visible).

Reason:

- Aligns with blueprint Objective D ("avoid excessive JavaScript dependencies"), PROJECT_VISION §4
  (progressive enhancement, performance budget), and the Infinity Next cautionary case (heavy
  rewrite/framework risk).
- Keeps the catalog cheap to serve and maintain, consistent with the static-gen + light-JS ethos.

Compliance note: the current public mockup (`staging/catalog_sample.htm`, v4) already follows this —
CSS-driven hover/zoom, IntersectionObserver fade-in that unobserves, a `.js-anim` gate so cards
stay visible without JS, `prefers-reduced-motion` respected, no framework, no external resource.
Open item for the real build: add an explicit user-facing effects off switch (the mockup currently
relies on `prefers-reduced-motion` + graceful degradation only).

### Adopt PIXMICAT_LONG_TERM_BLUEPRINT as Top-Level Living Reference

Decision: `~/codex-test/PIXMICAT_LONG_TERM_BLUEPRINT.md` is adopted as the top-level
engineering blueprint and living document. Its long-term objectives **A–H** are the canonical
objective taxonomy. `PROJECT_VISION.md`, `TECHNICAL_DEBT.md`, and `ROADMAP.md` are aligned to
A–H (VISION §6.1, ROADMAP §0.1 mapping table, TECHNICAL_DEBT register `Obj` column).

Reason:

- The blueprint refines and supersedes the earlier charter as the standing direction document;
  it explicitly requires VISION/TECHNICAL_DEBT/ROADMAP/DECISIONS to stay in sync.
- Cross-mapping objectives ↔ debt ↔ phases keeps the outline deliverables coherent and reviewable.

Directional confirmations carried from the blueprint (not yet board-specific commitments):

- Objective C (MariaDB) and H (storage): "measure first, do not rush" — keeps open decisions
  #2 and #3 in `NEXT_ACTIONS.md` in the "measure before deciding" state.
- Objective G: reversible moderation (soft-hide/quarantine) preferred over deletion as default.
- No production change in this session; documentation-only, governance-compliant.

### Adopt Charter Deliverables as Outline-First Documents

Decision: The three modernization-charter deliverables — `PROJECT_VISION.md`,
`TECHNICAL_DEBT.md`, and `ROADMAP.md` — are created in `.ai/` as **outline versions first**
(chapter skeletons + key bullets), to be expanded section-by-section after the requester
selects priorities.

Reason:

- Requester chose "outline first, then expand" to avoid misdirected effort on a 20-year-wide
  scope before priorities are confirmed.
- Keeps the documentation-only, governance-compliant posture (no production changes).

### Modernization Direction: Incremental, No Rewrite, Keep Static-Gen Model

Decision: Pixmicat modernization follows incremental, reversible change on the existing
PHP + static-HTML-generation + module architecture. No platform replacement (not LynxChan,
not vichan); no big-bang rewrite.

Reason:

- External research: Infinity Next (Laravel rewrite) was abandoned (licensing + CAPTCHA),
  a direct cautionary case for the charter's "avoid unnecessary rewrites" constraint.
- vichan/lainchan (closest architecture) validates keeping static-gen + dynamic-PHP model.
- LynxChan is a modern reference for JSON-first/modular front-end, not a migration target.

## 2026-06-15

### Adopt Mandatory Project Governance Policy

Decision: The handoff package now has a mandatory Project Governance Policy.

Reason:

- Future contributors need a reliable workflow for startup, shutdown, documentation, and source-of-truth handling.
- Important project knowledge must not exist only in chat output.
- The handoff package must be the primary source of truth when it conflicts with chat history, memory, comments, or assumptions.

Policy:

- All project-related work must be documented in the handoff package.
- Before starting any project work, contributors must read all files under `.ai/` and review `CURRENT_STATUS.md`, `DECISIONS.md`, `OPEN_QUESTIONS.md`, and `NEXT_ACTIONS.md`.
- After completing any task, contributors must update `SESSION_LOG.md` and any other handoff documents affected by the work.
- Bazukachan and Pixmicat findings, decisions, and implementation plans must remain separate unless an explicit cross-project relationship is documented.
- AI agents and human maintainers must follow this policy before making recommendations, implementation plans, code changes, or architecture decisions.

### Adopt Change Control Policy

Decision: The project now requires explicit documentation gates for architecture decisions, implementation completion, and future work items.

Reason:

- Architectural decisions need a single accepted record.
- Implementation completion must leave a chronological trace.
- Future work must remain visible to future contributors.

Policy:

- No architectural decision is considered accepted until it is recorded in `DECISIONS.md`.
- No implementation task is considered complete until `SESSION_LOG.md` has been updated.
- No future work item may be added without being recorded in `NEXT_ACTIONS.md`.

### Keep the Two Project Lines Separate

Decision: Treat `/srv/majeur` and `/var/www/konomi/00` as separate systems.

Reason:

- `/srv/majeur` is the Bazukachan line and may be publicly named Zawarudo Board.
- `/var/www/konomi/00` is Pixmicat!-PIO / Konomi.
- API behavior, routing, and implementation constraints must not be copied between them without audit.

### Do Not Modify Production Code From This Handoff Task

Decision: This task only creates documentation under `~/codex-test/projects/zawarudo-board/`.

Reason:

- The requested output is a local handoff package.
- The user explicitly prohibited modifications to `/srv/majeur`, `/var/www/konomi/00`, and production website files.

### Bazukachan Has an Existing JSON API Baseline

Decision: Future Bazukachan API work should begin by documenting and validating the existing 4chan-compatible JSON API.

Reason:

- `/srv/majeur/inc/api.php` exists and identifies itself as a 4chan-compatible JSON API translation class.
- Generated JSON files such as `catalog.json`, `threads.json`, and `res/{thread_id}.json` are present.

### Avoid Cross-Board Post Lookup Until ID Scope Is Solved

Decision: Avoid `GET /api/post/{id}` unless cross-board ID uniqueness is proven or a lookup strategy is designed.

Reason:

- The safer design direction is `GET /api/post/{board}/{id}`.
- Board-scoped lookup avoids assuming global post ID uniqueness.

### Pixmicat API Requires Its Own Audit

Decision: Pixmicat API work must start with a separate read-only audit of Pixmicat routing, modules, and data access.

Reason:

- `mod_api.php` belongs to Pixmicat, not Bazukachan.
- In this observation, `/var/www/konomi/00/module/mod_api.php` was not present.
- Pixmicat has module conventions that must be respected.

### Archive Video Player Bug Fix: Use Minimal str_replace in archiveThread()

Decision: The recommended fix for the archive video player bug is Option A — a targeted str_replace of `player.php?v=/virtuelles/src/` to `player.php?v=/virtuelles/archive/src/` inserted in `Archive::archiveThread()` immediately after the existing href rewrite (archive.php line ~50), before the file_put_contents write (line ~68).

Reason:

- The fix is three lines, does not touch any other logic, and the replacement string is sufficiently specific to avoid false matches.
- Option B (using config variables) carries silent-failure risk if variable names differ from assumptions; Option A's hardcoded strings are safer for the first implementation.
- This fix is a hard pre-requisite for Phase 4 cutover; it must pass staging validation before any media path migration proceeds.
- The fix only affects future archive generation; existing 197 affected HTML files require a separate batch repair step (described in ARCHIVE_VIDEO_PLAYER_FIX_PLAN.md).

### Prefer Independent Static Subdirectory for Tomari Guruguru Integration

Decision: For Konomi homepage planning, Tomari Guruguru should be treated as an independent static app, preferably deployed under a same-origin subdirectory such as `/tomari-guruguru/`. If homepage embedding is required, iframe-loading that independent page is preferred over direct React embedding.

Reason:

- `/var/www/konomi/index.html` is a legacy frameset homepage that loads `menu.html` and `mainmenu.htm`.
- `/var/www/konomi/00/index.htm` is generated Pixmicat output from `inc_pixmicat.tpl`, with existing CSS, jQuery, Pixmicat scripts, and module hooks.
- Tomari Guruguru is a React/Vite app with full-page assumptions and global runtime behavior.
- Direct embedding would create higher CSS, JavaScript, event, and asset-path conflict risk.
- A same-origin static subdirectory preserves isolation, can be linked first, and can later be iframe-embedded with lower risk.

Constraints:

- This is an analysis/planning decision only; no production files were modified.
- Bundled Tomari character/audio assets must not be deployed publicly until rights are confirmed or assets are replaced with owned/permitted material.
