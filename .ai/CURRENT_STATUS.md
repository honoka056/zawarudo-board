---
Charter: v1.1
Slot: CURRENT_STATUS (Charter §6)
Phase: governance bootstrap (post GOV-GIT-06 gate, post GOV-INIT-01)
Gate: GOV-GIT-07A pending reviewer merge; then GOV-GIT-07B
LastVerifiedCommit: 9355813e6909bb46eefff8d7cfb4d07c84b5e69f
LastVerifiedBy: reviewer session 2026-07-06
LastVerifiedAt: 2026-07-06
---

# Current Status

## §6 Snapshot (2026-07-06)

- **Phase**: Governance bootstrap. Charter v1.1 in force after GOV-INIT-01.
- **Gate**: GOV-GIT-07A pending reviewer merge; then GOV-GIT-07B (NAS +
  VPS pull verification).
- **Repository baseline before this patch**: `origin/main` = `5b51b66`.
- **Preservation refs**: `origin/vps/master` (`312541d`),
  `origin/vps/wip` (`5afc29b`); integration record
  `origin/integrate-vps` (`5b51b66`).
- **Fast Path status for the next session on this workstation**: eligible
  after merge and clean pull (see Charter §6.1).
- **Next recommended action**: after merge, open GOV-GIT-07B for NAS + VPS
  sync verification.

Governance reads that answer "where are we right now" should treat the
§6 Snapshot as authoritative and the material below as preserved legacy
context. Any change to `LastVerifiedCommit` above must be paired with a
reviewer gate decision recorded in `DECISIONS.md`.

## Overall Status

This handoff package has been created in English under:

`~/codex-test/projects/zawarudo-board/.ai/`

The package is documentation-only. No production code was changed.

The handoff package now includes a mandatory Project Governance Policy in `PROJECT_OVERVIEW.md` and `DECISIONS.md`. The handoff package is the primary source of truth for future project work.

The governance policy now includes a Change Control Policy: architectural decisions require `DECISIONS.md`, implementation completion requires `SESSION_LOG.md`, and future work items require `NEXT_ACTIONS.md`.

## Country Flag Migration

First-stage migration away from the old `emoji-replace` architecture has been deployed to production on the active Pixmicat boards.

Staged target behavior:

- New Pixmicat posts should render country flags directly as structured elements such as:
  - `<span class="country-flag country-tw" title="TW" aria-label="TW"></span>`
- Raw flag emoji should no longer be written for new posts.
- The compatibility `flags.js` should only scan `.now` blocks and only convert legacy `🇹🇼`, `🇯🇵`, and `🇲🇴` emoji to `.country-flag` spans.
- The old full-page emoji replacement scan and `.emoji-replace` output are removed from the staged JavaScript.
- Country Flag PNG Migration Phase A is completed and accepted. The 13 common `.country-flag.country-*` classes use existing individual PNG files under `/var/www/konomi/flags/`, while all other `.country-flag` classes and legacy `.flag.flag-*` classes still use the existing `flags.png` sprite. No new flag assets were added.
- Existing qlink spacing is preserved.

Prepared/deployed locations:

- Backups: `projects/zawarudo-board/backups/country-flag-migration-20260618/`
- Staging: `projects/zawarudo-board/staging/country-flag-migration-20260618/`
- Deployment helper: `projects/zawarudo-board/staging/country-flag-migration-20260618/deploy_country_flags.sh`

Validation already performed on staged files:

- `php -l` passed for all three staged `pixmicat.php` files.
- `node --check` passed for all three staged `flags.js` files.
- Staged templates and current generated pages for `00`, `02`, and `64` contain the expected country flag CSS and compatibility JS load tags.

Production status:

