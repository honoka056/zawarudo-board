# Phase 3C-1B-RI Implementation History

Ledger of Reference Implementation patches and their gate decisions.

Governance:

```text
Specification: .ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md
Specification ID: P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703-001
Specification Status: APPROVED / FROZEN
Rule: Specification changes require implementation evidence.
      Implementation difficulty alone is not sufficient reason to modify the
      specification.
```

Each RI entry records: status, boundary, specification version, implementation
evidence, compatibility, and rollback artifact. Full implementation detail
stays in `SESSION_LOG.md`; this file is the quick-reference RI ledger.

---

## RI-01 ArchivePublisher Wrapper

```text
Status: PASS (reviewer gate decision, 2026-07-03)

Boundary:
  Publisher Wrapper
  ArchivePublisher::copy()  -> @copy()
  ArchivePublisher::write() -> @file_put_contents(..., LOCK_EX)
  Scope: the four Archive::archiveThread() publish call sites only.
  featureThread() publish writes intentionally excluded (separate failure
  domain outside the C1b base contract).

Specification Version:
  P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703

Implementation Evidence:
  None

Compatibility:
  Preserved (Compatibility Contract satisfied; zero functional change
  verified: error suppression, LOCK_EX, return values, paths, ordering,
  control flow all unchanged)

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri01-20260703
  (pre-edit SHA-256 faa63b94c1ef1e775825d4ed3ae2f2311c1bdb78578c290842129f83403408a5;
  post-patch SHA-256 a3375bd8cfc5d1b10c42e8e3e8c336ada15c0ee98ca896d41381d6de2a4a98ab)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean; standalone /tmp behavior check under E_ALL; diff review
  against backup; grep confirmed no remaining direct suppressed publish
  calls inside archiveThread().

Gate Decision (reviewer):
  PASS
  Scope: Completed
  Compatibility Contract: Satisfied
  Zero Functional Change: Verified
  Implementation Evidence: None
  Specification Status: APPROVED / FROZEN (unchanged)
  Architecture Expansion: Not Authorized
  Next Stage: RI-02 Strict Verification
```

---

## RI-02 Strict Verification

