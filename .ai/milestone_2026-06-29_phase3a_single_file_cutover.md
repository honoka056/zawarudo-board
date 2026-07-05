# Milestone — Phase 3A Complete

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS mirror-first migration  
**Phase:** Phase 3A — Single File Cutover Test  
**Date:** 2026-06-29  
**Status:** COMPLETE — ALL VERIFICATION PASSED

## Canonical Test Asset

```text
1723784211493.jpg
```

## Pre-check

- VPS path existed before cutover:
  `/srv/majeur/virtuelles/archive/src/1723784211493.jpg`
- NAS path existed:
  `/srv/ssd-public/zawarudo/virtuelles/archive/src/1723784211493.jpg`
- Size matched: `714850` bytes
- SHA256 matched:
  `3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`

## Cutover

Manual VPS action renamed:

```text
1723784211493.jpg
```

to:

```text
1723784211493.jpg.phase3a.bak
```

No delete, no batch move, no rsync, no nginx/PHP/Cloudflare/NAS config changes.

## Functional Verification

- Local VPS file hidden: PASS
- HTTP status: PASS (`HTTP/2 200`)
- `X-Archive-Origin`: PASS (`nas`)
- `Content-Length`: PASS (`714850`)
- `Content-Type`: PASS (`image/jpeg`)
- Body SHA256: PASS (`3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`)
- NAS access log: PASS (`200 714850`)
- VPS access log: PASS by manual root read
  - Canonical Test Asset: PASS
  - VPS access log: PASS

Conclusion: when the local VPS file was absent, production nginx correctly used `@archive_nas` and NAS archive-origin served the complete content.

## Rollback

Manual rollback completed:

```text
[phase3a] action=rollback
[phase3a] restoring backup to original
[phase3a] PASS: local VPS file restored
```

Post-rollback read-only confirmation:

- Original restored: yes
- Size: `714850`
- Owner/mode: `nobody:nogroup 644`
- SHA256:
  `3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`
- `.phase3a.bak`: absent

## Status

Phase 3A Complete. No Phase 3B implementation started.