- The user ran the prepared deployment helper with sudo.
- Production files now match the staged country flag migration by SHA-256 for the three active-board `pixmicat.php` files, the three active-board `js/flags.js` files, and `/var/www/konomi/flags/flags.css`.
- Production `pixmicat.php` now uses `render_country_flag()` and outputs `.country-flag country-*` markup for valid country codes.
- Production `flags.js` no longer contains the old `emoji-replace`, Noto Color Emoji import, or full-page `querySelectorAll('*')` scan.
- Current generated pages `index.htm` and `1.htm` through `10.htm` on `00`, `02`, and `64` include the new country flag CSS load and the scoped compatibility JS load.
- Production syntax checks passed for all three `pixmicat.php` files and all three `flags.js` files.
- Phase A backups: `projects/zawarudo-board/backups/country-flag-png-phase-a-20260618/`
- Phase A staging: `projects/zawarudo-board/staging/country-flag-png-phase-a-20260618/`
- Phase A changed only `/var/www/konomi/flags/flags.css` and active-board `inc_pixmicat.tpl` cache-busts.
- Phase A did not modify `pixmicat.php`, `flags.js`, server output logic, main JS, or thread cache.
- `mode=remake` was run for `00`, `02`, and `64`; current `index.htm` and `1.htm` through `10.htm` now load `/flags/flags.css?t=country-flag-png-phase-a-20260618`.
- User acceptance confirmed:
  - 13-country PNG display works.
  - Non-13 countries still display through the sprite fallback.
  - `qlink`, AJAX, and `initPost()` work normally.
  - No new frontend errors were observed.

Current country flag architecture:

- HTML: new posts keep the structured span form, e.g. `<span class="country-flag country-tw" title="TW" aria-label="TW"></span>`, appended inside `.now` after the post ID.
- CSS: `/var/www/konomi/flags/flags.css` is hybrid. The 13 accepted common countries (`tw`, `mo`, `jp`, `hk`, `au`, `it`, `us`, `lb`, `fr`, `gr`, `gb`, `kr`, `be`) use individual PNG backgrounds. The remaining `.country-flag.country-*` classes retain `flags.png` sprite backgrounds and positions. Legacy `.flag.flag-*` rules remain sprite-based.
- JS: `flags.js` remains a scoped compatibility layer for legacy `.now` emoji `🇹🇼`, `🇯🇵`, and `🇲🇴`; main JS `initPost()` remains DOM-aware and preserves `.country-flag` nodes.
- Assets: individual PNG and `flags.png` intentionally coexist during Phase A. The server still outputs all valid two-letter country codes as `.country-flag country-*`.

Phase B design draft, not implemented:

- Add a server-side supported-country whitelist, initially based on observed common countries.
- For whitelisted country codes, keep outputting `.country-flag country-{code}`.
- For valid but unsupported two-letter country codes, output visible text with `.country-code`, e.g. `<span class="country-code" title="CA" aria-label="CA">CA</span>`.
- For invalid, empty, or failed GeoIP lookup values, continue outputting unknown fallback such as `<span class="country-code" title="Unknown country">??</span>`.
- Shrink CSS only after server fallback is deployed and generated/thread cache strategy is settled.
- Run `mode=remake` for `00`, `02`, and `64` when Phase B changes server output or template cache-busts.
- Rebuild or clear thread cache for Phase B if cached thread HTML contains non-whitelisted empty `.country-flag` spans, because CSS cannot show text for an empty span.
- Main risks: stale thread cache, accidentally blanking non-whitelisted countries, old generated pages loading old CSS, and regression in legacy emoji compatibility.

## Zawarudo Board / Bazukachan

Observed path:

`/srv/majeur`

Current known state:

- The path is readable.
- It is not currently a Git repository in this deployment location.
- It contains Tinyboard/Bazukachan-style PHP files and generated board JSON files.
- `/srv/majeur/inc/api.php` exists and describes a JSON API compatible with the 4chan API.
- `/srv/majeur/inc/route.php` includes routes for board page JSON, `threads.json`, and `catalog.json`.
- `/srv/majeur/post.php` has partial `json_response` support for posting flows.

Known API findings:

- `catalog.json` exists.
- `threads.json` exists.
- `res/{thread_id}.json` exists.
- Board page JSON exists, routed as `/%b/%d.json`.
- `post.php` supports `json_response` partially.
- No confirmed standalone `post/{id}` endpoint.
- No confirmed public search JSON API.
- No confirmed `boards.json` implementation.

### Git Migration Planning

Planning document:

`GIT_MIGRATION_PLAN.md`

Current status:

- A planning-only clean source repository plan has been drafted for `zawarudo-bazukachan`.
- The plan explicitly keeps `/srv/majeur` as production runtime and does not initialize Git there.
- 2026-06-20 local tooling readiness check was added to `GIT_MIGRATION_PLAN.md`.
- Current host has `git 2.47.3`, Debian-packaged `gh 2.46.0-3`, OpenSSH client, and usable `ssh-agent` outside the Codex sandbox.
- `~/.ssh` contains existing key pairs named `debian9_migration` and `konomi_sftp`.
- Debian 13 recommendation: keep existing Git for local inventory/baseline work, but replace or upgrade `gh` through the official `cli.github.com` apt repository before GitHub authentication, remote repository creation, pull request work, or GitHub Actions checks.
- The intended first step is a read-only source-boundary inventory before creating any repository.
- The future source repository should include application source, templates, public static source assets, durable docs, and sanitized example config only.
- Generated board output, generated JSON, cache, logs, sessions, uploads, thumbnails, archive media, backups, database dumps, and secrets must be excluded.
- The proposed first repository preparation sequence is:
  - classify production paths into source/docs/example-config/runtime/private groups;
  - produce a read-only inventory artifact in the handoff package;
  - create a temporary local staging copy;
  - add `.gitignore` before `git init`;
  - run secret/file inventory checks;
  - only then create the first baseline commit.
- Proposed docs for the future repo include source boundary, configuration, deployment, API, routing, archive media, maintenance, security, fork workflow, and patch series documentation.
- The first patch series should be documentation/import/check-harness focused before any behavior changes.
- The first behavior patch candidate after baseline work is the already documented archive video player path fix, only if still approved and staging-validated.

## Pixmicat!-PIO / Konomi

Observed path:

`/var/www/konomi/00`

Current known state:

- The path is readable.
- It contains Pixmicat-style directories including `lib/`, `module/`, `src/`, `thumb/`, and `cache/`.
- The module directory contains modules such as `mod_ajax.php`, `mod_catalog.php`, and `mod_threadlist.php`.
- The planned API module path is `/var/www/konomi/00/module/mod_api.php`.
- In this read-only observation, `mod_api.php` was not present.

Pixmicat still needs a separate read-only audit before any API implementation.

### Pixmicat Naming and Module Focus Update

Current working preference:

- The `konomi` project name is being retired for future maintained work.
- `/var/www/konomi/00` should be treated as the current legacy production Pixmicat deployment path until any production path migration is explicitly planned and approved.
- `/var/www/2cha-core/core/module/` is an incomplete integration direction and is currently on hold.
- The 2cha-core module integration remains a possible future direction, but it is not the active target for the immediate Markdown module work.

Current active module focus:

- Active production-side module under review: `/var/www/konomi/00/module/mod_markdown_simplified.php`.
- Current active production boards for this Markdown work are `00`, `02`, and `64`.
- The Markdown module and CSS are currently content-identical across `00`, `02`, and `64`, so Markdown fixes should be applied to all three active board directories together.
- `/var/www/konomi/01/config.php` also lists `mod_markdown_simplified`, but `01` is not part of the current active-board target set unless explicitly reactivated.
- The module currently supports four simplified Markdown syntaxes:
  - `~~text~~` for strikethrough.
  - `==text==` for hidden/highlight spoiler-style text.
  - `**text**` for bold.
  - `_text_` for italic.