```text
Status: PASS (reviewer gate decision, 2026-07-03)

Boundary:
  Strict verification lives inside ArchivePublisher only.
  copy(): source is_file/is_readable -> copy() -> destination is_file ->
          size match -> sha256 match (spec 5.1).
  write(): written_bytes === strlen(content), LOCK_EX preserved (spec 5.2).
  archiveThread() only consumes boundary results and source-read/transform
  results; it contains no filesystem verification logic itself.

Specification Version:
  P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703

Declared Functional Change (this is not a zero-functional-change patch):
  archiveThread() now returns false, before the archive DB insert, when a
  required publish step fails verification. Eight return-false sites, each
  mapped to a spec 3.1 Failure Policy Table row (see SESSION_LOG traceability
  table). On such failure the C1a caller guard preserves the live thread.
  Threads with missing source HTML/JSON or missing/unreadable media now fail
  archiving instead of silently archiving incomplete artifacts and allowing
  live-thread deletion.

Valid thumbnail name interpretation (spec 1.1, not a spec change):
  thumb values 'spoiler' and 'file' are static-asset sentinels, and thumb
  may be absent/empty on legacy rows; these skip thumbnail copy. Legacy
  @copy silently did nothing for them, so filesystem outcome is identical.

Implementation Evidence:
  None. The sentinel-thumbnail case is resolved by the existing spec 1.1
  "valid thumbnail name" provision; no contract contradiction found.

Compatibility:
  Success-path behavior unchanged (URLs, JSON schema, DB schema, index,
  featureThread(), purgeArchive(), deleteFeatured() untouched).
  DB insert still occurs only after all publish steps verified (spec 2.2:
  failed attempts never claim completed archive state).

Not in RI-02 (deferred per RI series):
  staging, manifest (RI-03), failure evidence (RI-04), cleanup of
  partially published final artifacts (no attempt tracking yet; spec 3.3
  forbids deleting pre-existing finals), archive index verification
  (frozen open question 1), DB row verification, NAS/backends.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri02-20260703
  (pre-edit SHA-256 a3375bd8cfc5d1b10c42e8e3e8c336ada15c0ee98ca896d41381d6de2a4a98ab;
  post-patch SHA-256 5bc4d01a147f2717c3bbb9ead23f7345bdfa6d6be176631df3159c4a3084b306)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean; /tmp strict-semantics tests (success + failure paths, hash
  comparison); diff review against backup; static caller-invariant trace
  (functions.php:1915-1924, functions.php:1950-1959, mod/pages.php:3890-3894).

Gate Decision (reviewer, 2026-07-03):
  PASS
  Patch: RI-02 Strict Verification
  Declared Functional Change: Verified
  Boundary Contract: PASS
  Failure Contract: PASS
  Compatibility Contract: PASS
  Caller Invariant: PASS
  Implementation Evidence: None
  Specification: APPROVED / FROZEN
  Architecture Expansion: NOT AUTHORIZED
  Next Authorized Patch: RI-03 Manifest

Reviewer Observations (not blockers):
  A. Sentinel thumbnail values ('spoiler', 'file', absent thumb) are Legacy
     Compatibility, not an Implementation Bug; the specification already
     reserved "with a valid thumbnail name" (spec 1.1). Agreed: not
     Implementation Evidence; no specification reopening needed.
  B. No cleanup of partially published final artifacts is expected: without
     staging there is no safe cleanup; staging/cleanup arrive in RI-03/RI-04.
     This is Roadmap, not a defect.

Reviewer Note (recorded verbatim to preempt future misreading):
  RI-02 successfully validates that the frozen Failure Contract is
  implementable without reopening the Specification. The remaining
  limitations are expected consequences of features intentionally deferred
  to RI-03 and RI-04, not specification defects.

Authorization record (2026-07-03):

Authorization scope:
  Starting RI-02 is approved. No specific code change is pre-approved;
  the implemented patch must pass the RI-02 Reviewer Gate below.

RI-02 Reviewer Gate (success criterion):
  The functional changes introduced by RI-02 must be exactly those defined
  in the frozen Archive Writer Specification. No more. No less.
  Review criterion changes from "Zero Functional Change" to
  "Declared Functional Change exactly matches the Frozen Specification".

Reviewer Checkpoints:
  1. Boundary Check: verification exists only in the Publisher Boundary,
     not scattered back into archiveThread().
  2. Failure Contract Check: every new false return maps to a spec
     section 3.1 Failure Policy Table entry; no failure conditions
     outside the specification.
  3. Compatibility Check: archive URL, board URL, JSON schema, DB schema,
     featureThread(), purgeArchive() unaffected.
  4. Caller Invariant Check: Publisher verification fail -> archiveThread()
     returns false -> C1a guard -> live thread preserved.

Traceability requirement:
  Every new `return false;` must answer: "which Failure Contract entry
  is this?" If unanswerable, either the specification is missing a case
  or the implementation exceeded the specification.

Constraints:
  No architecture expansion authorized.
  No specification modification without Implementation Evidence.
```

## RI-03 Manifest

