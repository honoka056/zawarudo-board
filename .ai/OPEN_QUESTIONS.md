# Open Questions

## Zawarudo Board / Bazukachan

- Which boards should be included in any future `GET /api/boards` endpoint?
- Should `GET /api/boards` read static configuration, live board directories, or both?
- What is the intended response schema for `GET /api/latest`?
- Should `GET /api/latest` aggregate across boards, or remain board-scoped?
- Are post IDs globally unique across boards, or only unique per board?
- Should `GET /api/thread/{board}/{id}` wrap or redirect to the existing `res/{thread_id}.json` format?
- Should future endpoints live under `/api/`, or should existing 4chan-compatible paths remain the primary public API?
- Is there a public search requirement, or should search remain HTML/moderation-focused?
- Is `boards.json` desired for 4chan compatibility, or should `/api/boards` be the preferred endpoint?

## Pixmicat!-PIO / Konomi

- Does `mod_api.php` need to be created from scratch, restored from another environment, or designed as a new module?
- What Pixmicat routing hook should expose `/00/api/latest`, `/00/api/post/123`, and `/00/api/thread/123`?
- Which Pixmicat data source should the API use: PIO, generated files, or module helpers?
- What fields are safe to expose publicly?
- Should Pixmicat attempt 4chan compatibility, Bazukachan compatibility, or a Pixmicat-native schema?
- How should Pixmicat handle deleted posts, hidden posts, stopped threads, and admin-only metadata?
- What manual test board or fixture should be used before touching production files?
- For Thumbnail Hide Mode, should the requested new root-level `css/` and `assets/` directories be created per active board, or should assets be placed under an existing path such as `module/css/` or a shared common directory?
- Is `assets/00031-3572356942.png` already available outside `/var/www/konomi`, or should it be supplied/created before implementation?
- Should Thumbnail Hide Mode be rolled out to only `00`, `02`, and `64`, or also to inactive/stop/test Pixmicat board directories?
- After tpl edits, what exact Pixmicat rebuild/cache-clear step should be used to regenerate all affected pages?

## Process

- Should future implementation work happen in a staging copy before any production deployment?
- Should there be a formal API contract file, such as OpenAPI or JSON Schema, before implementation?

## Storage Migration

- Is `/mnt/debian3/virtuelles/archive/src` cold archive data, or do active generated pages still depend on local filesystem access?
- Should migrated media preserve same-origin URLs, or is a Cloudflare R2/CDN hostname acceptable?
- Is `/var/www/konomi/69_stop` publicly reachable or operationally inactive?
- Does `majeur-carousel` read from `/mnt/debian3`, write derived state elsewhere, or only consume public/generated endpoints?
- What backup target and retention policy should be used before any storage move?
- What nginx log retention policy is intended for `/var/log/nginx`?
- What is the monthly request volume for media URLs, especially `/virtuelles/src` and `/virtuelles/archive/src`, after Cloudflare cache hits are excluded?
- Is the local Debian 13 host intended only for backup, or should it become a production origin for archived media?
- What home-network uplink bandwidth, static IP/DDNS, tunnel, and power/UPS reliability are available for the local Debian 13 host?
- Should the home NAS be reached from the VPS by private tunnel, public HTTPS, or mounted filesystem?
- Should `/virtuelles/archive/src` remain same-origin behind VPS nginx, or may users be redirected to a separate home-host/archive hostname?
- Should old archived HTML files be mechanically rewritten to fix `player.php?v=/virtuelles/src/`, or should only future archive generation be fixed?
- Should `/srv/majeur/virtuelles/archive/thumb` stay on the VPS for faster page rendering, or be offloaded with original media later?
- What exact NAS destination path should store the rsync mirror?
- Should the rsync mirror preserve deleted source files as backup, or become an exact mirror with `--delete-delay`?
- What freshness target is required for the archive mirror: hourly, every 6 hours, daily, or manual?
- What sustained home uplink/downlink throughput should be assumed for bandwidth limiting and sync scheduling?
- What alerting mechanism should report stale or failed rsync mirror runs?
- What exact home NAS filesystem or mount is intended for this project, and how much free space is reserved for archive mirror, delete quarantine, and logs?
- Does the home ISP allow this use case, and are there monthly data caps or server-hosting restrictions?
- What real production request count and byte volume does `/virtuelles/archive/src/` receive after CDN/VPS cache effects?
- If R2 is used, should it be backup-only first, or should it become a public media origin after cache and request-cost testing?
- For nginx proxy/cache to a NAS origin, what cache size and cache retention policy should be reserved on the VPS?

## Konomi Homepage / Tomari Guruguru

- Is the target integration location the root homepage, the `/00` Pixmicat board homepage, or both?
- Should the public experience expose `guruguru.html`, `talk.html`, or both?
- Is microphone support required for the Konomi deployment?
- Should Tomari Guruguru be hosted same-origin under `2cha.org`, or loaded from upstream GitHub Pages?
- Are the bundled Tomari character/audio assets licensed for this deployment, or must they be replaced?
- What public path should be used for an independent static deployment?
- Do production web server headers include CSP or Permissions-Policy settings that affect iframe and microphone behavior?

## Site Mascot Character Assets

- Should the first site mascot be bust-up, half-body, or full-body?
- Should the first prototype target 25 directions or a reduced 9-direction set?
- Is blink required on the homepage prototype?
- Is talk/microphone mode required for the first release?
- Should production use WebP only, or keep PNG fallback slices?
- What official name should the site mascot use?
- What visual style should be canonical for Zawarudo Board / 2cha?

Resolved:

- The handoff package is now the primary source of truth for AI-agent and human maintainer work.