- 2026-06-18 verification found the active boards `00`, `02`, and `64` are aligned to Markdown module `VERSION = 1.6.0-palette`.
- The active Markdown module now also supports `[small]...[/small]`, `[large]...[/large]`, and color tags `[c1]...[/c1]` through `[c12]...[/c12]`.
- Legacy color aliases remain accepted: `[red]`, `[blue]`, `[green]`, and `[gray]`; additional aliases `[white]`, `[brown]`, and `[black]` are also supported.
- The color-help popup now uses mobile fixed centered positioning to avoid drifting off-screen.
- All three active-board Markdown PHP files share SHA-256 `adf9abc68a34c71a3fd0a632834bdc38b2dc9d0266e7c22e6755e1f844569222`.
- All three active-board Markdown CSS files share SHA-256 `b9f8f7ade22e2ab2badb1b2182ec30854218f6575b4db4efee1fb731b497f247`.
- `php -l` passed for all three active-board `module/mod_markdown_simplified.php` files during the 2026-06-18 verification.
- The current `/var/www/konomi/00` implementation uses soft conversion by default, so stored post content is not rewritten.
- Any optimization should be scoped to the production Pixmicat module first; do not use the incomplete 2cha-core copy as the active implementation target.

### Thumbnail Hide Mode Planning

First-phase planning for a Pixmicat/Konomi front-end Thumbnail Hide Mode has been recorded in `THUMBNAIL_HIDE_MODE_PLAN.md`.

Current implementation status:

- `/var/www/konomi/00` production files have been deployed by user-run sudo script.
- The deployment created `/var/www/konomi/00/inc_pixmicat.tpl.bak-thumbnail-hide-20260617-202503`.
- The deployed `inc_pixmicat.tpl` contains the CSS/JS load tags for Thumbnail Hide Mode.
- Deployed JS, CSS, and WebP files match the staging copies.
- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` now contain the new `thumbnail-hide-mode` CSS/JS load tags.
- Public checks against `https://2cha.org/00/` and the three new resources returned the expected results: page HTML contains the load tags, JS/CSS/WebP resources return HTTP 200.
- Follow-up change integrated the old "move to bottom" and "back to top" buttons into the same fixed lower-right Thumbnail Hide Mode control group in `/var/www/konomi/00/js/thumbnail-hide-mode.js` and `/var/www/konomi/00/css/thumbnail-hide-mode.css`.
- `/var/www/konomi/00/inc_pixmicat.tpl` no longer contains the old inline `scrollToBottom` and `back-to-top` controls, and now uses cache-bust query `thumbnail-controls-20260617`.
- Historical `/00` generated-page refresh issue was resolved before the 2026-06-18 verification; generated pages checked on active boards now reference v3 load tags.
- The target is a front-end-only feature that replaces `.file-thumb img` thumbnail `src` values with aspect-ratio-appropriate WebP placeholders while preserving existing thumbnail dimensions, classes, style, and parent original-file links.
- The requested standalone files are `js/thumbnail-hide-mode.js` and `css/thumbnail-hide-mode.css`.
- The runtime placeholder was changed per follow-up requirement to `assets/thumbnail-hidden-placeholder.webp`, generated from `~/codex-test/assets/00031-3572356942.png`.
- Generated placeholder details: source `1024 x 1536` PNG; final `250 x 250` WebP; final size `8,288` bytes.
- The active production boards under consideration are `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64`.
- Historical note: `/var/www/konomi/00/css` and `/var/www/konomi/00/assets` were not present during the first read-only observation; these directories now exist on active boards after Thumbnail Hide Mode deployment.
- The `inc_pixmicat.tpl` files differ across `00`, `02`, and `64`, so implementation must be applied and reviewed per board.
- 2026-06-18 read-only verification found active boards `00`, `02`, and `64` are aligned to Thumbnail Hide Mode v3.
- The deployed JS and CSS on all three active boards match `projects/zawarudo-board/staging/thumbnail-hide-v3-00-02-64/shared/` by SHA-256.
- The deployed v3 placeholder/source assets on all three active boards match staging:
  - `thumbnail-hide-portrait.webp`
  - `thumbnail-hide-landscape.webp`
  - `thumbnail-hide-square.webp`
  - `00031-3572356942.png`
  - `00057-3572356949.png`
  - `00065-3572356947.png`