```text
Status: PASS (reviewer gate decision, 2026-07-03)

Boundary:
  New class ArchiveAttempt = attempt identity + manifest builder
  (spec 1.1 "C1b manifest builder"; helper classes allowed by spec 8).
  ArchivePublisher gains read-side helpers exists()/describe() per the
  spec 7.2 stable publish interface (exists/stat/sha256).
  All filesystem access stays inside the boundary classes.

Specification Version:
  P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703

Attempt Identity (the actual goal, per reviewer emphasis):
  attempt_id per spec 4.3: <board>-<thread_id>-<YYYYMMDDTHHMMSSZ>-<pid>-<rand6>
  staging root per spec 4.4 example: <board>/archive/.stage/<attempt_id>/
  manifest.json per spec 4.2, schema_version p3c1b-c1b-manifest-v1 (4.4),
  all spec 4.5 required attempt/artifact/verification fields present;
  values not yet produced by the RI-03 direct-publish model are null
  (staging_path, staging_* verification) or false (db.verified,
  index.verified), never fabricated.
  pre_existing_final recorded per artifact before overwrite (spec 3.3) -
  this plus the per-attempt staging root is the safe-cleanup association
  RI-04 needs.

Declared Functional Change:
  archiveThread() now creates an attempt (identity + staging root +
  initial manifest) before publishing, records every published artifact
  in the manifest, writes a pre-commit manifest checkpoint (status
  "verified") before the DB insert (spec 2.1 condition 8), and finalizes
  the manifest (status "completed", spec 6.6) before returning true.
  Seven new return-false sites, all mapped to spec 3.1 rows
  (manifest write failure x3 with error_log fallback; final verification
  failure x4 via addArtifact/describe). Manifest statuses used:
  staging -> verified -> completed (subset of spec 7.3).
  No external URL, DB schema, NAS, index, featureThread(), purgeArchive()
  change. Success path additionally writes manifest.json under
  archive/.stage/<attempt_id>/ (new files only; no existing path altered).

Implementation Evidence:
  None. Spec 4.3-4.5 implemented as written; no contradiction found.

Not in RI-03 (deferred per RI series and reviewer scope):
  staged artifact writes/promote, cleanup of staging roots (RI-04),
  failure stage/reason recording in manifest.failure (RI-04 evidence),
  DB row verification, index verification, TSV export (frozen open
  question 5), NAS/backends.

Observation for reviewer:
  Staging root location comes from the frozen spec 4.4 example and lives
  under the public archive tree; manifest content is metadata of already
  public files (paths/sizes/hashes). /virtuelles/archive/.stage/ currently
  returns 404 (not yet created in production). Whether nginx should deny
  dotfile paths is an infrastructure decision outside RI scope.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri03-20260703
  (pre-edit SHA-256 5bc4d01a147f2717c3bbb9ead23f7345bdfa6d6be176631df3159c4a3084b306;
  post-patch SHA-256 2712cd85372d8f9f4da686cdd30552c8009a0277d67ab2c2c6653d31151959bb)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean. /tmp lifecycle test: begin -> publish+addArtifact ->
  verified checkpoint -> completed finalize; manifest parsed back, schema
  version and all spec 4.5 artifact fields verified present, recorded
  sha256 matches the actual final file hash; attempt id format matches
  spec 4.3. Failure paths: unwritable staging parent -> begin() false
  (no warning emitted); describe() of missing file -> false. Diff review
  against backup (329-line diff, additions only as designed).

Gate Decision (reviewer, 2026-07-03):
  PASS
  Implementation Evidence: None (no specification reopening required)
  Architecture Expansion: None observed
  Reviewer assessment: RI-03 completed one of the most important
  foundations of the RI series - Attempt Identity - and established a
  reliable precondition for RI-04 Safe Cleanup and Failure Evidence.
  Specification: APPROVED / FROZEN (unchanged)
  Next Authorized Patch: RI-04 Failure Evidence

Authorization record (2026-07-03):

Authorization scope (reviewer wording):
  Implement exactly what the frozen specification defines; do not redesign.
    - Local attempt manifest (JSON).
    - Attempt identity.
    - Association between staging/manifest and cleanup.
    - Foundation for RI-04 Failure Evidence and Safe Cleanup.
  Constraints: no external URL change, no DB schema change, no NAS change,
  no archive behavior change beyond additions the manifest requires.

Reviewer emphasis:
  The goal of RI-03 is not "produce a manifest file" but "establish Attempt
  Identity". The manifest's value is that the system starts to know "which
  attempt is this archive run?" - which is what lets RI-04 safely clean only
  the current attempt's temp files, never touch pre-existing final
  artifacts, and leave matching failure evidence.

Gate: independent review after implementation. Frozen Specification
maintained; no architecture expansion authorized.
```

## RI-04 Failure Evidence

