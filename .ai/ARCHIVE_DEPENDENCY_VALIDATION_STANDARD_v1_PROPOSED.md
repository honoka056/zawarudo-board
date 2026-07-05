# Archive Dependency Validation Standard (ADVS) v1.0 Proposed

**Status:** Proposed  
**Technical Review:** PASS  
**Document Review:** PASS  
**Promotion Draft -> Proposed:** COMPLETE  
**Promotion Proposed -> Approved:** DEFERRED  
**Current reference implementation candidate:** Zawarudo Board Phase 3C

This document is a proposed governance standard. It does not authorize execution, cleanup, rollback, symlink rename, nginx reload, Cloudflare change, NAS change, Batch03 work, or any production operation.

## 1. Purpose

ADVS defines a repeatable governance model for validating changes that affect archive serving dependencies.

The standard exists to ensure that archive serving independence, operational stability, evidence integrity, rollback readiness, and cleanup boundaries are validated before irreversible or hard-to-reverse data lifecycle actions occur.

ADVS separates:

- design validity, established by technical review of the standard;
- operational validity, established by a reference implementation in production;
- data lifecycle management, performed only after serving and stability evidence are accepted.

## 2. Scope

ADVS applies to any change that can alter where archive media is served from, or whether archive media remains available.

Normative applicability rule:

```text
If the change can alter where /virtuelles/archive/src/* is served from, or whether it remains available, ADVS applies.
```

Applicable changes include:

- Archive Storage Migration
- Storage Backend Replacement
- Archive Routing Change
- Archive Dependency Removal
- Object Storage Migration, such as Cloudflare R2
- CDN Origin Routing Change, when it affects archive serving dependency
- NAS replacement or archive-origin replacement
- Linode Volume retirement

Non-applicable changes include:

- general PHP feature changes
- archive page UI changes
- archive metadata updates
- maintenance that does not affect archive serving dependency
- documentation-only changes
- staging-only work that does not affect production archive serving path

## 3. Requirements Language

ADVS uses the following normative terms:

- `MUST`: a mandatory requirement. A project that fails a `MUST` requirement is not ADVS conformant unless a Recorded Exception applies.
- `MUST NOT`: a mandatory prohibition. A project that violates a `MUST NOT` requirement is not ADVS conformant unless a Recorded Exception applies.
- `SHOULD`: an expected requirement under normal conditions. A project that deviates from a `SHOULD` requirement must document the reason and obtain reviewer acceptance.
- `MAY`: an optional practice. Use or omission does not affect conformance.

Examples:

- The Evidence Package MUST be immutable after acceptance.
- Freeze observations MUST be collected under the same Production Configuration Fingerprint.
- Production changes MUST NOT occur during Freeze except rollback under failure criteria.
- A project SHOULD record latency min, median, p95, and max for each required sample class.
- A project MAY include additional sample classes beyond the required scope.

## 4. Terminology

- **Archive Serving Dependency:** The production dependency chain that allows archive media URLs to resolve and serve content.
- **Production Configuration:** The full production serving state being validated, including nginx routing, Docker/NAS origin configuration, symlink topology, Cloudflare routing, and archive serving paths.
- **Production Configuration ID:** A stable identifier assigned to one production configuration instance.
- **Configuration Fingerprint:** A reproducible checksum set or manifest proving the configuration identity at execution and freeze acceptance time.
- **Gate:** A controlled review point with metadata, requirements, evidence, and a result.
- **Evidence Package:** The immutable accepted evidence object used as the basis for review and acceptance.
- **Evidence Addendum:** A later supplement to an accepted Evidence Package. It does not overwrite the original package.
- **Freeze:** A no-change observation period under the same Production Configuration Fingerprint.
- **Reference Implementation:** A real project execution used to validate ADVS operationally.
- **Cleanup Boundary:** The explicit limit of what may be deleted, reclaimed, or made harder to roll back.
- **Recorded Exception:** A documented, reviewed, and accepted deviation from a normative requirement.

## 5. Design Principles

