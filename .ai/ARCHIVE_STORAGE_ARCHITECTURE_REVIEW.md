# Archive Storage Architecture Review

Date: 2026-06-16

Scope: read-only architecture review of whether the Linode Block Storage path `/mnt/debian3/virtuelles/archive/src` can be replaced by NAS-only, NAS-origin, Cloudflare R2, or NAS+R2 hybrid storage.

No production files were modified. No nginx configuration, archive code, symlink, mount, rsync job, NAS configuration, or Cloudflare configuration was changed.

## Evidence Base

This review synthesizes existing handoff evidence from:

- `STORAGE_MIGRATION_AUDIT.md`
- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`
- `ARCHIVE_RSYNC_MIRROR_PLAN.md`
- `NAS_INFRASTRUCTURE_ASSESSMENT.md`

No fresh production measurement was performed in this review. Existing recorded values remain the source of truth:

- Source path: `/mnt/debian3/virtuelles/archive/src/`
- Public path: `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src`
- Size: about `39.824 GiB` / `42,760,238,655` logical bytes
- Files: `58,545`
- Recent growth: about `0.739 GiB` over 30 days
- Current Linode volume: about `79-80G`, estimated `$7.90-$8.00/month`
- Archive source alone: about `40G`, approximately half of the volume

Important application caveat:

- Existing archived video player links are not fully rewritten. `197` archived HTML files still contained `player.php?v=/virtuelles/src/`, while `0` contained `player.php?v=/virtuelles/archive/src/` in the previous audit.
- Removing the Linode archive media copy before fixing or compensating for this can break archived video player flows.

## Option 1: NAS Rsync Mirror Only

Model:

```text
VPS /mnt/debian3/virtuelles/archive/src -> NAS mirror by rsync pull
Production serving remains on Linode Block Storage
```

Technical feasibility: high.

Required changes:

- Prepare NAS destination storage, preferably `80-100 GiB` reserved.
- Create dedicated SSH credentials for NAS pull from VPS.
- Run rsync dry-run, then initial sync without `--delete`.
- Add recurring sync with systemd timer or cron.
- Add verification: count, logical bytes, latest mtime, manifest, sample checksums.
- Add stale-sync alerting before treating the mirror as operationally important.

Risk level: low.

Rollback complexity: very low. Stop the NAS timer or ignore the mirror; production serving remains unchanged.

Estimated monthly cost impact:

- Near-term Linode savings: `$0/month`, because the Linode volume remains in use.
- Value: improves recoverability and prepares later migration.

Operational burden: low to medium.

- Low once automated, but requires monitoring for failed/stale syncs, disk-full conditions, and delete-policy decisions.

Assessment:

- Best immediate step.
- Does not replace Linode Block Storage by itself.

## Option 2: NAS as Archive Origin via nginx Proxy

Model:

```text
client -> VPS nginx /virtuelles/archive/src/... -> proxy/cache -> NAS origin
```

Technical feasibility: medium-high, conditional.

Required changes:

- Complete and verify NAS mirror first.
- Choose private tunnel, public HTTPS origin, or other secure VPS-to-NAS transport.
- Add VPS nginx location/proxy/cache for `/virtuelles/archive/src/`.
- Test direct images, MP4/WebM, Range requests, cache miss, cache hit with NAS offline, missing files, timeouts, and logging.
- Keep Linode archive copy until the proxy path is stable and rollback is tested.
- Fix or compensate for archived `player.php?v=/virtuelles/src/` behavior before deleting the Linode archive source.

Risk level: medium.

- Lower than direct public redirect because URLs stay same-origin and the VPS can cache.
- Still depends on home uplink, power, NAS health, routing, and cache correctness.

Rollback complexity: low to medium if the Linode copy is retained.

- Roll back nginx location to local filesystem serving.
- Complexity becomes high if the Linode copy is deleted too early.

Estimated monthly cost impact:

- Potential storage saving: up to about `$4/month` if only the `40G` archive source is removed from the provisioned Linode volume and the volume can be resized or replaced.
- Potential full-volume saving: about `$7.90-$8.00/month` only if all remaining dependencies on the volume are removed.
- Home power, storage, and bandwidth costs are external and not quantified.

Operational burden: medium to high.

- Requires NAS uptime, monitoring, cache sizing, tunnel/DNS management, origin failure handling, and nginx cache operations.

Assessment:

- Viable as a later production design.
- Should not be the first replacement step.

## Option 3: Cloudflare R2

Model:

```text
VPS archive source -> R2 bucket
future serving through Cloudflare/CDN hostname or same-origin proxy/redirect
```

Technical feasibility: high for sync/offsite storage, medium-high for production serving after URL and request-cost design.

Required changes:

- Create R2 bucket and credentials with least privilege.
- Sync archive media and verify object count/size/manifests.
- Decide URL strategy: same-origin VPS proxy, Cloudflare-hosted media hostname, redirects, or future archive HTML rewrite.
- Define delete/moderation behavior: backup-preserving versus exact mirror.
- Measure real request volume and Cloudflare cache-hit behavior before public cutover.
- Fix or account for archived video player links before relying on archive-only media URLs.

Risk level: medium.

- Storage durability and availability are stronger than home NAS origin.
- Main risks are request charges, URL behavior, deletion semantics, and archive/player compatibility.

Rollback complexity: medium.

- Easy if R2 is backup-only.
- More complex after public URLs or generated archive pages point at R2.

Estimated monthly cost impact:

- Archive-only storage estimate: about `(40G - 10G free) * $0.015 = $0.45/month`, before request charges.
- Current used volume footprint estimate: about `(62G - 10G free) * $0.015 = $0.78/month`, before request charges.
- Current provisioned Linode volume estimate: about `$7.90-$8.00/month`.
- Request-charge risk: high-read uncached traffic can exceed storage savings. Example already recorded: `100M` monthly R2 read operations could be about `$32.40` after the free tier.

Operational burden: medium.

- Less hardware/network burden than NAS origin.
- Requires object sync, credential management, cost monitoring, cache strategy, and deletion policy.

Assessment:

- Strong candidate for offsite backup and likely a better production origin than home NAS if request costs are controlled by CDN caching.
- Should be prototyped archive-only before any active media move.

## Option 4: NAS + Cloudflare R2 Hybrid

Model:

```text
Linode source during transition
NAS rsync mirror for local recovery
R2 archive bucket for offsite/object storage
future serving from R2 or VPS proxy/cache, with NAS as recovery/fallback
```

Technical feasibility: high as staged architecture; medium for final production serving until URL, cache, and rollback behavior are tested.

Required changes:

- Implement NAS mirror first and validate it.
- Add R2 sync as backup-only or second target.
- Keep source-of-truth and delete policy explicit for each target.
- Measure production request volume before choosing the public serving origin.
- Later choose serving path:
  - R2-backed media hostname or same-origin proxy if R2 economics are acceptable.
  - NAS behind VPS proxy/cache only if home-network reliability is acceptable.
- Fix archived video player URL behavior before removing Linode archive media.

Risk level: low-medium during backup-only phases; medium during serving cutover.

- Hybrid reduces single-target dependency.
- Operational mistakes become easier if source-of-truth and delete policies are ambiguous.

Rollback complexity: low during backup-only phases; medium after serving cutover.

- With the Linode archive copy retained, rollback is straightforward.
- After deleting Linode media, rollback depends on restoring from NAS/R2 and switching nginx/application paths back.

Estimated monthly cost impact:

- Near-term: no Linode saving until serving/storage cutover.
- R2 archive-only storage adds about `$0.45/month` before request charges.
- Long-term: can save about `$4/month` for archive-only removal from the volume, or about `$7.90-$8.00/month` only if the whole volume can be retired.
- NAS hardware/power/bandwidth costs are external and not quantified.

Operational burden: medium.

- More moving parts than one target, but better recovery posture.
- Requires clear monitoring for NAS sync freshness, R2 sync status, R2 cost, and production cache/origin health.

Assessment:

- Best strategic path if the goal is to reduce Linode dependency without betting production availability entirely on the home network.
- Use NAS for recovery and R2 as likely public/offsite storage candidate, subject to request-cost measurement.

## Comparison Summary

| Option | Feasibility | Risk | Rollback | Cost impact | Operational burden |
|---|---:|---:|---:|---:|---:|
| NAS rsync mirror only | High | Low | Very low | No immediate Linode saving | Low-medium |
| NAS origin via nginx proxy | Medium-high | Medium | Low-medium if Linode copy kept | Potential archive-only saving about `$4/month` | Medium-high |
| Cloudflare R2 | High for sync, medium-high for serving | Medium | Medium | Archive storage about `$0.45/month`, request charges unknown | Medium |
| NAS + R2 hybrid | High staged, medium serving | Low-medium before cutover, medium after | Low then medium | Best long-term flexibility; no immediate saving | Medium |

## Recommendation

Recommended migration path:

1. Use NAS rsync mirror only as the first implementation step.
2. Add Cloudflare R2 as an archive-only offsite sync target after NAS mirror validation, if credentials and policy are available.
3. Measure real production request count and bytes for `/virtuelles/archive/src/`.
4. Prefer R2 or same-origin VPS proxy/cache for production serving only after cache/request economics are known.
5. Use NAS as production origin via nginx proxy/cache only if home uplink, power, tunnel/DNS, monitoring, and cache tests are acceptable.
6. Do not delete the Linode archive copy until the chosen serving path, player-link behavior, and rollback have been tested.

Preferred final direction:

```text
NAS mirror for recovery + R2 archive sync/offsite storage + measured serving cutover later
```

This gives the best balance of cost reduction, durability, and operational risk. NAS-only production origin is not recommended as the primary long-term design unless avoiding R2 is a hard requirement.

## Recommended Implementation Order

1. Decide NAS target path, retention/delete policy, sync freshness target, and alerting.
2. Implement NAS pull rsync dry-run and initial sync without `--delete`.
3. Validate mirror count, byte totals, manifest, latest mtime, and sample checksums.
4. Observe recurring sync stability for several days.
5. Measure production request count and byte volume for `/virtuelles/archive/src/`.
6. Fix or stage a fix for archived video player URL rewriting.
7. Prototype R2 archive-only sync, if desired.
8. Prototype reversible nginx proxy/cache only after mirror/R2 validation and traffic measurement.
9. Keep Linode archive source until production cutover has a tested rollback.

## Immediate Next Task

The next most valuable task is to implement the NAS mirror as a non-production-impacting backup:

- choose exact NAS destination path;
- choose backup-preserving versus exact-mirror delete policy;
- create dedicated SSH key/access;
- run rsync dry-run from NAS;
- run initial sync without `--delete`;
- validate count, bytes, manifest, and sample checksums.

## Tasks Not Recommended Yet

Do not do these yet:

- Do not modify production nginx.
- Do not modify archive PHP code.
- Do not change `/srv/majeur/virtuelles/archive/src` symlink.
- Do not delete or shrink the Linode volume.
- Do not make the NAS a production origin before mirror validation and proxy/cache testing.
- Do not redirect users directly to a home-host URL.
- Do not enable `rsync --delete` before retention/deletion policy is decided and dry-runs are reviewed.
- Do not rewrite existing archive HTML until backup, staging validation, and player-link strategy are settled.
- Do not move active `/mnt/debian3/virtuelles/src` or Konomi media as part of this archive-source migration.
