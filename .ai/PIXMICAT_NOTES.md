# Pixmicat Notes

## Identity

- Project line: Pixmicat!-PIO / Konomi
- Local path: `/var/www/konomi/00`
- Planned API module path: `/var/www/konomi/00/module/mod_api.php`

This is not the Bazukachan line.

## Current Observation

Observed Pixmicat directories:

- `lib/`
- `module/`
- `src/`
- `thumb/`
- `cache/`

## Thread Merge Production Readiness

Thread Merge for `/var/www/konomi/00` is production-ready for controlled deployment after Deployment Gate Review.

Key handoff:

- `threadmerge/THREADMERGE_PRODUCTION_HANDOFF.md`
- PIO prepare script: `/home/linne056/codex-test/staging/threadmerge-phase1c/prepare_phase1c_sudo.sh`
- Module deploy script: `/home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh`
- Staged module: `/home/linne056/codex-test/staging/threadmerge-phase1c/work/module/mod_threadmerge.php`

Current scope remains `/00` only. Do not deploy to `/02` or `/64` without a separate phase.

Observed module examples:

- `mod_ajax.php`
- `mod_catalog.php`
- `mod_threadlist.php`
- `mod_recaptcha_v2.php`
- `mod_recaptcha_v3.php`

In this read-only observation, `/var/www/konomi/00/module/mod_api.php` was not present.

## Planned API Direction

Previously planned Pixmicat endpoints:

- `/00/api/latest`
- `/00/api/post/123`
- `/00/api/thread/123`

These endpoints belong to Pixmicat and should not be treated as Bazukachan routes.

## Required Audit Before Implementation

Before implementing anything, audit:

- Pixmicat module loading rules.
- How modules register hooks or routes.
- How posts and threads are read from PIO.
- How generated HTML pages map to internal post records.
- How file and thumbnail URLs are formed.
- What metadata must remain private.
- How JSON output should be encoded.
- How errors should be returned.

## Design Warning

Do not copy Bazukachan `inc/api.php` behavior into Pixmicat blindly.

Pixmicat may use different data structures, security assumptions, routing paths, and module lifecycle behavior. Any compatibility target must be explicitly chosen after the audit.

## Thumbnail Hide Mode Front-End Plan

Planning document: `THUMBNAIL_HIDE_MODE_PLAN.md`.

Implementation status: implemented on active production boards `00`, `02`, and `64` as of the 2026-06-18 read-only alignment check.

Current deployed Thumbnail Hide Mode baseline:

- All three active boards load `css/thumbnail-hide-mode.css?t=thumbnail-mode-menu-20260618`.
- All three active boards load `js/thumbnail-hide-mode.js?t=thumbnail-mode-menu-20260618`.
- Generated `index.htm` and `1.htm` through `10.htm` were verified locally on all three active boards.
- Runtime placeholder selection uses portrait, landscape, and square WebP placeholders based on displayed thumbnail aspect ratio.
- The top-row `隱圖` control opens a floating menu with `關閉`, `看板娘`, and `模糊`.
- `看板娘` uses placeholder replacement; `模糊` uses CSS blur on original thumbnails.
- Remaining work is browser interaction testing, not basic deployment.

Relevant observations:

- `inc_pixmicat.tpl` loads `js/script_optimized_with_zh_comments.js` in `JSHEADER`.
- Generated pages use `.file-thumb img` with inline `style="width: ...; height: ...;"`.
- AJAX thread expansion inserts HTML and calls existing post-load handlers.
- The recommended implementation is a standalone `js/thumbnail-hide-mode.js` plus `css/thumbnail-hide-mode.css`, not a merge into `script_optimized_with_zh_comments.js`.
- The recommended AutoPager/AJAX strategy is a `MutationObserver` watching `#threads` or `document.body`.
- Runtime placeholder path should be `assets/thumbnail-hidden-placeholder.webp`, generated from source image `assets/00031-3572356942.png`.