1. **Configuration is evidence.** ADVS validates which Production Configuration was tested, not only which commands were run.
2. **Evidence is immutable.** Acceptance is based on fixed evidence, not later-edited working notes.
3. **Serving validation precedes cleanup.** Production serving must be proven before data cleanup starts.
4. **Configuration changes invalidate freeze.** Freeze only proves stability when the same fingerprint remains in force.
5. **Rollback remains available until cleanup.** Before cleanup, rollback must remain available. After cleanup, rollback boundaries must be redefined.

## 6. Lifecycle

ADVS standard lifecycle:

```text
Draft
-> Technical Review
-> Proposed
-> Reference Implementation
-> Post-Implementation Review
-> Lessons Learned
-> Revision Decision
    -> No Change
    -> Patch
    -> Minor
    -> Major
-> Approved
-> Active
-> Superseded
-> Retired
```

Revision decision meanings:

- `No Change`: the Proposed standard may proceed to Approved.
- `Patch`: wording, formatting, examples, or non-requirement fixes; no gate semantics change.
- `Minor`: limited requirement additions or adjustments; may require targeted re-review.
- `Major`: material governance-model change; creates a new Draft and restarts review.

ADVS v1.0 Proposed review status:

```text
Technical Review: PASS
Document Review: PASS
Promotion Draft -> Proposed: COMPLETE
Promotion Proposed -> Approved: DEFERRED
```

Required pre-Proposed additions reviewed:

- Requirements Language
- ADVS Conformance

These additions are present and were accepted for Proposed status.

## 7. Conformance

A project may claim ADVS conformance only when it records the ADVS version used and satisfies all applicable normative requirements.

Conformance states:

- **Fully Conformant:** All applicable normative requirements are complete and no exception was used.
- **Conformant with Recorded Exception:** One or more normative requirements were not followed, but every deviation was handled through the Exception Process.
- **Non-Conforming:** A normative requirement is incomplete, missing, or violated without a Recorded Exception; a required gate is missing; the Evidence Package is missing; the freeze fingerprint is invalid; or acceptance is not completed.

Minimum conformance requirements:

- ADVS version MUST be recorded.
- Applicable normative requirements MUST be completed.
- Required gates MUST be completed.
- Gate Metadata MUST be recorded.
- Production Configuration ID MUST be recorded.
- Configuration Fingerprint MUST be recorded.
- Immutable Evidence Package MUST be created.
- Freeze MUST complete under the same fingerprint unless an exception is recorded.
- Review and Acceptance MUST be completed.
- Exceptions, if used, MUST follow the Exception Process.
- Unfinished or deviating items MUST be marked as Non-Conforming or Conformant with Recorded Exception.

## 8. Gate Requirements

Each ADVS-controlled change MUST use explicit gates. At minimum:

- Configuration Gate
- Execution Gate
- Evidence Gate
- Freeze Gate
- Acceptance Gate
- Cleanup Gate, if cleanup is planned
- Post-Implementation Review Gate

Each gate MUST have a result:

- `PASS`
- `HOLD`
- `FAIL`
- `RECORDED_EXCEPTION`
- `NOT_APPLICABLE`

Gate outputs MUST state whether the project may proceed to the next gate.

## 9. Gate Metadata

Each gate MUST include:

```text
Gate ID:
Phase:
Execution ID:
Execution Time:
Operator:
Reviewer:
Production Configuration ID:
Configuration Fingerprint:
Rollback Plan Version:
Evidence Package Version:
ADVS Version:
Result:
```

If a field is not applicable, the gate MUST explicitly record `NOT_APPLICABLE` and explain why.

## 10. Production Configuration ID

Every execution MUST assign a Production Configuration ID before execution.

Example:

```text
CFG-2026-07-02-001
```

The Production Configuration ID SHOULD identify one coherent production archive serving state and MUST map to a Configuration Fingerprint.

The Production Configuration ID SHOULD cover:

- nginx configuration version
- Docker compose or NAS archive-origin revision
- symlink topology
- archive routing version
- Cloudflare rule revision or export
- rollback plan version

## 11. Configuration Fingerprint

The Configuration Fingerprint MUST be recorded before execution and after freeze.

The fingerprint SHOULD include:

- nginx site config SHA256
- archive-relevant nginx include SHA256, if any
- Docker compose file SHA256 or revision
- NAS archive-origin config SHA256
- symlink inventory checksum
- archive routing manifest SHA256
- Cloudflare rule revision or exported config hash
- ADVS version
- rollback plan version

If the fingerprint changes during freeze:

```text
Freeze Invalid
```

The project MUST restart freeze or open a new gate with an explicit Recorded Exception.

## 12. Immutable Evidence Package

The Evidence Package is the basis for Acceptance, not a work notebook.

The accepted Evidence Package MUST be immutable. It MUST NOT be edited after acceptance.

If correction or supplement is required, the project MUST create an Evidence Addendum.

Versioning example:

```text
Evidence Package v1.0
Evidence Addendum v1.1
Evidence Addendum v1.2
```

An Evidence Package SHOULD include:

- HTTP verification results
- SHA256 verification
- Range `206` verification
- latency statistics
- repeated request stability statistics
- VPS access/error log summary
- NAS access/error log summary
- Cloudflare cache-busting verification
- freeze-period observation log
- rollback unused confirmation, unless rollback was required
- operator sign-off
- reviewer sign-off

## 13. Freeze Requirements

Freeze is a no-change observation period under the same Production Configuration Fingerprint.

Freeze MUST define:

- start time
- end time
- duration
- Production Configuration ID
- starting Configuration Fingerprint
- ending Configuration Fingerprint
- allowed actions
- forbidden actions
- observation log
- failure criteria

Allowed freeze actions include:

- `curl`
- `HEAD`
- `GET`
- log inspect
- log export
- checksum verification
- read-only status checks
- rollback only if failure criteria are met

Forbidden freeze actions include:

- `rsync`
- delete
- rename
- move
- chmod/chown
- nginx reload
- Docker restart
- Cloudflare rule change
- NAS configuration change
- PHP change
- Batch expansion
- cleanup or reclamation

Acceptance invariant:

```text
Freeze observations MUST be collected from the same Production Configuration ID and matching Configuration Fingerprint that passed execution.
```

## 14. Acceptance Criteria

Acceptance MUST be based on evidence review, not operator assertion alone.

Minimum acceptance conditions:

- execution gate passed
- required HTTP samples passed
- required SHA256 checks passed where applicable
- required Range `206` checks passed where applicable
- latency and repeated request stability evidence reviewed
- VPS access/error logs reviewed
- NAS access/error logs reviewed
- Cloudflare cache-busting evidence reviewed where applicable
- freeze completed under the same fingerprint
- rollback remained available until cleanup
- no unresolved user-visible archive serving failures
- Evidence Package created and locked
- operator sign-off recorded
- reviewer sign-off recorded

Acceptance action MUST be distinct from execution and review.

## 15. Exception Process

ADVS permits exceptions for incidents or emergency changes, but exceptions MUST be explicit.

Examples:

- NAS failure
- Cloudflare major incident
- storage origin outage
- security emergency
- data corruption containment
- urgent rollback or hotfix

Exception records MUST include:

```text
Exception ID:
Incident / Emergency Change ID:
Reason:
ADVS Version:
Skipped Gates:
Skipped Evidence:
Risk Accepted:
Operator:
Reviewer:
Start Time:
End Time:
Post-Incident Validation Plan:
Final Disposition:
```

After an exception, the project MUST either perform post-incident validation or record why validation cannot be performed.

## 16. Cleanup Boundary Rules

Cleanup MUST NOT begin until serving validation and freeze acceptance are complete, unless a Recorded Exception explicitly allows otherwise.

Cleanup scope MUST be explicit:

- files or directories in scope
- files or directories out of scope
- order of cleanup
- expected space reclaimed
- verification method
- rollback boundary after each cleanup step

Cleanup MUST NOT expand beyond accepted scope.

After cleanup, rollback capability MUST be redefined. A project MUST NOT claim the same rollback boundary that existed before deletion unless the deleted data remains restorable from another accepted source.

## 17. Promotion Rules

ADVS v1.0 Proposed current review conclusion:

```text
ADVS v1.0 Proposed
Technical Review: PASS
Document Review: PASS

Required pre-Proposed additions:
- Requirements Language
- ADVS Conformance

Promotion Draft -> Proposed:
COMPLETE

Promotion Proposed -> Approved:
DEFERRED
```