- `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64` templates and generated `index.htm` plus `1.htm` through `10.htm` all reference `thumbnail-hide-v3-20260617`.
- The generated pages checked on all three active boards no longer contain the old inline scroll controls or the old v1 `thumbnail-hidden-placeholder.webp` runtime reference.
- `node --check` passed for all three deployed `js/thumbnail-hide-mode.js` files during the 2026-06-18 verification.
- Later on 2026-06-18, all active boards `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64` were aligned to the Thumbnail Mode Menu behavior.
- The fixed toolbar is icon-based: `↑` / `↻` / `↓`.
- The top-row `隱圖` control now opens a menu with `關閉`, `看板娘`, and `模糊`.
- Later on 2026-06-18, all active boards `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64` were updated with a Thumbnail Mode Menu `黑圖` option.
- The top-row `隱圖` control now opens a menu with `關閉`, `看板娘`, `模糊`, and `黑圖`.
- Thumbnail Hide Mode storage now supports `thumbnailHideMode = off | placeholder | blur | black`, while treating old stored `true` as `placeholder`.
- `黑圖` keeps the original thumbnail `src` in place and applies the CSS class `thumbnail-hide-mode-black`.
- All active boards now use CSS/JS cache-bust query `black-thumbnail-20260618`.
- Backups for this change are in `projects/zawarudo-board/backups/thumbnail-black-mode-20260618/`.
- All active-board Thumbnail Hide Mode JS files share SHA-256 `3ecf1c0c0666740776334a8b13ab9987297ccd720345b338bb4bef143c61fb44`.
- All active-board Thumbnail Hide Mode CSS files share SHA-256 `5a4173aa64c89a1604677f625f3a21cd0c58d3da9e73087d97dc99dd61250cc4`.
- Later on 2026-06-18, the `隱圖` menu layout was changed from horizontal to vertical downward expansion.
- All active boards now use CSS/JS cache-bust query `thumbnail-menu-vertical-20260618`.
- Backups for the vertical menu change are in `projects/zawarudo-board/backups/thumbnail-menu-vertical-20260618/`.
- All active-board Thumbnail Hide Mode CSS files now share SHA-256 `8199bd05673e35fce6037b8153ce290227286ae18dda9c2e3ac1753712e35b36`.
- Later on 2026-06-18, the `隱圖` control was moved from the top links row into the fixed lower-right toolbar.
- The fixed toolbar order is now `↑`, `↻`, `隱圖`, `↓`.
- The top links row no longer renders `[隱圖]`; the toolbar button uses the same `thumbnail-hide-mode-link` ID at runtime.
- The mode menu is positioned from the toolbar button and clamps inside the viewport, opening upward when there is not enough space below the button.
- All active boards now use CSS/JS cache-bust query `thumbnail-toolbar-hide-20260618`.
- Backups for the toolbar hide-button change are in `projects/zawarudo-board/backups/thumbnail-toolbar-hide-20260618/`.
- All active-board Thumbnail Hide Mode JS files now share SHA-256 `656650959c4b55893a0ebad6ae9ce591183e1f750bde0f70320d3c91c5eee4d2`.
- Later on 2026-06-18, the fixed lower-right toolbar was reduced to three buttons by removing the refresh button.
- The fixed toolbar order is now `↑`, `隱圖`, `↓`.
- The `重新整理` link was restored to the top links row as `[<a href="index.htm?">重新整理</a>]`.
- All active boards now use CSS/JS cache-bust query `thumbnail-toolbar-three-20260618`.
- Backups for the three-button toolbar change are in `projects/zawarudo-board/backups/thumbnail-toolbar-three-20260618/`.
- All active-board Thumbnail Hide Mode JS files now share SHA-256 `ec8cf362322729220016695c41df26ada5585a5a2fbe22dd1b1ebfd42c29f777`.
- Later on 2026-06-18, the active board templates were updated to add a literal space between `<span class="now">{$NOW}</span>` and `<span class="qlink" data-no="{$NO}">{$QUOTEBTN}</span>` in both `THREAD` and `REPLY` blocks.
- This qlink spacing fix was applied to `/var/www/konomi/00/inc_pixmicat.tpl`, `/var/www/konomi/02/inc_pixmicat.tpl`, and `/var/www/konomi/64/inc_pixmicat.tpl`.
- Backups for the qlink spacing template change are in `projects/zawarudo-board/backups/qlink-now-spacing-20260618/`.
- Existing generated pages such as `index.htm` and numbered board pages need regeneration or a separate generated-page sync before the spacing change appears in already-written static HTML.