```text
Status: IMPLEMENTED - AWAITING REVIEW (2026-07-03)

Boundary:
  ArchiveAttempt::fail($stage, $reason, $context, $cleanup = true)
  All evidence recording and cleanup logic lives in ArchiveAttempt;
  archiveThread() failure sites call fail() and return its false.

Specification Version:
  P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703

Failure evidence (spec 3.4, exact field set):
  attempt_id, thread_id, board, stage, reason, artifact_type, source_path,
  staging_path, final_path, expected_size, expected_sha256, actual_size,
  actual_sha256, cleanup_attempted, cleanup_skipped,
  caller_action_expectation, timestamp_utc.
  Expected/actual size+hash auto-filled from the filesystem when paths are
  known and values were not supplied ("if available" per spec 3.4).
  caller_action_expectation is always live_thread_preserved: it is the one
  spec 3.4 value that is true for every caller, since archiveThread()
  cannot know whether clean() or mod_archive_thread() invoked it.

Evidence location (frozen open question 3, answered within RI scope as
spec 11 permits - not a specification change):
  <board>/archive/.evidence/<attempt_id>.json
  Archive-local (allowed by spec 1.1), outside every attempt staging root,
  therefore survives attempt cleanup and is excluded from it (spec 3.3).

Safe cleanup (spec 3.3/6.7/6.8):
  Removes only the current attempt staging root: unlink(manifest.json) +
  rmdir(staging_root). rmdir() only removes an empty directory, so final
  artifacts, DB rows, evidence, NAS artifacts, and unrelated files are
  structurally unreachable by the cleanup code path.
  Final artifacts are never auto-deleted; they are recorded in evidence as
  cleanup_skipped with pre_existing_final ownership from the RI-03
  manifest.
  Post-commit failure (finalize) uses cleanup=false per spec 6.7: staging
  root and manifest are preserved for manual consistency review.
  begin() failure remains error_log-only: spec 3.4 requires evidence for
  failures "after attempt creation".

Failure stage/reason wiring (14 sites, stages align with spec 7.3):
  stage:    html_source_read_failed, html_transform_failed,
            json_source_read_failed
  publish:  html_write_byte_count_mismatch, json_write_byte_count_mismatch,
            file_copy_or_verify_failed, thumb_copy_or_verify_failed
  verify:   final_artifact_describe_failed (x4),
            manifest_precommit_write_failed
  commit:   db_insert_failed (evidence recorded, then the existing DB hard
            error is preserved - allowed caller return per spec 3.1)
  finalize: manifest_finalize_write_failed (cleanup=false)

Declared Functional Change:
  On archive failure the system now records a failure evidence file and
  removes the current attempt's staging root (except post-commit). All
  caller-visible returns are unchanged from RI-02/RI-03: false, or the
  existing DB hard error. C1a caller invariant intact. Success-path
  behavior identical except evidence directory creation on first failure
  ever occurs; no external URL, DB schema, NAS, index, featureThread(),
  purgeArchive() change.

Implementation Evidence:
  None. Spec 3.3/3.4/6.7/6.8 implemented as written.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri04-20260703
  (pre-edit SHA-256 2712cd85372d8f9f4da686cdd30552c8009a0277d67ab2c2c6653d31151959bb;
  post-patch SHA-256 fdc1eb5386d6ef594148d2185204c0836618030549f7bfaef43825b4e2d7ad55)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean. /tmp tests (E_ALL): fail() returns false; staging root
  removed on cleanup; final artifact untouched by cleanup; evidence file
  created outside staging with all spec 3.4 fields present; auto-described
  expected sha256 matches actual source hash; cleanup_skipped carries
  final_path + pre_existing_final; finalize-mode (cleanup=false) preserves
  the staging root. Diff review against backup (141 changed lines).

Gate Decision (reviewer, 2026-07-03):
  PASS
  Status: APPROVED
  Implementation Evidence: None
  Specification: APPROVED / FROZEN
  Architecture Expansion: None
  RI Series: COMPLETE
  Reviewer reasoning: failure evidence established; cleanup limited to the
  current attempt; caller invariant preserved; nothing exceeds the Frozen
  Specification; no new architecture introduced.

Authorization record (2026-07-03):

Authorization scope (reviewer wording):
  Implement failure evidence recording and safe cleanup only.

Inputs:
  RI-02 failure points / spec 3.1 Failure Policy Table
  RI-03 attempt identity
  RI-03 manifest and pre_existing_final ownership data

Required behavior:
  On failure, record evidence with attempt id, thread id, board, stage,
  reason, relevant paths, expected/actual size/hash where available,
  cleanup flags, caller action expectation, and UTC timestamp.
  Cleanup may remove only the current attempt staging root and
  current-attempt temp files.
  Cleanup must not remove final artifacts, pre-existing artifacts, DB
  rows, NAS artifacts, old evidence, or unrelated files.
  archiveThread() failure must still return false or hard error according
  to the frozen specification.
  C1a caller invariant must remain intact: failed archive must preserve
  the live thread.

Not authorized:
  NAS changes, nginx/Docker changes, DB schema changes, archive URL
  changes, specification expansion, C2 transaction engine, RI-05 or
  final review work.

After RI-04: next step is Phase 3C-1B Final Verification Review
(RI-01 through RI-04 versus the Frozen Specification), not C2.
```

---

## Phase 3C-1B Final Verification Review

