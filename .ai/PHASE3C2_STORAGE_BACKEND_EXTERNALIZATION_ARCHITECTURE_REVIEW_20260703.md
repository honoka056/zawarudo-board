# Phase 3C-2 Storage Backend Externalization Architecture Review

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-2 (successor phase; formerly sketched as "Phase 3C-1B-C2")
**Review ID:** P3C2-STORAGE-BACKEND-ARCH-REVIEW-20260703-001
**Created UTC:** 2026-07-03
**Status:** ARCHITECTURE REVIEW - AWAITING REVIEWER DECISION

## 0. Scope And Boundary

Phase 3C-1B is CLOSED with status IMPLEMENTATION VERIFIED (DECISIONS.md
2026-07-03). Phase 3C-2 START was approved with the current stage limited to
Architecture.

This session's constraints (reviewer wording):

```text
Do not modify production.
Do not replace Local Filesystem.
Do not introduce NAS writes.
Produce Architecture Review only.
After Architecture Review, submit a new Frozen Specification before any
implementation begins.
```

This document authorizes nothing. It is input to the future Phase 3C-2
Frozen Specification.

Naming note: earlier documents used "Phase 3C-1B-C2" for the transaction
engine concept and, in older forbidden-lists, "Phase 3C-2" for the next sync
batch stage of the superseded P3C1A-SYNC route. The reviewer has now assigned
"Phase 3C-2" to Storage Backend Externalization; that assignment supersedes
both older usages.

## 1. Inputs

```text
Code (production, read-only):
  /srv/majeur/inc/archive.php  (post RI-04, sha256 fdc1eb53...)
  /srv/majeur/inc/functions.php, /srv/majeur/inc/mod/pages.php (C1a guards)

Documents:
  PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md (frozen, verified;
    sections 7.1-7.3 are the designed-for-C2 compatibility surface)
  PHASE3C1B_C2_ARCHIVE_TRANSACTION_ENGINE_CONCEPT_20260703.md (concept note)
  ARCHITECTURE_PIVOT_NOTICE_PHASE3C1B_20260703.md (why externalization)
  PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md
    (Option A-D analysis; addendum: C1 local verified publish -> C2 NAS
    public archive tree backend -> C3 cutover planning)
  RI_IMPLEMENTATION_HISTORY.md (RI-01..04 PASS; findings F1-F7)
  Milestone snapshot: git tag phase3c1b-complete, commit 25562b5

Infrastructure context (recorded in earlier phases; re-verify during spec):
  NAS public archive tree: /srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}
  Read path for /virtuelles/archive/src/: nginx local-first with NAS fallback
    (Phase 2C); archive src media partially cut over in Phase 3A/3B batches.
  Media reach the NAS today via operator-run batch/rsync flows, not via the
  archive writer.
```

## 2. Current State (post Phase 3C-1B)

### 2.1 Writer-side boundary (what C1 built for C2)

```text
ArchivePublisher (publish boundary, local filesystem):
  copy($source, $destination)   -> verified copy (exist/readable, size, sha256)
  write($destination, $content) -> strict write (byte count, LOCK_EX)
  exists($path)                 -> is_file
  describe($path)               -> {size_bytes, sha256}

ArchiveAttempt (attempt identity + manifest + failure evidence):
  begin() / addArtifact() / setStatus() / setCommitted() / write() / fail()
  attempt id, staging root archive/.stage/<attempt_id>/, manifest.json,
  evidence archive/.evidence/<attempt_id>.json, safe cleanup,
  pre_existing_final ownership tracking.

Archive::archiveThread():
  consumes only the boundary above; all 14 failure sites mapped to the
  frozen Failure Policy Table; C1a callers preserve live threads on !== true.
```

Everything `archiveThread()` does to storage already flows through four
boundary methods plus the attempt manifest/evidence writers. This is the
designed insertion point for backend externalization (spec 7.2).

### 2.2 Local consumer inventory (critical constraint)

The archive writer is not the only code that touches the local archive tree:

```text
purgeArchive()        unlink local archive/{src,thumb,res} files
featureThread()       read local archive HTML; copy local archive media to
                      featured/mod_archive trees
deleteFeatured()      unlink local featured/mod_archive files
buildArchiveIndex()   file_write local archive/index.html
public read path      nginx serves local archive tree first (NAS fallback
                      exists for archive/src only, per Phase 2C)
```

Consequence: any design in which new artifacts exist ONLY on an external
backend breaks purge, feature, index, and (for res/thumb) public reads.
This constraint shapes the recommendation in section 6.

### 2.3 The problem being solved

From the pivot notice: as long as archive generation writes only locally,
new archive output accumulates as unsynced local VPS state, and every sync
baseline drifts (observed: 67 -> 218 files before one execution approval).
Externalization means the writer itself can place verified output on the
external archive tree, removing the sync layer as a growth path.

## 3. Objective

