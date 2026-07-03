# Phase 3B Manual Evidence Collection

Use these scripts when normal monitoring returns `MANUAL_REQUIRED` because logs are root-only or only present on the target host.

The scripts are read-only:

- no file writes
- no reload
- no rollback
- no rename
- no rsync
- no nginx/PHP/Docker/Cloudflare modification

## VPS

Host: VPS (Production)

Command:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3b-20260630/monitoring/phase3b-collect-vps-evidence-sudo.sh
```

Reads:

```text
/var/log/nginx/zawarudo.log
/var/log/nginx/zawarudo_error.log
```

Expected output includes:

```text
access_summary total_assets=... requested_assets=... requested_pass=... requested_fail=... not_requested=... error=...
ERROR_LOG: PASS
NO_RELEVANT_ERRORS
PASS
```

## NAS

Host: NAS (Debian)

Copy the full staging bundle to NAS. The script defaults to the bundle-local manifest:

```text
../batch02/batch02-manifest.tsv
```

Command:

```bash
sudo bash phase3b-collect-nas-evidence-sudo.sh
```

Reads:

```text
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
```

Expected output includes:

```text
access_summary total_assets=... requested_assets=... requested_pass=... requested_fail=... not_requested=... error=...
ERROR_LOG: PASS
NO_RELEVANT_ERRORS
PASS
```

## Acceptance Interpretation

Monitoring can proceed beyond `MANUAL_REQUIRED` when operator-provided evidence shows:

- VPS script: `PASS`
- NAS script: `PASS`
- `ERROR_LOG: PASS` or `NO_RELEVANT_ERRORS`
- `requested_fail=0`
- `error=0`

`NOT_REQUESTED` remains informational and does not block acceptance.

Unrelated PHP/FastCGI/application errors, including paths such as `back.php`, do not affect archive monitoring unless the same log line also contains archive-specific context such as `/virtuelles/archive/src/`, `archive-origin`, `@archive_nas`, `proxy_pass`, or `100.64.141.13:8080`.