## Konomi Homepage / Tomari Guruguru Integration

Read-only analysis has been recorded in `KONOMI_HOMEPAGE_TOMARI_GURUGURU_ANALYSIS.md`.

Observed homepage structure:

- Root homepage entry: `/var/www/konomi/index.html`.
- Root homepage uses frames: `menu.html` and `mainmenu.htm`.
- Mobile/simple homepage variant: `/var/www/konomi/index2.html`.
- Non-frame homepage variant observed: `/var/www/konomi/index3.html`.
- Pixmicat `/00` board generated homepage: `/var/www/konomi/00/index.htm`.
- Pixmicat `/00` template: `/var/www/konomi/00/inc_pixmicat.tpl`.

Integration assessment:

- Direct React embedding into the existing homepage or Pixmicat generated pages is high risk because of global CSS, legacy frames, jQuery, and existing Pixmicat scripts.
- The preferred integration direction is an independent same-origin static subdirectory, with iframe embedding as the safest homepage embedding method if embedded display is required.
- The upstream Tomari Guruguru app uses React 18 and Vite 8 for build, but the built output should be deployable as static assets.
- Upstream bundled character/audio assets have separate restrictions and require rights review or replacement before public Konomi/2cha deployment.

## Site Mascot Character Requirements

Character replacement requirements for Tomari-style integration have been recorded in `TOMARI_CHARACTER_REQUIREMENTS.md`.

Key conclusions:

- Future work must not use the original Tomari character/audio assets.
- Full upstream-compatible talk mode requires six `4500 x 4500` transparent PNG source sheets: `A` through `F`.
- Each source sheet is a `5 x 5` direction grid with nominal `900 x 900` cells.
- Full output is `150` slices: `6` states x `25` directions.
- Runtime slices use paths like `slices2/A/r2c2.webp`.
- Minimum homepage guruguru with blink can start with `A` and `D` only, for `50` slices.
- A no-blink prototype can start with `A` only, for `25` slices, if code/config is adjusted.
- A reduced `3 x 3` direction prototype is feasible but requires code/config changes and gives less smooth tracking.
- Recommended local asset workspace: `~/codex-test/projects/zawarudo-board/assets/character/site-mascot/`.

## Storage Migration Audit

Read-only storage audit has been recorded in `STORAGE_MIGRATION_AUDIT.md`.

Key findings:

- `/dev/sda` mounted on `/` is `25G` with `20G` used and `3.8G` available.
- `/dev/sdc` mounted on `/mnt/debian3` is `79G` with `62G` used and `13G` available.
- Root filesystem usage is led by `/var` (`6.6G`), `/srv` (`4.2G`), `/usr` (`3.3G`), and `/home` (`2.0G`).
- `/var/log/nginx` is a major root-filesystem consumer at about `2.2G`.
- `/mnt/debian3` is mostly uploaded/static media: `/mnt/debian3/virtuelles` (`58G`) and `/mnt/debian3/konomi` (`3.9G`).
- `/srv/majeur/virtuelles/src` and `/srv/majeur/virtuelles/archive/src` are symlinks into `/mnt/debian3`.
- `/var/www/konomi/69_stop/src` is a symlink into `/mnt/debian3/konomi/69/src`.
- No database files, backup archives, logs, Docker volumes, or temporary/cache files were identified on `/mnt/debian3` in the non-Docker scan.
- Docker checks were skipped by user instruction.