```text
Make the archive publish backend pluggable so that a future, separately
approved decision can point archive writes at an external storage target
without touching archiveThread(), the success/failure contracts, the
manifest/evidence semantics, or the C1a caller invariant.
```

Phase 3C-2 deliverable is the pluggability and one externally-usable
backend implementation path - not the cutover itself (that is C3-style
future work with its own gates).

## 4. Target Architecture

### 4.1 Backend interface (engine/backend split)

Follow the concept note's split. The attempt/verification engine keeps
owning contract logic; backends own transport.

```text
interface ArchiveStorageBackend
  putFile($source_local_path, $target_path)      // copy semantics
  putContent($bytes, $target_path)               // write semantics
  exists($target_path)
  describe($target_path)                         // {size_bytes, sha256}
  read($target_path)                             // for verification/feature
  delete($target_path)                           // restricted; never called
                                                 // by failure handling
  publicUrl($target_path)                        // reserved for C3 cutover

Engine (ArchivePublisher + ArchiveAttempt) owns:
  strict verification rules, byte-count semantics, manifest, evidence,
  attempt identity, cleanup boundaries, failure mapping.

Backend owns:
  transport, path mapping, atomicity primitives (temp+rename where the
  transport supports it), backend-specific stat/hash, timeouts.
```

Mapping from today's code: `ArchivePublisher::copy/write/exists/describe`
become thin delegations to the configured backend; `LocalFilesystemBackend`
reproduces current behavior byte-for-byte. The RI-01 pattern (wrapper with
zero functional change) applies again one level down.

### 4.2 Backend selection model

```text
Config-driven, default local:
  $config['archive']['storage_backend'] = 'local'   (default, only value
                                                     implemented first)

Per-destination-class routing reserved in the design:
  res / src / thumb may be externalized at different times, because the
  cutover history is already per-class (src partially on NAS; res/thumb
  local-only). The spec should define routing by artifact destination
  class, defaulting all classes to local.
```

### 4.3 Verification across backends

```text
Local backend:    current RI-02 semantics unchanged.
Remote backends:  verification must use backend primitives
                  (describe/exists on the backend), never local stat of a
                  remote target. The frozen verification matrix (spec 5)
                  stays the contract; only the primitive provider changes.
```

### 4.4 Manifest and evidence

```text
Per-artifact manifest entries gain backend identity (e.g. backend: local |
nas-...). This is a manifest schema addition -> new schema version string,
to be fixed in the Phase 3C-2 Frozen Specification. Evidence records gain
the same field. Attempt/staging/evidence files themselves remain local:
they are operator-facing state, not published artifacts.
```

## 5. Candidate Backend Options

Evaluated per the pivot-notice criteria (scope, reliability, code impact,
maintenance, extensibility, failure behavior, rollback complexity).

```text
B1 Local filesystem (reference implementation)
   Scope: extraction refactor only. Reliability: current. Rollback: trivial.
   Role: default backend and permanent fallback. Not optional.

B2 NAS via mounted filesystem on the VPS (NFS or SSHFS)
   + Reuses all local-filesystem semantics including temp+rename atomicity.
   + Smallest backend code (path prefix swap).
   - Mount availability becomes a runtime dependency of the posting flow
     (archiveThread runs inside clean() during posting); a hung NFS/SSHFS
     mount can block PHP workers, which is worse than a clean failure.
   - Mount management is production infrastructure work (fstab/systemd),
     with its own approval surface.

B3 NAS via SSH/SFTP push from PHP
   + No kernel mount; failures are clean, timeout-bounded errors -> maps
     naturally to the frozen failure contract (false, evidence, thread
     preserved).
   + Transport already proven operationally (rsync/SSH mirror flows).
   - Per-file round-trips add latency to archiving of media-heavy threads.
   - Remote sha256 verification needs a remote command or read-back;
     must be specified precisely.
   - New dependency decision (phpseclib vs proc-based ssh/scp).

B4 Dual-write: local (authoritative) + external (replica), verify both
   + Local tree stays complete -> purge/feature/index/public reads keep
     working unchanged (section 2.2 constraint satisfied).
   + External failure can be policy-selectable: warn-and-continue
     (replica lag recorded in manifest/evidence) or hard-fail; safe default
     is warn during introduction, promote to required before any cutover.
   + Directly kills baseline drift: every new artifact lands on the NAS at
     publish time; the historical rsync mirror becomes reconciliation only.
   + Rollback = disable external leg; local behavior identical.
   - Write amplification (acceptable: archive writes are low-volume).
   - Needs explicit consistency rules for partial success (specified via
     manifest per-leg verification results).
   B4 is a MODE built on top of B2-or-B3 transport, not a third transport.

B5 Object storage (Cloudflare R2 / S3)
   Strategic candidate per the blueprint's NAS + R2 hybrid direction, but
   blocked on the standing "measure first" decisions (request volume,
   cache hit) and different URL semantics. Keep the interface compatible
   (publicUrl, describe), do not implement in the first C2 series.
```

## 6. Recommendation

