# Phase 3B Batch01 T+0 Monitoring Report

**Date:** 2026-06-29T19:21:29Z  
**Batch:** Batch01  
**Framework:** Request-aware Phase 3B Monitoring Framework  
**Status:** MANUAL_REQUIRED

## Scope

Batch manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Manifest integrity:

```text
lines=101
entries=100
sha256=af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83
```

## Scripts Executed

### VPS Access Log

Command:

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh \
  projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Result:

```text
[phase3b-monitor-vps-access] starting
[phase3b-monitor-vps-access] MANUAL_REQUIRED: log is not readable without elevated privileges: /var/log/nginx/zawarudo.log
```

### VPS Error Log

Command:

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-error-log.sh
```

Result:

```text
[phase3b-monitor-vps-error] starting
[phase3b-monitor-vps-error] MANUAL_REQUIRED: log is not readable without elevated privileges: /var/log/nginx/zawarudo_error.log
```

### NAS Access Log

Command:

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh \
  projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Result:

```text
[phase3b-monitor-nas-access] starting
[phase3b-monitor-nas-access] MANUAL_REQUIRED: log is not readable on this host/path: /srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
```

### NAS Error Log

Command:

```bash
bash projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-error-log.sh
```

Result:

```text
[phase3b-monitor-nas-error] starting
[phase3b-monitor-nas-error] MANUAL_REQUIRED: log is not readable on this host/path: /srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
```

## Request-Aware Metrics

The request-aware access-log metrics could not be computed by Codex because the required logs were not readable without elevated privileges or were not available on this host.

| Metric | Value |
| --- | --- |
| total_assets | 100 |
| requested_assets | MANUAL_REQUIRED |
| requested_pass | MANUAL_REQUIRED |
| requested_fail | MANUAL_REQUIRED |
| not_requested | MANUAL_REQUIRED |
| error | MANUAL_REQUIRED |

## Interpretation

This is not a production failure.

The monitoring scripts executed correctly and followed the framework rule:

- no sudo attempted
- no production modification
- unreadable logs reported as `MANUAL_REQUIRED`

Manual log review is required to classify Batch01 requests into:

- `REQUESTED_PASS`
- `NOT_REQUESTED`
- `REQUESTED_FAIL`
- `ERROR`

## Required Manual Follow-Up

Run the request-aware access-log monitors in an environment where logs are readable:

- VPS access log: `/var/log/nginx/zawarudo.log`
- VPS error log: `/var/log/nginx/zawarudo_error.log`
- NAS archive-origin access log: `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log`
- NAS archive-origin error log: `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log`

Do not start Batch02 until Batch01 monitoring evidence is accepted.
