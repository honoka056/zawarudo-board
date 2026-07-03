# Archive Rsync Mirror Plan

Date: 2026-06-16

Scope: implementation plan for mirroring `/mnt/debian3/virtuelles/archive/src` to a home Debian 13 NAS with `rsync`.

This is a planning document only. No `rsync` command was executed. No production environment, nginx configuration, archive logic, symlink, service, cron job, or NAS path was modified.

## Source Summary

Source path:

```text
/mnt/debian3/virtuelles/archive/src/
```

Public production path:

```text
/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src
```

Observed data profile:

- Logical file bytes: `42,760,238,655` bytes.
- Logical size: `39.824 GiB`.
- `du -sh`: `40G`.
- File count: `58,545`.
- Average file size: about `713 KiB`.
- Largest observed files: about `10 MiB`.
- Last observed source directory modification: `2026-06-08 22:59:52 UTC`.

File type distribution:

- `png`: `27,532` files, `31.62G`.
- `jpg`: `25,694` files, `6.05G`.
- `jpeg`: `4,620` files, `0.70G`.
- `gif`: `226` files, `0.67G`.
- `mp4`: `261` files, `0.62G`.
- `webm`: `57` files, `0.12G`.
- `webp`: `155` files, `0.04G`.

Recent source growth by mtime:

- Last 1 day: `0` files, `0 GiB`.
- Last 7 days: `0` files, `0 GiB`.
- Last 30 days: `484` files, `0.739 GiB`.
- Last 90 days: `1,373` files, `1.341 GiB`.

Implication:

- The first sync is the only large transfer.
- Regular incremental syncs should usually be small.
- The path is not purely historical; it still had new files in 2026, so a recurring mirror is appropriate.

## Recommended Direction

Use the home Debian 13 NAS as a mirror/backup target first.

Recommended topology:

```text
NAS pulls from VPS over SSH with rsync.
```

Reasoning:

- The NAS can initiate outbound SSH to the VPS; this avoids exposing the NAS to inbound Internet traffic.
- The VPS does not need credentials that can write into the home network.
- Failure leaves production serving unchanged because the current Linode volume remains authoritative.
- The mirror can later support nginx proxy/cache testing, but this plan does not modify nginx.

Recommended initial target path on NAS:

```text
/srv/archive-mirror/zawarudo/virtuelles/archive/src/
```

The exact NAS path can be changed, but keep the final `src/` directory explicit and avoid syncing into a user home directory.

## Rsync Strategy

### Mode

Use one-way pull sync:

```text
VPS source -> NAS destination
```

Treat the VPS path as authoritative until a later production migration decision is made.

### Base Options

Recommended options for this media-only tree:

```text
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 --contimeout=30 \
  -e "ssh -o BatchMode=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=4"
```

Option notes:

- `-a`: preserves file mode, mtime, symlinks if any appear, and directory structure.
- `--numeric-ids`: avoids user/group name mismatch between VPS and NAS.
- `--partial --partial-dir=.rsync-partial`: keeps interrupted large-file transfers resumable without exposing partial files as final files.
- `--delay-updates`: writes completed files into place at the end of a run.
- `--timeout` and `--contimeout`: avoid stuck runs during network issues.
- `--itemize-changes --stats`: produces useful logs.

Do not use routine `--checksum` for normal incremental syncs. It forces full file reads on both sides and is unnecessary for an archive media tree where size+mtime should be adequate. Use checksum verification selectively.

### Delete Policy

There are two valid policies:

1. Backup-preserving mirror:
   - Do not use `--delete`.
   - NAS retains files even if the VPS source later deletes them.
   - Safer for accidental deletion recovery.
   - May conflict with moderation/legal deletion requirements.

2. Exact production mirror:
   - Use `--delete-delay` only after dry-run validation.
   - Optionally use `--backup --backup-dir=...` to quarantine deleted files on NAS.
   - Better if the NAS mirror will later become production origin.
   - Riskier if the wrong source/destination path is configured.

Recommended first phase:

- Start without `--delete`.
- After several successful runs and a deletion-retention policy decision, switch to `--delete-delay` if an exact mirror is required.

### Bandwidth Limit

Use `--bwlimit` during business/peak hours if needed.

Example planning values:

- `--bwlimit=5000`: about `5 MB/s`, roughly `40 Mbps`.
- `--bwlimit=10000`: about `10 MB/s`, roughly `80 Mbps`.

The exact limit should be based on home uplink and VPS transfer tolerance.

## Initial Sync Flow

Future implementation flow, not executed in this planning task:

1. Prepare NAS target filesystem with enough free space.
   - Minimum: `50 GiB`.
   - Recommended: `80-100 GiB` for mirror growth, partial files, logs, and quarantine/deleted-file staging.