```text
R1. Extract ArchiveStorageBackend + LocalFilesystemBackend first, zero
    functional change (RI-01 pattern, one level down). Local remains the
    default and the permanent fallback.

R2. First externalization mode: B4 dual-write (local authoritative +
    external replica), with the external leg initially optional
    (warn-and-record), promotable to required by a later decision.
    Rationale: it is the only option that satisfies the local consumer
    inventory (2.2) without touching purge/feature/index/nginx, and it
    removes sync drift immediately.

R3. External transport: decide B2 vs B3 in the Frozen Specification after
    one focused ops assessment (mount-hang risk vs per-file latency).
    Default leaning: B3 (SSH push) because failure behavior maps cleanly
    onto the frozen failure contract and adds no kernel-level coupling to
    the posting flow.

R4. Defer B5 (R2/object storage) and any public URL change to C3-style
    future phases; keep publicUrl() in the interface so the contract does
    not need reshaping later.

R5. Keep the C2 series in the RI discipline: gate per patch, START separate
    from code approval, backup chain, ledger, declared-functional-change
    statements, One Patch At A Time.
```

Illustrative patch series shape (NOT authorized; the spec will fix it):

```text
C2-RI-01  Backend interface + LocalFilesystemBackend, zero functional change
C2-RI-02  Config-driven backend selection, local-only values accepted
C2-RI-03  External backend implementation behind a disabled flag + test
          harness against a non-production target
C2-RI-04  Dual-write mode (external leg optional), manifest/evidence
          schema vNext, staging-area rehearsal
(then)    separate cutover/promotion decisions - not part of C2-RI
```

## 7. Risk Analysis

```text
K1 Posting-flow coupling: archiveThread runs inside clean() during posting.
   A slow/hung external backend degrades posting. Mitigations: B3 timeouts,
   optional-leg dual-write, and the C1a guard (failure = thread preserved,
   never data loss). A hung mount (B2) is the worst case - main reason R3
   leans B3.
K2 Split-brain: local and external trees diverge (external leg down).
   Mitigation: per-leg verification results in the manifest; replica lag is
   recorded evidence, and the old rsync mirror remains as reconciliation.
K3 Secrets/credentials for SSH push live in production config; handle under
   existing instance-config practices; never in the docs repo (milestone
   snapshot precedent: secrets excluded from git).
K4 Local consumers (purge/feature) mutate only the local tree in C2 ->
   external replica keeps purged/featured artifacts until reconciliation
   rules exist. Acceptable while local is authoritative; must be specified
   before any leg promotion.
K5 Scope creep risk: transaction persistence / resume / queue workers from
   the C2 concept note are NOT required for backend externalization. Keep
   them out of the first C2 spec unless the reviewer explicitly expands
   scope.
```

## 8. Compatibility Contract Carry-Over

The Phase 3C-1B contract items remain binding for all C2 work, plus new
invariants:

```text
Everything in spec 8 of P3C1B-C1B-ARCHIVE-WRITER-SPEC-20260703, unchanged.
Local filesystem remains the default backend and the rollback target.
Public archive URLs and board URLs unchanged in C2 (URL changes are C3+).
Attempt identity, manifest lifecycle, evidence semantics, failure mapping,
and the C1a caller invariant survive backend substitution unchanged.
purgeArchive()/featureThread()/deleteFeatured()/buildArchiveIndex() remain
local-tree consumers and must keep working without modification in C2.
```

## 9. Open Questions For The Frozen Specification

```text
Q1 Transport: B2 mount vs B3 SSH push (R3 leans B3; needs ops assessment).
Q2 Dual-write external-leg policy at introduction: warn-and-record vs
   hard-fail (recommendation: warn first, promote later by decision).
Q3 Per-destination-class routing granularity (res/src/thumb) - in first
   spec or reserved-only?
Q4 Remote verification method for B3: remote sha256 command vs read-back
   hash vs size-only (spec 5 says sha256; define the remote mechanism).
Q5 Manifest schema vNext: field names for backend identity and per-leg
   verification results.
Q6 Timeout/retry budget for the external leg inside the posting flow.
Q7 Reconciliation ownership: does the legacy rsync mirror remain the
   reconciliation tool, and under whose runbook?
Q8 Test harness target: which non-production destination stands in for the
   NAS during C2-RI testing?
```

## 10. Decision Gate

Requested reviewer decisions before specification drafting:

```text
D1 Accept/adjust the recommendation set R1-R5 (especially R2 dual-write as
   the first externalization mode and R3's B3 leaning).
D2 Confirm C2 scope excludes transaction persistence/resume/queue concepts
   (K5) unless explicitly expanded.
D3 Authorize drafting of the Phase 3C-2 Frozen Specification on the
   accepted option set.
```

## 11. Authorization Boundary

```text
Production modification authorized: NO
Local filesystem replacement authorized: NO
NAS write authorized: NO
Implementation authorized: NO
Next artifact: Phase 3C-2 Frozen Specification (after reviewer decision)
```