```text
Date: 2026-07-03
Type: read-only review of RI-01 through RI-04 against the Frozen
Specification (P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703).
Full matrix: SESSION_LOG.md entry "Phase 3C-1B Final Verification Review".

Integrity: backup chain contiguous (faa63b94 -> a3375bd8 -> 5bc4d01a ->
2712cd85 -> fdc1eb53); php -l clean on archive.php, functions.php,
mod/pages.php; C1a guards intact; cumulative diff confined to file header
and archiveThread() - purgeArchive/featureThread/deleteFeatured/index
functions provably untouched.

Success Contract (2.1): conditions 1-4, 7, 8, 12, 15 MET; 5, 6, 9, 10
ADAPTED (verified direct publish instead of staged-write+promote); 11
PARTIAL (per-artifact verification at publish, no whole-set re-pass);
13 deferred (db.verified=false recorded); 14 partial (rebuilt, not
verified; frozen open question 1).

Failure Contract (3): implemented rows all evidence-backed and stage-
mapped; staging/promote rows unreachable in direct model; index rebuild
failure and auto-feature failure remain legacy hard errors (safe
direction, thread preserved) - recorded as future-work findings F3/F4.

Manifest (4): MET. Verification policy (5): MET/PARTIAL as recorded
honestly in manifests. Lifecycle (6): MET in collapsed form; 6.7/6.8
boundaries MET. Future compatibility (7): stable interfaces all present;
all filesystem access centralized for C2 backend replacement.
Compatibility Contract (8): all items verified. RI series rules (9): MET.

Findings for future work (F1-F7, none blocking): staged-write model,
DB row verification, index verification, auto-feature isolation,
end-to-end regression, retention/nginx dotfile policy, TSV export.

Verdict (implementer self-review): RI-01..04 conform to the Frozen
Specification within authorized RI scope; all gaps are recorded
deferrals, authorized adaptations, or protected legacy behavior.
No Implementation Evidence in any patch or in this review.
The specification survives its reference implementation unamended.

Specification: APPROVED / FROZEN (unchanged)
Architecture Expansion: none
C2: not started

Reviewer acceptance (2026-07-03): PASS
  Frozen Specification: IMPLEMENTATION VERIFIED
  F1-F7: all accepted as Future Work, none is a Blocker or a
  Specification Failure (F1 staged publish = C2 scope; F3 index verify =
  future improvement; F5 production E2E = validation, not architecture).
  Reviewer basis: every step from Architecture -> Specification ->
  RI-01..04 -> Final Verification carried a gate, rollback, review,
  ledger, and session log; no genuine Implementation Evidence ever
  overturned the Specification.

Final phase declaration (reviewer, 2026-07-03):
  Phase 3C-1B Status: COMPLETE
  Architecture: COMPLETE
  Specification: IMPLEMENTATION VERIFIED
  Reference Implementation: RI-01 PASS / RI-02 PASS / RI-03 PASS / RI-04 PASS
  Final Verification: PASS
  Current Active Patch: None
  Phase Status: CLOSED
  Next Engineering Phase: C2 - Storage Backend Externalization
  (new engineering work, not a continuation of Phase 3C-1B)
```

---

# Phase 3C-2 Reference Implementation History

Governance:

```text
Specification: .ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
Specification ID: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Specification Status: APPROVED / FROZEN
Rule: one patch at a time; each patch requires its own START gate,
      implementation, review, PASS, and return to Current Active Patch: None.
```

## C2-RI-01 Backend Interface + LocalFilesystemBackend

```text
Status: PASS (reviewer gate decision, 2026-07-03)

Boundary:
  Add ArchiveStorageBackend interface below the existing ArchivePublisher
  boundary.
  Add LocalFilesystemBackend implementing copy/write/exists/describe/publicUrl.
  ArchivePublisher keeps the same public static methods and delegates to the
  local backend.
  Scope: /srv/majeur/inc/archive.php header publisher/backend boundary only.
  archiveThread() and class Archive body unchanged byte-for-byte.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  Zero. Local filesystem behavior, strict verification, return values,
  LOCK_EX write behavior, error suppression, manifest/evidence callers,
  archiveThread() control flow, public URLs, DB schema, nginx, Docker, NAS,
  featureThread(), purgeArchive(), deleteFeatured(), and buildArchiveIndex()
  are unchanged.

Implementation Evidence:
  None. The frozen C2 specification was implementable as written for RI-01.

Compatibility:
  Preserved. ArchivePublisher::copy/write/exists/describe still return the
  same values for the same local filesystem conditions. publicUrl() exists as
  reserved C2 surface and returns the local target path as an internal
  descriptor; it is not used to change URLs.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c2-ri01-20260703
  (pre-edit SHA-256 fdc1eb5386d6ef594148d2185204c0836618030549f7bfaef43825b4e2d7ad55;
  post-patch SHA-256 724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean on /srv/majeur/inc/archive.php.
  Boundary behavior test PASS on production file:
    ArchivePublisher::copy()
    ArchivePublisher::write()
    ArchivePublisher::exists()
    ArchivePublisher::describe()
    ArchivePublisher::publicUrl()
  class Archive section unchanged byte-for-byte from backup.
  Production file hash matches verified work file.
  Production owner/group/mode preserved as nobody:nogroup 775.

Gate Decision (reviewer, 2026-07-03):
  PASS
  Reviewer confirmation: PASS approved by user/reviewer on 2026-07-03.
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next possible patch: C2-RI-02 Local Backend Selection Wiring, only after a
  separate START gate.
```