Reason:

```text
ADVS v1.0 has sufficient design completeness for Proposed status, but requires successful operational validation through Phase 3C before Approval.
```

Operational validation path:

```text
Execution
-> Freeze
-> Acceptance
-> Cleanup
-> Post-Implementation Review
-> Lessons Learned
-> Revision Decision
```

ADVS MUST NOT be promoted to Approved until at least one complete reference implementation has completed the operational validation path and the revision decision permits approval.

## 18. Normative vs Informative Sections

Normative sections define requirements for ADVS conformance.

Normative sections:

- Purpose
- Scope
- Requirements Language
- Terminology
- Design Principles
- Lifecycle
- Conformance
- Gate Requirements
- Gate Metadata
- Production Configuration ID
- Configuration Fingerprint
- Immutable Evidence Package
- Freeze Requirements
- Acceptance Criteria
- Exception Process
- Cleanup Boundary Rules
- Promotion Rules
- Normative vs Informative Sections
- Lessons Learned / Post-Implementation Review
- Revision History

Informative sections provide examples or guidance:

- Reference Implementation Model
- Phase 3C Mapping as informative guidance
- example observation log fields
- example evidence package layout
- example latency table
- example configuration fingerprint contents
- example exception record

If an informative example conflicts with a normative requirement, the normative requirement controls.

## 19. Reference Implementation Model

A reference implementation is a real project run used to test ADVS operational validity.

A reference implementation SHOULD include:

- a named project and phase
- the ADVS version used
- Production Configuration ID
- Configuration Fingerprint
- execution evidence
- freeze evidence
- acceptance evidence
- cleanup evidence, if cleanup is part of the implementation
- post-implementation review
- lessons learned
- revision decision

The reference implementation MUST NOT be treated as the standard itself. The standard defines requirements; the project applies them.

## 20. Phase 3C Mapping as Informative Guidance

This section is informative.

Zawarudo Board Phase 3C adopts ADVS v1.0 Proposed as its reference standard and may serve as the first ADVS v1.0 reference implementation.

Suggested mapping:

```text
Phase 3C-1: Volume Dependency Test Execution
Phase 3C-1 Evidence Package: immutable v1.0
Phase 3C-1 Freeze: 24h observation under same Configuration Fingerprint
Phase 3C-1 Acceptance: accepted after freeze
Phase 3C-2: Space Reclamation
Post-Implementation Review: ADVS operational validation review
Lessons Learned: input to ADVS revision decision
```

Phase 3C-1 tests serving independence. Phase 3C-1 Freeze tests operational stability under the same configuration. Phase 3C-2 handles cleanup only after prior gates pass.

Phase 3C execution is not authorized by this proposed standard alone. Phase 3C-1 still requires a separate Execution Approval Gate.

## 21. Lessons Learned / Post-Implementation Review

Post-Implementation Review MUST produce Lessons Learned.

Lessons Learned MUST answer:

- Which ADVS requirements worked well?
- Which requirements were unclear or hard to execute?
- Which evidence fields were insufficient?
- Which gates were too heavy or too light?
- Did any exception occur?
- Was the Configuration Fingerprint sufficient to determine same configuration?
- Did Freeze effectively isolate delayed issues?
- Was the Cleanup Boundary clear?
- Does ADVS need revision?

Lessons Learned MUST feed the Revision Decision.

Revision Decision outcomes:

- `No Change`
- `Patch`
- `Minor`
- `Major`

## 22. Revision History

| Version | Status | Date | Notes |
| --- | --- | --- | --- |
| v1.0 | Draft | 2026-07-01 | Initial governance draft assembled from Phase 3C-1 design/governance gate review. Technical Review PASS; Draft -> Proposed recommended after Requirements Language and Conformance are reviewed; Approved deferred pending Phase 3C operational validation. |
| v1.0 | Proposed | 2026-07-01 | Document Review PASS. Required pre-Proposed additions, Requirements Language and ADVS Conformance, accepted. Phase 3C adopts ADVS v1.0 Proposed as reference standard. Approved remains deferred pending Phase 3C operational validation. |
