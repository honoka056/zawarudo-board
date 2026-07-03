# Canonical Test Suite

CTS is a reusable verification framework for Zawarudo archive storage.

It verifies the current system state only. It must not rename, move, delete,
rsync, reload nginx, modify nginx/PHP/Cloudflare/Docker, or use sudo.

## Files

- `canonical-assets.json`: only source of canonical asset metadata.
- `verify.sh`: entrypoint.
- `verify-lib.sh`: shared shell functions.
- `reports/`: generated verification reports.

## Usage

```bash
./verify.sh --version
./verify.sh --mode local --asset phase3a-canonical-jpg
./verify.sh --mode fallback --asset phase3a-canonical-jpg
./verify.sh --mode range --asset phase3a-canonical-jpg
```

## Status Values

- `PASS`: all required checks passed.
- `FAIL`: at least one required check failed.
- `MANUAL_REQUIRED`: root-only/manual verification is required.
- `BLOCKED`: precondition is not satisfied.
- `SKIPPED`: mode/check is intentionally not applicable.

Root-only VPS access-log checks are reported as `MANUAL_REQUIRED`; CTS never
attempts sudo.
