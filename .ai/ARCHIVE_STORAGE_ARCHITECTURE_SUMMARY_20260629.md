# Archive Storage Architecture Summary — 2026-06-29

## Storage Layer Final Architecture

`virtuelles/archive/src` now uses a mirror-first storage and serving layer:

- VPS keeps the canonical local archive media path available at:

  ```text
  /srv/majeur/virtuelles/archive/src
  ```

- That path resolves to the existing archive source tree:

  ```text
  /mnt/debian3/virtuelles/archive/src
  ```

- NAS holds a verified mirrored copy at:

  ```text
  /srv/ssd-public/zawarudo/virtuelles/archive/src
  ```

- NAS serves that mirror through an independent Tailscale-only `archive-origin` nginx container:

  ```text
  100.64.141.13:8080
  ```

No PHP, Bazukachan archive generation, URL format, or Cloudflare configuration was changed.

## Local-First + NAS Fallback Flow

Archive URLs remain unchanged:

```text
/virtuelles/archive/src/{filename}
```

Production VPS nginx now handles this prefix before generic and regex locations:

```nginx
location ^~ /virtuelles/archive/src/ {
    try_files $uri @archive_nas;
}
```

Flow:

1. Request arrives for `/virtuelles/archive/src/{filename}`.
2. VPS nginx checks local file under `root /srv/majeur`.
3. If the local file exists, nginx serves it directly.
4. If the local file is missing, nginx falls back to:

   ```nginx
   proxy_pass http://100.64.141.13:8080;
   ```

5. The URI is preserved, so the NAS origin receives the same `/virtuelles/archive/src/{filename}` path.

`X-Archive-Origin: nas` is added only on fallback responses from `@archive_nas`.

## Rollback Method

Production VPS nginx rollback:

```bash
sudo cp -p /etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629 \
  /etc/nginx/sites-available/majeur.zawarudo.org
sudo /usr/sbin/nginx -t
sudo /usr/sbin/nginx -s reload
```

NAS origin rollback:

```bash
cd /srv/ssd-public/zawarudo/deploy/archive-origin
docker compose down
```

Because the VPS still keeps a complete local copy, stopping NAS origin should not affect current local-first hits.

## Completed Verification

- Phase 1 mirror verification: count, bytes, manifest diff, re-dry-run, sample SHA256, NAS-only/VPS-only diff all passed.
- Phase 2B archive-origin verification:
  - container running
  - `/healthz` 200
  - jpg/png/webp 200
  - mp4/webm 200
  - Range 206
  - missing file 404
  - origin access/error logs
- Phase 2C VPS nginx verification:
  - production patch applied
  - `sudo nginx -t` passed
  - graceful reload passed
  - local-first 200 passed
  - Range 206 passed
  - fallback path verified by missing file 404 + `X-Archive-Origin: nas`
  - VPS access log passed
  - NAS access log passed

- Phase 3A single-file cutover verification:
  - Canonical Test Asset: `1723784211493.jpg`
  - VPS local file temporarily renamed to `.phase3a.bak`
  - fallback HTTP 200 passed
  - `X-Archive-Origin: nas` passed
  - `Content-Length: 714850` passed
  - `Content-Type: image/jpeg` passed
  - body SHA256 matched NAS/VPS precheck
  - VPS access log passed
  - NAS access log passed
  - rollback restored the local VPS file

## Phase 3 Backlog

- Phase 3B Bulk Cutover remains design-only; see `PHASE3B_BULK_CUTOVER_DESIGN_20260629.md`.
- Design NAS mirror refresh cadence and monitoring.
- Decide whether rsync remains manual, cron, systemd timer, or pull/push workflow.
- Add alerting for archive-origin health and mirror freshness.
- Define policy for local retention beyond the initial observation period.
- Revisit backup artifacts under `archive/res/*.html.bak.archive-player-links-20260626`.
- Consider optional VPS/NAS log format improvements for archive-specific metrics.
- Plan a controlled fallback 200 test using a safe synthetic object or future naturally NAS-only file, only after explicit approval.