## Archive NAS Migration Assessment

Read-only archive migration assessment has been recorded in `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`.

Key findings:

- `/srv/majeur/virtuelles/archive/src` is a symlink to `/mnt/debian3/virtuelles/archive/src`.
- Archive original media is about `40G`; archive HTML/JSON and thumbnails remain on the root filesystem at about `2.2G` total.
- `Archive::archiveThread()` copies live thread HTML/JSON and media into archive paths, then rewrites normal `href`/`src` links by string replacement.
- Existing archive video player links are not fully rewritten: `197` archived HTML files still contain `player.php?v=/virtuelles/src/`, while none contain `player.php?v=/virtuelles/archive/src/`.
- Best first home-NAS use is one-way `rsync` backup/mirror, followed by a VPS nginx proxy/cache prototype for `/virtuelles/archive/src/`.
- Direct public redirect to the home NAS is higher risk than same-origin nginx proxy/cache.

## Archive Rsync Mirror Plan

Read-only rsync mirror implementation plan has been recorded in `ARCHIVE_RSYNC_MIRROR_PLAN.md`.

Current source baseline for `/mnt/debian3/virtuelles/archive/src`:

- Logical bytes: `42,760,238,655`.
- Logical size: `39.824 GiB`.
- File count: `58,545`.
- Average file size: about `713 KiB`.
- Last 30 days by mtime: `484` files, `0.739 GiB`.
- Last 90 days by mtime: `1,373` files, `1.341 GiB`.

Plan recommendation:

- Use the home Debian 13 NAS as a mirror/backup first.
- Prefer NAS pull from VPS over SSH with `rsync`.
- Use systemd timer over cron for logging and missed-run handling.
- Start without `--delete`, then decide exact mirror deletion policy later.
- Do not use the NAS mirror for production serving until a separate nginx proxy/cache plan is approved and tested.

## NAS Infrastructure Assessment

Read-only NAS infrastructure assessment has been recorded in `NAS_INFRASTRUCTURE_ASSESSMENT.md`.

Current-session limitation:

- `/srv/majeur`, `/mnt/debian3`, and the previous production nginx site files were not exposed in the current sandbox view, so fresh production-path measurements could not be repeated.
- The assessment uses the existing 2026-06-16 recorded audit values as source-of-truth evidence.

Key conclusions:

- The home NAS is highly suitable as a first-phase archive mirror/backup target for `/mnt/debian3/virtuelles/archive/src`.
- The NAS is only conditionally suitable as a production archive origin after mirror validation, home-network checks, nginx proxy/cache testing, and rollback planning.
- A VPS nginx proxy/cache path is preferable to direct public redirects to a home-host URL if the NAS is used for serving.
- Cloudflare R2 is a strong sync/offsite-storage candidate for archive media, but production serving requires request-volume and cache-hit measurement.
- Recommended NAS capacity reservation is `80-100 GiB` for archive mirror use, with `150 GiB+` preferable if adding delete quarantine, cache staging, or future media trees.
- Initial archive mirror transfer is about `39.824 GiB` / `42.76 GB`; recent incremental growth was about `0.739 GiB` over 30 days.

## Archive Storage Architecture Review

Read-only architecture review has been recorded in `ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`.

Key conclusions:

- NAS rsync mirror-only is technically feasible and low risk, but does not reduce Linode cost by itself.
- NAS as archive origin through VPS nginx proxy/cache is feasible later, but conditional on home-network reliability, cache/Range testing, monitoring, and rollback.
- Cloudflare R2 is a strong archive sync/offsite-storage candidate; production serving depends on measured request volume and CDN cache-hit behavior.
- NAS + R2 hybrid is the preferred strategic direction: NAS for recovery, R2 as offsite/object storage, then measured production serving cutover.
- The recommended immediate next task is a NAS pull rsync mirror dry-run and initial sync without `--delete`, followed by manifest and sample-checksum validation.
- Production nginx, archive PHP, symlinks, and Linode volume deletion/shrink should not be changed yet.

