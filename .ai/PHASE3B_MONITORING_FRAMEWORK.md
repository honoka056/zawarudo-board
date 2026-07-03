# Phase 3B Monitoring Framework

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS fallback migration  
**Date:** 2026-06-29  
**Scope:** Batch01, Batch02, Batch03+, maintenance, and future storage migration monitoring  
**Status:** Framework established; Batch01 accepted

This framework is for observation and acceptance only. It does not perform cutover, rollback, reload, rename, delete, rsync, nginx changes, Docker changes, PHP changes, Cloudflare changes, or CTS feature changes.

## Architecture Decision: Request-Aware Monitoring

Monitoring must distinguish the batch manifest from the set of assets actually requested during an observation window.

The manifest is the complete cutover candidate set. It is not a demand generator, and production users may request only a small subset of the files during any given window. Therefore, a manifest entry that does not appear in logs is not a failure by itself.

Access-log monitoring uses these states:

| State | Meaning | Acceptance impact |
| --- | --- | --- |
| `REQUESTED_PASS` | A request occurred and the observed status is acceptable, normally `200` or `206`. | Counts toward requested success. |
| `NOT_REQUESTED` | No request for this asset occurred in the reviewed log/window. | Informational; does not fail the batch. |
| `REQUESTED_FAIL` | A request occurred but did not produce an acceptable status. | Fails monitoring unless explained and accepted. |
| `ERROR` | Monitoring could not classify a requested asset, for example due log parse ambiguity. | Requires review; fails automated monitoring. |

The previous `seen` / `missing` model was incorrect because it treated "not requested by users yet" as equivalent to "failed to serve." That does not reflect production behavior for archive media, where long-tail files may remain idle for hours or days after cutover.

The revised model validates only actual requests. It still records idle assets as `NOT_REQUESTED`, preserving visibility without creating false failures.

## Current Baseline

Batch01 status:

- Cutover completed by operator.
- Acceptance Review result: `ACCEPTED`.
- Functional sample verification: PASS.
- Rollback readiness: PASS.
- VPS manual evidence collection: PASS.
- NAS manual evidence collection: PASS.

Batch02 status:

- Not started.
- Blocked until explicit approval is given.

## Monitoring Runbook

### Monitoring Checklist

Required per batch:

- Confirm batch manifest path and checksum.
- Confirm rollback manifest path and entry count.
- Confirm quarantine path remains intact.
- Confirm sampled HTTP requests return expected statuses.
- Confirm cutover files return `X-Archive-Origin: nas`.
- Confirm Content-Length matches manifest for sampled files.
- Confirm body SHA256 matches manifest for sampled files where practical.
- Confirm VPS access log classifies actual requests as `REQUESTED_PASS`, `REQUESTED_FAIL`, `NOT_REQUESTED`, or `ERROR`.
- Confirm NAS archive-origin access log classifies actual requests as `REQUESTED_PASS`, `REQUESTED_FAIL`, `NOT_REQUESTED`, or `ERROR`.
- Confirm VPS error log has no relevant fallback/upstream errors.
- Confirm NAS archive-origin error log has no relevant errors.
- Confirm no user-visible image/video failures are reported.
- Confirm rollback has not been triggered.

Recommended per batch:

- Verify at least one file per extension represented in the batch.
- For small batches, verify every file.
- Include at least one Range request when videos or large binary assets are included.
- Record monitoring timestamps and operator initials in the batch milestone.
- Keep rollback manifest and quarantine files unchanged until batch acceptance is finalized.

Optional:

- Capture response timing and compare against pre-cutover baseline.
- Track total fallback traffic volume by hour.
- Track NAS bandwidth or connection counts from system tooling.

### Observation Timeline

Batch01 minimum timeline:

| Time | Required Checks | Result Needed |
| --- | --- | --- |
| T+0 immediate | cutover PASS, local files absent, quarantine present, rollback manifest readable, representative HTTP fallback checks | PASS or rollback consideration |
| T+1 hour | VPS/NAS access-log classification for actual requests, VPS/NAS error logs, user-visible issue check | no `REQUESTED_FAIL` / `ERROR`, or `MANUAL_REQUIRED` with operator owner |
| T+6 hours | requested asset counts, requested pass/fail counts, 5xx count, NAS error log, user report review | no new relevant errors |
| T+24 hours | repeat log/error review, confirm no unresolved incidents, decide final acceptance | PASS to promote to `ACCEPTED` |

For Batch02+:

- Use the same T+0, T+1h, T+6h, T+24h checkpoints.
- Increase sample size when batch file count or total bytes increase.
- Add video/Range checks if the batch includes `mp4` or `webm`.

### Acceptance Criteria

Minimum criteria to keep a batch in `ACCEPTED_WITH_MONITORING`:

- Cutover script reported PASS.
- Rollback manifest exists and has expected entry count.
- Quarantine files exist.
- Representative HTTP fallback verification PASS.
- No confirmed 5xx or content mismatch.
- Access-log monitoring has no `REQUESTED_FAIL` or `ERROR` for actually requested assets.
- `NOT_REQUESTED` assets are recorded but do not fail the batch.
- Rollback remains available.
- Outstanding log checks are tracked as evidence collection pending, not accepted as final.

Criteria to promote `ACCEPTED_WITH_MONITORING` to `ACCEPTED`:

- T+24h observation window completed.
- VPS access log verification PASS.
- NAS archive-origin access log verification PASS.
- All requested assets in the reviewed window are `REQUESTED_PASS`.
- Requested success rate is 100% for classified requested assets.
- `NOT_REQUESTED` assets are reported separately and not counted as failures.
- VPS error log has no relevant fallback/upstream errors.
- NAS archive-origin error log has no relevant errors.
- No unresolved user-visible archive media failures.
- No Content-Length mismatch.
- No SHA256 mismatch in sampled body verification.
- Rollback path remains deterministic.

`MANUAL_REQUIRED` is not an acceptance endpoint. It means normal non-sudo monitoring could not read the required evidence. The next step is to collect evidence with the read-only sudo scripts for the correct execution host.

Error log evaluation is archive-specific. Unrelated PHP/FastCGI/application errors are not archive migration failures and must not fail Phase 3B monitoring unless they occur on a log line with archive migration context.

Relevant archive migration context includes:

- `/virtuelles/archive/src/`
- `archive-origin`
- `@archive_nas`
- `proxy_pass`
- `100.64.141.13:8080`
- NAS archive-origin static file paths

Examples of unrelated errors that must be ignored when they lack archive context:

- `back.php`
- `php-fpm`
- unrelated FastCGI upstream failures
- unrelated application route errors

### Escalation Flow

1. **Observation anomaly**

   - Examples: `ERROR` classification, transient timeout, one sampled request fails once.
   - Action: repeat read-only verification once, capture exact URL, status, headers, and timestamp.
   - Do not rollback automatically.

2. **Functional failure**

   - Examples: `REQUESTED_FAIL`, HTTP non-200 for an actually requested existing file, missing `X-Archive-Origin: nas`, Content-Length mismatch, SHA256 mismatch.
   - Action: stop expansion, mark batch `BLOCKED`, prepare rollback recommendation.
   - Rollback requires explicit human approval.

3. **Operational failure**

   - Examples: NAS archive-origin unreachable, repeated 5xx, relevant nginx upstream errors, user-visible failure reports.
   - Action: stop all new batches, preserve evidence, request rollback decision.

4. **Data integrity failure**

   - Examples: quarantine missing, rollback manifest mismatch, content hash mismatch.
   - Action: stop immediately, do not run more cutovers, escalate for operator decision.

### Rollback Trigger

Rollback should be considered when any Required condition fails:

- Existing cutover file returns non-200 and retry confirms.
- Access-log monitoring reports `REQUESTED_FAIL` for a user/requested cutover asset and follow-up HTTP verification confirms the failure.
- Access-log monitoring reports `ERROR` for requested assets and the ambiguity cannot be resolved.
- `X-Archive-Origin: nas` missing for a cutover file that is absent locally.
- Content-Length mismatches manifest.
- body SHA256 mismatches manifest.
- NAS archive-origin logs relevant errors for tested files.
- VPS error log shows relevant fallback/upstream errors.
- Multiple user-visible image/video failures are reported.
- Rollback manifest or quarantine files are compromised.

Rollback is never automatic in this framework.

## Monitoring Scripts

Reusable read-only helper scripts:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-error-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-error-log.sh
```

Script rules:

- no sudo
- no file writes
- no reload
- no rename
- no rollback
- no production modification
- output `PASS`, `FAIL`, or `MANUAL_REQUIRED`
- classify each manifest asset as `REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, or `ERROR`
- summarize `total_assets`, `requested_assets`, `requested_pass`, `requested_fail`, `not_requested`, and `error`

Access-log scripts pass when:

- all observed/requested assets are `REQUESTED_PASS`, and
- unobserved assets are only `NOT_REQUESTED`, and
- no asset is `REQUESTED_FAIL` or `ERROR`.

Access-log scripts fail when:

- any requested asset is `REQUESTED_FAIL`, or
- any requested asset cannot be classified and is marked `ERROR`.

Example usage for Batch01:

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh
```

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-error-log.sh
```

On NAS, after copying the full staging bundle:

```bash
bash phase3b-monitor-nas-access-log.sh
bash phase3b-monitor-nas-error-log.sh
```

If a log is root-only or not present on the current host, the script must return `MANUAL_REQUIRED` and exit without attempting sudo.

## Manual Evidence Collection Scripts

When normal monitoring returns `MANUAL_REQUIRED`, use the host-specific read-only sudo scripts below to complete evidence collection.

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-nas-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/MANUAL_EVIDENCE_COLLECTION.md
```

Rules:

- scripts are read-only
- scripts require sudo because the logs may be root-only
- scripts do not write files
- scripts do not reload
- scripts do not rollback
- scripts do not rename/move/delete
- scripts do not modify nginx, Docker, PHP, Cloudflare, NAS data, or VPS data

VPS evidence script:

- execution host: VPS (Production)
- defaults to the bundle-local manifest at `../batch01/batch01-manifest.tsv`
- reads `/var/log/nginx/zawarudo.log`
- reads `/var/log/nginx/zawarudo_error.log`
- evaluates only archive-specific error log entries
- ignores unrelated PHP/FastCGI/application errors without archive context
- classifies Batch manifest URLs as `REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, or `ERROR`
- prints `access_summary total_assets=... requested_assets=... requested_pass=... requested_fail=... not_requested=... error=...`
- prints `ERROR_LOG: PASS` and `NO_RELEVANT_ERRORS` when no archive-related errors are found

NAS evidence script:

- execution host: NAS (Debian)
- defaults to the bundle-local manifest at `../batch01/batch01-manifest.tsv`
- reads `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log`
- reads `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log`
- evaluates only archive-origin error log entries
- classifies Batch manifest URLs as `REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, or `ERROR`
- prints `access_summary total_assets=... requested_assets=... requested_pass=... requested_fail=... not_requested=... error=...`
- prints `ERROR_LOG: PASS` and `NO_RELEVANT_ERRORS` when no archive-related errors are found

Monitoring can proceed beyond `MANUAL_REQUIRED` only after operator-provided evidence from these scripts is recorded.

## Monitoring Metrics

Required metrics:

| Metric | Source | Method | Status |
| --- | --- | --- | --- |
| fallback requests | VPS access log / NAS access log | count batch URLs after cutover | Required |
| total assets | batch manifest | count manifest entries | Required |
| requested assets | VPS/NAS access log | count manifest entries with at least one request | Required |
| requested pass | VPS/NAS access log | count requested entries with acceptable status | Required |
| requested fail | VPS/NAS access log | count requested entries without acceptable status | Required |
| not requested | VPS/NAS access log | count manifest entries absent from reviewed window | Required |
| classification error | VPS/NAS access log | count requested entries with parse ambiguity | Required |
| HTTP 200 | NAS access log or HTTP sample | count status 200 | Required |
| HTTP 206 | NAS access log or Range sample | count status 206 | Required when Range assets exist |
| HTTP 404 | VPS/NAS logs | count relevant 404 | Required |
| HTTP 5xx | VPS/NAS logs | count 500-599 | Required |
| `X-Archive-Origin: nas` hits | HTTP sample | header check | Required |
| NAS error log | NAS archive-origin error log | relevant new errors | Required |
| VPS error log | VPS nginx error log | fallback/upstream errors | Required |
| rollback events | operator/milestone | rollback script execution record | Required |
| unexpected local-first miss | mismatch between local state and expected origin | local state + response header | Required |
| Content-Length mismatch | HTTP sample vs manifest | compare header/body size for requested or sampled assets | Required for samples |
| Range statistics | HTTP sample / NAS access log | 206 and Content-Range checks | Required for video/large binary batches |

Recommended metrics:

- median/max response time for sampled URLs
- NAS origin request volume per observation window
- per-extension success counts

Optional metrics:

- NAS bandwidth counters
- Cloudflare cache status, if later introduced
- daily trend report across batches

## Batch01 Observation Windows

### T+1 Hour Checklist

- Batch01 sampled URLs still return HTTP 200.
- `X-Archive-Origin: nas` present for sampled URLs.
- VPS access log classifies requested Batch01 assets, or manual owner assigned.
- NAS access log classifies requested Batch01 assets, or manual owner assigned.
- `NOT_REQUESTED` assets are recorded separately and do not fail the window.
- `REQUESTED_FAIL` or `ERROR` count is zero.
- VPS error log has no relevant fallback/upstream errors.
- NAS error log has no relevant archive-origin errors.
- No user-visible report is open.

### T+6 Hours Checklist

- No repeated 5xx for Batch01 URLs.
- Requested asset success rate remains 100% for classified requested assets.
- NAS archive-origin remains reachable.
- NAS error log remains clean.
- VPS error log remains clean for fallback/upstream errors.
- No unresolved user-visible archive media issue.
- Rollback manifest and quarantine directory still intact.

### T+24 Hours Checklist

- T+1h and T+6h checks remain clean.
- VPS access/error log verification is PASS using request-aware classification.
- NAS access/error log verification is PASS using request-aware classification.
- `REQUESTED_FAIL` count is zero.
- `ERROR` count is zero.
- `NOT_REQUESTED` assets are reported but not counted as failures.
- No relevant user-visible reports.
- No rollback trigger was hit.
- Batch01 may be promoted from `ACCEPTED_WITH_MONITORING` to `ACCEPTED`.

## Batch Acceptance Rule

`ACCEPTED_WITH_MONITORING` can become `ACCEPTED` only when:

- Functional verification is already PASS.
- Rollback readiness is PASS.
- Monitoring T+24h checklist is PASS.
- VPS log verification is PASS.
- NAS log verification is PASS.
- Requested asset success rate is 100% for observed requests.
- `REQUESTED_FAIL` count is zero.
- `ERROR` count is zero.
- No Critical or Major unresolved risk remains.

If any required log check remains without sudo evidence, the batch stays `ACCEPTED_WITH_MONITORING`.

If assets remain `NOT_REQUESTED`, the batch may still become `ACCEPTED` if all requested assets passed and no error/user-visible issue exists.

If any functional or integrity check fails, the batch becomes `BLOCKED` or `REJECTED` depending on severity.

## Batch02 Gate

### Required

- Batch01 T+24h observation accepted.
- VPS access/error log verification PASS for Batch01 using request-aware classification.
- NAS archive-origin access/error log verification PASS for Batch01 using request-aware classification.
- Batch01 requested asset success rate is 100%.
- Batch01 `REQUESTED_FAIL` count is zero.
- Batch01 `ERROR` count is zero.
- No user-visible Batch01 media failures.
- Rollback manifest and quarantine state remain intact.
- Explicit operator approval to plan Batch02.
- Batch02 manifest must be generated read-only and verified for VPS/NAS size and SHA256 before any cutover prep.

### Recommended

- Add CTS batch-manifest support or a stable CTS-compatible wrapper before scaling batch size.
- Add CTS status mapping for `REQUESTED_PASS`, `NOT_REQUESTED`, `REQUESTED_FAIL`, and `ERROR`.
- Verify all files for small image-only batches under 100 files.
- Keep Batch02 size close to Batch01 until at least one full 24h cycle is accepted.
- Record monitoring evidence in a dedicated Batch02 observation report.

### Optional

- Add response timing summaries.
- Add an index of monitoring reports.
- Add structured JSON report output for scripts.
- Add dashboard or daily metrics rollup after multiple batches.

## Future Expansion

Batch03+:

- Directly reusable if each batch has a manifest, rollback manifest, quarantine path, and observation report.
- Increase sample size by file count, bytes, and media type diversity.

Maintenance:

- Reuse monitoring scripts for archive-origin health checks.
- Use the same log/error criteria after NAS or network maintenance.

CTS Integration:

- Convert monitoring script outputs into CTS `PASS` / `FAIL` / `MANUAL_REQUIRED` checks.
- Preserve `NOT_REQUESTED` as an informational CTS status, not a failure.
- Add CTS batch manifest mode.
- Add report ingestion for manual VPS/NAS log checks.

Future Storage Migration:

- Reuse metrics and acceptance gates for R2, another NAS, or a different origin layer.
- Keep the same principle: stable public URL, deterministic rollback, explicit origin evidence, and no automatic destructive action.

## Current Recommendation

Batch01 is `ACCEPTED`.

Do not begin Batch02 until:

- the operator explicitly approves Batch02 planning.
