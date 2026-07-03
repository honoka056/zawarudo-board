# Storage Migration Audit

Date: 2026-06-16

Scope: read-only audit of `/` and `/mnt/debian3` storage usage, active references, data nature, and migration candidates.

No files were modified, deleted, moved, synced, compressed, or installed during this audit. Docker inspection was skipped per user instruction.

## Filesystem Summary

Observed `df -h`:

- `/dev/sda`: `25G` size, `20G` used, `3.8G` available, `84%`, mounted on `/`.
- `/dev/sdc`: `79G` size, `62G` used, `13G` available, `83%`, mounted on `/mnt/debian3`.

Observed mounts:

- `/` is ext4 on `/dev/sda`.
- `/mnt/debian3` is ext4 on `/dev/sdc`.
- `/etc/fstab` mounts `/dev/disk/by-id/scsi-0Linode_Volume_debian3` at `/mnt/debian3` with `defaults,noatime,nofail`.
- In the Codex sandbox view, `/` and `/mnt/debian3` appeared read-only, while selected workspace bind paths were writable.

## Root Filesystem Usage

Top-level `du -h --max-depth=1 -x /` found:

- `/var`: `6.6G`
- `/srv`: `4.2G`
- `/usr`: `3.3G`
- `/home`: `2.0G`
- `/boot`: `59M`
- `/etc`: `6.2M`

Important subdirectories:

- `/var/www`: `3.5G`
- `/var/log`: `2.4G`
- `/var/log/nginx`: `2.2G`
- `/var/www/konomi`: `3.5G`
- `/var/www/konomi/64`: `2.0G`
- `/var/www/konomi/00`: `492M`
- `/var/www/konomi/69_stop`: `250M`
- `/srv/majeur`: `4.2G`
- `/srv/majeur/virtuelles`: `2.6G` on root, excluding symlink targets on `/mnt/debian3`
- `/srv/majeur/demande`: `489M`
- `/srv/majeur/live`: `419M`
- `/home/linne056`: `2.0G`
- `/home/linne056/codex-test`: `221M`
- `/home/linne056/mariadb-data`: at least `210M`, but several database subdirectories were not readable.

Root filesystem data nature:

- `/var/www/konomi`: mostly web application files, static assets, generated board assets, and backups.
- `/srv/majeur`: Bazukachan/Tinyboard-style web application files, generated board files, and static assets.
- `/var/log/nginx`: active nginx access/error logs; should stay on VPS unless log shipping is designed.
- `/usr`: OS and package-managed software; should stay on VPS.
- `/home/linne056/mariadb-data`: database/stateful data; must be backed up before any move and should not be moved without service-specific planning.

## `/mnt/debian3` Usage

Top-level usage:

- `/mnt/debian3/virtuelles`: `58G`
- `/mnt/debian3/konomi`: `3.9G`
- `/mnt/debian3/lost+found`: not readable; reported as `16K` by non-root `du`.

Detailed usage:

- `/mnt/debian3/virtuelles/src`: `18G`
- `/mnt/debian3/virtuelles/archive/src`: `40G`
- `/mnt/debian3/konomi/69/src`: `3.9G`
- `/mnt/debian3/konomi/69/thumb`: `4.0K`
- `/mnt/debian3/konomi/00`: `4.0K`

File type counts and approximate total sizes:

- `png`: 36,923 files, `47.60G`
- `jpg`: 30,731 files, `7.16G`
- `mp4`: 502 files, `4.65G`
- `jpeg`: 5,456 files, `0.86G`
- `gif`: 261 files, `0.75G`
- `webm`: 101 files, `0.23G`
- `webp`: 745 files, `0.12G`

Largest observed files are MP4 files under `/mnt/debian3/konomi/69/src`, with top files around 50-105 MB.

## Data Type Checks

Observed on `/mnt/debian3`:

- Static web files: yes, through symlinked image/video paths served by nginx web roots.
- Uploaded images: yes, primarily `/mnt/debian3/virtuelles/src`, `/mnt/debian3/virtuelles/archive/src`, and `/mnt/debian3/konomi/69/src`.
- Thumbnails: no meaningful thumbnail volume observed on `/mnt/debian3`; `/mnt/debian3/konomi/69/thumb` is only `4.0K`.
- Archives: yes, `/mnt/debian3/virtuelles/archive/src` is `40G` of archived uploaded media.
- Database files: none found by extension scan for common database extensions.
- Backups: none found by extension scan for common backup/archive extensions.
- Logs: none found by log/path scan.
- Docker volumes: skipped per user instruction.
- Temporary files: none found by tmp/cache path scan.

## Active References to `/mnt/debian3`

Direct configuration references:

- `/etc/fstab` mounts `debian3` to `/mnt/debian3`.

Important symlinks:

- `/srv/majeur/virtuelles/src -> /mnt/debian3/virtuelles/src`
- `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src`
- `/var/www/konomi/69_stop/src -> /mnt/debian3/konomi/69/src/`
- `/var/www/konomi/00/src.bak.local -> /mnt/debian3/konomi/00/src`

Nginx roots:

- `/etc/nginx/sites-available/majeur.zawarudo.org` uses `root /srv/majeur`.
- `/etc/nginx/sites-available/2cha.org` uses `root /var/www/konomi`.
- `/etc/nginx/sites-available/test123.2cha.org` uses `root /var/www/konomi`.

Because nginx roots point at `/srv/majeur` and `/var/www/konomi`, nginx can serve `/mnt/debian3` content indirectly through the symlinks above.

Systemd/process observations:

- `/etc/systemd/system/majeur-carousel.service` runs `/opt/majeur-carousel/venv/bin/python /opt/majeur-carousel/virtuelles_feed_daemon.py` as user `carousel`.
- `ps aux` showed the `majeur-carousel` daemon running.
- `ps aux` showed nginx, php-fpm, dockerd, containerd, and a MariaDB container process running.
- `lsof +D /mnt/debian3` returned no open files under `/mnt/debian3`, with warnings about inaccessible pseudo filesystems and `/mnt/debian3/lost+found`.
- `fuser -vm /mnt/debian3` showed only the kernel mount, no user-space process with an open file under the mount at the time of audit.
- `systemctl list-units` could not connect to the system bus in the sandbox.
- `/opt/majeur-carousel` was not readable by the audit user, so code-level confirmation of its storage paths was not possible.

## Migration Assessment

Can move to home NAS:

- `/mnt/debian3/virtuelles/archive/src` is a strong candidate if public serving can tolerate NAS latency or if only cold archive access is needed.
- `/mnt/debian3/virtuelles/src` can move only if the web path, symlink, mount, caching, and upload/generation flow are redesigned and tested.
- `/mnt/debian3/konomi/69/src` can move only if `/var/www/konomi/69_stop` is confirmed inactive or a compatible serving path is provided.

Can move to Cloudflare R2:

- `/mnt/debian3/virtuelles/archive/src` is a strong object-storage candidate because it appears to be static archived media.
- `/mnt/debian3/virtuelles/src` is also technically suitable for R2 if application upload, generated HTML URLs, CDN/cache invalidation, and deletion/moderation workflows are adapted.
- `/mnt/debian3/konomi/69/src` is suitable for R2 only after confirming board status and URL behavior.

Should stay on VPS:

- `/usr` and package-managed OS content.
- Active nginx/php application code in `/srv/majeur` and `/var/www/konomi` unless a deployment migration is planned.
- `/var/log/nginx` unless log shipping/retention is intentionally changed.
- Database/stateful data such as `/home/linne056/mariadb-data` and MariaDB container data.

Should be backed up before moving:

- All `/mnt/debian3` media, because it is public user/application data.
- `/srv/majeur` and `/var/www/konomi`, because symlinks and generated HTML reference media paths.
- Any database/stateful data before changing paths that posts or generated pages depend on.

Unsafe to move without more work:

- `/mnt/debian3/virtuelles/src`, because it is actively served through `/srv/majeur/virtuelles/src`.
- `/mnt/debian3/virtuelles/archive/src`, if generated archive pages assume local filesystem paths.
- `/mnt/debian3/konomi/69/src`, until `/var/www/konomi/69_stop` usage is confirmed.
- `/var/log/nginx`, because it is active service state.
- Any MariaDB data directory.

Disposable:

- No clearly disposable data was identified on `/mnt/debian3`.
- Caches/log retention on `/` may be tunable, but deletion was not evaluated or performed.

## Permission Errors and Skipped Checks

Permission errors:

- `/mnt/debian3/lost+found`
- `/opt/majeur-carousel`
- `/var/lib/docker`
- `/var/lib/containerd`
- selected `/var/lib`, `/var/cache`, `/var/log`, `/var/tmp`, `/srv/ssl`, `/home/linne056/mariadb-data`, and `/var/yonkoma/docker/mysql` subdirectories.

Unavailable or skipped:

- `systemctl list-units` failed due system bus access restrictions.
- Docker checks were skipped by user instruction after `docker ps` had shown one running `mariadb-main` container.
- `sudo -n du ...` could not run because sudo required a password.

## Recommended Next Steps

1. Treat `/mnt/debian3/virtuelles/archive/src` as the first migration candidate; it is the largest cold-media-looking directory at `40G`.
2. Before moving anything, inventory generated HTML/JSON references for `/virtuelles/src` and `/virtuelles/archive/src` URLs and decide whether URLs remain same-origin or move to an object-storage/CDN hostname.
3. Confirm whether `/var/www/konomi/69_stop` is still served or only historical; if inactive, `/mnt/debian3/konomi/69/src` may be a simpler archive/offload candidate.
4. Review nginx log rotation and retention for `/var/log/nginx`, because it consumes about `2.2G` on the root filesystem.
5. Perform a privileged read-only pass if exact Docker/MariaDB sizes or `majeur-carousel` code paths are needed.
6. Take backups before changing symlinks, mounts, nginx roots, upload paths, or application configuration.

## Cost Direction: Linode Volume vs R2 vs Local Debian Host

Pricing references checked on 2026-06-16:

- Akamai/Linode Block Storage starts at `$0.10/GB-month`.
- Cloudflare R2 Standard storage is `$0.015/GB-month`.
- Cloudflare R2 Standard includes `10 GB-month` free storage and `10 million` Class B read operations per month; egress to the Internet is free, but Class A/B operations are billable after free tier.

Approximate monthly storage-only comparison for the current `/mnt/debian3` footprint:

- Current provisioned Linode volume: about `79-80G`, roughly `$7.90-$8.00/month`.
- R2 Standard for `62G` stored: about `(62 - 10) * $0.015 = $0.78/month`, before request charges.
- R2 Standard for `79G` stored: about `(79 - 10) * $0.015 = $1.04/month`, before request charges.

Request-charge caveat:

- A one-time migration of about 74,000 objects should be within the R2 monthly `1 million` free Class A operation tier if done once and not repeatedly.
- Public asset reads are Class B operations. If Cloudflare CDN cache is used well, R2 only sees cache misses. If every asset read reaches R2 directly, request charges can dominate storage savings.
- Example: `100M` monthly R2 read operations would be about `(100M - 10M) * $0.36/M = $32.40`, even though bandwidth egress is free.

Local Debian 13 host with `rsync`:

- Best fit as a backup/replica target first. This improves recoverability but does not reduce Linode volume cost unless production storage is also moved.
- Reasonable as cold archive storage for `/mnt/debian3/virtuelles/archive/src` if public serving can tolerate home-network uptime/bandwidth risk or if the VPS keeps a cache/proxy layer.
- Risky as a direct replacement for active `/mnt/debian3/virtuelles/src`, because current production paths are local filesystem symlinks served by nginx and may also be touched by application upload/generation flows.
- If used for serving, prefer a staged model: keep active/new media on VPS or R2, sync cold archive to the home host, expose archive via nginx proxy/cache, and keep a fallback/rollback path.