2. Create a dedicated NAS-side SSH key for pulling from the VPS.
3. Configure the VPS account or restricted SSH key to allow read-only access to `/mnt/debian3/virtuelles/archive/src/`.
4. Run a dry-run from the NAS:

```text
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 --contimeout=30 \
  -e "ssh -o BatchMode=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  --dry-run \
  VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/ \
  /srv/archive-mirror/zawarudo/virtuelles/archive/src/
```

5. Review dry-run output for path correctness.
6. Run initial sync without `--delete`.
7. Save rsync output logs.
8. Validate file count, total bytes, and sample checksums.
9. Keep the Linode volume as source of truth.

Critical path rule:

- The source path must end with `/src/`.
- The destination path must also end with `/src/`.
- A missing trailing slash can create an unintended nested `src` directory.

## Incremental Sync Flow

Recommended recurring flow:

1. Acquire a lock so only one sync runs.
2. Confirm NAS destination filesystem is mounted and writable.
3. Confirm source is reachable over SSH.
4. Run rsync with the base options.
5. Record stats and exit status.
6. If rsync exits non-zero, keep the previous mirror state and alert/log.

Normal incrementals:

- Use size+mtime comparison.
- Avoid `--checksum`.
- Start without `--delete`.

Periodic deeper check:

- Weekly or monthly, run a verification-only dry-run with `--checksum` on a maintenance window, or verify a deterministic sample set with hashes.
- Do not use checksum verification on every timer run.

## systemd Timer Option

Recommended over cron for Debian 13 because it gives structured logs, missed-run handling, and better failure state.

Planned service shape:

```ini
[Unit]
Description=Mirror Zawarudo archive src from VPS to NAS
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/zawarudo-archive-rsync-mirror.sh
Nice=10
IOSchedulingClass=best-effort
IOSchedulingPriority=7
```

Planned timer shape:

```ini
[Unit]
Description=Run Zawarudo archive rsync mirror

[Timer]
OnCalendar=hourly
RandomizedDelaySec=10m
Persistent=true

[Install]
WantedBy=timers.target
```

Recommended schedule:

- Initial phase: every `6 hours`, to observe behavior.
- After stable: hourly or every `2-4 hours`, depending on desired freshness.
- If the archive remains low-change, every `6-12 hours` is likely enough.

Recommended script behavior:

- Use `flock` to prevent overlapping runs.
- Check destination mount path before syncing.
- Use `set -euo pipefail`.
- Log rsync output to journald and optionally to a NAS-local log file.
- Exit non-zero on SSH, mount, or rsync failure.

This plan does not install the service, timer, or script.

## Cron Option

Cron is acceptable if the NAS is kept minimal.

Planned cron shape:

```text
17 */6 * * * /usr/bin/flock -n /run/zawarudo-archive-rsync.lock /usr/local/sbin/zawarudo-archive-rsync-mirror.sh
```

Cron tradeoffs:

- Simpler.
- Less structured failure visibility.
- No native `Persistent=true` catch-up after downtime.
- Logs depend on mail/syslog configuration.

Recommendation:

- Use systemd timer unless there is a specific reason to use cron.

## Verification Plan

### Fast Verification After Every Run

Compare source and destination:

- File count.
- Total logical bytes.
- Latest mtime.
- rsync exit status.
- rsync changed-file count.

Planning commands:

```text
find SOURCE -maxdepth 1 -type f | wc -l
find SOURCE -maxdepth 1 -type f -printf '%s\n' | awk '{b+=$1;c++} END {print c,b}'
find SOURCE -maxdepth 1 -type f -printf '%T@ %f\n' | sort -n | tail
```

Run equivalent commands on NAS destination.

Expected current source baseline:

- `58,545` files.
- `42,760,238,655` logical bytes.
- Latest observed file mtimes around `2026-06-08 22:59:52 UTC`.

### Manifest Verification

Create metadata manifests on both sides:

```text
find SOURCE -maxdepth 1 -type f -printf '%P\t%s\t%T@\n' | sort > source.manifest
find DEST   -maxdepth 1 -type f -printf '%P\t%s\t%T@\n' | sort > dest.manifest
diff -u source.manifest dest.manifest
```

This checks filename, size, and mtime without reading all file contents.

### Content Verification

Recommended:

- Run full checksum verification once after initial sync if time permits.
- After that, use deterministic sample checksums.

Examples for future implementation:

```text
find SOURCE -maxdepth 1 -type f -printf '%P\n' | sort | awk 'NR % 100 == 0' > sample-files.txt
```

Then hash the listed files on both source and destination and compare.

Full content verification is slower but defensible before relying on the NAS mirror for recovery.

## Rollback Plan

During mirror-only phase:

- Rollback is simple: stop the timer/cron on the NAS and ignore or remove the NAS mirror.
- Production serving remains unchanged because `/srv/majeur/virtuelles/archive/src` still points to the Linode volume.
- No VPS nginx or archive logic rollback is needed because this plan does not change them.

