# Milestone — Phase 2B Archive Origin Ready

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS mirror-first migration  
**Phase:** Phase 2B — NAS archive-origin ready  
**Date:** 2026-06-29  
**Status:** COMPLETE — ALL VERIFICATION PASSED

## Summary

`archive-origin` has been successfully started on the NAS as an independent Tailscale-only nginx origin for `virtuelles/archive/src`.

- Origin binding: `100.64.141.13:8080->80/tcp`
- Deployment path: `/srv/ssd-public/zawarudo/deploy/archive-origin/`
- Data mount: `/srv/ssd-public/zawarudo/virtuelles:/srv/web/virtuelles:ro`
- Logs: `/srv/ssd-public/zawarudo/logs/archive-origin/`

## Verification

- `docker compose config`: PASS (`COMPOSE_CONFIG_OK`)
- Container running: PASS (`archive-origin Up ... 100.64.141.13:8080->80/tcp`)
- `/healthz`: PASS (`200`)
- Images: PASS
  - jpg -> `200 image/jpeg`
  - png -> `200 image/png`
  - webp -> `200 image/webp`
- Videos: PASS
  - mp4 -> `200 video/mp4`
  - webm -> `200 video/webm`
- Range request: PASS (`206 Partial Content`, `Accept-Ranges: bytes`, `Content-Range`)
- Missing file: PASS (`404`)
- access log: PASS (`archive-origin.access.log` contains verification requests)
- error log: PASS (`archive-origin.error.log` exists; 0 bytes during verification)

## Scope Boundaries

- VPS nginx has not been modified.
- Production nginx has not been reloaded.
- PHP / Bazukachan / Cloudflare were not modified.
- Phase 2C has not started.

## Next Step

Stop here. Await explicit instruction before Phase 2C.
