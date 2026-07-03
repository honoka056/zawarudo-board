# Archive NAS Migration Assessment

Date: 2026-06-16

Scope: read-only assessment of moving `/srv/majeur/virtuelles/archive/src` from the Linode volume to a home Debian 13 NAS using `rsync`, nginx redirect/proxy, or archive logic changes.

No production files were modified.

## Current Archive Structure

Observed structure:

- `/srv/majeur/virtuelles/archive/index.html`: archive index page on the root filesystem.
- `/srv/majeur/virtuelles/archive/res`: archived thread HTML/JSON on the root filesystem.
- `/srv/majeur/virtuelles/archive/thumb`: archived thumbnails on the root filesystem.
- `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src`: archived original media via symlink to the Linode volume.

Observed size:

- `/srv/majeur/virtuelles/archive`: about `2.2G`, excluding symlink targets.
- `/srv/majeur/virtuelles/archive/res`: about `1.2G`.
- `/srv/majeur/virtuelles/archive/thumb`: about `1.1G`.
- `/mnt/debian3/virtuelles/archive/src`: about `40G`.

Observed counts:

- `/srv/majeur/virtuelles/archive/res`: `3,485` files total.
- `/srv/majeur/virtuelles/archive/res/*.html`: `825` files.
- `/mnt/debian3/virtuelles/archive/src`: `58,545` files.

## Archive Logic

Relevant files:

- `/srv/majeur/inc/archive.php`
- `/srv/majeur/inc/config.php`
- `/srv/majeur/templates/post/image.html`
- `/srv/majeur/player.php`

Observed behavior:

- `Archive::archiveThread()` reads the generated live thread HTML from `res/`.
- It rewrites links by string replacement:
  - `src="/{board}/...` becomes `src="/{board}/archive/...`
  - `href="/{board}/...` becomes `href="/{board}/archive/...`
- It writes the modified HTML to `archive/res/{thread}.html`.
- It copies original files from live `src/` to `archive/src/`.
- It copies thumbnails from live `thumb/` to `archive/thumb/`.
- It inserts archive metadata into the `archive_{board}` database table.
- `Archive::buildArchiveIndex()` builds `archive/index.html` from database archive rows.

Important limitation:

- `templates/post/image.html` generates MP4/WebM player links as `player.php?v={config.uri_img}{post.file}`.
- `Archive::archiveThread()` rewrites normal `href="/virtuelles/src/...` links, but does not rewrite the `player.php?v=/virtuelles/src/...` query parameter.
- `player.php` simply emits `<video src="{v}">`; it does not know archive context.
- In the current audit, `197` archived HTML files still contained `player.php?v=/virtuelles/src/`, and `0` contained `player.php?v=/virtuelles/archive/src/`.

This means archived video direct file links point to `/virtuelles/archive/src/...`, but player-page links can still point to live `/virtuelles/src/...`.

## Option A: Home NAS with `rsync`, Keep Same URLs via VPS nginx

Model:

- Copy `/mnt/debian3/virtuelles/archive/src` to the home Debian 13 host with `rsync`.
- Replace the VPS-side `/virtuelles/archive/src` serving path with one of:
  - a mounted remote filesystem from the home host,
  - nginx reverse proxy to the home host,
  - nginx redirect to a home-host public URL.

Assessment:

- Lowest application-code change if URLs stay `/virtuelles/archive/src/{file}`.
- Best first use of the home host is backup/replica, not production origin.
- Direct production serving from home has uptime, power, ISP, bandwidth, latency, CGNAT/static IP, DDoS, and TLS risks.
- If public URLs remain same-origin through the VPS, nginx proxy/cache can hide the home origin and preserve existing HTML.
- If nginx sends external redirects to a home hostname, generated static HTML can remain unchanged, but clients will depend directly on the home network.

Recommended shape if using home NAS:

1. Start with one-way `rsync` backup from VPS to home host.
2. Test a read-only nginx proxy path on the VPS for `/virtuelles/archive/src/`.
3. Add VPS-side caching for proxied files before using it in production.
4. Keep the Linode volume copy until the proxy path has been tested and rollback is clear.

Pros:

- Avoids mass rewriting archive HTML.
- Keeps application archive logic mostly unchanged.
- Can be staged gradually.
- Preserves same public URL if nginx proxies instead of redirecting.

Cons:

- Does not remove Linode volume cost until the VPS copy is removed or no longer provisioned.
- Production availability becomes dependent on home-host availability unless the VPS keeps a cache/fallback.
- Existing `player.php?v=/virtuelles/src/` archive video bug remains unless fixed separately.

Risk level:

- As backup only: low.
- As production origin through VPS proxy/cache: medium.
- As direct public redirect to home host: high.

## Option B: nginx Redirect for `/virtuelles/archive/src`

Model:

- Move archive original media to the home host.
- Configure VPS nginx to redirect `/virtuelles/archive/src/{file}` to a home-host URL.

Assessment:

- Simple to understand and easy to reverse if isolated to one location block.
- Keeps VPS bandwidth low.
- Makes users fetch media directly from the home host.
- Exposes home-origin reliability and bandwidth directly to users.
- Does not help with `player.php?v=/virtuelles/src/...` because those requests do not hit `/virtuelles/archive/src/...`.

Risk level:

- Medium-high to high for production.

Recommendation:

- Avoid as the first production design.
- Prefer proxy/cache over redirect if the home host is used.

## Option C: Modify Static Generation to Use Remote Archive Media URLs

Model:

- Change `Archive::archiveThread()` so future archive pages write media links as a dedicated archive media base URL.
- Example target: `/virtuelles/archive/src/{file}` preserved through nginx, or `https://archive-media.example/...`.
- Also fix player links so `player.php?v=` points to archive media, not live `src`.

Assessment:

- Correct long-term design if archive media is no longer local.
- Can be done narrowly in archive generation without changing live post rendering.
- Existing archived HTML must be rebuilt or mechanically rewritten if old pages should use the new target.
- Needs careful handling of direct image links, thumbnail links, player links, JSON files, featured/mod_archive copies, and purge/delete operations.

Risk level:

- Medium if limited to future archived threads and tested on staging.
- Medium-high if rewriting all existing archive HTML in production.

Recommendation:

- Desirable after the current archive logic is fully mapped.
- First fix should be the player query rewrite bug in archive generation.

## Option D: Modify Archive Logic to Stop Local Copying

Model:

- Change `Archive::archiveThread()` so it uploads or copies media to the home NAS/R2 directly instead of local `archive/src`.
- Update purge, feature, mod_archive, and delete flows accordingly.

Assessment:

- Most complete implementation, but highest blast radius.
- Requires replacing local filesystem assumptions in:
  - archive copy,
  - purge/delete,
  - featured/mod_archive copy,
  - generated HTML/JSON URL behavior,
  - operational recovery.
- Home NAS remote writes from PHP are not recommended unless failure handling is excellent.

Risk level:

- High for direct NAS writes from production PHP.

Recommendation:

- Do not do this first.
- Keep production PHP writing local archive files until there is a proven async offload pipeline.

## Recommended Plan

Recommended staged approach:

1. Keep production archive logic unchanged for now.
2. Use `rsync` to build a home NAS mirror of `/mnt/debian3/virtuelles/archive/src`.
3. Verify mirror integrity with counts and checksums on a sample set.
4. Fix or plan a fix for archived video player URLs:
   - future generation: rewrite `player.php?v=/virtuelles/src/` to `player.php?v=/virtuelles/archive/src/`;
   - existing pages: mechanically rewrite only after backup and staging validation.
5. Prototype VPS nginx proxy/cache for `/virtuelles/archive/src/` to the home host.
6. Test behavior for:
   - direct image file,
   - MP4/WebM direct file,
   - `player.php?v=/virtuelles/archive/src/...`,
   - cache miss with home host online,
   - cache hit with home host offline,
   - missing file,
   - range requests for videos.
7. Only after production-like testing, consider removing archive original media from the Linode volume.

Preferred first production change:

- Do not redirect users directly to the home NAS.
- Prefer same-origin `/virtuelles/archive/src/...` served by VPS nginx with proxy cache to the home NAS.

Fallback:

- Keep the Linode volume archive copy until the NAS-backed path has been stable for a defined period.

## Open Technical Questions

- Does the home Debian 13 host have static IP, DDNS, Tailscale/WireGuard, or Cloudflare Tunnel?
- What is the home uplink bandwidth and monthly transfer tolerance?
- Should archive media remain same-origin under `majeur.zawarudo.org`, or may it move to another hostname?
- How should nginx handle Range requests for MP4/WebM through proxy/cache?
- Should `/srv/majeur/virtuelles/archive/thumb` also be offloaded later, or only `archive/src`?
- Should old archived HTML be rewritten in place, or only future archive generation fixed?