If a future phase uses the NAS for production serving:

- Keep the Linode archive source copy until the NAS-backed path is stable.
- Preserve the existing symlink and mount layout until cutover is intentionally approved.
- Roll back by returning traffic to the original `/mnt/debian3/virtuelles/archive/src` path.
- Do not delete the Linode archive source until rollback has been tested.

## Network Interruption Handling

Expected behavior:

- `rsync` exits non-zero.
- Partial files remain under `.rsync-partial`.
- Completed destination files remain valid.
- Next run resumes partial transfers where possible.

Recommended controls:

- `--partial --partial-dir=.rsync-partial`
- `--delay-updates`
- SSH keepalives with `ServerAliveInterval` and `ServerAliveCountMax`.
- `--timeout` and `--contimeout`.
- A lock to prevent overlapping retries.
- Alert/log on non-zero exit.

Do not delete source or destination files automatically after a failed run.

## NAS Offline Handling

If the NAS is offline:

- The timer/cron run should fail before rsync starts or fail with SSH connection errors.
- The previous NAS mirror remains as-is.
- Production remains unaffected.

Recommended script checks:

- Verify the destination mount or directory exists.
- Verify there is enough free space.
- Use SSH `BatchMode=yes` so the job fails instead of hanging on prompts.
- Keep `Persistent=true` in systemd timer so one missed run can catch up after NAS returns.

Operational recommendation:

- Treat the NAS mirror freshness as an observable metric.
- Alert if the last successful sync age exceeds the expected recovery point objective.

## Bandwidth and Time Estimate

Initial transfer size:

- Source logical size: `39.824 GiB`, about `42.76 GB`.
- Raw bits: about `342 Gbit`.
- Add 10-20% practical overhead for SSH, TCP, filesystem metadata, small-file overhead, and retransmits.

Estimated initial sync time:

| Sustained throughput | Raw time | Practical estimate |
|---:|---:|---:|
| `10 Mbps` | about `9.5 h` | `10.5-12 h` |
| `20 Mbps` | about `4.8 h` | `5.3-6 h` |
| `50 Mbps` | about `1.9 h` | `2.1-2.5 h` |
| `100 Mbps` | about `57 min` | `65-75 min` |
| `300 Mbps` | about `19 min` | `22-30 min` |

Recent incremental size:

- Last 30 days: `0.739 GiB`, about `6.35 Gbit`.
- Last 90 days: `1.341 GiB`, about `11.52 Gbit`.

Estimated monthly incremental transfer from recent 30-day growth:

| Sustained throughput | Raw time for `0.739 GiB` |
|---:|---:|
| `10 Mbps` | about `10.6 min` |
| `20 Mbps` | about `5.3 min` |
| `50 Mbps` | about `2.1 min` |
| `100 Mbps` | about `1.1 min` |

Because there were no files newer than 7 days in the current observation, many timer runs may transfer no content.

## Security Notes

Recommended:

- Use a dedicated SSH key for this mirror.
- Prefer NAS pull from VPS.
- Restrict SSH key capabilities where possible.
- Store the mirror under a dedicated NAS path with clear ownership.
- Keep logs free of secrets.
- Do not grant the mirror job write access to production VPS paths.

If using a dedicated VPS account later:

- Give it read-only access to `/mnt/debian3/virtuelles/archive/src`.
- Avoid broad sudo.
- Avoid shell access if a forced-command rsync setup is practical.

## Risks

Primary risks:

- Wrong trailing slash causing nested or incorrect destination path.
- Accidental `--delete` removing valid NAS files.
- NAS filesystem full during initial sync.
- Long first run interrupted repeatedly by unstable home network.
- User/group IDs not matching between VPS and NAS.
- Assuming mirror is production-ready before validation.

Mitigations:

- Always dry-run first.
- Start without `--delete`.
- Use `--numeric-ids`.
- Validate counts and bytes after each run.
- Keep the Linode source untouched.
- Do not use the NAS mirror for nginx/proxy origin until a separate serving plan is approved and tested.

## Recommended Implementation Sequence

1. Decide NAS target path and retention/delete policy.
2. Prepare NAS storage and SSH key.
3. Run future dry-run from NAS.
4. Run future initial sync without `--delete`.
5. Validate count, total bytes, and sample checksums.
6. Enable a systemd timer every `6 hours`.
7. Observe logs and freshness for at least several days.
8. Decide whether exact mirror deletion is required.
9. Only after the mirror is stable, design a separate nginx proxy/cache proof of concept.

## Explicit Non-Goals for This Plan

This plan does not:

- Execute `rsync`.
- Modify nginx.
- Modify archive generation.
- Change symlinks.
- Remove or resize the Linode volume.
- Make the NAS a production origin.
- Rewrite old archive HTML.