## C2-RI-02 Local Backend Selection Wiring

```text
Status: PASS (implementation verification, 2026-07-03)

Authorization:
  User/reviewer authorized C2-RI-02 START on 2026-07-03.
  Scope locked to local backend selection wiring only.

Boundary:
  ArchivePublisher gained local-only selection helpers:
    BACKEND_LOCAL
    selectedBackendName()
    createBackend($backend_name)
  Default backend remains LocalFilesystemBackend.
  Accepted configured values: local, local-filesystem.
  Any other configured backend value falls back to local.
  No external backend class exists.
  archiveThread() and class Archive body unchanged byte-for-byte.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  Zero. Local filesystem behavior, strict verification, return values,
  LOCK_EX write behavior, manifest/evidence callers, archiveThread()
  control flow, public URLs, DB schema, nginx, Docker, NAS, featureThread(),
  purgeArchive(), deleteFeatured(), and buildArchiveIndex() are unchanged.

Implementation Evidence:
  None. The frozen C2 specification was implementable as written for RI-02.

Compatibility:
  Preserved. Default config, explicit local config, and an unauthorized
  ssh-sftp config all use LocalFilesystemBackend and preserve the same
  ArchivePublisher behavior.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c2-ri02-20260703
  (pre-edit SHA-256 724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc;
  post-patch SHA-256 cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean on staging work file and production file.
  Selection/behavior tests PASS:
    default config -> local backend behavior
    storage_backend=local -> local backend behavior
    storage_backend=ssh-sftp -> fallback local backend behavior
  class Archive section unchanged byte-for-byte from backup.
  Production file hash matches verified work file.
  Production owner/group/mode preserved as nobody:nogroup 775.

Gate Decision:
  PASS
  Reviewer confirmation: PASS approved by user/reviewer on 2026-07-03.
  Verified by reviewer: backend selection abstraction established; default
  backend remains LocalFilesystemBackend; invalid backend safely falls back
  to local; archiveThread() unchanged; no behavior change; no
  Implementation Evidence.
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next authorized patch: C2-RI-03 Manifest Schema vNext For Legs.
```

## C2-RI-03 Manifest Schema vNext For Legs

```text
Status: PASS (reviewer gate decision, 2026-07-03)
  (2026-07-03)

Authorization:
  User/reviewer authorized C2-RI-03 as the next patch on 2026-07-03 after
  confirming C2-RI-02 PASS.

Boundary:
  Manifest schema version changed to p3c2-storage-backend-manifest-v1.
  Attempt phase changed to Phase 3C-2.
  ArchiveAttempt::addArtifact() now records a local primary leg for each
  artifact under artifacts[].legs[0].
  Existing artifact top-level fields are preserved for RI-04 cleanup and
  evidence compatibility.
  Scope: manifest shape only.
  archiveThread() and class Archive body unchanged byte-for-byte.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  Manifest shape only. Archive artifacts, local filesystem behavior,
  ArchivePublisher behavior, public URLs, DB schema, nginx, Docker, NAS,
  featureThread(), purgeArchive(), deleteFeatured(), buildArchiveIndex(),
  timeout/retry behavior, and archiveThread() control flow are unchanged.

Implementation Evidence:
  None. The frozen C2 specification was implementable as written for RI-03.

Compatibility:
  Preserved. Existing top-level artifact fields final_path and
  pre_existing_final remain available to failure cleanup/evidence. New local
  leg fields record the required primary local leg without adding any
  external backend or dual-write behavior.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c2-ri03-20260703
  (pre-edit SHA-256 cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719;
  post-patch SHA-256 85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean on staging work file and production file.
  Manifest lifecycle test PASS on staging and production:
    schema_version p3c2-storage-backend-manifest-v1
    attempt.phase Phase 3C-2
    artifacts[].legs[0].leg_name local
    backend_type local-filesystem
    backend_role primary
    required true
    attempted true
    success true
    path_or_remote_path final local path
    public_url local path descriptor
    size_bytes and sha256 match final artifact
    verification_success true
    failure_stage/failure_reason null
  class Archive section unchanged byte-for-byte from backup.
  Production file hash matches verified work file.
  Production owner/group/mode preserved as nobody:nogroup 775.

Gate Decision:
  PASS
  Reviewer confirmation: PASS approved by user/reviewer on 2026-07-03.
  Verified by reviewer: manifest schema evolved to leg model; local primary
  leg established; legacy compatibility preserved; archiveThread()
  unchanged; no behavior change; no Implementation Evidence.
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next authorized patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By
  Default.
```

