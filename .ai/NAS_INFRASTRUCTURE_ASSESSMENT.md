# NAS Infrastructure Assessment

Date: 2026-06-16

Scope: read-only infrastructure assessment for using a home NAS with the Zawarudo/Bazukachan archive media path, including archive mirror suitability, archive origin suitability, nginx proxy target suitability, Cloudflare R2 sync source suitability, storage capacity, bandwidth requirements, and risks.

No production files were modified. No `rsync`, nginx, symlink, mount, archive logic, Cloudflare, or NAS configuration changes were made.

## Evidence Base

This assessment uses the current handoff package as the source of truth, especially:

- `STORAGE_MIGRATION_AUDIT.md`
- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`
- `ARCHIVE_RSYNC_MIRROR_PLAN.md`

Important current-session limitation:

- In this session, `/srv/majeur`, `/mnt/debian3`, and the previous production nginx site files were not exposed in the sandbox view.
- Fresh `df`, `du`, and `find` checks against `/mnt/debian3/virtuelles/archive/src` could not be repeated.
- The current host view shows different local mounts such as `/mnt/nas-hdd2t`, `/mnt/sas4tb`, and `/mnt/hgst4t`, but these were not confirmed as the target home NAS for this project.

Therefore, capacity and traffic conclusions below are based on the already-recorded read-only audit values from earlier on 2026-06-16, not on newly remeasured production paths.

## Recorded Source Baseline

Archive original media source:

```text
/mnt/debian3/virtuelles/archive/src/
```

Public production path:

```text
/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src
```

Recorded source profile:

- Logical bytes: `42,760,238,655`.
- Logical size: `39.824 GiB`.
- `du -sh`: about `40G`.
- File count: `58,545`.
- Average file size: about `713 KiB`.
- Largest observed files: about `10 MiB`.
- Last 30 days by mtime: `484` files, `0.739 GiB`.
- Last 90 days by mtime: `1,373` files, `1.341 GiB`.

Related archive data on the VPS root filesystem:

- `/srv/majeur/virtuelles/archive/res`: about `1.2G`.
- `/srv/majeur/virtuelles/archive/thumb`: about `1.1G`.
- `/srv/majeur/virtuelles/archive` excluding symlink targets: about `2.2G`.

Recorded broader storage context:

- `/mnt/debian3`: `79G` size, `62G` used, `13G` available.
- `/mnt/debian3/virtuelles/src`: about `18G`.
- `/mnt/debian3/virtuelles/archive/src`: about `40G`.
- `/mnt/debian3/konomi/69/src`: about `3.9G`.

## Archive Mirror Suitability

Assessment: suitable as a first NAS use case.

The archive media tree is a strong candidate for a one-way NAS mirror because it is mostly static media, modest in size, and has low recent write volume. The current path is not purely historical, but recent growth is small enough that recurring incremental sync is practical.

Recommended mirror model:

```text
NAS pulls from VPS over SSH with rsync.
```

Reasons:

- Keeps production serving unchanged while the mirror is proven.
- Avoids giving the VPS write credentials into the home network.
- Works with normal outbound NAS connectivity.
- Supports backup/recovery even before any serving migration.
- Allows validation with count, byte-total, manifest, and sample checksum checks.

Recommended minimum NAS capacity for mirror-only use:

- Hard minimum: `50 GiB` for the current archive source plus temporary partial files.
- Practical minimum: `80-100 GiB` for growth, logs, `.rsync-partial`, and optional deleted-file quarantine.
- Better if this NAS will later support exact mirror mode, proxy cache staging, or multiple media trees: `150 GiB+` reserved for this project.

Delete policy:

- Start without `--delete`.
- Decide separately whether the NAS is a backup-preserving mirror or an exact production mirror.
- If exact mirror mode is required later, use `--delete-delay` only after repeated dry-run validation and preferably with deleted-file quarantine.

Verdict:

- Backup/mirror suitability: high.
- Operational risk as mirror only: low.

## Archive Origin Suitability

Assessment: conditionally suitable, but not as the first production step.

Using the home NAS as the authoritative production origin for `/virtuelles/archive/src/` would reduce or remove dependence on the Linode volume for archived originals, but it would move availability and performance risk onto the home network.

Suitable only if these conditions are met:

- NAS has reliable power, storage health monitoring, and enough free space.
- Home network has stable uplink capacity and acceptable monthly transfer tolerance.
- Origin access is protected by a private tunnel, restricted public endpoint, or another deliberate access design.
- VPS keeps a cache or fallback for hot/large media.
- Rollback to the Linode volume path remains tested and available.
- Range requests for MP4/WebM work through the serving layer.
- Existing archived video player link behavior is fixed or accounted for.

Known application caveat:

- Existing archived HTML has a recorded video player rewrite bug: `197` archived HTML files still contained `player.php?v=/virtuelles/src/`, while `0` contained `player.php?v=/virtuelles/archive/src/`.
- Removing the Linode archive media copy before fixing or compensating for this can break archived video player flows.

Unsuitable as direct origin if:

- Home IP is dynamic without robust DDNS/tunnel handling.
- ISP uplink is low, unstable, capped, or blocks server-style traffic.
- There is no UPS/power strategy.
- The NAS is also used for unrelated interactive workloads that cannot tolerate traffic spikes.

Verdict:

- Archive production origin suitability: medium after mirror validation and proxy/cache testing.
- Direct user-facing home-host origin suitability: low to medium depending on home network reliability.
- Recommended first role: mirror/backup, not authoritative origin.

## nginx Proxy Target Suitability

Assessment: suitable for a controlled proof of concept; preferable to redirecting users directly to the NAS.

Best future serving shape if the NAS is used:

```text
client -> VPS nginx /virtuelles/archive/src/... -> proxy/cache -> home NAS origin
```

Reasons:

- Preserves same-origin public URLs.
- Avoids mass rewriting old archive HTML.
- Lets the VPS absorb client-facing TLS, hostnames, and some caching.
- Keeps the home NAS hidden behind a controlled path.
- Allows rollback by changing one nginx location back to local serving.

Required nginx proof-of-concept checks:

- Direct image file.
- Direct MP4/WebM file.
- `Range` and partial-content behavior for video seeking.
- Cache miss with NAS online.
- Cache hit with NAS offline.
- Missing file behavior.
- Timeout behavior.
- Cache size limits and eviction.
- Logging that distinguishes cache hit, cache miss, and origin failure.

Proxy risks:

- Cache miss latency depends on home uplink and route quality.
- A popular uncached file can saturate home uplink.
- Range requests can defeat naive caching if not configured carefully.
- Origin outages still affect uncached files.
- If proxy buffering/cache storage is too small, the VPS becomes a pass-through bottleneck rather than a protective layer.

Verdict:

- nginx proxy target suitability: medium-high for a staged prototype.
- Production readiness: medium only after range/cache/offline tests.
- Preferred over direct `302` redirect to a home NAS URL.

## Cloudflare R2 Sync Source Suitability

Assessment: suitable as a sync source, especially for archive media.

`/mnt/debian3/virtuelles/archive/src` is a strong Cloudflare R2 candidate because it is static archived media, object names appear flat enough for object storage, and the source size is modest.

Why archive media fits R2:

- Current source is about `40G`, well within practical object-storage scale.
- About `58,545` files is a manageable object count.
- New archive growth is low, so incremental sync costs and operation counts should be modest.
- Public serving can later be placed behind Cloudflare caching to reduce origin request charges.

R2 source model:

```text
VPS archive source -> sync tool -> R2 bucket
```

Potential future serving models:

- Keep URLs same-origin and have VPS/nginx or application redirect/proxy to an R2-backed hostname.
- Rewrite future archive HTML to an archive media hostname.
- Use R2 as a second offsite backup first, before serving from it.

Important cost caveat:

- R2 storage is cheap relative to the current recorded Linode volume cost.
- Request charges can dominate if every media read reaches R2 directly.
- CDN cache behavior must be measured before moving high-read active media.

Operational caveats:

- Moderation/deletion policy must be explicit. Object storage can preserve deleted files if sync is backup-preserving, or delete them if exact mirror mode is used.
- URL behavior needs a deliberate choice: same-origin through VPS, Cloudflare-hosted media hostname, or rewritten archive pages.
- Sync tooling should keep manifests and support dry-run/delete review.

Verdict:

- R2 sync source suitability for archive media: high.
- R2 production serving suitability: medium-high if Cloudflare cache hit rate is good and URL/deletion behavior is designed.
- R2 suitability for active `/mnt/debian3/virtuelles/src`: lower until upload, delete, moderation, and generated-URL flows are redesigned.

## Storage Capacity Assessment

Current recorded VPS pressure:

- `/mnt/debian3` was `79G` total with `62G` used and `13G` available.
- The archive source alone was about `40G`, roughly half of the volume.
- Moving only `/mnt/debian3/virtuelles/archive/src` off the Linode volume could remove the largest cold-media-looking component from that volume.

NAS mirror sizing:

- `50 GiB`: bare minimum for current archive media.
- `80-100 GiB`: recommended initial reservation.
- `150 GiB+`: better if using deleted-file quarantine, proxy cache staging, future thumbnails, or multiple archive trees.

VPS cache sizing if NAS-backed proxy is tested:

- Small proof of concept: `5-10 GiB` cache can validate behavior but will not cover the archive set.
- Practical hot-file cache: `20-40 GiB`, depending on traffic distribution.
- Full archive cache: not useful unless the goal is effectively keeping the archive local, because the archive source itself is about `40G`.

R2 sizing:

- Current archive source: about `40G`.
- Current full `/mnt/debian3` media footprint: about `62G` used.
- Initial R2 bucket should be planned above current size, for example `60-80G` for archive-only with growth buffer or `100G+` for broader media trials.

## Bandwidth Requirements

Initial NAS mirror transfer:

- Source logical size: `39.824 GiB`, about `42.76 GB`.
- Raw bits: about `342 Gbit`.
- Practical transfer budget with overhead: about `380-410 Gbit`.

Estimated initial sync time:

| Sustained throughput | Practical estimate |
|---:|---:|
| `10 Mbps` | `10.5-12 h` |
| `20 Mbps` | `5.3-6 h` |
| `50 Mbps` | `2.1-2.5 h` |
| `100 Mbps` | `65-75 min` |
| `300 Mbps` | `22-30 min` |

Incremental sync based on recorded recent growth:

- Last 30 days: `0.739 GiB`, about `6.35 Gbit`.
- At `10 Mbps`, that is about `10.6 min` of raw transfer spread across a month.
- At `50 Mbps`, that is about `2.1 min` of raw transfer spread across a month.

Production serving bandwidth:

- Not enough access-log data was available in the current session to measure real archive request volume.
- Before using the NAS or R2 as production origin, measure requests and bytes for `/virtuelles/archive/src/` and `/virtuelles/src/` after Cloudflare/VPS cache behavior is known.

Bandwidth planning rules:

- Mirror-only NAS use needs download capacity to the NAS and does not affect public users.
- NAS as origin needs sustained home uplink for cache misses and uncached video/image reads.
- nginx proxy/cache can reduce repeated origin reads, but first-hit latency and bandwidth still hit the NAS.
- R2 serving needs request-volume measurement because egress may be free but operations are not free after the included tier.

## Risk Register

### High Risks

- Treating the NAS mirror as a production origin before validation.
- Removing the Linode archive source before rollback and player-link behavior are tested.
- Direct public redirects to a home-host URL without uptime, DNS, TLS, and bandwidth guarantees.
- Losing moderation/delete semantics by choosing the wrong mirror delete policy.
- Assuming R2 request costs are negligible without measuring origin requests after cache.

### Medium Risks

- nginx proxy cache misconfiguration for Range requests and video seeking.
- Home network outages causing uncached archive media failures.
- NAS disk-full conditions during initial sync or deleted-file quarantine.
- Wrong `rsync` trailing slash creating nested `src/src` paths or wrong destination layout.
- Credentials that are too broad for NAS pull or R2 sync jobs.
- Stale mirror detection missing failed syncs.

### Lower Risks

- Mirror-only initial sync interruption, if `--partial`, `--delay-updates`, locking, and retries are used.
- Size/mtime incremental sync for static archive media, if periodic checksum sampling is added.
- Keeping `archive/res` and `archive/thumb` on the VPS while only mirroring/offloading original media.

## Recommendations

Recommended staged direction:

1. Keep production archive serving unchanged for now.
2. Use the NAS first as a one-way `rsync` mirror of `/mnt/debian3/virtuelles/archive/src`.
3. Validate mirror count, logical bytes, manifest, latest mtime, and sample checksums.
4. Decide the delete/retention policy before enabling any exact-mirror behavior.
5. Fix or account for archived `player.php?v=/virtuelles/src/` links before removing local archive media.
6. Prototype VPS nginx proxy/cache for `/virtuelles/archive/src/` to the NAS only after mirror validation.
7. Test image, video, Range, cache hit, cache miss, NAS offline, and missing-file behavior.
8. Treat Cloudflare R2 as a strong alternative or second offsite target for archive media.
9. Measure real archive media request volume before committing to NAS-origin or R2-origin production serving.

Current suitability summary:

| Use case | Suitability | Notes |
|---|---:|---|
| NAS archive mirror/backup | High | Best first step; low production impact. |
| NAS archive production origin | Medium | Needs uptime, bandwidth, proxy/cache, rollback, and player-link validation. |
| NAS direct public redirect target | Low-Medium | Avoid as first production design. |
| NAS behind VPS nginx proxy/cache | Medium-High | Best NAS serving model if home origin is used. |
| R2 archive sync target | High | Strong fit for static archive media. |
| R2 active media origin | Medium-Low currently | Needs upload/delete/generated-URL redesign. |

## Open Items Before Any Cutover

- Confirm exact NAS target path and free space.
- Confirm home uplink throughput, data caps, ISP server restrictions, static IP/DDNS/tunnel method, and power reliability.
- Decide backup-preserving mirror versus exact mirror with deletes.
- Measure current media request volume and bytes from real production logs.
- Confirm Cloudflare cache hit rate and R2 operation exposure if R2 is considered.
- Design alerting for stale or failed syncs.
- Test nginx proxy cache and Range request behavior in a non-production or reversible location block.
- Decide whether to rewrite existing archived video player links or only fix future archive generation.