## Archive Video Player Path Review

Read-only archive video player path review has been recorded in `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`.

Key findings:

- Archived HTML is generated by copying existing live thread HTML from `res/`, then applying archive rewrites in `Archive::archiveThread()`.
- `Archive::archiveThread()` rewrites `src="/{board}/...` and `href="/{board}/...`, but does not rewrite media paths embedded inside `player.php?v=...` query parameters.
- `player.php` simply reads `$_GET['v']` and emits it as the `<video src>`, so it has no archive context.
- Current observed counts remain `197` archived HTML files with `player.php?v=/virtuelles/src/` and `0` with `player.php?v=/virtuelles/archive/src/`.
- Minimal future fix should be a targeted `player.php?v=/{board}/src/` to `player.php?v=/{board}/archive/src/` rewrite inside `Archive::archiveThread()`, not a first-pass change to `player.php`.
- Existing archive HTML should be batch-repaired eventually, but only after backup and staging validation.

## Permission Notes

Recent storage audit permission limits:

- `/mnt/debian3/lost+found`, `/opt/majeur-carousel`, `/var/lib/docker`, `/var/lib/containerd`, selected system-private directories, and selected MariaDB data directories were not readable by the audit user.
- `systemctl list-units` could not connect to the system bus in the sandbox.
- `sudo -n` required a password.

## Catalog Mode Phase 1 Design Status

Read-only Catalog Mode investigation has been recorded in `CATALOG_MODE_PHASE1_DESIGN.md`.

Current observed Pixmicat state:

- `/var/www/konomi/00/module/mod_catalog.php`, `/var/www/konomi/02/module/mod_catalog.php`, and `/var/www/konomi/64/module/mod_catalog.php` are byte-identical legacy catalog modules.
- `/00` and `/02` currently load `mod_catalog`; `/64` has the file but does not load the module in `config.php`.
- The existing catalog module is an independent Pixmicat `ModulePage`, not generated static `catalog.htm`.
- Current catalog output uses `div.list > a > img` and does not use the normal `.file-thumb img` thumbnail contract.
- Thumbnail Hide Mode currently targets `.file-thumb img`, so it does not automatically affect existing catalog thumbnails.

Design conclusion:

- Phase 1 should modernize `mod_catalog` markup to a scoped catalog grid while preserving the existing module route.
- Catalog thumbnail markup should use `.file-thumb img` so Thumbnail Hide Mode compatibility comes from shared markup.
- Avoid widening Thumbnail Hide Mode selectors to arbitrary catalog images.
- If a future implementation adds a template CSS link, run `mode=remake`; thread cache rebuild is not expected.

## Pixmicat Frontend SAGE UI Removal

The visible frontend SAGE checkbox has been removed from the three active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files changed:

- `lib/lib_common.php`
- `inc_pixmicat.tpl`

Current behavior:

- Autosage / bump behavior remains controlled by the Thread Ordering Rework Phase 2 backend logic.
- User-submitted `sage` from the former checkbox is no longer exposed in the posting form.
- The anti-spam honeypot field is intentionally preserved:
  - `<input type="text" class="hide" name="email" value="foo@foo.bar" />`
- The randomized real e-mail/SAGE field name `FT_EMAIL` (`ObHGyhdTR`) is no longer emitted by the frontend checkbox.
- No database schema change or old-post migration was required.

Static pages were regenerated with `mode=remake` for `00`, `02`, and `64`.

Validation performed:

- `php -l` passed for all three active-board `lib/lib_common.php` files.
- `index.htm` and `1.htm` on all three boards no longer contain `femail`, visible `SAGE`, or `name="ObHGyhdTR"`.
- `index.htm` and `1.htm` on all three boards still contain the `name="email" value="foo@foo.bar"` honeypot.

Operational note:

- Running `mode=remake` from CLI on `00` and `64` emitted existing `error.log` permission warnings from `lib/lib_simplelogger.php`; static page regeneration still completed successfully.