## C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default

```text
Status: PASS (reviewer gate decision, 2026-07-03)
  (2026-07-03)

Authorization:
  User/reviewer authorized C2-RI-04 as the next patch on 2026-07-03 after
  confirming C2-RI-03 PASS.

Boundary:
  Add SshSftpBackendHarness implementing ArchiveStorageBackend.
  Harness is disabled by default and fails closed.
  ArchivePublisher selection cannot activate SshSftpBackendHarness.
  No ssh-sftp createBackend() case was added.
  No transport command is executed.
  No NAS path is written.
  No dual-write path is added.
  archiveThread() and class Archive body unchanged byte-for-byte.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  Zero in production/default path. Local ArchivePublisher behavior remains
  local-only. The new harness is direct-testable but unreachable from
  ArchivePublisher selection.

Implementation Evidence:
  None. The frozen C2 specification was implementable as written for RI-04
  as a disabled harness.

Compatibility:
  Preserved. storage_backend=ssh-sftp still falls back to local because
  selection wiring remains local-only. The harness redacts secrets and
  exposes timeout/remote-description verification helpers without performing
  network or filesystem writes.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c2-ri04-20260703
  (pre-edit SHA-256 85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13;
  post-patch SHA-256 30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean on staging work file and production file.
  Production selection remains local PASS with storage_backend=ssh-sftp.
  Disabled harness fail-closed PASS:
    copy/write/exists/describe return false
    publicUrl returns null
    write does not create target file
  Timeout helper PASS:
    connect, transfer, remote sha256, and overall artifact timeouts are
    configurable and default to spec values when omitted.
  Remote sha256 description helper PASS:
    size+sha256 match returns true
    size mismatch returns false
  Secret redaction PASS:
    password/private_key/passphrase/token are not emitted by
    redactedDescription().
  class Archive section unchanged byte-for-byte from backup.
  Production file hash matches verified work file.
  Production owner/group/mode preserved as nobody:nogroup 775.

Gate Decision:
  PASS
  Reviewer confirmation: PASS approved by user/reviewer on 2026-07-03.
  Verified by reviewer: SSH/SFTP backend abstraction established; harness
  implemented; fail-closed by default; no backend activation; no NAS writes;
  no dual-write; archiveThread() unchanged; no Implementation Evidence.
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next authorized patch: C2-RI-05 Optional External Dual-Write, Disabled By
  Default.
```

## C2-RI-05 Optional External Dual-Write, Disabled By Default

```text
Status: PASS (reviewer gate decision, 2026-07-03)
  (2026-07-03)

Authorization:
  User/reviewer authorized C2-RI-05 as the next patch on 2026-07-03 after
  confirming C2-RI-04 PASS.
  Reviewer gate changed from Zero Functional Change to:
    Declared Functional Change == Frozen C2 Specification

Boundary:
  Add optional external dual-write policy after local publish success.
  Default policy disabled: external_dual_write.enabled=false in manifest and
  no fabricated external per-artifact success.
  When enabled, local leg remains primary/authoritative/required.
  External leg is replica/non-authoritative/optional.
  External failure does not convert local publish success into archive
  failure.
  External pass/fail is recorded as an additional artifact leg.
  Manifest and evidence/local cleanup compatibility preserved.
  archiveThread() and class Archive body unchanged byte-for-byte.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  Optional external dual-write behavior is now present when explicitly
  configured by external_dual_write_enabled=true. Default production behavior
  remains local-only. This functional change exactly matches the frozen C2
  specification: local primary, external optional, archive success may
  continue on optional external failure, and manifest records each leg.

Implementation Evidence:
  None. The frozen C2 specification was implementable as written for RI-05.

Compatibility:
  Preserved for default production configuration. Existing local artifact
  creation, ArchivePublisher local behavior, public URLs, DB schema, nginx,
  Docker, featureThread(), purgeArchive(), deleteFeatured(),
  buildArchiveIndex(), and archiveThread() control flow are unchanged.

Rollback:
  projects/zawarudo-board/backups/archive.php.bak-phase3c2-ri05-20260703
  (pre-edit SHA-256 30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6;
  post-patch SHA-256 5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314)

Changed file:
  /srv/majeur/inc/archive.php

Verification:
  php -l clean on staging work file and production file.
  Disabled default policy PASS:
    external_dual_write.enabled=false
    manifest records only the local leg
    no fabricated external success
  Required reviewer scenario PASS:
    Local PASS -> External FAIL -> Archive SUCCESS ->
    Manifest records external failure
  Required reviewer scenario PASS:
    Local PASS -> External PASS ->
    Manifest records both legs PASS
  class Archive section unchanged byte-for-byte from backup.
  Production file hash matches verified work file.
  Production owner/group/mode preserved as nobody:nogroup 775.

Gate Status:
  Implementation verification: PASS
  Reviewer confirmation: PASS
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next authorized patch: C2-RI-06 Optional External Dual-Write Rehearsal.
```

## C2-RI-06 Optional External Dual-Write Rehearsal

```text
Status: PASS (reviewer gate decision, 2026-07-03)
  (2026-07-03)

Authorization:
  User/reviewer confirmed C2-RI-05 PASS and authorized C2-RI-06 Optional
  External Dual-Write Rehearsal as the next patch on 2026-07-03.

Boundary:
  Rehearsal only.
  No new production functionality.
  No new backend architecture.
  No production code edit.
  Exercise the existing C2-RI-05 optional external dual-write pipeline against
  a non-production local root and non-production external root under /tmp.

Specification Version:
  P3C2-STORAGE-BACKEND-SPEC-20260703

Declared Functional Change:
  None. C2-RI-06 validates the C2-RI-05 behavior but does not modify
  /srv/majeur/inc/archive.php or enable any production external backend.

Implementation Evidence:
  None requiring specification change. The frozen C2 specification was
  sufficient for the rehearsal.

Artifacts:
  Rehearsal script:
    staging/phase3c2-ri06-rehearsal.php
  Rehearsal summary:
    staging/phase3c2-ri06-rehearsal/evidence.json
  Non-production local root:
    /tmp/phase3c2-ri06-rehearsal/local/
  Non-production external root:
    /tmp/phase3c2-ri06-rehearsal/external/

Verification:
  php -l staging/phase3c2-ri06-rehearsal.php:
    No syntax errors detected
  Rehearsal execution:
    PASS
  Local PASS -> External PASS:
    manifest completed and records both local primary and external optional
    replica legs.
  Evidence:
    forced failure wrote evidence under non-production
    /tmp/phase3c2-ri06-rehearsal/local/archive/.evidence/.
  Rollback:
    external_dual_write_enabled=false created a local-only manifest with one
    local leg.
  Production code hash after rehearsal:
    5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314

Not performed:
  Production archive.php modification.
  NAS write.
  SSH/SFTP production activation.
  nginx/Docker/DB/public URL change.
  transaction persistence / resume / queue / async retry.
  C3 or object storage work.

Gate Status:
  Implementation verification: PASS
  Reviewer confirmation: PASS
  Specification: APPROVED / FROZEN
  Implementation Evidence: None
  Architecture Expansion: None
  Current Active Patch: None
  Next patch: None authorized.
```

## Phase 3C-2 Reference Implementation Closure

```text
Decision: PASS
Status: CLOSED
Implementation Status: IMPLEMENTATION VERIFIED
Reviewer Decision Date: 2026-07-03

Patch decisions:
  C2-RI-01 Backend Interface: PASS
  C2-RI-02 Backend Selection: PASS
  C2-RI-03 Manifest vNext: PASS
  C2-RI-04 SSH/SFTP Harness: PASS
  C2-RI-05 Optional Dual-write: PASS
  C2-RI-06 Rehearsal: PASS

Closure findings:
  Reference Implementation completed without requiring Specification
  modification.
  No Implementation Evidence requiring Architecture Review was discovered.
  C2-RI-06 was rehearsal only and did not modify production archive.php.
  Production archive.php hash remained:
    5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
  No unauthorized production infrastructure change.
  No NAS write.
  No nginx/Docker/DB/public URL change.
  No C3/object storage work.

Next phase:
  Phase 3D Production Rollout Planning.
  This is Deployment Engineering, not Reference Implementation.
  Required topics: pilot deployment, feature flag activation, observation,
  rollback, and production evidence.
```
