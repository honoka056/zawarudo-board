# Session Log

## 2026-07-04 NAS-S01 Archive Serving Cutover Preparation

Authorization:

```text
START NAS-S01 Archive Serving Cutover
```

Read/audited:

```text
/etc/nginx/sites-available/majeur.zawarudo.org
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/
/etc/nginx/snippets/cloudflare-only.conf
/srv/majeur/virtuelles/archive/src
/mnt/debian3/virtuelles/archive/src
NAS HTTP origin at http://100.64.141.13:8080
```

Observed current serving config:

```text
location ^~ /virtuelles/archive/src/ {
    try_files $uri @archive_nas;
}

location @archive_nas {
    proxy_pass http://100.64.141.13:8080;
    proxy_set_header Range $http_range;
    proxy_set_header If-Range $http_if_range;
    add_header X-Archive-Origin nas always;
}
```

Pre-install checks:

```text
NAS image origin direct: 200 OK
NAS MP4 Range direct: 206 Partial Content
NAS missing direct: 404 Not Found
/srv/majeur/virtuelles/archive/src: ordinary directory, 218 files
/mnt/debian3/virtuelles/archive/src: ordinary directory, 58393 files
```

Prepared one-line nginx change:

```diff
-        try_files $uri @archive_nas;
+        try_files /__nas_s01_force_archive_nas_origin_20260704__ @archive_nas;
```

Prepared artifacts:

```text
staging/nas-s01-20260704/majeur.zawarudo.org.before
staging/nas-s01-20260704/majeur.zawarudo.org.after
staging/nas-s01-20260704/install-nas-s01-cutover.sh
staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
staging/nas-s01-20260704/verify-nas-s01-cutover.sh
.ai/NAS_S01_ARCHIVE_SERVING_CUTOVER_20260704.md
```

Manual install command:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/install-nas-s01-cutover.sh
```

Manual verification command:

```bash
bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/verify-nas-s01-cutover.sh
```

Manual rollback command:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
```

Root blocker:

```text
sudo -n /usr/sbin/nginx -t: sudo: a password is required
sudo /usr/sbin/nginx -t: sudo requires a terminal/password
```

Status:

```text
NAS-S01 prepared but not installed by Codex.
Current Active Patch: NAS-S01 manual install pending.
Linode volume removal remains NOT GRANTED.
```

## 2026-07-04 NAS-M01 Archive Media Backfill To NAS

Authorization:

```text
START NAS-M01 Archive Media Backfill To NAS
```

Read first:

```text
.ai/DECISIONS.md
.ai/NEXT_ACTIONS.md
.ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md
.ai/ARCHIVE_RSYNC_MIRROR_PLAN.md
.ai/ARCHIVE_NAS_MIGRATION_ASSESSMENT.md
.ai/NAS_INFRASTRUCTURE_ASSESSMENT.md
.ai/phase3c1a-sync-20260702/dry-run-evidence.md
```

Audit summary:

```text
Active target: Bazukachan
Production code/config change authorization: not granted
/srv/majeur/virtuelles/archive/src: ordinary directory, not symlink
/srv/majeur/virtuelles/archive/src file count: 218
/srv/majeur/virtuelles/archive/src apparent du: 120M
/mnt/debian3/virtuelles/archive/src apparent du: 40G
NAS destination pre-sync file count: 58593
NAS destination free space: 106G
```

Action performed:

```text
rsync from /srv/majeur/virtuelles/archive/src/ to
linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Safety controls:

```text
--ignore-existing used
--delete absent
--omit-dir-times used
source and destination trailing slashes verified
dry-run before real sync
post-sync dry-run after real sync
SHA256 comparison for all 218 source files
```

Result:

```text
dry-run before sync: 218 new-file candidates, all <f+++++++++
real rsync exit code: 0
real rsync transferred: 218 files / 124,526,215 bytes
post-sync dry-run: empty
NAS destination file count: 58811
source file count retained: 218
SHA256 diff exit: 0 for 218 local vs 218 remote hashes
```

Not performed:

```text
VPS source deletion
NAS deletion
NAS overwrite
Linode volume removal
symlink change
nginx change
PHP/archive.php change
production config write
secret creation
Docker/DB/public URL change
3D-T02 implementation
external dual-write activation
```

Artifact:

```text
.ai/NAS_M01_ARCHIVE_MEDIA_BACKFILL_20260704.md
```

Current state:

```text
NAS-M01 COMPLETE
Current Active Patch: None
Serving cutover / Linode volume dependency removal still requires a separate
START gate.
```

## 2026-06-20 Local GitHub Tooling Readiness Check

Read the relevant handoff files under `projects/zawarudo-board/.ai/` and `projects/nginx-cross-board-moderation/` before updating the Git migration plan.

Read-only system checks:

- `git` is installed at `/usr/bin/git`; version `2.47.3`.
- `gh` is installed at `/usr/bin/gh`; version `2.46.0-3` from Debian `trixie/main`.
- `ssh` is installed at `/usr/bin/ssh`; OpenSSH client is available.
- `ssh-agent` is installed. It cannot bind its `/tmp` socket inside the Codex sandbox, but it starts successfully outside the sandbox.
- No active `SSH_AUTH_SOCK` was set in the checked shell.
- `~/.ssh` exists and contains existing key pairs `debian9_migration` and `konomi_sftp`, plus `authorized_keys` and known-host files.

Planning recommendation recorded:

- Existing `git` is sufficient for the immediate local source-boundary inventory and clean baseline draft.
- Before GitHub remote work, replace or upgrade the Debian-packaged `gh 2.46.0-3` with GitHub CLI's official apt repository package for Debian 13.
- Suggested installation commands were documented but not executed.

Files updated:

- `GIT_MIGRATION_PLAN.md`
- `CURRENT_STATUS.md`
- `SESSION_LOG.md`

No installation commands were run. No production files were modified.

## 2026-06-20 Git Migration Plan for Clean Bazukachan Source Repository

Governance startup was followed by reading the relevant `.ai/` handoff documents, including current status, current task, next actions, project overview, decisions, project context, Bazukachan notes, project map, open questions, API plan, and Pixmicat notes for project-line separation.

Active target confirmed:

- Zawarudo Board / Bazukachan
- Proposed clean source repository name: `zawarudo-bazukachan`

Constraints confirmed:

- Planning and file organization only.
- Do not modify production.
- Do not initialize Git inside `/srv/majeur`.
- Keep Bazukachan separate from Pixmicat/Konomi.

Files updated:

- `GIT_MIGRATION_PLAN.md`: added planning-only source repository migration plan covering pre-repository preparation, proposed `.gitignore`, proposed `docs/`, fork workflow, and first patch series split.
- `PROJECT_MAP.md`: added the new Git migration plan to the handoff file map.
- `CURRENT_STATUS.md`: recorded the current Git migration planning state.
- `NEXT_ACTIONS.md`: added recommended Bazukachan Git migration next steps.
- `SESSION_LOG.md`: recorded this planning update.

No production files were modified.

## 2026-06-18 Catalog Mode Phase 1 Read-Only Investigation

Read all `.ai/` handoff files first, then performed a read-only audit of Konomi Catalog Mode paths under `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64`.

Observed production state:

- `/var/www/konomi/00/module/mod_catalog.php`
- `/var/www/konomi/02/module/mod_catalog.php`
- `/var/www/konomi/64/module/mod_catalog.php`
- `/var/www/konomi/00/config.php`
- `/var/www/konomi/02/config.php`
- `/var/www/konomi/64/config.php`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/css/thumbnail-hide-mode.css`
- `/var/www/konomi/00/module/mod_ajax.php`
- `/var/www/konomi/00/js/script.js`
- `/var/www/konomi/00/js/script_optimized_with_zh_comments.js`

Findings:

- The three `mod_catalog.php` files are byte-identical.
- `/00` and `/02` load `mod_catalog`; `/64` has the module file but does not load it.
- Existing catalog output is a legacy float-based `div.list > a > img` album page.
- Existing catalog thumbnails do not use `.file-thumb img`, so Thumbnail Hide Mode does not apply to them.
- Normal post and AJAX thumbnail markup already uses `.file-thumb img`.
- Thumbnail Hide Mode should remain scoped to `.file-thumb img`; Phase 1 Catalog Mode should adopt that markup rather than broadening the selector.

Documentation updated:

- `CATALOG_MODE_PHASE1_DESIGN.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-18 Country Flag Migration Staged

Prepared the first-stage Pixmicat country flag migration for active boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production backup directory:

- `projects/zawarudo-board/backups/country-flag-migration-20260618/`

Staging directory:

- `projects/zawarudo-board/staging/country-flag-migration-20260618/`

Staged behavior changes:

- `pixmicat.php` no longer generates raw flag emoji for new posts.
- New posts render country flags as structured HTML:
  - `<span class="country-flag country-tw" title="TW" aria-label="TW"></span>`
- Unknown or invalid country lookup output falls back to:
  - `<span class="country-code" title="Unknown country">??</span>`
- `flags.js` was reduced to a compatibility layer that only scans `.now` blocks and only converts legacy `🇹🇼`, `🇯🇵`, and `🇲🇴` emoji into `.country-flag` spans.
- The old full-page text-node scan and `.emoji-replace` output are removed from staged `flags.js`.
- `/var/www/konomi/flags/flags.css` is staged with generated `.country-flag.country-*` aliases that reuse the existing `flags.png` sprite.
- `inc_pixmicat.tpl` and current generated `index.htm` plus `1.htm` through `10.htm` are staged to load `/flags/flags.css?t=country-flag-20260618` and `js/flags.js?t=country-flag-compat-20260618`.
- Existing qlink spacing is preserved.

Validation:

- `php -l` passed for all three staged `pixmicat.php` files.
- `node --check` passed for all three staged `flags.js` files.
- Verified all staged active-board templates and current generated pages contain exactly one new country flag CSS load and one updated `flags.js` load.

Production deployment status:

- Deployment was attempted but blocked by file permissions on `00/pixmicat.php`, board `js/flags.js` files, and `/var/www/konomi/flags/flags.css`.
- A partial write occurred for writable files during the attempt; those files were immediately rolled back to the backup versions.
- Hash verification confirmed production files were restored to the pre-change backup versions after rollback.
- The migration is staged but not deployed to production yet.

Prepared deployment helper:

- `projects/zawarudo-board/staging/country-flag-migration-20260618/deploy_country_flags.sh`

Deployment follow-up:

- The user ran `sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/country-flag-migration-20260618/deploy_country_flags.sh`.
- Production deployment completed with message: `Country flag migration deployed.`
- Post-deploy hash verification confirmed production matches staging for:
  - `/var/www/konomi/00/pixmicat.php`
  - `/var/www/konomi/02/pixmicat.php`
  - `/var/www/konomi/64/pixmicat.php`
  - `/var/www/konomi/00/js/flags.js`
  - `/var/www/konomi/02/js/flags.js`
  - `/var/www/konomi/64/js/flags.js`
  - `/var/www/konomi/flags/flags.css`
- `php -l` passed for all three production `pixmicat.php` files.
- `node --check` passed for all three production `js/flags.js` files.
- Verified `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` on all three active boards each contain exactly one `/flags/flags.css?t=country-flag-20260618` load and one `js/flags.js?t=country-flag-compat-20260618` load.
- Verified `/var/www/konomi/flags/flags.css` contains `.country-flag.country-tw`, `.country-flag.country-jp`, and `.country-flag.country-mo`.
- Verified production `pixmicat.php` files now use `render_country_flag()` and output `.country-flag country-*` markup for valid country codes.
- Verified production `flags.js` no longer contains the old `emoji-replace`, Noto Color Emoji import, or full-page `querySelectorAll('*')` scan; it only contains the legacy `🇹🇼`, `🇯🇵`, and `🇲🇴` compatibility map.

## 2026-06-18 Qlink Now Spacing Template Fix

Updated post-head spacing on active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `inc_pixmicat.tpl`

Behavior change:

- Added one literal space between the `now` span and the outer `qlink` span in both `THREAD` and `REPLY` blocks.
- Template output changes from `</span><span class="qlink"...>` to `</span> <span class="qlink"...>`.
- No CSS workaround was added.

Backups:

- `projects/zawarudo-board/backups/qlink-now-spacing-20260618/`

Validation:

- Verified both template occurrences were updated on all three active boards.
- Captured unified diffs against the pre-change backups.

Regeneration note:

- The template fix affects new dynamic output, AJAX output through `mod_ajax.php`, and future static page generation.
- Existing generated files such as `index.htm` and numbered board pages keep their old HTML until Pixmicat regenerates them or a separate generated-page sync is performed.

No generated static pages were modified in this step.

## 2026-06-18 Thumbnail Toolbar Three Buttons

Updated Thumbnail Hide Mode on active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `js/thumbnail-hide-mode.js`
- `inc_pixmicat.tpl`
- `index.htm`
- `1.htm` through `10.htm`

Behavior changes:

- Removed the fixed lower-right toolbar refresh button.
- Fixed lower-right toolbar order is now `↑`, `隱圖`, `↓`.
- Restored the top links row refresh link as `[<a href="index.htm?">重新整理</a>]`.
- CSS/JS cache-bust query is now `thumbnail-toolbar-three-20260618`.

Backups:

- `projects/zawarudo-board/backups/thumbnail-toolbar-three-20260618/`

Validation:

- `node --check` passed for all three deployed `js/thumbnail-hide-mode.js` files.
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode JS files share SHA-256:
  - `ec8cf362322729220016695c41df26ada5585a5a2fbe22dd1b1ebfd42c29f777`
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode CSS files remain unchanged and share SHA-256:
  - `8199bd05673e35fce6037b8153ce290227286ae18dda9c2e3ac1753712e35b36`
- Verified `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` on all three active boards each contain exactly one `[<a href="index.htm?">重新整理</a>]` link.
- Verified `thumbnail-hide-mode-refresh`, `refreshButton`, `thumbnail-toolbar-hide-20260618`, and `thumbnail-menu-vertical-20260618` are no longer present in active Thumbnail Hide Mode JS/templates/generated pages.

No browser interaction test was performed in this session.

## 2026-06-18 Thumbnail Hide Control Moved To Toolbar

Updated Thumbnail Hide Mode on active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `js/thumbnail-hide-mode.js`
- `inc_pixmicat.tpl`
- `index.htm`
- `1.htm` through `10.htm`

Behavior changes:

- Removed the top links row `[隱圖]` entry from templates and generated pages.
- The fixed lower-right toolbar now creates the `隱圖` button.
- Toolbar order is now `↑`, `↻`, `隱圖`, `↓`.
- The toolbar `隱圖` button uses the existing `thumbnail-hide-mode-link` ID so existing menu/update code remains scoped to the same control.
- Menu positioning is now anchored to the toolbar button and clamped inside the viewport; it opens upward when there is not enough room below the button.
- CSS/JS cache-bust query is now `thumbnail-toolbar-hide-20260618`.

Backups:

- `projects/zawarudo-board/backups/thumbnail-toolbar-hide-20260618/`

Validation:

- `node --check` passed for all three deployed `js/thumbnail-hide-mode.js` files.
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode JS files share SHA-256:
  - `656650959c4b55893a0ebad6ae9ce591183e1f750bde0f70320d3c91c5eee4d2`
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode CSS files remain unchanged and share SHA-256:
  - `8199bd05673e35fce6037b8153ce290227286ae18dda9c2e3ac1753712e35b36`
- Verified `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` on all three active boards reference `thumbnail-toolbar-hide-20260618`.
- Verified generated pages/templates on the three active boards no longer contain the old static `id="thumbnail-hide-mode-link"` top-link entry.
- Verified the previous cache-bust query `thumbnail-menu-vertical-20260618` is no longer present on the three active boards.

No browser interaction test was performed in this session.

## 2026-06-18 Thumbnail Mode Menu Vertical Layout

Updated Thumbnail Hide Mode menu layout on active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `css/thumbnail-hide-mode.css`
- `inc_pixmicat.tpl`
- `index.htm`
- `1.htm` through `10.htm`

Behavior changes:

- `#thumbnail-hide-mode-menu` now uses `flex-direction: column`.
- Menu buttons now have a stable minimum width and left-aligned text.
- The menu still opens below the top-row `隱圖` link.
- CSS/JS cache-bust query is now `thumbnail-menu-vertical-20260618`.

Backups:

- `projects/zawarudo-board/backups/thumbnail-menu-vertical-20260618/`

Validation:

- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode CSS files share SHA-256:
  - `8199bd05673e35fce6037b8153ce290227286ae18dda9c2e3ac1753712e35b36`
- Verified `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` on all three active boards reference `thumbnail-menu-vertical-20260618`.
- Verified the previous generated-page cache-bust query `black-thumbnail-20260618` is no longer present on the three active boards.

No browser interaction test was performed in this session.

## 2026-06-18 Thumbnail Mode Menu Black Option

Updated Thumbnail Hide Mode on active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `js/thumbnail-hide-mode.js`
- `css/thumbnail-hide-mode.css`
- `inc_pixmicat.tpl`
- `index.htm`
- `1.htm` through `10.htm`

Behavior changes:

- Added `thumbnailHideMode = black`.
- The top-row `隱圖` menu now contains `關閉`, `看板娘`, `模糊`, and `黑圖`.
- `黑圖` applies `thumbnail-hide-mode-black` to thumbnail images while keeping the original thumbnail `src`.
- Switching modes clears the other mode classes before applying the selected mode.
- Legacy stored value `true` is still treated as `placeholder`.
- CSS/JS cache-bust query is now `black-thumbnail-20260618`.

Backups:

- `projects/zawarudo-board/backups/thumbnail-black-mode-20260618/`

Validation:

- `node --check` passed for all three deployed `js/thumbnail-hide-mode.js` files.
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode JS files share SHA-256:
  - `3ecf1c0c0666740776334a8b13ab9987297ccd720345b338bb4bef143c61fb44`
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode CSS files share SHA-256:
  - `5a4173aa64c89a1604677f625f3a21cd0c58d3da9e73087d97dc99dd61250cc4`
- Verified `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` on all three active boards reference `black-thumbnail-20260618`.

No browser interaction test was performed in this session.

## 2026-06-18 Markdown Palette and Mobile Popup Fix Installed

The user ran the sudo deployment script for the active Pixmicat boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Installed files:

- `module/mod_markdown_simplified.php`
- `module/css/markdown-simplified.css`

Local staging source:

- `projects/zawarudo-board/staging/markdown-color-palette-20260618/module/mod_markdown_simplified.php`
- `projects/zawarudo-board/staging/markdown-color-palette-20260618/module/css/markdown-simplified.css`

Local pre-deploy backups:

- `projects/zawarudo-board/backups/markdown-color-palette-20260618/`

Production backups created by deploy script:

- `/var/www/konomi/00/module/mod_markdown_simplified.php.bak-palette-20260618`
- `/var/www/konomi/00/module/css/markdown-simplified.css.bak-palette-20260618`
- `/var/www/konomi/02/module/mod_markdown_simplified.php.bak-palette-20260618`
- `/var/www/konomi/02/module/css/markdown-simplified.css.bak-palette-20260618`
- `/var/www/konomi/64/module/mod_markdown_simplified.php.bak-palette-20260618`
- `/var/www/konomi/64/module/css/markdown-simplified.css.bak-palette-20260618`

Behavior changes:

- Module version is now `1.6.0-palette`.
- Color code support expanded from `c1-c8` to `c1-c12`.
- Added colors:
  - `c9` `雪白` `#F8FAFC`
  - `c10` `茶褐` `#92400E`
  - `c11` `墨黑` `#111827`
  - `c12` `松綠` `#166534`
- Existing color labels were shortened to two-character names:
  - `寶藍`, `湖翠`, `暖橘`, `藤紫`, `玫紅`, `靛青`, `琥珀`, `柔灰`
- Legacy aliases remain supported:
  - `[red]`, `[blue]`, `[green]`, `[gray]`
- New aliases are supported:
  - `[white]`, `[brown]`, `[black]`
- Mobile color-help popup now uses fixed centered positioning with max height and vertical scrolling to avoid drifting off one side of the viewport.
- White text color `c9` has text-shadow for visibility on light backgrounds.

Validation:

- `php -l` passed for all three installed PHP module files.
- All three installed PHP files share SHA-256:
  - `adf9abc68a34c71a3fd0a632834bdc38b2dc9d0266e7c22e6755e1f844569222`
- All three installed CSS files share SHA-256:
  - `b9f8f7ade22e2ab2badb1b2182ec30854218f6575b4db4efee1fb731b497f247`
- Verified installed PHP files contain `VERSION = 1.6.0-palette`, `c12`, two-character color labels, and aliases `white`, `brown`, `black`.
- Verified installed CSS files contain `markdown-color-c9` through `markdown-color-c12`, mobile `position: fixed`, centered `left: 50%`, `max-height`, and `overflow-y: auto`.
- Production parser test passed for `c9-c12`, `white`, `brown`, `black`, and existing `red` alias.

No browser/mobile-device interaction test was performed in this session.

## 2026-06-18 `/02` and `/64` Thumbnail Mode Menu Rollout

Applied the `/00` Thumbnail Mode Menu behavior to the remaining active boards:

- `/var/www/konomi/02`
- `/var/www/konomi/64`

Production files modified:

- `/var/www/konomi/02/inc_pixmicat.tpl`
- `/var/www/konomi/02/js/thumbnail-hide-mode.js`
- `/var/www/konomi/02/css/thumbnail-hide-mode.css`
- `/var/www/konomi/02/index.htm`
- `/var/www/konomi/02/1.htm` through `/var/www/konomi/02/10.htm`
- `/var/www/konomi/64/inc_pixmicat.tpl`
- `/var/www/konomi/64/js/thumbnail-hide-mode.js`
- `/var/www/konomi/64/css/thumbnail-hide-mode.css`
- `/var/www/konomi/64/index.htm`
- `/var/www/konomi/64/1.htm` through `/var/www/konomi/64/10.htm`

Local backups created under:

- `projects/zawarudo-board/backups/thumbnail-mode-menu-02-64-20260618/`

Backed-up production files:

- `02-inc_pixmicat.tpl.bak`
- `02-thumbnail-hide-mode.js.bak`
- `02-thumbnail-hide-mode.css.bak`
- `64-inc_pixmicat.tpl.bak`
- `64-thumbnail-hide-mode.js.bak`
- `64-thumbnail-hide-mode.css.bak`

Staging files prepared under:

- `projects/zawarudo-board/staging/thumbnail-mode-menu-02-64/`

Behavior after rollout:

- `/02` and `/64` now match `/00` for Thumbnail Hide Mode behavior.
- Top-row `隱圖` opens a floating menu with `關閉`, `看板娘`, and `模糊`.
- Fixed toolbar remains `↑` / `↻` / `↓`.
- `看板娘` uses the existing aspect-ratio placeholder replacement behavior.
- `模糊` uses CSS blur on the original thumbnail.
- All active boards now use `thumbnail-mode-menu-20260618` for Thumbnail Hide Mode CSS/JS cache-busting.

Validation:

- `node --check` passed for `/var/www/konomi/02/js/thumbnail-hide-mode.js` and `/var/www/konomi/64/js/thumbnail-hide-mode.js`.
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode JS files now share SHA-256:
  - `497f41a3f12ad5e0483aa46597cf9805ed7549e2b680635f07b0734d9250c61e`
- `/00`, `/02`, and `/64` deployed Thumbnail Hide Mode CSS files now share SHA-256:
  - `a12b0a87176d02a1aa6417e9ec62dafcebf3098d17002f79b9722054a1c3d6ac`
- `/02` and `/64` generated `index.htm` plus `1.htm` through `10.htm` all reference `thumbnail-mode-menu-20260618`.
- `/02` and `/64` generated pages contain `id="thumbnail-hide-mode-link">隱圖`.
- `/02` and `/64` generated pages no longer contain the old top-row `[重新整理]` link.
- `/02` still loads its board-specific main script `js/script.js?t=id-colors-20260617124839`.
- `/64` still loads `js/script_optimized_with_zh_comments.js?t=id-colors-20260617124839`.

No browser interaction test was performed in this session.

## 2026-06-18 `/00` Thumbnail Mode Menu

Changed only `/var/www/konomi/00`.

User request:

- Convert the top-row `隱圖` control into a floating options menu.
- Keep the fixed toolbar as `↑` / `↻` / `↓`.
- Provide two hiding modes:
  - `看板娘`: current placeholder-image replacement behavior.
  - `模糊`: blur the original thumbnail instead of replacing its `src`.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/css/thumbnail-hide-mode.css`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm`

Local backups created:

- `projects/zawarudo-board/backups/thumbnail-mode-menu-00-20260618/inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/thumbnail-mode-menu-00-20260618/thumbnail-hide-mode.js.bak`
- `projects/zawarudo-board/backups/thumbnail-mode-menu-00-20260618/thumbnail-hide-mode.css.bak`

Staging files:

- `projects/zawarudo-board/staging/thumbnail-mode-menu-00/inc_pixmicat.tpl`
- `projects/zawarudo-board/staging/thumbnail-mode-menu-00/thumbnail-hide-mode.js`
- `projects/zawarudo-board/staging/thumbnail-mode-menu-00/thumbnail-hide-mode.css`

Behavior after change:

- Top-row `隱圖` opens a small floating menu.
- Menu options are `關閉`, `看板娘`, and `模糊`.
- `看板娘` keeps the existing aspect-ratio placeholder replacement behavior.
- `模糊` restores any placeholder image back to the original thumbnail and applies CSS blur via `thumbnail-hide-mode-blur`.
- Stored mode now uses `thumbnailHideMode = off | placeholder | blur`.
- Backward compatibility: old stored value `true` is treated as `placeholder`; old `false` or missing value is treated as `off`.
- The top-row label shows current mode: `隱圖`, `看板娘`, or `模糊`.
- JS/CSS cache-bust changed to `thumbnail-mode-menu-20260618`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` all reference `thumbnail-mode-menu-20260618`.
- The same generated pages all contain `id="thumbnail-hide-mode-link">隱圖`.
- Verified CSS contains `#thumbnail-hide-mode-menu` and `.thumbnail-hide-mode-blur`.

No `/02` or `/64` files were modified.

## 2026-06-18 `/00` Top Thumbnail Toggle Text Restore

Changed only `/var/www/konomi/00`.

Follow-up request:

- Keep the fixed toolbar icons.
- Change the top-row Thumbnail Hide Mode control back from icon-only to Chinese text:
  - disabled: `隱圖`
  - enabled: `顯圖`

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm`

Local backups created:

- `projects/zawarudo-board/backups/thumbnail-toplink-text-00-20260618/inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/thumbnail-toplink-text-00-20260618/thumbnail-hide-mode.js.bak`

Staging files:

- `projects/zawarudo-board/staging/thumbnail-toplink-text-00/inc_pixmicat.tpl`
- `projects/zawarudo-board/staging/thumbnail-toplink-text-00/thumbnail-hide-mode.js`

Behavior after change:

- Fixed toolbar remains icon/symbol-only:
  - `↑`: smooth-scroll to top.
  - `↻`: refreshes via `index.htm?`.
  - `↓`: smooth-scroll to bottom.
- Top-row Thumbnail Hide Mode link displays `隱圖` when disabled and `顯圖` when enabled.
- JS cache-bust changed to `thumbnail-toplink-text-20260618`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` all reference `thumbnail-toplink-text-20260618`.
- The same generated pages all contain `id="thumbnail-hide-mode-link">隱圖`.
- The same generated pages no longer contain the intermediate icon-only top-row `▧` link.

The first attempt to update generated HTML without escalation hit a sandbox read-only filesystem warning; the same limited update was then rerun with approval and succeeded.

## 2026-06-18 `/00` Toolbar Icons Update

Changed only `/var/www/konomi/00`.

Follow-up request:

- Replace the newly added Chinese control labels with icons.
- Use an arrow icon for the top control.
- Use a refresh-style icon for the refresh control.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm`

Local backups created:

- `projects/zawarudo-board/backups/thumbnail-toolbar-icons-00-20260618/inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/thumbnail-toolbar-icons-00-20260618/thumbnail-hide-mode.js.bak`

Staging files:

- `projects/zawarudo-board/staging/thumbnail-toolbar-icons-00/inc_pixmicat.tpl`
- `projects/zawarudo-board/staging/thumbnail-toolbar-icons-00/thumbnail-hide-mode.js`

Behavior after change:

- Fixed toolbar visible controls are now icon/symbol-only:
  - `↑`: smooth-scroll to top.
  - `↻`: refreshes via `index.htm?`.
  - `↓`: smooth-scroll to bottom.
- Top-row Thumbnail Hide Mode link now uses `▧` when disabled and `▩` when enabled.
- The top-row home/search/file-area/catalog/admin links remain unchanged.
- JS cache-bust changed to `thumbnail-toolbar-icons-20260618`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` all reference `thumbnail-toolbar-icons-20260618`.
- The same generated pages all contain `id="thumbnail-hide-mode-link">▧`.
- The same generated pages no longer contain the old top-row `[重新整理]` link or the intermediate visible `[隱圖]` text.

No sudo was required.

## 2026-06-18 `/00` Toolbar Refresh / Thumbnail Toggle Swap

Changed only `/var/www/konomi/00`.

User request:

- Inspect `/00/` page layout first.
- Change the fixed lower-right toolbar from top / hide thumbnails / bottom to top / refresh / bottom.
- Move the thumbnail-hide toggle into the page's existing top refresh-link position.
- Keep the original top UI links such as home, search, file area, catalog/classic-mode-related link, and admin unchanged.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm`

Local backups created:

- `projects/zawarudo-board/backups/thumbnail-toolbar-refresh-00-20260618/inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/thumbnail-toolbar-refresh-00-20260618/thumbnail-hide-mode.js.bak`

Staging files:

- `projects/zawarudo-board/staging/thumbnail-toolbar-refresh-00/inc_pixmicat.tpl`
- `projects/zawarudo-board/staging/thumbnail-toolbar-refresh-00/thumbnail-hide-mode.js`

Behavior after change:

- The fixed toolbar now creates three buttons:
  - `至上`: smooth-scroll to top.
  - `重新整理`: navigates to `index.htm?`, matching the old refresh-link behavior.
  - `至下`: smooth-scroll to bottom.
- The top link row now renders `[隱圖]` in the old refresh-link position.
- Clicking `[隱圖]` toggles Thumbnail Hide Mode.
- The `[隱圖]` link changes to `[顯圖]` when Thumbnail Hide Mode is enabled.
- JS cache-bust changed from `thumbnail-hide-v3-20260617` to `thumbnail-toolbar-refresh-20260618`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` all reference `thumbnail-toolbar-refresh-20260618`.
- The same generated pages all contain `id="thumbnail-hide-mode-link">隱圖`.
- The same generated pages no longer contain the old top-row `[重新整理]` link.
- Verified the top row still includes the unchanged links for home, search, file area, catalog mode, and admin.

Operational note:

- `php pixmicat.php` exited with status `0` but did not refresh the generated HTML files; it emitted `error.log` permission warnings.
- Because the generated HTML files were writable, the generated pages were updated directly with exact string replacements.
- No sudo was required.

## 2026-06-18 `/var/www/konomi` Active-Board Alignment Check

Performed a read-only alignment check for active Pixmicat/Konomi production boards:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Thumbnail Hide Mode findings:

- All three active boards have `js/thumbnail-hide-mode.js`, `css/thumbnail-hide-mode.css`, and v3 assets installed.
- Deployed Thumbnail Hide Mode JS hash matches staging on all three boards:
  - `1929bc3a64b4228c5f7607e511483699fa9ae986e2283de2f66f27483578bf4e`
- Deployed Thumbnail Hide Mode CSS hash matches staging on all three boards:
  - `3ef54026bc7a177bd0888285e60de8d74729dfe5c3696e457b1169e299a821cb`
- Deployed v3 assets match staging on all three boards:
  - `thumbnail-hide-portrait.webp`
  - `thumbnail-hide-landscape.webp`
  - `thumbnail-hide-square.webp`
  - `00031-3572356942.png`
  - `00057-3572356949.png`
  - `00065-3572356947.png`
- `inc_pixmicat.tpl`, `index.htm`, and generated `1.htm` through `10.htm` on all three active boards reference `thumbnail-hide-v3-20260617`.
- Generated pages checked on all three active boards no longer contain the old inline `scrollToBottom`/`back-to-top` controls or the old v1 `thumbnail-hidden-placeholder.webp` runtime reference.
- `node --check` passed for all three deployed `js/thumbnail-hide-mode.js` files.

Markdown findings:

- All three active boards are aligned to Markdown module `VERSION = 1.5.0-colorcode`.
- Current deployed syntax support includes the original four syntaxes plus `[small]`, `[large]`, `[c1]` through `[c8]`, and legacy `[red]`, `[blue]`, `[green]`, `[gray]` aliases.
- All three active-board Markdown PHP files share SHA-256:
  - `aac754d2e04859cb39c5f7be2d88d6c8af6d85f10ac25eb1c6e165305bd44f40`
- All three active-board Markdown CSS files share SHA-256:
  - `3586935edf9b5ea54d3d019501ca1164e0a8df68bf5903738311919524183c7d`
- `php -l` passed for all three active-board `module/mod_markdown_simplified.php` files.

ID color/cache-bust findings:

- Active templates still reference JS cache-bust key `id-colors-20260617124839`.
- Active ID-color script hashes match the previous recorded deployment:
  - `/00` and `/64`: `dd58a75e4454e193bcf3468e580a2811265859705abdf69685d9eaf769b9e235`
  - `/02`: `0dfd37404284cbb01626524a0f7df91e254da6ac29bda625b385c037f96efbb6`

Documentation updates:

- Updated `CURRENT_STATUS.md` with the 2026-06-18 `/var/www/konomi` alignment findings.
- Updated `NEXT_ACTIONS.md` to remove stale Thumbnail Hide Mode refresh/rollout tasks and replace them with remaining browser-test tasks.
- Updated this `SESSION_LOG.md`.

No production files were modified.

## 2026-06-18 Konomi Country Flag PNG Phase A Deployment

Implemented the approved Phase A country flag asset validation on production.

Scope:

- Kept existing `render_country_flag()` behavior and server output unchanged.
- Kept the existing `.country-flag country-*` span HTML structure.
- Kept all country-code support.
- Kept `flags.js` compatibility logic unchanged.
- Kept legacy `.flag.flag-*` sprite rules unchanged.
- Did not clear thread cache.

Files modified:

- `/var/www/konomi/flags/flags.css`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/02/inc_pixmicat.tpl`
- `/var/www/konomi/64/inc_pixmicat.tpl`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

Backups:

- `projects/zawarudo-board/backups/country-flag-png-phase-a-20260618/flags.css.bak`
- `projects/zawarudo-board/backups/country-flag-png-phase-a-20260618/00.inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/country-flag-png-phase-a-20260618/02.inc_pixmicat.tpl.bak`
- `projects/zawarudo-board/backups/country-flag-png-phase-a-20260618/64.inc_pixmicat.tpl.bak`

Staging:

- `projects/zawarudo-board/staging/country-flag-png-phase-a-20260618/`

Implementation summary:

- Updated 13 common `.country-flag.country-*` rules to use existing individual PNG files:
  - `tw`, `mo`, `jp`, `hk`, `au`, `it`, `us`, `lb`, `fr`, `gr`, `gb`, `kr`, `be`
- Left non-13 `.country-flag.country-*` rules on `background:url(flags.png) no-repeat` with their original sprite `background-position`.
- Left legacy `.flag.flag-*` sprite rules unchanged.
- Updated active-board template CSS cache-busts to:
  - `/flags/flags.css?t=country-flag-png-phase-a-20260618`

Deployment and remake:

- Production files were copied from staging.
- SHA-256 verified production `flags.css` and all three `inc_pixmicat.tpl` files match staging.
- Ran `mode=remake` for `00`, `02`, and `64` via CLI include of `pixmicat.php`.
- `00` and `64` emitted non-fatal `error.log` permission warnings from `lib_simplelogger.php`; the remake command exited `0` and static pages were regenerated.

Validation:

- `00`, `02`, and `64` `inc_pixmicat.tpl`, `index.htm`, and `1.htm` through `10.htm` now load `/flags/flags.css?t=country-flag-png-phase-a-20260618`.
- Production CSS contains the 13 expected individual PNG rules with `background:url('/flags/{code}.png') no-repeat 0 0; background-size:16px 11px`.
- Sample non-13 rules (`ca`, `de`, `br`, `cn`, `sg`, `th`) still use `flags.png` sprite with `background-position`.
- Existing `tw`, `mo`, `jp`, `hk`, `au`, `it`, `us`, `lb`, `fr`, `gr`, `gb`, `kr`, and `be` PNG files exist under `/var/www/konomi/flags/`.
- `pixmicat.php`, `flags.js`, and main JS SHA-256 values were recorded after deployment and were not intentionally changed.
- Generated pages still include `initpost-country-flag-20260618`, `js/flags.js?t=country-flag-compat-20260618`, and `qlink` markup.

Residual notes:

- Thread cache was intentionally not cleared, so thread cache entries that embed the previous CSS cache-bust may continue using the sprite CSS until rebuilt or expired.
- This phase is an asset-source validation only; no whitelist or country-code fallback change was introduced.

## 2026-06-18 Konomi Country Flag PNG Phase A Acceptance and Phase B Draft

Recorded user acceptance of Country Flag PNG Migration Phase A.

Accepted results:

- 13-country individual PNG display works.
- Non-13 country flags still render from `flags.png` sprite fallback.
- `qlink` works normally.
- AJAX works normally.
- `initPost()` works normally.
- No new frontend errors were observed.

Current architecture summary:

- HTML remains the Konomi structured span form, for example `<span class="country-flag country-tw" title="TW" aria-label="TW"></span>`.
- CSS is hybrid: 13 common `.country-flag.country-*` classes use individual PNG files, while all other `.country-flag.country-*` classes still use `flags.png` sprite coordinates.
- Legacy `.flag.flag-*` CSS remains sprite-based.
- JS is unchanged: `flags.js` only converts legacy `.now` emoji for `TW`, `JP`, and `MO`; `initPost()` remains DOM-aware and preserves country flag spans.
- Server output is unchanged and still emits `.country-flag country-*` for valid two-letter country codes.

Phase B design draft recorded:

- Introduce a server-side country whitelist only after Phase A stability is accepted.
- Whitelisted countries continue to render as `.country-flag country-{code}`.
- Valid but unsupported two-letter countries render as visible `.country-code` text, for example `<span class="country-code" title="CA" aria-label="CA">CA</span>`.
- Invalid or failed lookups continue to render unknown fallback, for example `<span class="country-code" title="Unknown country">??</span>`.
- `mode=remake` is required for generated pages when Phase B changes server output or template cache-busts.
- Thread cache handling must be stricter than Phase A: stale thread HTML containing empty non-whitelisted `.country-flag` spans can display blank, so thread cache rebuild or targeted clearing is recommended for Phase B.
- Primary Phase B risks are stale thread cache, blank flags for non-whitelisted codes, old CSS cache-busts in generated/thread pages, and regressions in legacy emoji compatibility.

Files updated:

- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified during this acceptance/design update.

## 2026-06-17 Pixmicat/Konomi Naming and Web Root Discussion

Discussed retiring the `konomi` project name for future Pixmicat-related work and using clearer naming for the maintained personal project line.

Read handoff context from the required `.ai/` directory:

- `PROJECT_OVERVIEW.md`
- `CURRENT_STATUS.md`
- `DECISIONS.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `CURRENT_TASK.md`
- `PROJECT_CONTEXT.md`
- `PROJECT_MAP.md`
- `PIXMICAT_NOTES.md`
- `API_PLAN_PIXMICAT.md`
- `API_PLAN_BAZUKACHAN.md`
- `BAZUKACHAN_NOTES.md`
- `SESSION_LOG.md`

Clarified current project naming state:

- The existing handoff package under `projects/zawarudo-board/.ai/` documents two separate project lines: Pixmicat!-PIO / Konomi and Bazukachan / Zawarudo Board.
- The separation is currently documentation-level, not a clean filesystem split under `projects/`.
- Future Pixmicat-related work should treat `/var/www/konomi/00` as a legacy deployment path if the maintained project name moves away from `konomi`.

Read-only production path observations for a possible `/var/www/konomi` to `/var/www/2cha` migration:

- `/var/www/konomi` exists and is owned by `nobody:nogroup`.
- `/var/www/2cha` does not currently exist.
- `/var/www/2cha-core` exists and is separate.
- nginx site configs currently reference `root /var/www/konomi` in:
  - `/etc/nginx/sites-available/2cha.org`
  - `/etc/nginx/sites-available/2cha.org.bak`
  - `/etc/nginx/sites-available/test123.2cha.org`
  - `/etc/nginx/sites-available/test123.2cha.org.bak`
- `/var/www/konomi` contains root homepage files, Pixmicat imageboard directories, textboard directories, backup directories, stopped board directories, common assets, and generated files.

Operational recommendation:

- Do not directly rename `/var/www/konomi` to `/var/www/2cha` as a first step.
- Prefer creating `/var/www/2cha` as the new canonical path only after a focused path audit and backup.
- For production cutover, prefer a reversible compatibility strategy such as updating nginx root with a fallback symlink or keeping `/var/www/konomi` as a symlink/legacy alias during transition.
- Test nginx config before reload and keep a rollback path that restores `root /var/www/konomi`.

No production files were modified.

## 2026-06-17 Simplified Markdown Color Code Staging

Prepared a short-form Simplified Markdown help update with fixed modern UI color codes.

Staged files:

- `projects/zawarudo-board/staging/markdown-colorcode-v1/module/mod_markdown_simplified.php`
- `projects/zawarudo-board/staging/markdown-colorcode-v1/module/css/markdown-simplified.css`
- `deploy_markdown_colorcode_00_02_64.sh`

Behavior:

- Post help text is shortened to the common syntax plus a `色碼` hover/focus tip.
- The color tip explains that the palette uses softer modern UI colors with texture.
- New public color syntax is `[c1]...[/c1]` through `[c8]...[/c8]`.
- Old aliases remain accepted for compatibility: `[red]`, `[blue]`, `[green]`, `[gray]`.
- CSS includes hover/focus popup support for desktop, keyboard, and mobile tap focus.

Palette:

- `c1` deep royal blue `#1E3A8A`
- `c2` teal `#0D9488`
- `c3` warm orange `#F97316`
- `c4` vibrant purple `#8B5CF6`
- `c5` rose `#E11D48`
- `c6` indigo `#4F46E5`
- `c7` amber `#D97706`
- `c8` soft gray `#64748B`

Validation:

- `php -l projects/zawarudo-board/staging/markdown-colorcode-v1/module/mod_markdown_simplified.php`
- `bash -n deploy_markdown_colorcode_00_02_64.sh`

Production note:

- Production was not modified because passwordless sudo is unavailable in the session.
- Run `sudo bash /home/linne056/codex-test/deploy_markdown_colorcode_00_02_64.sh` to deploy to `/var/www/konomi/{00,02,64}`.
- Regenerate/refresh generated board pages after deployment so the new help text and CSS version are emitted.

## 2026-06-17 Thumbnail Hide Mode `/00` Post-Deploy Check

The user ran the generated sudo deployment script for `/var/www/konomi/00`.

Post-deploy checks performed:

- Confirmed deployed files exist:
  - `/var/www/konomi/00/js/thumbnail-hide-mode.js`
  - `/var/www/konomi/00/css/thumbnail-hide-mode.css`
  - `/var/www/konomi/00/assets/00031-3572356942.png`
  - `/var/www/konomi/00/assets/thumbnail-hidden-placeholder.webp`
  - `/var/www/konomi/00/inc_pixmicat.tpl.bak-thumbnail-hide-20260617-202503`
- Confirmed deployed runtime placeholder:
  - `thumbnail-hidden-placeholder.webp`: `250 x 250 WEBP`, `8,288` bytes
  - source PNG: `1024 x 1536 PNG`, `1,734,060` bytes
- Confirmed deployed JS/CSS/WebP match staging copies by `cmp`.
- Confirmed `/var/www/konomi/00/inc_pixmicat.tpl` includes:
  - `css/thumbnail-hide-mode.css?t=thumbnail-hide-20260617`
  - `js/thumbnail-hide-mode.js?t=thumbnail-hide-20260617`
- Confirmed production `thumbnail-hide-mode.js` uses `assets/thumbnail-hidden-placeholder.webp`.
- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- Diff from backup tpl to current tpl contains only the two intended load-tag additions.
- PHP syntax checks passed for `/var/www/konomi/00/pixmicat.php` and `/var/www/konomi/00/config.php`.

Remaining issue:

- `/var/www/konomi/00/index.htm` and `/var/www/konomi/00/*.htm` did not yet contain `thumbnail-hide-mode`; generated pages still need regeneration/refresh before the feature appears publicly.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode v2 Aspect Ratio Placeholder Staging

Read and followed `~/codex-test/thumbnail-hide-mode_v2.txt`.

Prepared v2 staging files under:

- `~/codex-test/projects/zawarudo-board/staging/thumbnail-hide-v2-00/`

Source images:

- `~/codex-test/assets/00031-3572356942.png`: `1024 x 1536`
- `~/codex-test/assets/00057-3572356949.png`: `1536 x 640`

Generated runtime placeholders:

- `assets/thumbnail-hide-portrait.webp`
  - Source: `00031-3572356942.png`
  - Final dimensions: `250 x 375`
  - Final size: `13,138` bytes
- `assets/thumbnail-hide-landscape.webp`
  - Source: `00057-3572356949.png`
  - Final dimensions: `500 x 250`
  - Final size: `13,962` bytes

Conversion method:

- ImageMagick `magick`
- `-auto-orient`
- `-resize '250x375^'` / `-resize '500x250^'`
- `-gravity Center`
- `-extent`
- `-strip`
- `-quality 70`
- `-define webp:method=6`

Prepared JS behavior:

- Keeps existing localStorage key: `thumbnailHideMode`.
- Uses `img.clientWidth` and `img.clientHeight` as the primary displayed-size inputs.
- Falls back to `getBoundingClientRect()` only if client dimensions are unavailable.
- Calculates `ratio = width / height`.
- Uses landscape placeholder when `ratio > 1.5`.
- Uses portrait placeholder otherwise.
- Keeps existing AutoPager/MutationObserver behavior.

Prepared files:

- `staging/thumbnail-hide-v2-00/assets/thumbnail-hide-portrait.webp`
- `staging/thumbnail-hide-v2-00/assets/thumbnail-hide-landscape.webp`
- `staging/thumbnail-hide-v2-00/js/thumbnail-hide-mode.js`
- `staging/thumbnail-hide-v2-00/inc_pixmicat.tpl`

Validation:

- `node --check` passed for the staged v2 JS.
- Both generated WebP placeholders are below the `80KB` target.

Production deployment status:

- Direct production copy was blocked because `/var/www/konomi/00/assets` requires privileged write access and non-interactive sudo needs a password.
- Created sudo deployment script:
  - `~/codex-test/deploy_thumbnail_hide_mode_v2_00.sh`
- `bash -n deploy_thumbnail_hide_mode_v2_00.sh` passed.

No production files were modified by this v2 staging step.

## 2026-06-17 Thumbnail Hide Mode v2 `/02` and `/64` Deployment Script

Prepared `/02` and `/64` rollout staging after the user approved the `/00` version.

Production files were not modified directly in this step.

Prepared staging tree:

- `~/codex-test/projects/zawarudo-board/staging/thumbnail-hide-v2-02-64/`

Prepared board-specific template files:

- `02/inc_pixmicat.tpl`
- `64/inc_pixmicat.tpl`

Prepared shared files copied from the approved `/00` implementation:

- `shared/js/thumbnail-hide-mode.js`
- `shared/css/thumbnail-hide-mode.css`
- `shared/assets/thumbnail-hide-portrait.webp`
- `shared/assets/thumbnail-hide-landscape.webp`
- `shared/assets/00031-3572356942.png`
- `shared/assets/00057-3572356949.png`

Template changes for both boards:

- Added `css/thumbnail-hide-mode.css?t=thumbnail-controls-text-20260617`.
- Added `js/thumbnail-hide-mode.js?t=thumbnail-hide-v2-20260617`.
- Removed old `scrollToBottom` inline handler and button.
- Removed old `back-to-top` footer button and inline handler.

Validation:

- `node --check` passed for the shared staged JS.
- Diffs for `/02` and `/64` show only the expected template load additions and old scroll-control removals.
- Deployment script syntax check passed with `bash -n`.

Deployment script:

- `~/codex-test/deploy_thumbnail_hide_mode_v2_02_64.sh`

The script:

- Creates timestamp backups for each board's `inc_pixmicat.tpl`.
- Backs up existing thumbnail-hide JS/CSS if present.
- Creates `js`, `css`, and `assets` directories as needed.
- Copies the shared JS/CSS/placeholders/source PNGs.
- Installs the board-specific tpl files.
- Verifies the new load tags, placeholder paths, `ratio > 1.5` logic, and absence of old scroll-control IDs.

Required after user runs the script:

- Refresh/regenerate `/02` and `/64` generated pages.
- Verify public pages and resources for both boards.

## 2026-06-17 Thumbnail Hide Mode v3 Square Placeholder Staging

Processed the third placeholder source image and prepared a v3 deployment covering `/00`, `/02`, and `/64`.

Production files were not modified directly in this step.

Source images:

- `assets/00031-3572356942.png`: `1024 x 1536`
- `assets/00057-3572356949.png`: `1536 x 640`
- `assets/00065-3572356947.png`: `1024 x 1024`

Generated runtime WebP placeholders:

- `thumbnail-hide-portrait.webp`: `250 x 375`, `13,138` bytes
- `thumbnail-hide-landscape.webp`: `500 x 250`, `13,962` bytes
- `thumbnail-hide-square.webp`: `250 x 250`, `10,972` bytes

Prepared staging tree:

- `~/codex-test/projects/zawarudo-board/staging/thumbnail-hide-v3-00-02-64/`

Prepared JS ratio logic:

- Compute `ratio = width / height` from displayed thumbnail dimensions.
- `ratio > 1.5`: use `thumbnail-hide-landscape.webp`.
- `ratio < 0.8`: use `thumbnail-hide-portrait.webp`.
- `0.8 <= ratio <= 1.5`: use `thumbnail-hide-square.webp`.

Preserved behavior:

- localStorage key remains `thumbnailHideMode`.
- AutoPager/MutationObserver flow remains unchanged.
- Source PNGs are copied only as source-reference assets; runtime JS references only WebP placeholders.

Validation:

- `node --check` passed for staged v3 JS.
- `bash -n deploy_thumbnail_hide_mode_v3_00_02_64.sh` passed.
- Staged tpl files for `/00`, `/02`, and `/64` reference `thumbnail-hide-v3-20260617`.

Deployment script:

- `~/codex-test/deploy_thumbnail_hide_mode_v3_00_02_64.sh`

Required after user runs the script:

- Refresh/regenerate `/00`, `/02`, and `/64` generated pages.
- Verify public pages and resources for all three boards.

## 2026-06-17 Thumbnail Hide Mode `/00` Text Toggle Labels

Changed the thumbnail hide toggle from an icon-only button to a clearer text-state button.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/css/thumbnail-hide-mode.css`

Local backups created under:

- `~/codex-test/projects/zawarudo-board/backups/thumbnail-text-toggle-20260617-2052/`

Behavior:

- Disabled state button text: `隱圖`
- Enabled state button text: `顯圖`
- Tooltip/ARIA remain English:
  - disabled: `Hide thumbnails`
  - enabled: `Show thumbnails`
- Removed icon-only CSS pseudo-elements.
- Mobile buttons keep larger touch targets, with the text toggle allowed to auto-width.
- CSS/JS cache-bust query updated to `thumbnail-controls-text-20260617`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- Public JS URL returned HTTP 200:
  - `https://2cha.org/00/js/thumbnail-hide-mode.js?t=thumbnail-controls-text-20260617`
  - `content-length: 5291`
- Public CSS URL returned HTTP 200:
  - `https://2cha.org/00/css/thumbnail-hide-mode.css?t=thumbnail-controls-text-20260617`
  - `content-length: 2007`

Remaining issue:

- Generated pages need refresh/regeneration so `/00/index.htm` and page files reference `thumbnail-controls-text-20260617`.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode `/00` English Icon Label

Updated the thumbnail hide icon button's accessible English label.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`

Local backups created under:

- `~/codex-test/projects/zawarudo-board/backups/thumbnail-icon-english-20260617-2042/`

Behavior:

- The icon remains visual-only.
- Tooltip and `aria-label` now use `Hide thumbnails` when disabled.
- Tooltip and `aria-label` switch to `Show thumbnails` when enabled.
- JS cache-bust query updated to `thumbnail-controls-icon-en-20260617`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- Public JS URL returned HTTP 200:
  - `https://2cha.org/00/js/thumbnail-hide-mode.js?t=thumbnail-controls-icon-en-20260617`
  - `content-length: 5295`

Remaining issue:

- Generated pages need refresh/regeneration so `/00/index.htm` and page files reference `thumbnail-controls-icon-en-20260617`.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode `/00` Icon Button Tuning

Changed the thumbnail hide toggle from the text label `圖` to a CSS-drawn thumbnail icon.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js`
- `/var/www/konomi/00/css/thumbnail-hide-mode.css`

Local backups created under:

- `~/codex-test/projects/zawarudo-board/backups/thumbnail-icon-button-20260617-2040/`

Behavior:

- The hide toggle button now has an empty visual text label and uses CSS pseudo-elements to draw a small thumbnail-frame icon.
- Active state adds a diagonal slash over the icon and keeps the active button color.
- `title` and `aria-label` remain `縮圖隱藏模式`.
- CSS and JS cache-bust queries now both use `thumbnail-controls-icon-20260617`.

Validation:

- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` passed.
- Public CSS URL returned HTTP 200 with `content-length: 3019`.
- Public JS URL returned HTTP 200 with `content-length: 5177`.

Remaining issue:

- Generated pages need refresh/regeneration so `/00/index.htm` and page files reference `thumbnail-controls-icon-20260617`.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode `/00` Mobile Soft Visual Tuning

Applied a mobile usability and visual tuning pass to `/var/www/konomi/00`.

Production files modified:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/css/thumbnail-hide-mode.css`

Local backups created under:

- `~/codex-test/projects/zawarudo-board/backups/thumbnail-controls-soft-20260617-2039/`

Changes:

- Added semi-transparent floating/embossed styling for the fixed control group.
- Added soft inset highlights, shadow, and `backdrop-filter` blur.
- Increased hover/focus opacity.
- Kept mobile/coarse-pointer buttons at `44 x 44` pixels.
- Kept mobile controls raised above the bottom browser toolbar area using `bottom: max(68px, calc(env(safe-area-inset-bottom) + 56px))`.
- Updated CSS cache-bust query to `thumbnail-controls-soft-20260617`.

Validation:

- `/var/www/konomi/00/inc_pixmicat.tpl` now references `css/thumbnail-hide-mode.css?t=thumbnail-controls-soft-20260617`.
- Public CSS URL returned HTTP 200:
  - `https://2cha.org/00/css/thumbnail-hide-mode.css?t=thumbnail-controls-soft-20260617`
  - `content-length: 2003`

Remaining issue:

- Generated pages still need refresh/regeneration after this CSS cache-bust change. During the last check, `/var/www/konomi/00/index.htm` mtime was still `2026-06-17 20:35:23 UTC`, older than the CSS/tpl update.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode `/00` Refresh Verification

After the user refreshed/regenerated `/00`, verified that generated pages now include Thumbnail Hide Mode load tags.

Local generated-page checks:

- `/var/www/konomi/00/index.htm` contains:
  - `css/thumbnail-hide-mode.css?t=thumbnail-hide-20260617`
  - `js/thumbnail-hide-mode.js?t=thumbnail-hide-20260617`
- `/var/www/konomi/00/1.htm` through `/var/www/konomi/00/10.htm` contain the same load tags.
- `index.htm` and `1.htm` mtimes updated to `2026-06-17 20:26:46 UTC`.
- `node --check /var/www/konomi/00/js/thumbnail-hide-mode.js` still passed.

Public HTTPS checks:

- `https://2cha.org/00/` contains both Thumbnail Hide Mode load tags.
- `https://2cha.org/00/js/thumbnail-hide-mode.js` returned HTTP 200 with `content-length: 4338`.
- `https://2cha.org/00/css/thumbnail-hide-mode.css` returned HTTP 200 with `content-length: 653`.
- `https://2cha.org/00/assets/thumbnail-hidden-placeholder.webp` returned HTTP 200 with `content-length: 8288` and `content-type: image/webp`.

Remaining verification:

- Browser interaction testing: toggle button, localStorage persistence, thumbnail layout stability, original image/video expansion, AJAX thread expansion, and checks that Markdown/ID color behavior is unchanged.

No `/02` or `/64` files were modified.

## 2026-06-17 Thumbnail Hide Mode First-Phase Plan

Read and followed `~/codex-test/thumbnail-hide-mode.txt`.

Governance startup was performed by reviewing the handoff package before planning. The active target line is Pixmicat/Konomi, not Bazukachan.

Read-only production observations:

- Active boards under consideration: `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64`.
- `inc_pixmicat.tpl` contains the relevant template load points.
- `js/script_optimized_with_zh_comments.js` handles `.file-thumb` click expansion and AJAX thread expansion.
- Generated thumbnails use `.file-thumb img` with inline width/height styles.
- `#threads.autopagerize_page_element` is the main thread container.
- `/var/www/konomi/00/css` and `/var/www/konomi/00/assets` were not present.
- No existing `00031-3572356942.png` placeholder was found under `/var/www/konomi`.
- The active-board `inc_pixmicat.tpl` files are not checksum-identical, so any implementation must be reviewed per board.

Created planning document:

- `THUMBNAIL_HIDE_MODE_PLAN.md`

Updated handoff files:

- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `PIXMICAT_NOTES.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified. Implementation is pending explicit confirmation.

## 2026-06-17 Thumbnail Hide Mode Second-Stage Staging for `/00`

Read and followed the updated `~/codex-test/thumbnail-hide-mode.txt`, which authorised second-stage implementation for `/var/www/konomi/00` only.

Prepared staging files under:

- `~/codex-test/projects/zawarudo-board/staging/thumbnail-hide-mode-00/`

Prepared files:

- `inc_pixmicat.tpl`
- `js/thumbnail-hide-mode.js`
- `css/thumbnail-hide-mode.css`
- `assets/00031-3572356942.png`
- `assets/thumbnail-hidden-placeholder.webp`

Placeholder conversion:

- Source file: `~/codex-test/assets/00031-3572356942.png`
- Source dimensions: `1024 x 1536`
- Runtime placeholder: `assets/thumbnail-hidden-placeholder.webp`
- Final dimensions: `250 x 250`
- Final file size: `8,288` bytes
- Conversion command: `magick assets/00031-3572356942.png -auto-orient -resize '250x250^' -gravity North -extent 250x250 -strip -quality 60 -define webp:method=6 .../thumbnail-hidden-placeholder.webp`

Validation completed:

- `node --check` passed for `thumbnail-hide-mode.js`.
- Template diff against `/var/www/konomi/00/inc_pixmicat.tpl` contains only two intended load additions:
  - `css/thumbnail-hide-mode.css?t=thumbnail-hide-20260617`
  - `js/thumbnail-hide-mode.js?t=thumbnail-hide-20260617`

Production deployment status:

- Blocked by filesystem permissions.
- `/var/www/konomi/00` and `/var/www/konomi/00/js` are owned by `nobody:nogroup` with mode `755`.
- The deployment user is `linne056` and belongs to `nogroup`, but group write is not enabled.
- Non-interactive `sudo -n mkdir -p ...` failed because a password is required.
- Therefore `/var/www/konomi/00/css`, `/var/www/konomi/00/assets`, backup file creation, and production file copy could not be completed in this session.

No production files were modified.

## 2026-06-17 Pixmicat ID Color Rule Update

Changed the active Pixmicat board ID color behavior on production boards `00`, `02`, and `64`.

Scope:

- `/var/www/konomi/00/js/script_optimized_with_zh_comments.js`
- `/var/www/konomi/02/js/script.js`
- `/var/www/konomi/64/js/script_optimized_with_zh_comments.js`

Behavior:

- Previous rule colored IDs by same-ID post count using `id3`, `id5`, `id8`, and `id9`.
- New rule derives a deterministic RGB background from the ID string itself, similar to the `/srv/majeur` `id_colors.js` approach.
- The visible ID count text remains unchanged, e.g. `ID:xxxx(2/3)`.
- Text color is selected from luminance for black/white contrast.
- Non-hex IDs fall back to a deterministic string hash.

Deployment:

- Staged files under `/tmp/pixmicat_id_colors_20260617/`.
- Installed with `/tmp/install_pixmicat_id_colors_20260617.sh`.
- Backups created with suffix `.bak-id-colors-20260617`.

Verification:

- `node --check` passed for all three production JS files.
- SHA-256 after install:
  - `00`: `dd58a75e4454e193bcf3468e580a2811265859705abdf69685d9eaf769b9e235`
  - `02`: `0dfd37404284cbb01626524a0f7df91e254da6ac29bda625b385c037f96efbb6`
  - `64`: `dd58a75e4454e193bcf3468e580a2811265859705abdf69685d9eaf769b9e235`
- `00` and `64` remain identical.
- File modes remain `644`; ownership/group preserved per board.

## 2026-06-17 Pixmicat JS Cache Bust Update

Updated the active Pixmicat board templates so browsers reload the changed ID-color JavaScript.

Scope:

- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/02/inc_pixmicat.tpl`
- `/var/www/konomi/64/inc_pixmicat.tpl`

Behavior:

- All three active boards now use the same JS cache-busting key:
  - `id-colors-20260617124839`
- Existing posts and new posts both use the new ID color rule after page reload, because the color is applied client-side by JavaScript rather than stored in post data.

Deployment:

- Installed with `/tmp/install_pixmicat_tpl_cache_bust_20260617.sh`.
- Backups created with suffix `.bak-tpl-cache-bust-20260617`.
- The first script version failed after creating the `00` backup due to a Perl regex delimiter issue; the script was corrected and dry-run tested against `/tmp` copies before the final install.

Verification:

- Confirmed all three templates now reference:
  - `?t=id-colors-20260617124839`
- Confirmed backups exist for `00`, `02`, and `64`.
- File modes remain `644`; ownership/group preserved as `linne056:linne056`.

## 2026-06-17 Pixmicat Markdown Module Read-Only Check

Performed a read-only check for the Pixmicat module that displays the post-form note:

`支援簡易 Markdown：~~刪除線~~、==反白==、**粗體**、_斜體_`

Files inspected:

- `/var/www/konomi/00/config.php`
- `/var/www/konomi/00/module/mod_markdown_simplified.php`
- `/var/www/konomi/00/module/css/markdown-simplified.css`
- `/var/www/2cha-core/core/module/mod_markdown_simplified.php`
- `/var/www/2cha-core/core/module/css/markdown-simplified.css`
- `/var/www/2cha-core/docs/core_phase8_5_markdown_analysis.md`
- generated `/var/www/konomi/00/*.htm` pages via read-only search

Findings:

- `/var/www/konomi/00/config.php` enables `mod_markdown_simplified`.
- `/var/www/konomi/00/module/mod_markdown_simplified.php` injects the post-form note through `autoHookPostInfo()`.
- The module runs in soft-conversion mode by default because `$HARD_TRANSLATE = false`.
- In soft mode it converts rendered comment HTML during `ThreadPost` and `ThreadReply`, leaving stored post content unchanged.
- The supported conversions are:
  - `~~text~~` to `<del class="markdown-simplified">text</del>`
  - `==text==` to `<mark class="markdown-simplified">text</mark>`
  - `**text**` to `<strong class="markdown-simplified">text</strong>`
  - `_text_` to `<em class="markdown-simplified">text</em>`
- The `/var/www/konomi/00` implementation skips full `<a>...</a>` fragments and HTML tags before parsing Markdown, which reduces link-corruption risk.
- Generated `/var/www/konomi/00/*.htm` pages already include the Markdown note and rendered Markdown output.
- The `/var/www/2cha-core/core` copy differs from the `/var/www/konomi/00` copy and has different CSS behavior; this should be reviewed before treating them as interchangeable.

No production files were modified.

## 2026-06-17 Pixmicat Markdown Priority Update

Recorded the user's current direction for Pixmicat module work.

Status update:

- `/var/www/2cha-core/core/module/` is an incomplete integration path.
- That 2cha-core integration direction is on hold for now.
- It remains a possible future direction, but it is not the active implementation target.
- Immediate work should focus on the production Pixmicat module at `/var/www/konomi/00/module/mod_markdown_simplified.php`.
- The current compatibility baseline is the existing four simplified Markdown syntaxes: `~~text~~`, `==text==`, `**text**`, and `_text_`.

Files updated:

- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-17 Pixmicat Markdown Optimization Prepared

Prepared an optimized version of the production Pixmicat Markdown module in `/tmp/pixmicat_markdown_opt_20260617/`.

Prepared files:

- `/tmp/pixmicat_markdown_opt_20260617/module/mod_markdown_simplified.php`
- `/tmp/pixmicat_markdown_opt_20260617/module/css/markdown-simplified.css`
- `/tmp/pixmicat_markdown_opt_20260617/test_markdown_simplified.php`

Changes prepared:

- Added `VERSION = 1.3.1` to the module.
- Changed CSS cache busting from `?t=time()` to `?v=1.3.1` to avoid unnecessary cache churn.
- Kept the existing four syntax baseline only: `~~text~~`, `==text==`, `**text**`, and `_text_`.
- Tightened bold, strikethrough, and mark parsing so marker content cannot start or end with whitespace and cannot cross newlines.
- Added `tabindex="0"` to generated `<mark>` output so spoiler/highlight text can be focused.
- Updated CSS to make focused spoiler/highlight text readable and visible for keyboard/mobile interaction.

Validation:

- `php -l /tmp/pixmicat_markdown_opt_20260617/module/mod_markdown_simplified.php` passed.
- `/tmp/pixmicat_markdown_opt_20260617/test_markdown_simplified.php` passed 10 parser tests.

Production write status:

- Production was not modified.
- `/var/www/konomi/00/module/mod_markdown_simplified.php` is `linne056:nogroup 664`.
- `/var/www/konomi/00/module/css/markdown-simplified.css` is `nobody:nogroup 644`, so installing the CSS change requires root/sudo or owner adjustment.
- Per user instruction, sudo/root installation was not performed.

## 2026-06-17 Pixmicat Markdown Optimization Installed and Verified

The user approved and ran the root installation script for the active Pixmicat boards.

Installation scope:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Installed files:

- `module/mod_markdown_simplified.php`
- `module/css/markdown-simplified.css`

Backups confirmed:

- `/var/www/konomi/00/module/mod_markdown_simplified.php.bak-markdown-20260617`
- `/var/www/konomi/02/module/mod_markdown_simplified.php.bak-markdown-20260617`
- `/var/www/konomi/64/module/mod_markdown_simplified.php.bak-markdown-20260617`
- `/var/www/konomi/00/module/css/markdown-simplified.css.bak-markdown-20260617`
- `/var/www/konomi/02/module/css/markdown-simplified.css.bak-markdown-20260617`
- `/var/www/konomi/64/module/css/markdown-simplified.css.bak-markdown-20260617`

Post-install validation:

- `php -l` passed for all three installed module files.
- All three installed PHP module files have identical SHA-256 hash: `94839b8d113e45759a782925b3e892c7515db6cf15d39802de19c15579eafcbd`.
- All three installed CSS files have identical SHA-256 hash: `52f3ad8e4ed943757302412edd93025ed014dbad65b2bc4b0e96ac7d917929b1`.
- Installed PHP modules report `VERSION = 1.3.1`.
- Installed PHP modules generate `<mark class="markdown-simplified" tabindex="0">` for `==text==`.
- Installed CSS includes `:focus-visible` handling for mark/spoiler text.

No nginx reload was required.

## 2026-06-17 Pixmicat 64 Markdown Text Effects Test Prepared

Prepared a `/64/`-only test version of `mod_markdown_simplified`.

Scope:

- Target board: `/var/www/konomi/64` only.
- `/var/www/konomi/00` and `/var/www/konomi/02` are intentionally not included in this test rollout.
- This is a feature test for additional text effects; it is not yet the shared active-board baseline.

Prepared files:

- `/tmp/pixmicat_markdown_64_effects_20260617/module/mod_markdown_simplified.php`
- `/tmp/pixmicat_markdown_64_effects_20260617/module/css/markdown-simplified.css`
- `/tmp/pixmicat_markdown_64_effects_20260617/test_markdown_effects.php`
- `/tmp/install_pixmicat_64_markdown_effects_20260617.sh`

New test syntaxes:

- `[small]text[/small]`
- `[large]text[/large]`
- `[red]text[/red]`
- `[blue]text[/blue]`
- `[green]text[/green]`
- `[gray]text[/gray]`

Safety constraints:

- No arbitrary CSS.
- No arbitrary color values.
- No parameterized `[color=...]` syntax.
- Empty/whitespace-only bracket content is not converted.
- Multiline bracket content is not converted.
- Existing anchor-skipping behavior remains in place.

Validation:

- `php -l /tmp/pixmicat_markdown_64_effects_20260617/module/mod_markdown_simplified.php` passed.
- `/tmp/pixmicat_markdown_64_effects_20260617/test_markdown_effects.php` passed 16 parser tests.
- `bash -n /tmp/install_pixmicat_64_markdown_effects_20260617.sh` passed.

Production write status:

- The `/64/` test version has been prepared but not installed by Codex.
- Per user workflow, installation requires the user to run the sudo script manually.

## 2026-06-17 Pixmicat Markdown Text Effects Active-Board Script Prepared

After the `/64/` test direction was accepted, prepared a synchronized active-board install script for the same text-effect Markdown module.

Scope:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Prepared script:

- `/tmp/install_pixmicat_markdown_effects_all_active_20260617.sh`

Source files:

- `/tmp/pixmicat_markdown_64_effects_20260617/module/mod_markdown_simplified.php`
- `/tmp/pixmicat_markdown_64_effects_20260617/module/css/markdown-simplified.css`

Validation before script generation:

- `php -l /tmp/pixmicat_markdown_64_effects_20260617/module/mod_markdown_simplified.php` passed.
- `/tmp/pixmicat_markdown_64_effects_20260617/test_markdown_effects.php` passed 16 tests.
- `bash -n /tmp/install_pixmicat_markdown_effects_all_active_20260617.sh` passed.

Script behavior:

- Requires root/sudo.
- Backs up each active board's current PHP and CSS files with suffix `.bak-markdown-effects-all-20260617`.
- Installs the prepared module and CSS to all three active boards.
- Preserves intended per-board ownership/mode:
  - `00` PHP: `linne056:nogroup 664`
  - `02` PHP: `linne056:nogroup 644`
  - `64` PHP: `nobody:nogroup 644`
  - all three CSS files: `nobody:nogroup 644`
- Runs `php -l` after installation and prints installed ownership/modes and SHA-256 hashes.

Production write status:

- The script was prepared but not executed by Codex.

## 2026-06-17 Pixmicat Markdown Text Effects Installed and Verified

The active-board Markdown text effects script was run by the user and verified read-only afterward.

Installed scope:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Installed feature set:

- Existing syntax remains supported: `~~text~~`, `==text==`, `**text**`, `_text_`.
- New white-listed text-effect syntax is installed: `[small]text[/small]`, `[large]text[/large]`, `[red]text[/red]`, `[blue]text[/blue]`, `[green]text[/green]`, `[gray]text[/gray]`.
- Arbitrary CSS, arbitrary color values, parameterized `[color=...]`, empty bracket content, and multiline bracket content remain unsupported.

Validation:

- `php -l` passed for all three installed PHP module files.
- All three installed PHP module files have identical SHA-256 hash: `885307d072f8a7c594163c17bccbec9a8b2cebbb79da140487212df83753fd3e`.
- All three installed CSS files have identical SHA-256 hash: `070b736a53148532569b0d1c282d6381a593c84c6155d9ce5e3ab48819b96a8b`.
- Installed PHP modules report `VERSION = 1.4.0-64test`.
- Installed PHP modules include the new bracket parser methods and post-form syntax notes.
- Installed CSS includes `markdown-size-*` and `markdown-color-*` classes.
- Parser regression test `/tmp/pixmicat_markdown_64_effects_20260617/test_markdown_effects.php` passed 16 tests.

Backups confirmed:

- Each active board has `.bak-markdown-effects-all-20260617` backups for both `mod_markdown_simplified.php` and `markdown-simplified.css`.

No nginx reload was required.

## 2026-06-17 Pixmicat Active JS ID Color Rule Read-Only Check

Performed a read-only check of the active Pixmicat board JavaScript and CSS ID color rules.

Active script loading:

- `/var/www/konomi/00/inc_pixmicat.tpl` loads `js/script_optimized_with_zh_comments.js`.
- `/var/www/konomi/02/inc_pixmicat.tpl` loads `js/script.js`.
- `/var/www/konomi/64/inc_pixmicat.tpl` loads `js/script_optimized_with_zh_comments.js`.
- `/var/www/konomi/00/js/script_optimized_with_zh_comments.js` and `/var/www/konomi/64/js/script_optimized_with_zh_comments.js` have identical SHA-256 hash.
- `/var/www/konomi/02/js/script.js` is a different file but contains the same ID count/color-class logic.

ID behavior found:

- `initPost()` parses `ID:...` from `.now` and creates `<span class="id" data-id="...">`.
- `makeIDIndex()` indexes posts by thread OP and ID and enables hover popup for repeated IDs.
- `makeIDCount()` rewrites visible ID labels as `ID:foo(n/total)` when the same ID appears more than once in the same thread.
- `makeIDCount()` assigns color-level classes by total same-ID count:
  - `2-3`: `id3`
  - `4-5`: `id5`
  - `6-8`: `id8`
  - `9+`: `id9`

CSS color definitions:

- Light/default themes define ID classes in `/var/www/konomi/common/css/mainstyle.css` and `/var/www/konomi/common/css/2cat.css`.
- Dark theme defines ID classes in `/var/www/konomi/common/css/dark.css`.
- The bold rule for `.id3, .id5, .id8, .id9` is currently commented out in all inspected theme CSS files.

No production files were modified.

## 2026-06-16 Archive Video Player Fix Plan

Created `ARCHIVE_VIDEO_PLAYER_FIX_PLAN.md` — a detailed planning document for fixing the archive video player path bug.

Governance startup: `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md` and `ARCHIVE_TRAFFIC_AND_VIDEO_IMPACT_ASSESSMENT.md` reviewed before work began (both already read in this session).

No production PHP, HTML, nginx, symlinks, or media files were modified.

Document contents:

1. Minimum fix location: `archive.php` line ~50 (immediately after existing href rewrite, before file_put_contents on line ~68).
2. Two implementation options: Option A (hardcoded str_replace, recommended) and Option B (config-variable-based, higher silent-failure risk).
3. Impact scope: only future calls to archiveThread(); live page generation, player.php, images, and existing archive HTML are unaffected.
4. Staging test procedure: copy archive.php to project workspace, apply fix, run PHP test script (test_player_rewrite.php) without touching production; full archiveThread() integration test if staging environment available.
5. Batch repair requirement: existing 197 HTML files need separate batch repair; timing is after archive.php fix is validated in production, before Phase 4 cutover.
6. Batch repair dry-run commands: grep counts, sed dry-run preview, pre-repair verification — all read-only or stdout-only.
7. Actual batch repair command (sed -i): clearly marked as requiring explicit authorisation before execution.
8. Verification steps for both archive.php fix (test script PASS, new archive HTML inspection) and batch repair (grep count = 0 for live src, ≥197 for archive src, browser spot-check).
9. Rollback procedures: archive.php restore from dated backup; HTML restore from cp -a backup. Rollback trigger conditions listed.
10. Risk register: High (no backup before batch repair, sed false match, silent fix failure); Medium (line number drift, featureThread() companion risk, archive/src missing); Low (future code overwrite, no MP4 in test input).
11. Appendix: featureThread() and mod_archive companion risk check commands.

Decisions recorded:

- `DECISIONS.md`: archived the Option A fix choice and its rationale.

Files updated:

- `ARCHIVE_VIDEO_PLAYER_FIX_PLAN.md` (created)
- `PROJECT_MAP.md` (added pointer)
- `DECISIONS.md` (recorded fix option decision)
- `SESSION_LOG.md` (this entry)

No production files were modified.

## 2026-06-16 Archive Traffic and Video Player Impact Assessment

Created `ARCHIVE_TRAFFIC_AND_VIDEO_IMPACT_ASSESSMENT.md` as a read-only analysis of archive traffic measurement methods and the archive video player bug's impact on migration planning.

Governance startup completed: all required `.ai/` files were read before work began (`ARCHIVE_MIGRATION_MASTER_PLAN.md`, `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`, `STORAGE_MIGRATION_AUDIT.md`, `CURRENT_STATUS.md`).

No production files, nginx configuration, archive PHP, symlinks, or media files were modified.

Document contents:

1. How to measure archive traffic: nginx access log commands for archive/src, archive HTML, player.php; Cloudflare Analytics; gotchas for rotated logs and Cloudflare cache bypassing origin counts.
2. Data requirements for NAS vs R2 vs retain Linode decision: mandatory data set (origin requests/month, bytes/month, Cloudflare cache-hit rate, player.php context split); NAS origin gate criteria (cache-hit ≥ 80%, uplink ≥ 20 Mbps); R2 decision formula; conditions for retaining Linode.
3. Archive video player bug analysis:
   - 197 of 825 archive HTML files affected (23.9%).
   - Bug is MP4/WebM player links only; image display and MP4/WebM direct download links are correctly rewritten.
   - Images: not affected. Thumbnails: not affected. Direct video file links: not affected. Video player page links: affected.
   - Player bug is a hard pre-requisite for Phase 4 cutover.
4. Risk register: High (player bug unresolved before cutover, no rollback plan, R2 costs unmeasured, unstable home NAS as origin); Medium (Range request config, rsync slash errors, incomplete traffic measurement, featured/mod_archive player bug risk); Low (sync interruption, uid mismatch, timing errors).
5. "What happens if archive/src is removed today?" analysis:
   - All archive images: 404.
   - All archive MP4/WebM direct downloads: 404.
   - 76.1% of archive video player links: 404.
   - 23.9% (197 files, incorrectly rewritten): temporarily still works via live src — false stability.
   - Archive HTML page browsing and thumbnails: unaffected.
6. Minimum-cost traffic measurement plan: nginx log read-only shell script (no new tools needed), output to project workspace; 7-day snapshot first to check magnitude, 30 days for accurate estimates.
7. NAS vs R2 decision matrix template with data-fill-in format.
8. Appendix: note on featured/mod_archive player bug risk, with confirmation commands.

Files updated:

- `ARCHIVE_TRAFFIC_AND_VIDEO_IMPACT_ASSESSMENT.md` (created)
- `PROJECT_MAP.md` (added pointer)
- `SESSION_LOG.md` (this entry)

No production files were modified.

## 2026-06-16 Archive Migration Master Plan

Created `ARCHIVE_MIGRATION_MASTER_PLAN.md` as a formal migration planning document integrating all existing archive-related handoff evidence.

Governance startup completed: all `.ai/` files were read before work began (via full handoff package review at session start and the referenced documents listed in `ARCHIVE_MIGRATION_PLAN.txt`).

Source documents synthesized (no fresh production measurements performed):

- `STORAGE_MIGRATION_AUDIT.md`
- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`
- `ARCHIVE_RSYNC_MIRROR_PLAN.md`
- `NAS_INFRASTRUCTURE_ASSESSMENT.md`
- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`
- `ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`

Document contents:

1. Current-state summary (source path, size, file count, recent growth, VPS storage layout, current Linode cost).
2. Architecture diagram (VPS / nginx / symlink / Linode Block Storage relationships).
3. Archive workflow (archiveThread() flow, live page link generation, player.php behavior).
4. Known blockers (archive player bug as hard blocker, live media coupling, missing traffic data, unconfirmed NAS network conditions).
5. Option comparison table (NAS mirror, NAS proxy origin, R2, NAS+R2 hybrid).
6. Cost analysis (Linode $7.90–8.00/month; R2 archive ~$0.45/month storage; request charge risk quantified).
7. Risk register (high/medium/low).
8. Rollback plans per phase.
9. Recommended implementation sequence (Phase 0 preparation → Phase 1 NAS mirror → Phase 2 player bug fix → Phase 3 R2 offsite → Phase 4 production cutover → Phase 5 Linode volume retirement).
10. Phase 1–N roadmap (ASCII flowchart).
11. Acceptance criteria per phase (checklist format).
12. 16 open questions.
13. Claude's assessment: agrees with Codex's migration direction; adds three supplementary recommendations:
    - Prefer R2 over NAS as primary production serving origin.
    - Treat Phase 2 player bug fix as a hard pre-requisite for Phase 4, not optional.
    - Start traffic measurement in Phase 0 in parallel with Phase 1, not after Phase 3.

Files updated:

- `ARCHIVE_MIGRATION_MASTER_PLAN.md` (created)
- `PROJECT_MAP.md` (added pointer)
- `SESSION_LOG.md` (this entry)

No production files were modified.

## 2026-06-16 Archive Video Player Path Review

Performed a read-only investigation of archived MP4/WebM player links that still point at `/virtuelles/src/` instead of `/virtuelles/archive/src/`.

Production files inspected read-only:

- `/srv/majeur/inc/archive.php`
- `/srv/majeur/inc/functions.php`
- `/srv/majeur/inc/config.php`
- `/srv/majeur/inc/mod/pages.php`
- `/srv/majeur/templates/post/image.html`
- `/srv/majeur/templates/post/fileinfo.html`
- `/srv/majeur/player.php`
- selected generated files under `/srv/majeur/virtuelles/archive/res`

Key findings:

- `buildThread()` generates live thread HTML from `thread.html` and `Post`/`Thread` rendering, then writes it to `res/{thread}.html`.
- `post/image.html` emits MP4/WebM links as `player.php?v={config.uri_img}{post.file}`.
- `Archive::archiveThread()` reads the live thread HTML and rewrites `src="/{board}/...` and `href="/{board}/...` prefixes into archive paths.
- The current rewrite does not catch `/virtuelles/src/` when it appears inside the `player.php?v=` query parameter.
- `player.php` reads `$_GET['v']` and emits it directly as the video source; it does not know live/archive context.
- Current observed count remains `197` archived HTML files containing `player.php?v=/virtuelles/src/` and `0` containing `player.php?v=/virtuelles/archive/src/`.
- Minimal future fix should be a targeted rewrite inside `Archive::archiveThread()`, not a first-pass change to `player.php`.
- Existing archive HTML should be batch-repaired eventually, after backup and staging validation.

Files updated:

- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-16 Archive Storage Architecture Review

Performed a read-only architecture review of whether Linode Block Storage for `/mnt/debian3/virtuelles/archive/src` can be replaced by NAS mirror, NAS origin through nginx proxy, Cloudflare R2, or NAS+R2 hybrid architecture.

Governance startup completed by reading the requested handoff documents plus `PROJECT_OVERVIEW.md`, `DECISIONS.md`, and `SESSION_LOG.md`.

No fresh production-path measurement was performed in this review. The review synthesizes existing recorded evidence:

- Archive source is about `39.824 GiB` / `42,760,238,655` logical bytes.
- Archive source has `58,545` files.
- Recent recorded growth is about `0.739 GiB` over 30 days.
- Current Linode volume cost estimate is about `$7.90-$8.00/month`.
- R2 archive-only storage estimate is about `$0.45/month` before request charges.
- Existing archived video player links need to be fixed or accounted for before removing the Linode archive media copy.

Key conclusions:

- NAS rsync mirror-only is the best immediate step and has low production risk, but no immediate Linode cost saving.
- NAS production origin through VPS nginx proxy/cache is feasible later but should follow mirror validation, home-network checks, cache/Range testing, and rollback planning.
- Cloudflare R2 is a strong archive sync/offsite-storage candidate; production serving depends on measured request volume and CDN cache behavior.
- NAS + R2 hybrid is the preferred strategic direction: NAS for recovery, R2 for offsite/object storage, then measured production serving cutover.
- Do not modify production nginx, archive code, symlinks, or Linode volume allocation yet.

Files updated:

- `ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-16 Handoff Package Sync to VPS

Synced the updated local handoff package back to the VPS with `rsync`.

Approved command:

```text
rsync -av --itemize-changes --human-readable -e "ssh -F none -i /home/linne056/.ssh/debian13_vps" /home/linne056/projects/zawarudo-board/.ai/ linne056@100.109.219.21:/home/linne056/codex-test/projects/zawarudo-board/.ai/
```

Execution notes:

- First non-escalated attempt failed due sandbox network restriction: `socket: Operation not permitted`.
- The same command was rerun with approved network escalation and completed successfully.

Successful rsync itemized output:

- `.d..t...... ./`
- `<f.st...... CURRENT_STATUS.md`
- `<f+++++++++ NAS_INFRASTRUCTURE_ASSESSMENT.md`
- `<f.st...... NEXT_ACTIONS.md`
- `<f.st...... OPEN_QUESTIONS.md`
- `<f.st...... PROJECT_MAP.md`
- `<f.st...... SESSION_LOG.md`

Transfer summary:

- Sent `24.54K` bytes.
- Received `445` bytes.
- Total source size was `131.37K`.
- `NAS_INFRASTRUCTURE_ASSESSMENT.md` was created on the VPS.
- Existing handoff documents listed above were overwritten/updated on the VPS by newer local copies.

No production application files were modified.

## 2026-06-15

Created an English local project-management handoff package under:

`~/codex-test/projects/zawarudo-board/.ai/`

Read and followed:

`~/codex-test/Project_Plan.md`

Read-only observations performed:

- Listed files and directories under `/srv/majeur`.
- Listed files and directories under `/var/www/konomi/00`.
- Checked that `/srv/majeur` is not a Git repository in this deployment path.
- Checked for `/var/www/konomi/00/module/mod_api.php`; it was not present in this observation.
- Read `/srv/majeur/inc/api.php`.
- Confirmed `rg` is installed at `/usr/bin/rg` and reports ripgrep 14.1.1.
- Searched API-related PHP references with `rg`.

Findings recorded:

- Bazukachan has 4chan-compatible API generation code.
- Bazukachan has generated `catalog.json`, `threads.json`, page JSON, and `res/{thread_id}.json` files.
- Bazukachan `post.php` has partial `json_response` support.
- No confirmed standalone `post/{id}`, public search JSON API, or `boards.json` implementation.
- Pixmicat API work must be treated as a separate module-line task.

Files created or updated for this handoff:

- `PROJECT_OVERVIEW.md`
- `CURRENT_STATUS.md`
- `PROJECT_MAP.md`
- `DECISIONS.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`
- `BAZUKACHAN_NOTES.md`
- `PIXMICAT_NOTES.md`

No production files were modified.

## 2026-06-16 NAS Infrastructure Assessment

Performed a read-only NAS infrastructure assessment for the Zawarudo/Bazukachan archive media path.

Governance startup completed by reading the `.ai/` handoff package before analysis.

Current-session limitation:

- `/srv/majeur`, `/mnt/debian3`, and the previous production nginx site files were not exposed in the current sandbox view.
- Fresh production-path `df`, `du`, and `find` measurements could not be repeated.
- The assessment uses the existing 2026-06-16 recorded audit values from `STORAGE_MIGRATION_AUDIT.md`, `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`, and `ARCHIVE_RSYNC_MIRROR_PLAN.md`.

Key conclusions recorded:

- NAS archive mirror/backup suitability is high for `/mnt/debian3/virtuelles/archive/src`.
- NAS archive production-origin suitability is conditional and should follow mirror validation, home-network checks, proxy/cache testing, and rollback planning.
- VPS nginx proxy/cache is preferable to direct public redirects if a home NAS is used for serving.
- Cloudflare R2 is a strong sync/offsite-storage candidate for archive media, but serving economics depend on request volume and cache hit rate.
- Recommended NAS capacity reservation is `80-100 GiB` for archive mirror use, with `150 GiB+` preferable for delete quarantine, cache staging, or future media trees.
- Initial mirror transfer is about `39.824 GiB` / `42.76 GB`; recent recorded archive growth was about `0.739 GiB` over 30 days.

Files updated:

- `NAS_INFRASTRUCTURE_ASSESSMENT.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `OPEN_QUESTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-16 Archive Rsync Mirror Plan

Created a read-only implementation plan for mirroring `/mnt/debian3/virtuelles/archive/src` to a home Debian 13 NAS with `rsync`.

Governance startup completed by reading the `.ai/` handoff package before analysis.

Read-only source observations:

- Source path: `/mnt/debian3/virtuelles/archive/src`.
- Public symlink path: `/srv/majeur/virtuelles/archive/src`.
- Logical bytes: `42,760,238,655`.
- Logical size: `39.824 GiB`.
- File count: `58,545`.
- Average file size: about `713 KiB`.
- Last 30 days by mtime: `484` files, `0.739 GiB`.
- Last 90 days by mtime: `1,373` files, `1.341 GiB`.

Plan recommendations:

- Use NAS pull from VPS over SSH as the preferred topology.
- Start with mirror/backup only; do not make the NAS production origin in this phase.
- Prefer systemd timer over cron for recurring sync.
- Start without `--delete`; choose delete/retention policy before exact mirror mode.
- Validate with counts, total bytes, metadata manifests, and sample checksums.
- Keep production serving, nginx, symlinks, and archive logic unchanged.

Files updated:

- `ARCHIVE_RSYNC_MIRROR_PLAN.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `OPEN_QUESTIONS.md`
- `SESSION_LOG.md`

No `rsync` command was executed. No production files were modified.

## 2026-06-16 Archive NAS Migration Assessment

Performed a read-only assessment of moving `/srv/majeur/virtuelles/archive/src` to a home Debian 13 NAS using `rsync`, nginx redirect/proxy, or archive logic changes.

Files/code inspected:

- `/srv/majeur/virtuelles/archive`
- `/srv/majeur/inc/archive.php`
- `/srv/majeur/inc/config.php`
- `/srv/majeur/templates/post/image.html`
- `/srv/majeur/player.php`

Key findings:

- `/srv/majeur/virtuelles/archive/src` is a symlink to `/mnt/debian3/virtuelles/archive/src`.
- Archive original media is about `40G`; archive `res` and `thumb` on the root filesystem are about `2.2G` total.
- `Archive::archiveThread()` copies static live thread HTML/JSON and media, then rewrites normal `src`/`href` links into archive paths.
- Existing archived video player links are incomplete: `197` archived HTML files still contain `player.php?v=/virtuelles/src/`, and `0` contain `player.php?v=/virtuelles/archive/src/`.
- Recommended first step is home NAS `rsync` mirror/backup, then a same-origin VPS nginx proxy/cache prototype for `/virtuelles/archive/src/`.
- Direct user-facing redirect to the home NAS is higher risk than a VPS proxy/cache path.

Files updated:

- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `NEXT_ACTIONS.md`
- `OPEN_QUESTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-16 Storage Cost Direction Follow-up

Added a cost-direction note comparing the current Linode/Akamai Block Storage volume, Cloudflare R2, and a local Debian 13 host with `rsync`.

Key conclusions recorded:

- Current `79-80G` Linode/Akamai Block Storage volume is roughly `$7.90-$8.00/month` at `$0.10/GB-month`.
- Cloudflare R2 Standard storage for the current `62G` used footprint is roughly `$0.78/month` storage-only after the `10 GB-month` free tier, before request charges.
- R2 request charges can dominate if uncached asset reads are high; CDN caching must be measured before moving active media.
- A local Debian 13 host is safest first as a backup target, then possibly as cold archive storage. It is risky as a direct production replacement for active symlinked media without proxy/cache and rollback design.

Files updated:

- `STORAGE_MIGRATION_AUDIT.md`
- `NEXT_ACTIONS.md`
- `OPEN_QUESTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-16 Storage Migration Audit

Performed a read-only VPS storage audit for `/` and `/mnt/debian3` per `Storage_Migration_Audit.md`.

Commands used included:

- `df -h`
- `findmnt`
- `mount`
- `du -h --max-depth=1 -x`
- `find`
- `rg`
- `ls`
- `stat`
- `ps aux`
- `lsof +D /mnt/debian3`
- `fuser -vm /mnt/debian3`

Key findings:

- `/` is `25G`, `20G` used, `3.8G` available.
- `/mnt/debian3` is `79G`, `62G` used, `13G` available.
- `/mnt/debian3` is mostly static/uploaded media, led by `/mnt/debian3/virtuelles` (`58G`) and `/mnt/debian3/konomi` (`3.9G`).
- `/mnt/debian3/virtuelles/archive/src` is the largest migration candidate at about `40G`.
- `/srv/majeur/virtuelles/src` and `/srv/majeur/virtuelles/archive/src` symlink to `/mnt/debian3`.
- `/var/www/konomi/69_stop/src` symlinks to `/mnt/debian3/konomi/69/src`.
- Nginx roots are `/srv/majeur` and `/var/www/konomi`, so `/mnt/debian3` media is served indirectly through symlinked paths.
- `lsof +D /mnt/debian3` showed no open files; `fuser -vm /mnt/debian3` showed only the kernel mount at audit time.
- No database, backup archive, log, temp, or cache files were identified on `/mnt/debian3` by extension/path scans.
- Docker inspection was skipped by user instruction.

Permission limits:

- `/mnt/debian3/lost+found`, `/opt/majeur-carousel`, `/var/lib/docker`, `/var/lib/containerd`, selected system-private directories, and selected MariaDB data directories were not readable.
- `systemctl list-units` could not connect to the system bus in the sandbox.
- `sudo -n` required a password.

Files updated:

- `STORAGE_MIGRATION_AUDIT.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-15 Tomari-Style Site Mascot Character Requirements

Analyzed the upstream `tomari-guruguru` project structure for future replacement of original Tomari assets with an original 2D site mascot.

Governance startup completed by reading all `.ai/` files before analysis.

External project facts recorded:

- `src/character-config.js` centralizes character image path configuration.
- The default runtime path is `slices2/{sheet}/r{row}c{col}.webp`.
- The app uses `rows: 5` and `cols: 5`.
- The complete sheet set is `A` through `F`.
- `guruguru.html` uses eyes-open/mouth-closed and eyes-closed/mouth-closed states.
- `talk.html` uses eyes-open/eyes-closed plus mouth closed, half-open, and open states.
- `tools/slice_character_sheets.py` slices six source sheets into runtime frames.
- The source sheet specification is `4500 x 4500` transparent PNG, `5 x 5` grid, `900 x 900` nominal cells.
- The slicer defaults to `1200 x 1200` output frames and WebP output.

Findings recorded:

- Future work must not use original Tomari character/audio assets.
- Full talk mode requires six sheets and 150 slices.
- Minimum homepage guruguru with blink requires `A` and `D`, 50 slices.
- A no-blink prototype can use `A` only, 25 slices, with code/config adjustment.
- A reduced `3 x 3` direction prototype is feasible but requires code/config changes.
- Recommended local asset workspace is `~/codex-test/projects/zawarudo-board/assets/character/site-mascot/`.

Files updated:

- `TOMARI_CHARACTER_REQUIREMENTS.md`
- `CURRENT_STATUS.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `PROJECT_MAP.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-15 Konomi Homepage Tomari Guruguru Read-Only Analysis

Performed a read-only analysis of `/var/www/konomi` homepage structure and feasibility of integrating `https://github.com/rotejin/tomari-guruguru`.

Governance startup completed by reading all `.ai/` files before analysis.

Local files observed:

- `/var/www/konomi/index.html`
- `/var/www/konomi/index2.html`
- `/var/www/konomi/index3.html`
- `/var/www/konomi/menu.html`
- `/var/www/konomi/mainmenu.htm`
- `/var/www/konomi/common/js/menu.js`
- `/var/www/konomi/common/css/mainstyle.css`
- `/var/www/konomi/styles/main.css`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/lib/lib_common.php`
- `/var/www/konomi/00/lib/lib_pms.php`
- `/var/www/konomi/00/config.php`
- `/var/www/konomi/00/module/mod_catalog.php`

External project facts recorded from the upstream GitHub repository:

- Tomari Guruguru uses React 18 and Vite 8.
- Upstream build requires Node.js `^20.19.0 || >=22.12.0`.
- Upstream app has `index.html`, `guruguru.html`, and `talk.html` entry pages.
- Upstream Vite build base is `/tomari-guruguru/`.
- Built output should be suitable for static hosting.
- Upstream program code is MIT, but bundled character/audio assets are separately restricted and require rights review or replacement.

Findings:

- Root Konomi homepage is `/var/www/konomi/index.html`, a legacy frameset loading `menu.html` and `mainmenu.htm`.
- `/var/www/konomi/index2.html` is the mobile/simple homepage variant.
- `/var/www/konomi/index3.html` is a non-frame homepage variant but does not appear to be the root entry.
- Pixmicat `/00` homepage is generated as `/var/www/konomi/00/index.htm` from `/var/www/konomi/00/inc_pixmicat.tpl`.
- Pixmicat pages have module hook points including `Head`, `Toplink`, `PostInfo`, `PostForm`, `Foot`, and `ModulePage`.
- Root homepage files are static and do not use Pixmicat hooks.

Recommendation recorded:

- Prefer a same-origin independent static subdirectory such as `/tomari-guruguru/`.
- Add a normal homepage link first.
- Use iframe embedding only after testing frame sizing, HTTPS, and microphone permissions.
- Avoid direct React embedding into Konomi/Pixmicat pages as the first implementation path.

Files updated:

- `KONOMI_HOMEPAGE_TOMARI_GURUGURU_ANALYSIS.md`
- `PROJECT_MAP.md`
- `CURRENT_STATUS.md`
- `DECISIONS.md`
- `OPEN_QUESTIONS.md`
- `NEXT_ACTIONS.md`
- `SESSION_LOG.md`

No production files were modified.

## 2026-06-15 Project Governance Policy Update

Read and followed:

`~/codex-test/Project_Plan_v2.md`

Confirmed `rg` is installed and available:

- Path: `/usr/bin/rg`
- Version: ripgrep 14.1.1

Updated the handoff package to promote the workflow from guidance to mandatory project governance policy.

Files updated:

- `PROJECT_OVERVIEW.md`: added `Project Governance Policy` with mandatory startup, shutdown, documentation-first, source-of-truth, project separation, and contributor requirements.
- `DECISIONS.md`: recorded the adoption of the mandatory Project Governance Policy as a project decision.
- `CURRENT_STATUS.md`: recorded that the handoff package now contains mandatory governance and is the primary source of truth.
- `OPEN_QUESTIONS.md`: marked the source-of-truth question as resolved.
- `NEXT_ACTIONS.md`: aligned startup and documentation maintenance language with the mandatory governance policy.
- `SESSION_LOG.md`: recorded this update.

No production files were modified.

## 2026-06-15 Change Control Policy Update

Added a mandatory Change Control Policy to the handoff package.

Files updated:

- `PROJECT_OVERVIEW.md`: added `Change Control Policy` under `Project Governance Policy`.
- `DECISIONS.md`: recorded adoption of the Change Control Policy.
- `CURRENT_STATUS.md`: recorded that Change Control Policy is now part of governance.
- `NEXT_ACTIONS.md`: clarified that future work items must be recorded before they become project backlog.
- `SESSION_LOG.md`: recorded this update.

Policy recorded:

- No architectural decision is considered accepted until it is recorded in `DECISIONS.md`.
- No implementation task is considered complete until `SESSION_LOG.md` has been updated.
- No future work item may be added without being recorded in `NEXT_ACTIONS.md`.

No production files were modified.

## 2026-06-22 Thread Card Reply Button Analysis

Read-only analysis of adding a second `[回應]` (reply) link at the bottom of each
Pixmicat thread's OP card on the generated list pages (`index.htm` + pagination).
Scoped to the `THREAD` block + `{$REPLYBTN}`; the `thread-bottom-reply` /
`THREADSEPARATE` + `{$RESTO}` / `MAIN` approaches were explicitly excluded.

Findings:

- `index.htm` thread = `inc_pixmicat.tpl` `THREAD` block (lines 182-190, OP card only).
- `{$REPLYBTN}` is a valid THREAD label (`pixmicat.php:543`) and can be reprinted,
  guarded with `&IF($REPLYBTN,…)` like the existing `&IF($IMG_BAR,…)`/`&IF($CATEGORY,…)`.
- `{$REPLYBTN}` is non-empty only when `!$resno && !$i` (`pixmicat.php:481-483`), so the
  bottom button appears only on list pages, never on `pixmicat.php?res=xxxx` (where
  `$resno` is truthy) and never via AJAX expansion (`mod_ajax.php` never sets `$REPLYBTN`).
- Production templates on boards 00/02/64 are owned by `linne056` and writable without
  sudo; applying the template edit does NOT require sudo. A prior apply (00:55) was
  rolled back (00:56); production is on the clean baseline (0 `thread-reply-bottom`).

Files added:

- `THREAD_CARD_REPLY_BUTTON_PLAN.md`: full read-only analysis, proposed diff, placement
  caveat, and staging/safety notes.

Caveat recorded: the THREAD block is the OP card only, so the button lands at the bottom
of the OP card (above reply summaries), not after the last reply. Confirm interpretation
with requester before any apply.

No production files were modified.

## 2026-06-22 Thread Card Reply Button v2 — Position Approved, Artifacts Staged

Requester approved position `OP → reply summaries → [回應] → THREADSEPARATE`. Completed
the requested cross-board read-only audit and produced staging artifacts.

Audit results:

- `pixmicat.php` on 00/02/64 are NOT identical overall, but `arrangeThread()` is
  byte-identical on all three (md5 `7e1405ea…`), only at different line offsets.
- The patch point (after the post loop, before `THREADSEPARATE`, gated by `!$resno`)
  drives `index.htm`, `1.htm`, `2.htm`, and `mode=remake` (all `updatelog()` with
  `$resno==0`), and does NOT affect `pixmicat.php?res=xxxx` (`$resno` truthy) nor
  `mod_ajax.php` reply expansion (does not call `arrangeThread`).

Artifacts (staging only, NOT applied):

- `staging/reply-after-summary-20260622/` with `original/`, `patched/`, `diff/` for boards
  00/02/64 and `rollback_reply_after_summary.sh`.
- All three patched files pass `php -l`.
- No apply script produced (per task). Production unchanged (0 `thread-reply-bottom`).

Plan doc `THREAD_CARD_REPLY_BUTTON_PLAN.md` updated with the v2 audit and confirmed diff.

No production files were modified.

## 2026-06-22 Thread Card Reply Button v2 — APPLIED to production

Requester approved the change. Applied the `!$resno` bottom-`[回應]` insertion to
production `/var/www/konomi/{00,02,64}/pixmicat.php`.

- All three production files now contain the patch (1 occurrence of `thread-reply-bottom`
  each) and pass `php -l`; each is byte-identical to the staged `patched/` copy.
- Pre-apply integrity check confirmed production matched the staged `original/` before
  overwrite.
- Backup note: a co-located `*.bak` could NOT be created because
  `/var/www/konomi/{00,02,64}/` directories are not writable by `linne056` (only the
  existing `pixmicat.php` files are writable). Pre-patch originals are preserved in:
  - `staging/reply-after-summary-20260622/original/pixmicat.php.{00,02,64}`
  - `backups/reply-after-summary-20260622/pixmicat.php.{00,02,64}.orig`
- Rollback: `staging/reply-after-summary-20260622/rollback_reply_after_summary.sh`.

PENDING: static pages (`index.htm`, `N.htm`) are not yet regenerated. Regeneration must
run as www-data via the web (`pixmicat.php?mode=remake`, admin panel link) or will happen
naturally on the next post; `linne056` cannot write the `.htm` files (dir not writable).
Until then the bottom `[回應]` will not be visible on already-generated pages.

## 2026-06-22 Thread Card Reply Button v2 — VERIFIED LIVE

Requester regenerated the static pages and confirmed the bottom `[回應]` link now appears
at the end of each thread's reply summary on the list pages (`index.htm` / `N.htm`) across
boards 00/02/64. Feature is live and working as intended.

Final state:

- Production `pixmicat.php` (00/02/64): patched, `php -l` clean, button rendering on list
  pages; single-thread (`?res=xxxx`) and AJAX reply expansion confirmed unaffected by design.
- Task `thread-card-reply-button` / `THREAD_CARD_REPLY_BUTTON_PLAN_v2.md`: COMPLETE.
- Backups retained: `backups/reply-after-summary-20260622/` and
  `staging/reply-after-summary-20260622/original/`.
- Rollback available: `staging/reply-after-summary-20260622/rollback_reply_after_summary.sh`
  (followed by a `mode=remake` regeneration if ever used).
- Superseded/abandoned: the earlier template-based `staging/thread-card-reply-bottom-20260622`
  (wrong position: OP → button → replies). Do not apply it.

No further action required.

## 2026-06-22 Thread Bump & Sage Policy — Read-Only Analysis

Read-only audit of the bump/sage/sort/reply-limit/deletion model on Konomi boards
00/02/64 (SQLite3 backend). No production changes.

Key findings:

- Bump decision: `pixmicat.php:984-992` (`$age`); action: `pio.sqlite3.php:429-434`
  `UPDATE ... SET root=:now WHERE no=:resto`.
- Sage: `pixmicat.php:987` `stristr($email,'sage')` (+ `CLEAR_SAGE` strip at `:420`).
- Sort key: `root` column; `fetchThreadList` `ORDER BY root DESC` (`pio.sqlite3.php:295`).
- Reply limit: `MAX_RES=500`/`MAX_AGE_TIME=0` (config), checked at `pixmicat.php:987-988`;
  only stops bumping, does not block posting.
- Deletion does NOT recalc bump: `removePosts` (`pio.sqlite3.php:364-381`) only DELETEs;
  `usrdel` doesn't even regenerate list pages → bump-then-delete sorting abuse is open.
- Recompute is column-free and exact ONLY if sage is removed (use `MAX(time)` of survivors);
  with sage retained it needs a new per-reply bump column.

Recommendation recorded: Plan A (remove sage / always bump) wrapped as a reversible
`FORCE_BUMP` config flag (gives Plan B's admin toggle for free) + Plan C (recompute `root`
in `removePosts` + regenerate after delete). No DB schema migration. Root not required to
apply (files writable by linne056).

Doc added: `THREAD_BUMP_AND_SAGE_POLICY_PLAN.md` (full Q1-Q9 analysis + comparison).
Awaiting plan selection before generating staging patched/apply/rollback artifacts.

No production files were modified.

## 2026-06-22 Thread Ordering Rework Phase 1 — Staged (NOT applied)

Requester selected full Plan A (remove sage, no admin toggle) + Plan C (recompute root on
deletion), no new column, no migration. Generated staging artifacts for boards 00/02/64.

Changes (3 files × 3 boards):

- `config.php`: `MAX_RES → 0`; `MAX_AGE_TIME → 0` (00 already 0; 02 & 64 were 168h and had
  to be zeroed so "all replies always bump" actually holds on those boards).
- `pixmicat.php`: bump decision drops the `!stristr($email,'sage')` term → every reply bumps.
- `lib/pio/pio.sqlite3.php` `removePosts()`: capture affected threads pre-DELETE, then set
  surviving OP `root = MAX(time)` of remaining posts (column-free, exact under always-bump).

Verification: all 9 patched files pass `php -l`; apply/rollback pass `bash -n`. Production
untouched (no patch marker, MAX_RES still 500/100/300). Root NOT required to apply.

Artifacts: `staging/thread-ordering-rework-phase1-20260622/` (original/, patched/, diff/,
apply + rollback scripts). Apply does a pre-flight integrity check, backs up production into
a timestamped dir, then copies patched files; both scripts remind to run `mode=remake`.

Doc updated: `THREAD_BUMP_AND_SAGE_POLICY_PLAN.md` (Phase 1 Implementation section).

No production files were modified.

## 2026-06-22 Thread Ordering Rework Phase 2 — Autosage analysis (analysis only)

Requester switched the design from "always bump" to 4chan-style autosage. Read-only
analysis; no production or staging code generated this round.

Findings:

- `MAX_RES` is ALREADY an autosage limit: `postCount($resto) <= MAX_RES` gates bump only
  (posting always allowed); `postCount` = OP+replies, checked before insert. So Phase 2 =
  Phase 1 without zeroing MAX_RES, plus a corrected deletion recalc.
- Phase 1 staging is now partly WRONG for Phase 2 (MAX_RES=0 and `MAX(time)` recalc would
  re-bump autosaged threads). Do NOT apply the Phase 1 package as-is.
- `mode=remake` rebuilds page order from stored `root` only; it does not recompute bump/
  autosage, so the recalc must stay in `removePosts()`.
- Correct column-free recalc: order remaining thread posts by `no` ASC, take rank
  `min(MAX_RES+1, count)`, use its `time` as `root` (reconstructs the autosage cutoff).
- No new config param required; MAX_RES suffices.

Recommendation: Option A (repurpose MAX_RES as the autosage limit; optional `AUTOSAGE_LIMIT`
alias + comment) over Option B (add AUTOSAGE_LIMIT, keep MAX_RES) — lowest maintenance,
highest compatibility, no schema change. B only if a separate hard reply cap is wanted.

Doc updated: `THREAD_BUMP_AND_SAGE_POLICY_PLAN.md` (Phase 2 section with full A/B comparison
and the corrected recalc formula). Awaiting approval before generating Phase 2 artifacts.

No production files were modified.

## 2026-06-22 Thread Ordering Rework Phase 2 — Option A staged (NOT applied)

Requester approved Option A; generated the autosage staging package for boards 00/02/64.

Changes:

- `pixmicat.php` ×3: remove sage term, KEEP `postCount<=MAX_RES` (MAX_RES stays 500/100/300
  as the autosage threshold).
- `config.php` ×2 (02/64): `MAX_AGE_TIME → 0` (correctness: recalc models only the count
  rule; MAX_RES must be the sole bump gate). MAX_RES untouched.
- `lib/pio/pio.sqlite3.php` ×3: `removePosts()` rank-based autosage recompute —
  `root = time of post at no-ASC rank min(MAX_RES+1,count)` (newest if MAX_RES==0), positional
  placeholders, column-free.

Verification: 8 patched files pass `php -l`; apply/rollback pass `bash -n`; in-memory SQLite
test confirmed the recalc. Production untouched.

700→499 question answered: YES, the thread leaves autosage and re-bumps to the newest
*remaining* (older) reply's timestamp once count ≤ MAX_RES+1; 700→600 stays autosaged.
Un-autosage-on-deletion is inherent to a stateless rule with no new schema; "sticky"
autosage would need a new column (excluded).

Artifacts: `staging/thread-ordering-rework-phase2-20260622/` (original/patched/diff +
apply_thread_ordering_rework_phase2.sh + rollback_thread_ordering_rework_phase2.sh).
Phase 1 package is superseded — do not apply it.

Doc updated: `THREAD_BUMP_AND_SAGE_POLICY_PLAN.md` (Phase 2 Implementation section).

No production files were modified.

## 2026-06-22 Thread Ordering Rework Phase 2 — apply ABORTED + rolled back

Ran the Phase 2 apply (requester approved). It failed partway and was restored.

What happened:

- Pre-flight passed (production == staged originals; clean baseline).
- Apply patched 5 files (00/pixmicat, 00/pio, 02/config, 02/pio, 02/pixmicat) then ABORTED
  at `64/config.php`: "Permission denied".
- Root cause: `/var/www/konomi/64/config.php` is owned by **www-data**, mode 644, so
  `linne056` (group www-data) cannot write it. (00/02 config.php are owned by linne056.)
  The other 64 files — `64/pixmicat.php` (linne056) and `64/lib/pio/pio.sqlite3.php`
  (www-data, group-writable) — ARE writable. So only `64/config.php` is the blocker.
- Recovery: targeted restore of the 5 modified production files from staging `original/`
  (the stock `rollback` script could not be used as-is because it also rewrites the
  unwritable `64/config.php`). Verified all 8 target files byte-identical to staged
  originals; no patch markers; MAX_AGE_TIME back to 168 on 02/64. Production is a consistent
  clean baseline again.

Lesson: writability was only checked on board 00 earlier; ownership/perms must be verified
per board per file before apply. (Pre-flight should also test write access, not just
content match.)

Decision: requester chose to PAUSE — no changes applied; production stays at clean baseline.

Open options for resuming Phase 2 on board 64's MAX_AGE_TIME (kept in PLAN doc):
1. (no root) Re-stage so the age-stop is neutralised in `pixmicat.php` (writable on all
   boards) instead of editing `config.php`; leave config untouched. Uniform across boards.
2. Keep config-based approach + a sudo step for `64/config.php` only.
3. Pause (current).

No production files remain modified.

## 2026-06-22 Thread Ordering Rework Phase 2 — APPLIED (after permission fix)

Requester ran `fix_permissions_sudo.sh` (normalized the 9 target files to
`linne056:www-data` 664; `64/config.php` was owned by www-data 644 and is now writable),
then applied Phase 2. Verified the full apply:

- All 8 patched files (pixmicat+pio ×3, config ×2) are byte-identical to staging `patched/`
  on boards 00/02/64 — complete and consistent.
- All 9 production files pass `php -l`.
- Live behavior: user sage removed; replies bump while thread post count ≤ MAX_RES
  (500/100/300); past that → autosage (still postable, no bump); `MAX_AGE_TIME=0` on all
  boards so MAX_RES is the sole bump gate; `removePosts()` rank-based root recompute active
  for future deletions.

Backups / rollback:
- `staging/thread-ordering-rework-phase2-20260622/apply-backup-20260622-022717/` (pre-apply
  snapshot of the successful run; == clean baseline).
- `staging/thread-ordering-rework-phase2-20260622/original/` (clean baseline copies).
- `rollback_thread_ordering_rework_phase2.sh` (now works for all 8 files since 64/config.php
  is writable).
- (`apply-backup-20260622-021724/` is the earlier aborted partial run's snapshot.)

Permission script added: `fix_permissions_sudo.sh`.

PENDING (manual, by requester): regenerate static pages per board to reflect new ordering —
`https://2cha.org/{00,02,64}/pixmicat.php?mode=remake`. Not auto-run per instruction.

Status: Phase 2 COMPLETE in production; awaiting manual remake.

## 2026-06-22 Autosage threshold unified to 300 on all boards

Requester: set the autosage ("force-sink") threshold MAX_RES to 300 on every board.
Changed `00` (500→300) and `02` (100→300); `64` already 300. Applied in place via Python
truncate-write (the dirs are not writable, so `perl -i`/temp-file edits fail; the config
files themselves are writable). All three `config.php` pass `php -l`. MAX_RES now = 300 on
00/02/64; it feeds both the autosage bump cutoff and the `removePosts()` rank-based recalc.

Backup + rollback: `staging/maxres-300-all-20260622/before/config.php.{00,02,64}` and
`rollback_maxres.sh`. Takes effect for new posts immediately; existing threads' `root` is
unchanged until their next post/deletion. No remake required for the threshold itself.

## 2026-06-22 Frontend SAGE checkbox removed

Requester approved production changes to remove the obsolete visible frontend SAGE UI after
Thread Ordering Rework Phase 2 confirmed that user-selected sage no longer affects bump.

Changed active-board production files:

- `/var/www/konomi/00/lib/lib_common.php`
- `/var/www/konomi/02/lib/lib_common.php`
- `/var/www/konomi/64/lib/lib_common.php`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/02/inc_pixmicat.tpl`
- `/var/www/konomi/64/inc_pixmicat.tpl`

Implementation:

- Replaced the `{$FORM_EMAIL_FIELD}` value that emitted
  `<input type="checkbox" name="'.FT_EMAIL.'" id="femail" value="sage" />...`
  with only the hidden anti-spam honeypot:
  `<input type="text" class="hide" name="email" value="foo@foo.bar" />`.
- Replaced the template wrapper
  `[{$FORM_EMAIL_FIELD}<label for="femail">SAGE</label>]`
  with `{$FORM_EMAIL_FIELD}`.
- Backend Autosage, `MAX_RES`, `MAX_AGE_TIME`, and bump logic were not changed.

Backup:

- `/home/linne056/codex-test/projects/zawarudo-board/backups/remove-frontend-sage-20260622-184017`

Validation:

- `php -l` passed for all three active-board `lib/lib_common.php` files.
- Ran `mode=remake` for `00`, `02`, and `64`.
- Verified `index.htm` and `1.htm` on all three active boards no longer contain `femail`,
  visible `SAGE`, or `name="ObHGyhdTR"`.
- Verified `index.htm` and `1.htm` on all three active boards still contain
  `name="email" value="foo@foo.bar"`.

Notes:

- CLI `mode=remake` on `00` and `64` emitted existing
  `file_put_contents(.../error.log): Permission denied` warnings from
  `lib/lib_simplelogger.php`; static files were regenerated successfully.
- During application, `perl -i` could not edit production files directly because board
  directories are owned by `nobody:nogroup` and not writable by `linne056`; the files
  themselves are writable, so edits were applied by generating fixed copies under `/tmp`
  and overwriting the existing files with `cp`.

## 2026-06-23 Modernization Charter — startup review + strategy outlines

Followed `PIXMICAT_MODERNIZATION_CHARTER.md`. Completed the mandatory startup procedure:
read all core `.ai/` handoff docs (governance, CURRENT_STATUS, DECISIONS, OPEN_QUESTIONS,
NEXT_ACTIONS, PROJECT_MAP/OVERVIEW, PIXMICAT/BAZUKACHAN notes, latest SESSION_LOG entries),
the `nginx-cross-board-moderation/HANDOFF.md`, and the newest `CATALOG_MODE_PHASE1_ANALYSIS_20260623.md`.

Did external research (read-only, web) on modern imageboard engines per charter:
- LynxChan (NodeJS+MongoDB, JSON-RPC, still maintained) = closest modern reference, not a replacement target.
- vichan/lainchan (PHP+MySQL, static-gen + dynamic PHP, admin/mod/janitor roles) = architecturally closest.
- Infinity Next (PHP/Laravel) = abandoned rewrite (licensing + CAPTCHA) — evidence for "avoid rewrites".
- 4chan read-only JSON API (catalog/threads/res) = API-compat reference shared with Bazukachan.
- Audit-log / soft-delete / RBAC general best practices captured.

Produced three charter deliverables as **OUTLINE versions** (chapter skeletons + key bullets,
pending per-section expansion at requester's choice):
- `.ai/PROJECT_VISION.md`
- `.ai/TECHNICAL_DEBT.md` (debt register D1–D15 with Sev/Cmplx/Risk/Effort)
- `.ai/ROADMAP.md` (Phase 1–4, mapped to D1–D15)

No production files changed. No patch, no script, no remake. Documentation-only, consistent
with the existing governance policy. Next: requester selects which sections to expand and
confirms open decisions (API schema target, MariaDB scheduling, archive storage path,
account-based moderation scope).

## 2026-06-23 Long-Term Blueprint adopted + deliverables aligned to objectives A–H

Read `~/codex-test/PIXMICAT_LONG_TERM_BLUEPRINT.md` (top-level living blueprint; restates the
incremental/reversible/documentation-first/no-rewrite philosophy and defines long-term
objectives A–H). Verified the `.ai/` handoff package and the three 2026-06-23 deliverables
were intact and unchanged; nothing else changed in the repo.

Executed the blueprint as a documentation-alignment pass (no production change, no patch,
no script):
- `DECISIONS.md`: adopted the blueprint as top-level reference; recorded A–H as canonical
  objective taxonomy; noted directional confirmations (C/H "measure first", G "reversible
  moderation default").
- `TECHNICAL_DEBT.md`: added an `Obj` column mapping D1–D15 → A–H.
- `ROADMAP.md`: added §0.1 mapping table (Objective A–H ↔ Phase ↔ debt).
- `PROJECT_VISION.md`: added §6.1 listing objectives A–H and a top-level pointer to the blueprint.
- `PROJECT_MAP.md`: registered the blueprint as the top-level living document.

Mapping used: A→D3,D4,D5,D11,D12 · B→D1,D2 · C→D6 · D→D7 · E→D15 ·
F→D9,D10,D4,D5,D12,D13 · G→D2 · H→D8,D14.

Status: documentation-only. Still awaiting requester's section-expansion picks and the four
open decisions in `NEXT_ACTIONS.md`.

## 2026-06-23 Engineering Plan v1 created

Per `~/codex-test/MODERNIZATION_MASTER_PLAN.md`, created `.ai/ENGINEERING_PLAN.md` —
"Pixmicat Modernization Engineering Plan v1", a tactical execution plan positioned between
`PROJECT_VISION.md` and `ROADMAP.md` for the next 6–12 months. By design it references rather
than duplicates vision philosophy, the D1–D15 debt list, and handoff logs.

Contents: (1) Executive Summary, (2) Current Modernization Status, (3) Engineering Priorities
P0–P3 with rationale, (4) Dependency Graph (Git → permission norm → Catalog/API/Account; audit
depends on account system; Archive depends on D8 + traffic measurement), (5) Next 90 Days Plan
(item / effort PD / risk / acceptance; ~9–15 PD, production-touching items flagged ⚠ and
gated on per-item approval), (6) Deferred Work (MariaDB, Archive, cross-board identity,
2cha-core, flag Phase B, mascot — with reasons), (7) Success Metrics, (8) Now/Next/Later/Future
execution order.

Registered in `PROJECT_MAP.md` and `NEXT_ACTIONS.md`. No production change, no patch, no script.

## 2026-06-23 Health report + priority review

Read (read-only) `PROJECT_VISION.md`, `ENGINEERING_PLAN.md`, `ROADMAP.md`, `TECHNICAL_DEBT.md`
and produced `.ai/PROJECT_HEALTH_REPORT.md`. Assessment only — no new planning items; all
re-ordering operates on existing D1–D15 / P0–P3 / A–H.

Findings:
- Progress estimate: ~22% implementation vs ~65% planning maturity (weighted across the
  foundation/UX track + objectives A–H). Main health issue is execution speed, not direction.
- Remaining-risk register tied to existing D-numbers; top risks: D9 (no version control),
  D1/D2 (password admin + no audit), D3/D5 (permission drift), D4 (cache/remake), D8
  (user-visible archive player breakage), plus a process risk (planning-vs-execution gap).
- Priority review: existing ordering and dependency chain are sound; three recommended
  deltas — (1) pull D8 forward from Future to Q1–Q2 (decoupled from archive migration),
  (2) demote P0-3 catalog `.file-thumb` to weak-Now, (3) put a deadline on the API-schema
  decision so the Later bucket can't stall.
- Re-sequenced next-year table (Q1–Q4) using existing items only.

Recommendations only; ROADMAP / ENGINEERING_PLAN priorities left unchanged pending requester
approval. No production change, no patch, no script. Registered in `PROJECT_MAP.md`.

## 2026-06-23 Catalog presentation modernization — read-only audit + art mockups (no production change)

Context for future agents: requester first proposed promoting catalog "from module to core
architecture", then PAUSED that, and redirected to a smaller goal — modernize mod_catalog's
*presentation* into 4chan-style thread cards. All work below is read-only audit + standalone
mockups in `staging/`. No board/module/config/production file was changed.

### Read-only code audit (actual files, this session)
- `module/mod_catalog.php` (00/02/64 byte-identical; enabled on 00/02, NOT on 64) is a dynamic
  `ModulePage` reached via `pixmicat.php?mode=module&load=catalog` (see `pixmicat.php:1802`
  `case 'module'`). There is NO static catalog file.
- Current catalog is **post/image-centric**: it walks every post that HAS an image (OP + replies
  mixed), one `<div class="list"><a><img></a></div>` per image; "title" is just `WxH`. This is the
  source of the "messy, image-only" feel. Output uses a raw `<img>`, no `.file-thumb` (= debt D7).
- Architectural note: in this engine the **main thread list is ALSO a module** (`mod_threadlist`),
  so "module" is not second-class — modules ARE the architecture. This reframed the user's
  "module→core" idea (paused).
- Data layer is fully sufficient for thread-centric cards (PIO `pio.sqlite3`):
  - `fetchThreadList(start,amount,isDESC)` → OP `no` list, **default ordered by `root`** (matches
    the Thread Ordering Rework bump rank).
  - `fetchPosts($list)` → fields incl. `sub` (title), `com` (rendered HTML comment), `tim/ext/tw/th`.
  - reply count = `postCount($no) - 1` (same idiom `mod_threadlist.php:54,104` already uses).
  - image count per thread (the "I" stat) has NO direct method → needs a small COUNT query
    (`WHERE (no=op OR resto=op) AND ext<>''`). Deferred detail for the real implementation.
- Site palette (from `/common/css/mainstyle.css`, linked in `inc_pixmicat.tpl:10`):
  body `#f0f0f0`, post box `.reply #F5DEB3` (wheat), title `.title #8B0000`, links `a #4682B4`.
  Themes exist (`dark.css` 夜間 / `2cat.css` 淺藍) swapped via `/custom_css`.

### Mockup artifacts (staging only)
- `staging/catalog_sample.htm` — standalone, fake-data, front-end-only art mockup.
- `staging/deploy_catalog_sample.sh` — one-click deploy to web root with a **timestamped**
  filename (`catalog_sample_YYYYMMDD_HHMMSS.htm`, never overwrites), `sudo cp -n` +
  `chown www-data:www-data` + `chmod 644`, prints URL; `set -euo pipefail`, refuses to overwrite.
  Requester runs it (web root `/var/www/konomi` is www-data:755, not writable by linne056).

### Mockup iteration diff (so future agents see the design evolution)
- v1: thread cards, but colors hardcoded (wheat/dark-red/steel-blue copied as hex).
- v2 (requester: "配色必須與原架構一樣，使用者可自選但現在先不做，用原本偏黃"): stopped hardcoding
  colors — now links the real `/common/css/mainstyle.css`; cards carry the existing `.reply` class
  (themed bg), titles `.title` (themed red), links plain `a`; my CSS is layout-only. Left a
  commented `/custom_css` line so user theme-switching can be enabled later. (Must be viewed from
  same-origin URL or colors won't load; file:// shows colorless — expected.)
- v3 (requester: "朝 4chan Catalog 資訊密度"): thumbnail height 150→200px (now the card's main
  body); padding 8→4 / gap 6→3 (shorter cards); excerpt de-emphasized (.9→.76em, opacity .8→.7,
  4→2 lines); added centered bold **R/I stats** line under the thumbnail; grid density up
  (minmax 180→160px desktop, 140→120px mobile); title centered, ≤2 lines.

### Open decisions carried forward (need requester input before implementation)
- Show no-image threads in card mode, or hide them? (mockup shows them with a placeholder)
- Keep the legacy "純圖模式" (image-only browse) as a toggle alongside the new card mode?
- Confirm the "I" (image count) is wanted, given it needs an extra per-thread COUNT query.

Status: read-only audit + art mockups only. No production change, no patch applied to any module.
This is the enhanced form of ROADMAP Catalog Phase 1 (D7 / objective D); still module-layer,
reversible. Next step pending requester sign-off: (a) design doc or (b) staging module prototype.

### v4 (public-feedback version) — requester will post the mockup on a public board
Requester deployed a timestamped mockup (`catalog_sample_20260623_140744.htm`) and decided to
post it publicly to gather UX feedback. Pre-public hardening + lightweight JS effects applied to
`staging/catalog_sample.htm` (still fake-data, front-end only):
- Stripped internal dev comments from the served HTML (View-Source hygiene on a public page).
- Enabled `/custom_css` (second-style) so the mockup follows each viewer's own site theme
  (dark/淺藍) instead of always showing default yellow — better feedback fidelity.
- Added `<meta name="robots" content="noindex">`.
- Lightweight, low-CPU JS effects (inline, no library, no external request):
  (1) fade-in on scroll via `IntersectionObserver` (unobserve after reveal → ~zero ongoing cost;
      uses a `.js-anim` gate so cards stay visible if JS is blocked/unsupported);
  (2) mode-toggle buttons (卡片/純圖) visual active-state via one delegated listener.
  Hover lift + thumbnail zoom are pure CSS (GPU). Honors `prefers-reduced-motion`.
Deploy: requester re-runs `staging/deploy_catalog_sample.sh` (new timestamp, no overwrite) and
should `sudo rm` the older `catalog_sample_*.htm` after feedback. Security review done: 644
www-data static file, no PHP/form/DB, no third-party resources, no real post data or server paths
leaked. No production module changed.

## 2026-06-26 Bazukachan moderation UI handoff

Report queue thread-title display:

- Read-only analysis found Report queue is routed through `/srv/majeur/mod.php?/reports` to
  `inc/mod/pages.php::mod_reports()`.
- Prepared plan in
  `/home/linne056/codex-test/staging/bazukachan-report-thread-title-20260626`.
- Requester installed the change to production.
- Follow-up testing showed `templates/mod/report.html` source changed and queue still worked, but
  `Thread:` did not appear in the web view.
- Read-only diagnosis: current SQL could resolve a sample OP subject; compiled Twig cache under
  `/srv/majeur/templates/cache` still held the old `mod/report.html`. Recommended operation:
  clear Twig compiled cache.

Moderator cookie id beside IP:

- Requester asked to apply a community-shared change to
  `/srv/majeur/templates/post/ip.html`, showing the first 8 characters of `post.cookie` beside the
  moderator-visible IP address.
- Prepared plan in
  `/home/linne056/codex-test/staging/bazukachan-post-cookie-id-20260626`.
- Work file uses explicit Twig escaping for `post.cookie` because Bazukachan has
  `autoescape=false`.
- `install.sh` backs up `/srv/majeur/templates/post/ip.html`, installs the work file, and clears
  Twig compiled cache.
- `rollback.sh` restores the backup and clears Twig compiled cache.
- Codex did not install it because `/srv/majeur/templates/post/ip.html` is not writable by
  `linne056`, and sandbox sudo requires an interactive password. Requester should run the install
  script manually if not already done.

Archive video player path fix:

- Requester approved starting the archive fix line.
- Prepared plan in
  `/home/linne056/codex-test/staging/bazukachan-archive-player-path-20260626`.
- Work file changes `/srv/majeur/inc/archive.php::Archive::archiveThread()` only, adding a dynamic
  rewrite for `player.php?v=/{board}/src/` to `player.php?v=/{board}/archive/src/`.
- Tests passed:
  - PHP syntax check for work/archive.php.
  - shell syntax checks for install/rollback.
  - read-only rewrite test against `/srv/majeur/virtuelles/archive/res/1596600.html`
    (`before_live=1`, `after_live=0`, `after_archive=1`).
- Codex did not install it because `/srv/majeur/inc/archive.php` is not writable by `linne056`,
  and sandbox sudo requires an interactive password. Requester should run the install script
  manually if production install is desired.

## 2026-07-01 Phase 3C-1 Volume Dependency Test — execution acceptance + documentation session close

Documentation-only session. No Freeze started; no rollback / Phase 3C-2 / cleanup / Batch03 / production configuration change performed.

- Phase 3C-1 (Volume Dependency Test) execution passed immediate acceptance. Operator disabled the VPS local archive symlink (`sudo mv -T .../archive/src .../archive/src.disabled-phase3c-test-20260701T193751Z`, start 2026-07-01 19:37:51 UTC); the path auto-recreated as an empty `nobody:nogroup` directory.
- Rollback plan revised to `P3C1-ROLLBACK-v2` to resolve the resulting rollback-path ambiguity (classify absent / empty-dir / non-empty before restoring; HOLD on unexpected types). Rollback not used.
- With local files unavailable, production served all required samples via the NAS fallback: images/mp4/webm 200, missing 404, Range 206, cache-busting `X-Archive-Origin: nas` / `CF-Cache-Status: MISS`, SHA256 + Content-Length match, stable latency/repeated requests, NAS + VPS logs PASS.
- Reviewer decision `GO` at 2026-07-01 20:25:29 UTC; resulting state `ACCEPTED_FOR_FREEZE` (Decision and State kept as separate fields; do not merge into `GO_ACCEPTED_FOR_FREEZE`). Evidence Package `P3C1-EVIDENCE-v1.0-20260701` accepted, immutable from execution acceptance (addenda only).
- Current production state (still live, not rolled back): `/srv/majeur/virtuelles/archive/src` is an empty dir; disabled symlink preserved → `/mnt/debian3/virtuelles/archive/src`; archive traffic served through NAS archive-origin fallback.
- Cloudflare rule export remains `MANUAL_REQUIRED` (accepted fingerprint caveat, not a blocker).
- Freeze / Observation Window NOT started — held per operator instruction pending explicit approval.

Documentation produced this session:
- `.ai/milestone_2026-07-01_phase3c1_session_close.md`
- `.ai/EXECUTIVE_PROGRESS_BRIEF_20260701.md`
- `.ai/handoff_2026-06-27_archive_src_nas_mirror_plan.md` §47 (Phase 3C-1 execution + acceptance + session close)
- `.ai/PROJECT_MAP.md` (evidence status, brief, and two milestones indexed)
- this SESSION_LOG entry

## 2026-07-02 Phase 3C-1A sync-rule artifacts and runbook

Documentation/runbook-only session. No rsync executed; no cron or systemd timer created; no production/PHP/nginx/Docker/Cloudflare/NAS configuration change, rollback, cleanup, Freeze entry, Phase 3C-2, or Batch03 work performed.

- Freeze Entry remains blocked because production writer / archive generation still writes new archive output to `/srv/majeur/virtuelles/archive/src` local directory. This is a Freeze precondition gap, not a NAS fallback serving failure.
- Prepared `PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md` documenting the recommended strategy: create a `P3C1A-SYNC-v1` new archive output sync rule instead of modifying the PHP writer path or starting cleanup.
- Prepared `.ai/phase3c1a-sync-20260702/` containing the runbook and evidence templates for: local new archive source manifest, NAS pre-sync missing report, dry-run evidence, post-sync verification evidence, fingerprint addendum, and rollback-boundary addendum.
- `P3C1A-SYNC-v1` is explicitly gated: dry-run first, review second, and only then a separate approval may authorize execution. NAS delete is forbidden, overwriting existing NAS files with different content is forbidden, and the runbook cannot automatically enter Freeze or Phase 3C-2.
- Gate status: Phase 3C-1A Design/Artifact Gate `GO` for prepared documents only; `P3C1A-SYNC-v1` Execution Gate `NOT_STARTED`; Phase 3C-1 Freeze Re-entry `HOLD / NO-GO` until dry-run review, approved sync execution, post-sync verification, and fingerprint addendum are complete.

## 2026-07-02 Phase 3C-1A dry-run evidence collection

Dry-run evidence collection only. No real rsync executed; no cron or systemd timer created; no production/PHP/nginx/Docker/Cloudflare/NAS configuration change, rollback, cleanup, Freeze entry, Phase 3C-2, or Batch03 work performed.

- Collected source manifest: 67 local files in `/srv/majeur/virtuelles/archive/src/`, total `80168019` bytes, owner/group `nobody:nogroup`, mtime window `2026-07-01 23:49:51Z` to `2026-07-01 23:49:52Z`.
- Collected NAS pre-sync missing/mismatch report via read-only SSH: all 67 files are `MISSING` on `/srv/ssd-public/zawarudo/virtuelles/archive/src/`; zero same-name size/SHA256 mismatch; zero type conflict.
- Ran original runbook rsync dry-run with `--dry-run --ignore-existing`: exit code `0`, 67 file candidates plus one `./` directory mtime item. This was not a write, but it is a Real Sync Gate review concern.
- Ran refined rsync dry-run adding `--omit-dir-times`: exit code `0`, exactly 67 `<f+++++++++` file candidates, zero directory metadata items, zero delete items, zero `src/src` nesting.
- Evidence files created:
  - `.ai/phase3c1a-sync-20260702/local-new-archive-files-source-manifest.tsv`
  - `.ai/phase3c1a-sync-20260702/nas-pre-sync-missing-report.tsv`
  - `.ai/phase3c1a-sync-20260702/rsync-dry-run-output.raw.txt`
  - `.ai/phase3c1a-sync-20260702/rsync-dry-run-omit-dir-times-output.raw.txt`
  - `.ai/phase3c1a-sync-20260702/dry-run-evidence.md`
- Collector assessment: `GO_FOR_REAL_SYNC_GATE_REVIEW_WITH_COMMAND_REFINEMENT`; Real Sync Gate should explicitly review `--omit-dir-times` before approving any execution. Real sync remains `NOT_STARTED`; Freeze Re-entry remains `HOLD / NO-GO`.

## 2026-07-02 Phase 3C-1A Real Sync Gate Review PASS

Documentation/gate-record update only. No real rsync executed; no cron or systemd timer created; no production/PHP/nginx/Docker/Cloudflare/NAS configuration change, rollback, cleanup, Freeze entry, Phase 3C-2, or Batch03 work performed.

- Reviewer formally accepted the refined command shape with `--omit-dir-times`, `--numeric-ids`, `--ignore-existing`, `--itemize-changes`, and `--out-format='%i\t%n\t%l'`.
- Review checks passed: command complete; source path trailing slash correct; destination avoids `src/src`; SSH user/host/key correct; no `--delete`; no overwrite-oriented flags; dry-run and real command shape aligned; expected transfer count remains 67; NAS mismatch 0; NAS type conflict 0.
- Updated `.ai/phase3c1a-sync-20260702/P3C1A-SYNC-v1_RUNBOOK.md` so v1 now uses `--omit-dir-times` in dry-run and real sync templates, and records the Real Sync Gate Review result.
- Created `.ai/phase3c1a-sync-20260702/real-sync-execution-approval-gate.md` with status `READY — NOT YET APPROVED`.
- Added execution-time checklist: source manifest SHA256 unchanged; NAS pre-sync report unchanged; dry-run evidence unchanged; source file count still 67; source total bytes still 80168019; NAS mismatch 0; NAS type conflict 0; operator confirms no new archive generation since dry-run.
- Gate status: Phase 3C-1A Design/Artifact Gate `PASS`; P3C1A Dry Run Evidence `PASS`; Real Sync Gate Review `PASS`; Real Sync Execution Approval `READY — NOT YET APPROVED`; Real Sync Execution `NOT_STARTED`; Freeze Re-entry `HOLD`.

## 2026-07-02 Phase 3C-1A session close

Session close documentation only. No real rsync executed; no cron or systemd timer created; no production/PHP/nginx/Docker/Cloudflare/NAS configuration change, rollback, cleanup, Freeze entry, Phase 3C-2, or Batch03 work performed.

Completed today:

- Phase 3C-1 Freeze Entry blocker root cause investigation.
- Confirmed archive writer / archive generation still writes new output into `/srv/majeur/virtuelles/archive/src`.
- Completed Phase 3C-1A Writer Path / New Archive Output Sync Strategy.
- Completed `P3C1A-SYNC-v1` runbook and artifact bundle.
- Collected dry-run evidence: 67 source files, `80168019` bytes, NAS missing 67, NAS mismatch 0, NAS type conflict 0.
- Refined rsync command with `--omit-dir-times`; refined dry-run exit code 0, 67 file candidates, 0 directory metadata item, 0 delete, 0 `src/src`.
- Dry Run Review PASS.
- Real Sync Gate Review PASS, meaning `GO FOR EXECUTION APPROVAL`, not execution approval.

Session close artifacts:

- `.ai/milestone_2026-07-02_phase3c1a_session_close.md`
- `.ai/PHASE3C1A_PROGRESS_BRIEF_20260702.md`
- `.ai/handoff_2026-06-27_archive_src_nas_mirror_plan.md` §48
- `.ai/PROJECT_MAP.md` Phase3C1A index updates
- this SESSION_LOG entry

Current state:

```text
Current Phase: Phase 3C-1A
Current Gate: Real Sync Execution Approval
Current Status: READY_FOR_EXECUTION_APPROVAL
Next Required Action: Real Sync Execution Approval Review
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
```

Safe resume point:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/real-sync-execution-approval-gate.md
```

The next session must revalidate the execution-time checklist before any explicit execution approval is accepted. If source file count, source total bytes, NAS mismatch/type conflict status, dry-run evidence, or archive-generation state changed, HOLD and restart manifest/report/dry-run/review.

## 2026-07-02 Phase 3C-1A Execution Engineering Planning + Kickoff Review instruction

Planning/documentation-only session series. No real rsync executed; no cron or
systemd timer created; no production/PHP/nginx/Docker/Cloudflare/NAS
configuration change, rollback, cleanup, Freeze entry, Phase 3C-2, or Batch03
work performed. All state verification was read-only.

Resume Review:

- Re-established state from handoff documents; confirmed all documents
  consistent and gate `READY_FOR_EXECUTION_APPROVAL` still valid.
- Read-only freshness verification: local 67 files / 80168019 bytes / mtime
  window unchanged; NAS reachable; 67/67 manifest filenames still MISSING;
  0 mismatch / 0 type conflict.
- Created `real-sync-execution-approval-review-plan.md`; recorded the five
  evidence baseline SHA256 values (closing the unrecorded-baseline gap).

Execution Engineering Planning (7 new artifacts in `.ai/phase3c1a-sync-20260702/`):

- `EXECUTION_ENGINEERING_PLAN.md` (master, sections A–I; readiness 90/100,
  engineering side complete; remaining items operator-only by design).
- `approval-validity-policy.md` (P3C1A-APPROVAL-VALIDITY-v1): baseline anchor,
  validity conditions V1–V11, invalidation events I1–I13 with re-entry points.
- `execution-time-checklist.md` (P3C1A-EXEC-CHECKLIST-v1): 6 stages with
  responsibility separation (Evidence/Reviewer/Operator/Approval/Execution/
  Post-Evidence).
- `real-sync-execution-package.md` (P3C1A-EXEC-PACKAGE-v1): entry document;
  expected outcome (exit 0, exactly 67 files, 80168019 bytes via post-sync NAS
  sizes); abort criteria; rollback trigger analysis; Failure Matrix F1–F9,
  each with Stop Point / Evidence / Restart Point.
- `approved-real-sync-command.txt`: immutable command reference, SHA256
  `7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d`.
- `real-sync-execution-record.template.md` and
  `freeze-reentry-review.template.md`: closed the two evidence chain gaps;
  chain now complete end-to-end.
- Reviewed artifacts (gate, runbook, dry-run evidence) intentionally not
  modified to preserve reviewed-evidence immutability.

Approval Validity rev 1.1 (reviewer feedback):

- Added §7 Execution Window Validity: Clock A (baseline age) / Clock B
  (approval age); W1 same-session; W2 baseline re-check mandatory past 6h even
  if unchanged; W3 hard expiry 24h; W4 window bounds execution start only.
- Added §8 Approval Consumption state machine: UNUSED → CONSUMED (at command
  invocation, success or failure alike) → ARCHIVED (after evidence
  filed+hashed); terminal EXPIRED / VOID / WITHDRAWN; no state rollback.
- Propagated to checklist (A4/A5, X0, non-negotiables), execution record
  template (window verification + state transition blocks), package §2, and
  master plan §B.

Next session instruction:

- Operator draft reviewed; 7 supplements adopted, including the terminology
  fix (no approval exists yet → the session runs Stage 1 E1–E8 as fresh
  Clock A anchor) and the explicit cross-session approval boundary (kickoff
  GO does not carry freshness; approval + execution must share one session).
- Adopted instruction stored:
  `.ai/phase3c1a-sync-20260702/NEXT_SESSION_INSTRUCTION_execution-kickoff-review.md`
- Handoff document §49 appended; PROJECT_MAP updated.

Current state:

```text
Current Phase: Phase 3C-1A
Current Gate: Real Sync Execution Approval
Current Status: READY_FOR_EXECUTION_APPROVAL
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
Next Required Action: Execution Kickoff Review
```

Safe resume point:

```text
projects/zawarudo-board/.ai/phase3c1a-sync-20260702/NEXT_SESSION_INSTRUCTION_execution-kickoff-review.md
```

## 2026-07-03 Phase 3C-1B Archive Writer Externalization Analysis

Operator direction changed from repeatedly repairing the Phase 3C-1A sync
track to investigating whether archive generation should write directly to the
NAS public archive tree.

Read-only findings:

- NAS public archive tree exists at
  `/srv/ssd-public/archive/virtuelles/archive/{res,src,thumb}` and is served by
  `archive.zawarudo.org` through Docker nginx-public.
- Existing `P3C1A-SYNC-v1` is now treated as `FROZEN / HOLD` for planning
  purposes, pending writer externalization review.
- `Archive::archiveThread()` writes archived HTML/JSON to `archive/res` and
  copies original media/thumbs into `archive/src` and `archive/thumb`.
- Automatic cleanup and moderator manual archive paths both call
  `Archive::archiveThread()` before deleting the live thread.
- Existing `remote://` / `Remote::write()` support is insufficient for full
  archive externalization because archive currently uses direct
  `@file_put_contents`, `@copy`, and `@unlink`, and remote lacks stat, verify,
  delete, list, and transactional publish operations.
- Main safety concern: current suppressed write/copy errors can allow incomplete
  archive artifacts while caller proceeds to delete the original thread.

New analysis artifact:

```text
.ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ANALYSIS_20260703.md
```

No real sync, dry-run, production PHP modification, NAS modification, nginx /
Docker change, Freeze, rollback, cleanup, Phase 3C-2, or Batch03 work was
performed.

## 2026-07-03 Phase 3C-1B Architecture Plan

Created the Phase 3C-1B Archive Writer Externalization Architecture Plan.

New artifact:

```text
.ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md
```

Evaluated options:

```text
Option A: Direct write to NAS Public Archive Tree.
Option B: Archive Storage Backend abstraction.
Option C: Local Staging + Verified Publish.
Option D: Queue Worker / Asynchronous Publish.
```

Recommendation:

```text
Continue Phase 3C-1B with Option C:
  Local Staging + Verified Publish

Design Option C with a small publish interface so it can evolve toward
Option B Archive Storage Backend.
```

Old route status remains:

```text
P3C1A-SYNC-v1:
  FROZEN / SUPERSEDED CANDIDATE
```

No dry-run, rsync, production PHP modification, NAS modification, nginx /
Docker change, approval, cutover, Freeze, rollback, cleanup, Phase 3C-2, or
Batch03 work was performed.

## 2026-07-03 Verified Publish Flow First Clarification

Architecture direction was refined after review of `Archive::archiveThread()`.

Clarification:

```text
First refactoring target:
  Verified Publish Flow

Not first:
  Path Replacement
```

Reason:

```text
The current risk is not merely that archive output lands on VPS local storage.
The deeper risk is that archiveThread() mixes generation, publication, DB
mutation, index rebuild, and success determination without a consistency
boundary. Moving the same weak success semantics to NAS would not be safe.
```

Updated Phase 3C-1B sequence:

```text
C1. Verified Publish Flow on the existing/local writer boundary.
C2. NAS Public Archive Tree publish backend.
C3. Cutover / compatibility / cleanup planning.
```

Updated artifact:

```text
.ai/PHASE3C1B_ARCHIVE_WRITER_EXTERNALIZATION_ARCHITECTURE_PLAN_20260703.md
  Addendum - Verified Publish Flow First
```

No implementation, dry-run, rsync, production PHP modification, NAS
modification, nginx / Docker change, approval, cutover, Freeze, rollback,
cleanup, Phase 3C-2, or Batch03 work was performed.

## 2026-07-03 Archive Rewrite Draft Review

Reviewed local draft:

```text
/home/linne056/codex-test/archive_rewrite_phase3c1b_draft.php
```

Basic check:

```text
php -l: PASS
length: 785 lines
```

Review result:

```text
INCLUDE AS C1 PLANNING INPUT, NOT AS A DROP-IN IMPLEMENTATION.
```

Positive findings:

```text
- Decomposes archiveThread() into artifact build, publish, verify, cleanup,
  and DB insert.
- Moves archive DB insert after publish + verify.
- Keeps filesystem backend for now, matching C1 Verified Publish Flow first.
- Provides a future publish boundary where NAS/backend logic can later attach.
```

Blocking issues before construction:

```text
- Existing callers still ignore archiveThread() false before deleting live
  threads.
- Draft publishes directly to final local archive paths; it is not staging yet.
- Partial cleanup can delete pre-existing destination artifacts.
- Verification is v0: no per-thread manifest, weak hash/evidence semantics.
- writeFileStrict() does not compare written byte count to expected content
  length.
- auto-feature and featured/mod_archive behavior need explicit scope decisions.
```

New review artifact:

```text
.ai/PHASE3C1B_ARCHIVE_REWRITE_DRAFT_REVIEW_20260703.md
```

No production PHP modification, draft script modification, dry-run, rsync, NAS /
nginx / Docker operation, approval, or cutover was performed.

## 2026-07-03 Phase 3C-1B-C1 Implementation Planning

Created C1 implementation planning and next-session patch-scope instruction.

New artifacts:

```text
.ai/PHASE3C1B_C1_IMPLEMENTATION_PLAN_20260703.md
.ai/NEXT_SESSION_INSTRUCTION_phase3c1b_c1_patch_scope.md
```

C1 is split into:

```text
C1a. Strict local archive publish boundary
C1b. Local staging + per-thread manifest
C1c. Failure evidence and cleanup policy
```

Priority order:

```text
1. clean() / mod_archive_thread() must treat Archive::archiveThread() !== true
   as hard failure. No deletePostPermanent() or mod_delete() after failed
   archive.
2. Add per-thread staging directory, manifest, sha256/file-count verification,
   and atomic-ish promote to current local archive final paths.
3. Cleanup policy may clean only current attempt staging/temp artifacts and
   must not delete pre-existing final archive artifacts.
```

Next safe resume point:

```text
.ai/NEXT_SESSION_INSTRUCTION_phase3c1b_c1_patch_scope.md
```

No implementation, production PHP modification, dry-run, rsync, NAS / nginx /
Docker operation, approval, cutover, Freeze, rollback, cleanup, Phase 3C-2, or
Batch03 work was performed.

## 2026-07-03 Phase 3C-1B-C1 Patch Scope Complete

Created C1 patch-scope artifact:

```text
.ai/PHASE3C1B_C1_PATCH_SCOPE_20260703.md
```

Scope defines:

```text
- exact files to patch:
  /srv/majeur/inc/archive.php
  /srv/majeur/inc/functions.php
  /srv/majeur/inc/mod/pages.php

- exact functions to patch:
  Archive::archiveThread()
  clean()
  mod_archive_thread()

- caller failure behavior:
  Archive::archiveThread() !== true is hard failure.
  No deletePostPermanent() or mod_delete() after failed archive.

- local staging directory shape
- TSV manifest schema
- failure evidence fields
- verification checklist
- code rollback plan
```

Recommended next action after review:

```text
Implement C1a first:
  caller hard-failure handling + archiveThread strict return contract.

Do not start C1b staging/manifest code until C1a call-site safety is reviewed.
```

No implementation, production PHP modification, dry-run, rsync, NAS / nginx /
Docker operation, approval, cutover, Freeze, rollback, cleanup, Phase 3C-2, or
Batch03 work was performed.

## 2026-07-03 Phase 3C-1B-C2 Concept Captured

Captured future architecture concept:

```text
Phase 3C-1B-C2 - Archive Transaction Engine
```

New artifact:

```text
.ai/PHASE3C1B_C2_ARCHIVE_TRANSACTION_ENGINE_CONCEPT_20260703.md
```

Concept:

```text
ArchiveTransaction
  -> Stage
  -> Publish
  -> Verify
  -> Commit
  -> Finalize
```

Proposed states:

```text
PENDING
STAGED
PUBLISHED
VERIFIED
COMMITTED
COMPLETED

FAILED_STAGE
FAILED_PUBLISH
FAILED_VERIFY
FAILED_COMMIT
FAILED_FINALIZE
```

Key architectural idea:

```text
NAS, SSHFS, NFS, S3/object storage, and archive.zawarudo.org should become
Publish Backends. The transaction engine should own state, manifest,
verification, commit boundary, failure evidence, and resume rules.
```

Boundary:

```text
C2 is a future concept and must not be implemented yet.
Current active work remains C1 Patch Scope / Verified Publish Flow.
```

No implementation, production PHP modification, dry-run, rsync, NAS / nginx /
Docker operation, approval, cutover, Freeze, rollback, cleanup, Phase 3C-2, or
Batch03 work was performed.

## 2026-07-03 Architecture Pivot Notice Adopted

The project formally pivoted away from further Phase 3C-1A sync-route
optimization for now.

Route status:

```text
Phase 3C / P3C1A-SYNC-v1:
  FROZEN / SUPERSEDED CANDIDATE
```

Important terminology:

- This is a route freeze / planning freeze.
- It is not the Phase 3C production Freeze / Observation Window.
- No existing evidence was deleted or rewritten.
- Existing Phase 3C-1A sync artifacts remain preserved as historical baseline.

Reason:

```text
Archive lifecycle review showed that the main complexity comes from the
Archive Writer's local-output behavior, not from the sync mechanism itself.
Archive Writer Externalization may eliminate the recurring unsynced-local-output
problem at the architecture layer.
```

New active workstream:

```text
Phase 3C-1B - Archive Writer Externalization
```

New handoff artifacts:

```text
.ai/ARCHITECTURE_PIVOT_NOTICE_PHASE3C1B_20260703.md
.ai/NEXT_SESSION_INSTRUCTION_phase3c1b_architecture_plan.md
```

Next required action:

```text
Create Phase 3C-1B Archive Writer Externalization Architecture Plan.
```

The next session should compare at least:

```text
Option A: Direct write to NAS Public Archive Tree.
Option B: Archive Storage Backend abstraction.
Option C: Local Staging + Verified Publish.
Option D: Additional viable alternative if discovered.
```

No real sync, dry-run, production PHP modification, NAS modification, nginx /
Docker change, Freeze, rollback, cleanup, Phase 3C-2, or Batch03 work was
performed.

## 2026-07-03 Phase 3C-1B-C1a Caller Hard-Failure Handling Implemented

User explicitly approved implementation of C1a caller hard-failure handling
only, with no C1b staging/manifest work.

Production files changed:

```text
/srv/majeur/inc/functions.php
/srv/majeur/inc/mod/pages.php
```

Backup copies created before edit:

```text
projects/zawarudo-board/backups/functions.php.bak-phase3c1b-c1a-20260703
projects/zawarudo-board/backups/pages.php.bak-phase3c1b-c1a-20260703
projects/zawarudo-board/backups/archive.php.bak-phase3c1b-c1a-20260703
```

Implemented behavior:

```text
clean() overflow archive path:
  Archive::archiveThread($post['id']) is now checked strictly.
  If return value is not true, failure is logged, cleanup loop stops, and
  deletePostPermanent() is not called for that thread.

clean() early-404 archive path:
  Archive::archiveThread($post['thread_id']) is now checked strictly.
  If return value is not true, failure is logged, cleanup loop stops, and
  deletePostPermanent() is not called for that thread.

mod_archive_thread():
  Archive::archiveThread($post) is now checked strictly.
  If return value is not true, the moderator receives an error and mod_delete()
  is not called.
```

For `clean()` logging, the patch uses `modLog()` when request context includes
`$_SERVER['REMOTE_ADDR']`; otherwise it falls back to `error_log()` so CLI/cron
contexts do not fail only because moderator request context is unavailable.

Verification performed:

```text
php -l /srv/majeur/inc/functions.php
php -l /srv/majeur/inc/mod/pages.php
php -l /srv/majeur/inc/archive.php

All three reported: No syntax errors detected.
```

Grep review confirmed the remaining production `Archive::archiveThread()` call
sites in `functions.php` and `mod/pages.php` are now guarded by strict return
checks before deletion.

Not performed:

```text
C1b staging/manifest implementation
Archive::archiveThread() rewrite
NAS path changes
dry-run / rsync / real sync
nginx / Docker changes
Freeze / rollback / cleanup
Phase 3C-2 / Batch03
```

Residual limitation:

```text
Archive::archiveThread() still uses the legacy local writer internally.
This C1a patch only prevents callers from deleting live threads after an
explicit non-true archive result. The deeper verified publish/staging boundary
remains future C1b work.
```

## 2026-07-03 Phase 3C-1B-C1b Archive Writer Specification

Created formal Archive Writer Specification for future C1b/C1c implementation.

New artifact:

```text
.ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md
```

Updated index:

```text
.ai/PROJECT_MAP.md
```

Specification coverage:

```text
1. Archive Artifact Specification
2. Archive Success Contract
3. Archive Failure Contract
4. Archive Manifest Specification
5. Archive Verification Policy
6. Archive Publish Contract
7. Future Compatibility with C2
```

Key contract decisions recorded:

```text
- Base archive success requires archived HTML, archived JSON, required source
  files, required thumbnails, manifest, final verification, archive DB row, and
  archive index success.
- Archive DB row must be inserted only after required final artifact
  verification passes.
- Archive index rebuild is treated as required for C1b success unless future
  review records a contrary decision.
- Featured archive / mod archive artifacts remain out of base C1b success
  scope and are treated as separate failure domains.
- JSON is recommended as the formal manifest format; TSV may remain an optional
  human-readable export.
- C1b lifecycle is Stage -> Publish -> Verify -> Commit -> Finalize, without
  implementing the future C2 transaction engine.
- Cleanup remains limited to current-attempt staging/temp artifacts; final
  archive artifacts and DB rows are not automatically deleted by failure
  handling.
```

Open pre-implementation review questions recorded in the specification:

```text
1. Is archive index rebuild required for archiveThread() success?
2. Are thumbnails always required, or are any file types exempt?
3. Where should failure evidence be retained after attempt cleanup?
4. Should JSON validation be required or optional?
5. Should C1b use JSON manifest only, or also produce TSV export?
6. Should auto-feature failures be warnings only?
```

Not performed:

```text
production modification
archive.php modification
staging implementation
manifest implementation
NAS path change
rsync / dry-run
nginx / Docker modification
database schema change
archive writer behavior change
```

## 2026-07-03 Phase 3C-1B Specification Freeze

User formally approved the Phase 3C-1B Archive Writer Specification and moved
the workstream to Reference Implementation.

Decision recorded in:

```text
.ai/DECISIONS.md
```

Specification updated:

```text
.ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md
```

Gate:

```text
Decision: Specification Approved
Status: FROZEN
Next Stage: Reference Implementation
Rule: No further architecture expansion unless implementation reveals a blocker.
```

Freeze rule added:

```text
Specification changes require implementation evidence.
Implementation difficulty alone is not sufficient reason to modify the
specification.
```

Reference Implementation naming adopted:

```text
Phase 3C-1B-RI
RI-01 ArchivePublisher Wrapper
RI-02 Strict Verification
RI-03 Manifest
RI-04 Failure Evidence
```

Compatibility Contract added to the frozen specification:

```text
RI patches must preserve public archive URLs, board URLs, generated JSON schema,
archive DB schema, archive/res/src/thumb destination semantics, archive index
URL/location, featureThread() behavior, purgeArchive() behavior,
deleteFeatured() behavior, current local filesystem destination behavior, and
the C1a caller invariant.
```

RI-01 guidance recorded:

```text
Establish Publisher Boundary with zero functional change:
  @copy(...)              -> ArchivePublisher::copy(...)  -> copy(...)
  @file_put_contents(...) -> ArchivePublisher::write(...) -> file_put_contents(...)

No verification, manifest, NAS/backend/path behavior, or broad archiveThread()
restructure in RI-01.
```

Not performed:

```text
production modification
archive.php modification
Reference Implementation coding
staging implementation
manifest implementation
NAS path change
rsync / dry-run
nginx / Docker modification
database schema change
archive writer behavior change
```

## 2026-07-03 Phase 3C-1B-RI-01 ArchivePublisher Wrapper Implemented

Session governance basis:

```text
.ai/DECISIONS.md (2026-07-03 freeze decisions)
.ai/PHASE3C1B_C1B_ARCHIVE_WRITER_SPECIFICATION_20260703.md (APPROVED / FROZEN)
```

Production file changed:

```text
/srv/majeur/inc/archive.php
```

Backup created before edit:

```text
projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri01-20260703
```

Pre-edit SHA-256 verified identical to the C1a-era baseline:

```text
faa63b94c1ef1e775825d4ed3ae2f2311c1bdb78578c290842129f83403408a5
```

Implemented change (zero functional change):

```text
Added class ArchivePublisher in inc/archive.php (same file; no include changes).

ArchivePublisher::copy($source, $destination)
  -> return @copy($source, $destination);

ArchivePublisher::write($destination, $content)
  -> return @file_put_contents($destination, $content, LOCK_EX);

Rewired the four Archive::archiveThread() publish call sites:
  archived HTML write     @file_put_contents(...) -> ArchivePublisher::write(...)
  archived JSON write     @file_put_contents(...) -> ArchivePublisher::write(...)
  source media copy       @copy(...)              -> ArchivePublisher::copy(...)
  thumbnail copy          @copy(...)              -> ArchivePublisher::copy(...)
```

Scope decision recorded:

```text
featureThread() publish writes (1x @file_put_contents, 2x @copy) were
intentionally NOT routed through ArchivePublisher. Featured archive is a
separate failure domain outside the C1b base contract (spec sections 1.1 and
2.3). Routing it through the boundary in RI-01 would cause RI-02 strict
verification to change featureThread() behavior, violating the Compatibility
Contract requirement that featureThread() behavior be preserved.
```

Zero-functional-change preservation notes:

```text
Error suppression preserved: @ moved inside the wrapper methods.
LOCK_EX preserved inside ArchivePublisher::write().
Return values propagated unchanged (bool for copy, int|false for write);
all four call sites discard return values, as before.
No destination path, ordering, or control-flow change.
No new include/require; class defined in inc/archive.php, which functions.php
already loads via require_once.
```

Verification performed:

```text
php -l /srv/majeur/inc/archive.php
  No syntax errors detected.

Standalone behavior check under error_reporting(E_ALL), /tmp only:
  ArchivePublisher::write() returned byte count (int 10) on success.
  ArchivePublisher::copy() returned true on success; copied content matched.
  Both returned false on failure paths with no warning emitted
  (suppression semantics preserved).

grep review:
  Archive::archiveThread() contains no remaining direct @copy /
  @file_put_contents calls; the only remaining suppressed publish calls
  are the three intentional featureThread() call sites.

Diff review against the RI-01 backup confirmed the patch contains only the
class addition and the four call-site rewrites.
```

Compatibility Contract status: preserved (no external behavior change).

Implementation Evidence: none found. Specification remains APPROVED / FROZEN.
No specification review reopening required.

Not performed:

```text
RI-02 strict verification
manifest / staging / failure evidence
NAS or new storage backend
featureThread()/purgeArchive()/deleteFeatured() changes
nginx / Docker / database schema changes
rsync / dry-run / cutover
```

## 2026-07-03 Phase 3C-1B-RI-01 Review Decision: PASS

Reviewer issued the formal RI-01 gate decision:

```text
RI-01 Review Decision: PASS
Scope: Completed
Compatibility Contract: Satisfied
Zero Functional Change: Verified
Implementation Evidence: None
Specification Status: APPROVED / FROZEN (unchanged)
Architecture Expansion: Not Authorized
Next Stage: RI-02 Strict Verification
```

Reviewer confirmations:

```text
RI-01 scope discipline held: only ArchivePublisher addition plus the four
archiveThread() publish call-site rewrites; no opportunistic refactoring.
featureThread() exclusion from the boundary accepted as correct scope
control (separate failure domain).
Compatibility Contract items (archive URL, board URL, JSON schema, DB
schema, archive index, featureThread(), purgeArchive()) all untouched.
The frozen specification proved implementable without architecture
re-discussion; RI-01 validated the specification, not just the code.
```

New artifact created per reviewer suggestion:

```text
.ai/RI_IMPLEMENTATION_HISTORY.md
```

It is the quick-reference RI ledger: one entry per RI patch with status,
boundary, specification version, implementation evidence, compatibility, and
rollback artifact. RI-01 recorded as PASS; RI-02/03/04 recorded as NOT
STARTED. Future RI entries append to this file.

Index updated:

```text
.ai/PROJECT_MAP.md
.ai/NEXT_ACTIONS.md
```

Not performed:

```text
RI-02 implementation (requires explicit session approval)
specification changes
architecture expansion
```

## 2026-07-03 Phase 3C-1B Formal Project Status Declared

Reviewer formally declared the project status:

```text
Architecture: COMPLETE
Governance: STABLE
Specification: APPROVED / FROZEN
Reference Implementation: RI-01 PASSED
Current Active Patch: None
Next Authorized Patch: RI-02 Strict Verification
Architecture Expansion: CLOSED
Specification Review: CLOSED
```

Governance document set frozen by decision (recorded in `DECISIONS.md`):

```text
No new governance document types during Phase 3C-1B-RI.
RI progress and gate decisions -> RI_IMPLEMENTATION_HISTORY.md
Decision changes               -> DECISIONS.md
Detailed process               -> SESSION_LOG.md
Exception: a new major phase (e.g. actual C2 entry) may introduce new
document types under its own review.
```

Not performed:

```text
RI-02 implementation (next authorized patch; awaits explicit session start)
specification changes
architecture expansion
new governance document types
```

## 2026-07-03 Milestone: Phase 3C-1B Foundation Complete

Reviewer evaluation (recorded as chronological note; no new document type):

```text
Milestone: Phase 3C-1B Foundation Complete

  Governance Established
  Architecture Frozen
  Specification Frozen
  Documentation Structure Frozen
  RI-01 Passed

Ready for Verification Phase (RI-02 Strict Verification).
Working discipline confirmed: One Patch At A Time.
Current Active Patch: None - no partially finished work carries into the
next session; RI-02 starts clean when explicitly authorized.
```

## 2026-07-03 Phase 3C-1B-RI-02 Strict Verification Implemented (Awaiting Review)

Reviewer authorized RI-02 START (start only; code changes subject to the
RI-02 Reviewer Gate). Authorization and gate recorded in
`RI_IMPLEMENTATION_HISTORY.md`.

Production file changed:

```text
/srv/majeur/inc/archive.php
```

Backup created before edit:

```text
projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri02-20260703
pre-edit  SHA-256 a3375bd8cfc5d1b10c42e8e3e8c336ada15c0ee98ca896d41381d6de2a4a98ab
post-edit SHA-256 5bc4d01a147f2717c3bbb9ead23f7345bdfa6d6be176631df3159c4a3084b306
```

Pre-implementation code audit findings (resolved within the frozen spec):

```text
post.php assigns thumb sentinel values 'spoiler' (spoilered image) and
'file' (non-image file icon); neither is a file under dir.thumb. Deletion
flows can also unset thumb on legacy rows. Spec 1.1 already scopes the
thumbnail requirement to "every non-deleted file record with a valid
thumbnail name", so RI-02 skips thumbnail copy for sentinel/absent values.
Legacy @copy silently did nothing for them; filesystem outcome identical.
Not Implementation Evidence; no spec change needed.
```

Boundary implementation (verification only inside ArchivePublisher):

```text
ArchivePublisher::copy($source, $destination) returns true only when:
  source is_file && is_readable        (spec 3.1 missing/unreadable rows)
  copy() succeeded                     (spec 3.1 copy failure rows)
  destination is_file                  (spec 5.1 existence)
  filesize(source) === filesize(dest)  (spec 5.1 size)
  sha256(source) === sha256(dest)      (spec 5.1 hash, 5.3 sha256)

ArchivePublisher::write($destination, $content) returns true only when:
  written_bytes === strlen($content)   (spec 5.2 strict write semantics)
  LOCK_EX preserved from legacy behavior.
```

Traceability table - every new return false maps to a spec 3.1 row:

```text
1. HTML source read === false        -> HTML source read failure
2. transformed HTML not a string     -> HTML generation/transform failure
   (preg_replace returns null on PCRE error)
3. strict HTML write failed          -> HTML staging write byte-count mismatch
4. JSON source read === false        -> JSON source read failure
5. strict JSON write failed          -> JSON staging write byte-count mismatch
6. strict media copy failed          -> Source image missing/unreadable
                                        (boundary pre-check) or
                                        Source image copy failure
                                        (copy/size/hash verification)
7. strict thumbnail copy failed      -> Thumbnail missing/unreadable or
                                        Thumbnail copy failure
   (gated by spec 1.1 valid-thumbnail-name rule)

JSON generation/transform failure row: vacuously satisfied - the JSON
transform is str_replace on a verified string, which has no failure mode;
no unreachable check added.
```

All return-false sites execute before the archive DB insert, so a failed
attempt never claims completed archive state (spec 2.2). Existing hard
error() paths for invalid input and DB failure retained as allowed by
spec 3.1.

Caller invariant chain (checkpoint 4, static trace):

```text
Publisher verification fail
  -> archiveThread() returns false (before DB insert / feature / purge / index)
  -> C1a guards:
       inc/functions.php:1915-1924  clean() overflow path: logs, breaks loop,
                                    no deletePostPermanent()
       inc/functions.php:1950-1959  clean() early-404 path: logs, breaks loop,
                                    no deletePostPermanent()
       inc/mod/pages.php:3890-3894  mod_archive_thread(): moderator error,
                                    no mod_delete()
  -> live thread preserved
```

Declared functional changes (intended, spec-defined):

```text
Threads with missing/unreadable source HTML, source JSON, media files, or
real thumbnails now fail archiving with false instead of silently archiving
incomplete artifacts; the live thread is preserved and cleanup stops.
Media copies are now verified by size and sha256 (adds one hash pass per
copied file during archiving).
On failure, artifacts already published to final archive paths in the same
attempt remain on disk: RI-02 has no staging/attempt tracking, and spec 3.3
forbids deleting pre-existing final artifacts, which cannot yet be
distinguished from attempt-created ones. Retry overwrites them. Staging and
cleanup belong to RI-03/RI-04.
```

Success-path external behavior unchanged: archive URLs, board URLs, JSON
schema, DB schema, archive index behavior, featureThread(), purgeArchive(),
deleteFeatured() all untouched.

Verification performed:

```text
php -l /srv/majeur/inc/archive.php
  No syntax errors detected.

/tmp strict-semantics tests under error_reporting(E_ALL):
  copy() success -> true; content hash verified equal.
  write() success -> true (full byte count).
  copy() with missing source -> false, destination never created, no warning.
  write() to missing directory -> false, no warning.

Diff review against pre-RI-02 backup: patch contains only the
ArchivePublisher strict implementation and the guarded call sites above.
```

Residual limitation:

```text
End-to-end archiveThread() regression requires board/DB context and a real
archive action; not executable from this session without archiving a live
production thread. Static trace + boundary unit behavior tests stand in,
consistent with C1a/RI-01 precedent. Reviewer gate decision pending.
```

## 2026-07-03 Phase 3C-1B-RI-02 Review Decision: PASS

Reviewer issued the formal RI-02 gate decision:

```text
RI-02 Review Decision: PASS
Declared Functional Change: Verified
Boundary Contract: PASS
Failure Contract: PASS
Compatibility Contract: PASS
Caller Invariant: PASS
Implementation Evidence: None
Specification: APPROVED / FROZEN (unchanged)
Architecture Expansion: NOT AUTHORIZED
Next Authorized Patch: RI-03 Manifest
```

All four reviewer checkpoints passed. Checkpoint 4 highlighted as the most
important RI-02 validation: for the first time the chain
Verification Fail -> archiveThread() false -> C1a Guard -> Live Thread
Preserved is wired end to end; C1a moved from theory to working protection.

Two reviewer observations recorded (not blockers): sentinel thumbnails are
legacy compatibility covered by spec 1.1 "valid thumbnail name" (not
Implementation Evidence); absent cleanup is roadmap (staging arrives in
RI-03/RI-04), not a defect.

Reviewer note recorded verbatim in `RI_IMPLEMENTATION_HISTORY.md` to preempt
future misreading of deferred cleanup as a specification defect:

```text
RI-02 successfully validates that the frozen Failure Contract is
implementable without reopening the Specification. The remaining limitations
are expected consequences of features intentionally deferred to RI-03 and
RI-04, not specification defects.
```

Current state:

```text
Current Active Patch: None
Next Authorized Patch: RI-03 Manifest (queued; awaits explicit START)
```

Not performed:

```text
RI-03 implementation
specification changes
architecture expansion
```

## 2026-07-03 Phase 3C-1B-RI-03 Manifest / Attempt Identity Implemented (Awaiting Review)

Reviewer authorized RI-03 START with scope: local attempt manifest (JSON),
attempt identity, staging/manifest-cleanup association, foundation for RI-04;
no external URL / DB schema / NAS changes; no archive behavior change beyond
manifest-required additions. Reviewer emphasis: the goal is Attempt Identity,
not the JSON file itself.

Production file changed:

```text
/srv/majeur/inc/archive.php
```

Backup created before edit:

```text
projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri03-20260703
pre-edit  SHA-256 5bc4d01a147f2717c3bbb9ead23f7345bdfa6d6be176631df3159c4a3084b306
post-edit SHA-256 2712cd85372d8f9f4da686cdd30552c8009a0277d67ab2c2c6653d31151959bb
```

Implemented:

```text
ArchivePublisher gains read-side helpers (spec 7.2 stable interface):
  exists($path)   -> @is_file
  describe($path) -> {size_bytes, sha256} or false

New class ArchiveAttempt (spec 1.1 manifest builder; helper classes
permitted by spec 8):
  begin(board, thread_id, archive_dir)
    attempt_id per spec 4.3
    staging root <board>/archive/.stage/<attempt_id>/ per spec 4.4 example
    initial manifest (status "staging"), strict write + read-back parse +
    schema_version check
  addArtifact(type, id, required, source, final, pre_existing, sha_verified)
    all spec 4.5 artifact/verification fields; values not produced by the
    direct-publish model recorded as null, never fabricated
  setStatus() / setCommitted() / write()

archiveThread() integration:
  attempt created after OP validation, before publishing
  every published artifact recorded with pre_existing_final captured
    before overwrite (spec 3.3 cleanup-safety foundation)
  JSON artifact recorded once despite the legacy per-post rewrite loop
  pre-commit manifest checkpoint (status "verified") before DB insert
    (spec 2.1 condition 8: manifest generated and parsed before commit)
  finalize manifest (status "completed") before return true (spec 6.6)
```

Traceability - seven new return-false sites:

```text
 8. attempt begin() failed             -> Manifest write failure (+error_log)
 9. html addArtifact/describe failed   -> Final verification failure
10. json addArtifact/describe failed   -> Final verification failure
11. file addArtifact/describe failed   -> Final verification failure
12. thumb addArtifact/describe failed  -> Final verification failure
13. pre-commit manifest write failed   -> Manifest write failure (+error_log)
14. finalize manifest write failed     -> Manifest write failure (+error_log)
    (site 14 is post-commit: DB row already durable; false is the safe
    direction - live thread preserved; operator resolves per spec 3.2)
```

RI-02's seven sites are untouched. Failed attempts leave their staging root
and manifest at the last written status ("staging"/"verified") as diagnostic
state; failure stage/reason recording and staging cleanup are RI-04 scope.

Manifest status values used: staging -> verified -> completed (subset of
spec 7.3 state mapping).

Verification performed:

```text
php -l /srv/majeur/inc/archive.php: No syntax errors detected.

/tmp lifecycle test (E_ALL): begin -> boundary publish -> addArtifact ->
verified checkpoint -> completed finalize. Manifest read back: schema
version correct, status transitions correct, all spec 4.5 artifact fields
present, recorded sha256 equals actual final-file hash, attempt id matches
spec 4.3 format (example produced:
testboard-123-20260703T171905Z-642346-79c006).

Failure paths: unwritable staging parent -> begin() returns false, no
warning emitted; describe() on missing file -> false.

Diff review against backup: 329-line diff, additions only; no RI-02 line
modified except hoisting publish paths into variables required for
manifest recording.
```

Observation recorded for reviewer: staging root location under the public
archive tree comes from the frozen spec 4.4 example; manifest content is
metadata of already-public files; /virtuelles/archive/.stage/ currently 404
in production; nginx dotfile policy is an infrastructure decision outside
RI scope.

Implementation Evidence: none. Specification remains APPROVED / FROZEN.
Gate decision pending.

## 2026-07-03 Phase 3C-1B-RI-03 Review Decision: PASS

Reviewer approved RI-03:

```text
RI-03 Review Decision: PASS
Implementation Evidence: None (no specification reopening required)
Architecture Expansion: None observed
Specification: APPROVED / FROZEN (unchanged)
Next Authorized Patch: RI-04 Failure Evidence
```

Reviewer assessment: RI-03 completed one of the most important foundations
of the RI series - Attempt Identity - and established a reliable
precondition for RI-04 Safe Cleanup and Failure Evidence.

Current state:

```text
Current Active Patch: None
RI ledger: RI-01 PASS, RI-02 PASS, RI-03 PASS, RI-04 queued
Next Authorized Patch: RI-04 Failure Evidence (awaits explicit START)
```

Not performed:

```text
RI-04 implementation
specification changes
architecture expansion
```

## 2026-07-03 Phase 3C-1B-RI-04 Failure Evidence Implemented (Awaiting Review)

Reviewer authorized RI-04 START with scope: failure evidence recording and
safe cleanup only, using RI-02 failure points, RI-03 attempt identity, and
RI-03 manifest/pre_existing_final ownership data. After RI-04 the next step
is Phase 3C-1B Final Verification Review, not C2.

Production file changed:

```text
/srv/majeur/inc/archive.php
```

Backup created before edit:

```text
projects/zawarudo-board/backups/archive.php.bak-phase3c1b-ri04-20260703
pre-edit  SHA-256 2712cd85372d8f9f4da686cdd30552c8009a0277d67ab2c2c6653d31151959bb
post-edit SHA-256 fdc1eb5386d6ef594148d2185204c0836618030549f7bfaef43825b4e2d7ad55
```

Implemented:

```text
ArchiveAttempt::fail($stage, $reason, $context, $cleanup = true):
  1. Safe cleanup (spec 3.3/6.8): unlink this attempt's manifest.json and
     rmdir this attempt's staging root only. rmdir removes only an empty
     directory, so final artifacts / DB rows / evidence / unrelated files
     are structurally unreachable from the cleanup path.
  2. Evidence record with the exact spec 3.4 field set; expected/actual
     size+hash auto-filled from filesystem when paths known ("if
     available"); cleanup_skipped lists this attempt's published final
     artifacts with pre_existing_final ownership from the RI-03 manifest;
     caller_action_expectation = live_thread_preserved.
  3. Evidence written strictly to <board>/archive/.evidence/<attempt_id>.json
     (archive-local per spec 1.1; outside all staging roots so it survives
     cleanup; frozen open question 3 answered within RI scope per spec 11).
  4. Evidence write failure -> error_log() required by spec 3.1; failure
     path continues; caller still receives false.
  5. Returns false so failure sites read: return $attempt->fail(...).

archiveThread() wiring - all 13 post-attempt return-false sites now route
through fail() with spec 7.3-aligned stages:
  stage:    html_source_read_failed / html_transform_failed /
            json_source_read_failed
  publish:  html_write_byte_count_mismatch / json_write_byte_count_mismatch /
            file_copy_or_verify_failed / thumb_copy_or_verify_failed
  verify:   final_artifact_describe_failed (x4) /
            manifest_precommit_write_failed
  finalize: manifest_finalize_write_failed (cleanup=false per spec 6.7:
            post-commit state preserved for manual review)

DB insert failure: evidence recorded via fail('commit','db_insert_failed'),
then the existing hard error(db_error()) is preserved - the caller return
explicitly allowed by spec 3.1 for this row.

begin() failure remains error_log-only: spec 3.4 scopes the evidence
obligation to failures after attempt creation.
```

Caller-visible behavior: unchanged from RI-02/RI-03 (false or existing hard
error); C1a caller invariant intact; no external URL / DB schema / NAS /
index / featureThread() / purgeArchive() change.

Verification performed:

```text
php -l /srv/majeur/inc/archive.php: No syntax errors detected.

/tmp tests (E_ALL):
  fail() returned false; staging root removed; published final artifact
  untouched by cleanup; evidence file created outside staging; all spec
  3.4 fields present (asserted programmatically); auto-described
  expected_sha256 equals actual source file hash; cleanup_skipped carries
  final_path + pre_existing_final; finalize-mode fail(cleanup=false)
  preserved the staging root and manifest.

Diff review against backup: 141 changed lines; ArchiveAttempt gains
staging_root/archive_dir properties and fail(); 14 failure sites rewired;
no other logic touched.
```

Implementation Evidence: none. Specification remains APPROVED / FROZEN.
Gate decision pending. RI-04 completes the planned RI series; next step
after its gate decision is Phase 3C-1B Final Verification Review.

## 2026-07-03 Phase 3C-1B Final Verification Review (RI-01 through RI-04 vs Frozen Specification)

Read-only review. No production modification, no architecture expansion,
no C2 work. Note: the RI-04 gate decision was still PENDING when this
review started; this review supplies its verification basis.

### A. Integrity verification

```text
Backup chain (each pre-edit hash equals the previous post-patch hash):
  pre-RI-01  faa63b94... (equals C1a-era baseline)
  pre-RI-02  a3375bd8... (= RI-01 post)
  pre-RI-03  5bc4d01a... (= RI-02 post)
  pre-RI-04  2712cd85... (= RI-03 post)
  current    fdc1eb53... (= RI-04 post)
No untracked modification exists anywhere in the series.

php -l: archive.php, functions.php, mod/pages.php all clean.

C1a caller guards intact and unchanged:
  functions.php:1915-1923, functions.php:1950-1958, mod/pages.php:3890-3892.

Cumulative diff original -> current: every hunk falls in original lines
3-104 = file header (new classes) + archiveThread() body (11-120).
purgeArchive() (127-165), featureThread() (173-216), deleteFeatured()
(224-254), RebuildArchiveIndexes(), buildArchiveIndex(),
getArchiveList(), buildFeaturedIndex(), addVote(): zero changes -
mechanical proof of the Compatibility Contract.

Production runtime state: archive/.stage and archive/.evidence do not
exist yet (no archive attempt has run since deployment; both are created
on first use via recursive mkdir). Public URLs unchanged.
```

### B. Specification conformance matrix

Archive Success Contract (spec 2.1), condition by condition:

```text
 1 thread exists & is OP          MET (pre-existing hard errors)
 2 posts/files loaded             MET (pre-existing hard errors)
 3 HTML generated from source     MET (RI-02: read + transform checks)
 4 JSON generated from source     MET (RI-02)
 5 media copied into staging      ADAPTED: direct-to-final publish with
                                  full verification (RI-02); staged-write
                                  model not implemented in RI series
 6 thumbs copied into staging     ADAPTED (same; valid-thumbnail-name rule)
 7 write byte counts match        MET (RI-02, spec 5.2 exact semantics)
 8 manifest generated + parsed    MET (RI-03 pre-commit checkpoint with
                                  read-back parse + schema check)
 9 staging verification passed    ADAPTED: verification happens at publish
                                  time inside the boundary
10 publish/promote completed      ADAPTED: publish direct; no promote step
11 final verification passed      PARTIAL: per-artifact at publish
                                  (copy: exist+size+sha256 vs source;
                                  write: byte count; describe() re-read at
                                  manifest time); no separate whole-set
                                  final re-verification pass
12 DB row after verification      MET (all publish verification precedes
                                  the insert; failures abort pre-insert)
13 DB row verified post-insert    NOT IMPLEMENTED (deferred; manifest
                                  records db.verified=false honestly)
14 index rebuilt and verified     PARTIAL: rebuilt via legacy call; index
                                  verification not implemented (frozen
                                  open question 1; index.verified=false)
15 no failure evidence for run    MET (evidence written only on the
                                  failure path, which returns false)
```

Failure Contract (spec 3):

```text
3.1 rows implemented with evidence + mapped stages: HTML/JSON source read,
    HTML transform, HTML/JSON write byte-count, media/thumb missing or
    copy/verify failure, final-artifact describe failure, manifest write
    failure (pre-commit and finalize), DB insert failure (evidence then
    existing hard error - explicitly allowed), evidence write failure
    (error_log, continue, false).
3.1 rows retained as pre-existing hard errors (allowed): thread missing,
    not OP, DB fatal.
3.1 rows not reachable in the direct-publish model: staging verification
    failure, final promote failure (no staging/promote steps exist).
3.1 archive index rebuild failure: DEVIATION-BY-LEGACY - file_write()
    inside buildArchiveIndex() raises a hard error; live thread is still
    preserved (call precedes caller deletion) but no false/evidence.
    Index was untouched by RI scope. Recorded as future-work finding.
3.1 auto-feature failure: DEVIATION-BY-LEGACY - featureThread() error()
    after commit aborts before finalize instead of allowing base-archive
    true. Safe direction (thread preserved, archive committed); function
    untouched per Compatibility Contract. Future-work finding.
3.2 no automatic retry: MET. 3.3 cleanup boundaries: MET (RI-04; rmdir
    structural safety). 3.4 evidence fields: MET (exact field set).
```

Manifest (spec 4): format JSON, name manifest.json in attempt staging
root, attempt id per 4.3 (format verified in test), schema shape and all
4.5 required fields present with honest nulls; TSV export not produced
(optional, frozen open question 5). MET within RI scope.

Verification policy (spec 5): sha256 per 5.3 MET; byte-count 5.2 MET for
HTML/JSON/manifest/evidence writes; index write not wrapped - permitted
by 5.2's own wording "archive index write, if C1b wraps it"; copy
verification exist+size+hash MET; HTML/JSON final hash-match recorded as
null (not verified) - honest PARTIAL vs the 5.1 matrix.

Lifecycle (spec 6): Stage/Publish collapsed into verified direct publish;
Verify = boundary checks + pre-commit manifest checkpoint; Commit
ordering MET; Finalize MET (completed status, false on finalize-write
failure, cleanup=false post-commit per 6.7); rollback/cleanup boundaries
6.7/6.8 MET.

Future compatibility (spec 7): 7.1 stable interfaces all present (attempt
id, artifact descriptor, schema version, artifact type names, boundaries,
required flags, verification results, evidence shape,
created_by_attempt/pre_existing_final, publish backend boundary). 7.2 all
filesystem access centralized in ArchivePublisher/ArchiveAttempt - a C2
backend can replace internals without touching archiveThread(). 7.3
status values used are a clean subset (staging/verified/completed).

Compatibility Contract (spec 8): all items verified - public archive
URLs, board URLs, JSON schema, DB schema, res/src/thumb destination
semantics, index URL/location, featureThread(), purgeArchive(),
deleteFeatured(), local filesystem destination, C1a caller invariant.
Proof: cumulative diff confined to header + archiveThread(); guard grep;
public URL behavior unchanged; only additions are dot-directories
(.stage/.evidence) created on first use.

RI series requirements (spec 9): four patches, each small, reviewed
individually, independently rollbackable via verified backup chain,
php -l verified, regression-tested at boundary level in /tmp.

### C. Findings for future work (not blockers, not spec violations)

```text
F1 Staged-write + promote model (spec 6.2/6.3) not implemented; direct
   publish with verification stands in. Natural C2 scope.
F2 DB row post-insert verification (2.1 #13) deferred.
F3 Archive index verification (2.1 #14) deferred; index rebuild failure
   is a legacy hard error, not false+evidence (frozen open question 1).
F4 Auto-feature hard error after commit prevents finalize; spec 2.3/3.1
   prefer base-archive success isolation. featureThread() untouched by
   RI scope; needs its own decision.
F5 End-to-end archiveThread() regression still requires a real archive
   action in production context; per-patch /tmp boundary tests and static
   traces stand in (C1a/RI precedent).
F6 .stage/.evidence retention policy is future work (spec 6.6); nginx
   dotfile exposure noted in RI-03 observation.
F7 TSV manifest export not produced (optional; frozen open question 5).
```

### D. Verdict (implementer self-review; acceptance is the reviewer's)

```text
RI-01 through RI-04 conform to the Frozen Specification within the scope
the reviewer authorized for the RI series. Every deviation is either an
authorized adaptation (direct publish), an honest deferral recorded in
the manifest/ledger, or pre-existing legacy behavior protected by the
Compatibility Contract. No Implementation Evidence emerged in any patch
or in this review; the specification survives its reference
implementation unamended.

Specification: APPROVED / FROZEN (unchanged)
Architecture Expansion: none
C2: not started
Production: not modified by this review (read-only)
```

## 2026-07-03 Phase 3C-1B Closed: RI-04 PASS, Final Verification PASS

Reviewer issued both final rulings:

```text
Ruling 1 - RI-04 Failure Evidence: PASS
  Status: APPROVED
  Implementation Evidence: None
  Specification: APPROVED / FROZEN
  Architecture Expansion: None
  RI Series: COMPLETE

Ruling 2 - Phase 3C-1B Final Verification Review: PASS
  Frozen Specification: IMPLEMENTATION VERIFIED
```

F1-F7 all accepted by the reviewer as Future Work; none is a Blocker or a
Specification Failure.

Phase closure decision recorded in DECISIONS.md per reviewer instruction
(governance decision; no new document type):

```text
Phase 3C-1B: CLOSED
Status: IMPLEMENTATION VERIFIED
Future work (C2 and beyond) is new engineering work, not continuation of
Phase 3C-1B.
```

Final phase state:

```text
Phase 3C-1B Status: COMPLETE / CLOSED
Architecture: COMPLETE
Specification: IMPLEMENTATION VERIFIED
Reference Implementation: RI-01 PASS / RI-02 PASS / RI-03 PASS / RI-04 PASS
Final Verification: PASS
Current Active Patch: None
Next Engineering Phase: C2 - Storage Backend Externalization
  (replace ArchivePublisher backend local filesystem with NAS backend;
   requires its own governance and explicit authorization; NOT STARTED)
```

Updated artifacts:

```text
.ai/DECISIONS.md (phase closure decision)
.ai/RI_IMPLEMENTATION_HISTORY.md (RI-04 PASS; Final Verification PASS;
  final phase declaration)
.ai/NEXT_ACTIONS.md (phase closed; C2 gate noted)
```

Not performed:

```text
C2 work of any kind
production modification
specification changes
architecture expansion
```

## 2026-07-03 Phase 3C-1B Milestone Snapshot

Per reviewer suggestion, a milestone snapshot was taken before any C2 work.

Snapshot directory:

```text
projects/zawarudo-board/backups/milestone-phase3c1b-complete-20260703/
  srv-majeur-code-config-20260703.tar.gz   (16 MB, 2137 files, mode 600)
  zawarudo-board-ai-docs-20260703.tar.gz   (1.8 MB)
  SHA256-MANIFEST.txt
```

Production snapshot scope: /srv/majeur code and config, excluding
generated pages and media (res/, src/, thumb/, src_stop, src.disabled*,
src.empty*). Read-only against production. Tar integrity verified:
inc/archive.php extracted from the tar is byte-identical to production
(sha256 fdc1eb53...). The tar contains instance-config secrets and is
therefore mode 600 and excluded from git.

SHA256-MANIFEST.txt pins: the three deployed production files
(archive.php fdc1eb53..., functions.php 5b882ff8...,
mod/pages.php c835fe7e...), the full RI backup chain (faa63b94 ->
a3375bd8 -> 5bc4d01a -> 2712cd85), the three C1a backups, and both
snapshot tars.

Git baseline:

```text
Repository: initialized at projects/zawarudo-board/ (the workspace was
  not previously a git repository; production /srv/majeur remains
  non-git per the frozen GIT_MIGRATION_PLAN decision).
Commit: 25562b5 "Phase 3C-1B complete: archive writer governance +
  RI-01..04 verified" (786 files: .ai docs, backups, staging, CTS).
Tag: phase3c1b-complete (annotated; embeds the production archive.php
  baseline sha256).
.gitignore: excludes the production code/config tar (secrets); its
  sha256 remains pinned by the committed manifest.
Constraint recorded in the commit message: do not push this repository
  to any remote before a secret audit (GIT_MIGRATION_PLAN
  source-boundary rules).
```

Result: code, config, documentation, and the complete backup chain are
preserved and cross-pinned (git tag <-> sha256 manifest <-> production).
C2 can start from a clean, comparable, restorable baseline.

Not performed: C2 work, production modification, specification changes.

## 2026-07-03 Phase 3C-2 START: Storage Backend Externalization Architecture Review

Reviewer approved Phase 3C-2 START, current stage Architecture, with
constraints: no production modification, no local-filesystem replacement, no
NAS writes, Architecture Review only; a new Frozen Specification must be
submitted before any implementation.

New artifact (new phase, so a new document is permitted under the
document-set freeze exception):

```text
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md
```

Inputs used: post-RI-04 production code (read-only), the frozen and
implementation-verified C1b specification (sections 7.1-7.3), the C2
transaction engine concept note, the architecture pivot notice, the Phase
3C-1B architecture plan, RI ledger findings F1-F7, and the phase3c1b-complete
milestone snapshot.

Key architecture findings recorded:

```text
- The Phase 3C-1B boundary (ArchivePublisher 4 methods + ArchiveAttempt) is
  the complete storage touchpoint of archiveThread(); backend externalization
  inserts beneath it without touching archiveThread() or the contracts.
- Local consumer inventory constraint: purgeArchive(), featureThread(),
  deleteFeatured(), buildArchiveIndex(), and the nginx read path all consume
  the LOCAL archive tree; NAS-only writes would break them. This drives the
  dual-write recommendation.
- Recommendation set R1-R5: interface + LocalFilesystemBackend first (zero
  functional change); dual-write (local authoritative + optional external
  replica) as first externalization mode; transport leaning SSH push (B3)
  over mount (B2) because failure behavior maps cleanly to the frozen
  failure contract and avoids hung-mount coupling to the posting flow;
  object storage deferred; RI discipline carried forward.
- Risks K1-K5, open questions Q1-Q8, decision gate D1-D3 recorded in the
  review document.
```

Updated: PROJECT_MAP.md (index entry), NEXT_ACTIONS.md (phase state).

Not performed:

```text
production modification
local filesystem replacement
NAS writes
implementation of any kind
Phase 3C-2 specification drafting (awaits decision gate D1-D3)
```

## 2026-07-03 Phase 3C-2 Specification Draft

Session started from the closed Phase 3C-1B state:

```text
Phase 3C-1B: CLOSED / IMPLEMENTATION VERIFIED
Tag: phase3c1b-complete
Current Active Patch: None
C2 implementation: not started
```

Governance inputs read:

```text
.ai/DECISIONS.md
.ai/NEXT_ACTIONS.md
.ai/RI_IMPLEMENTATION_HISTORY.md
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md
```

Reviewer decisions D1-D3 were treated as the session authorization:

```text
D1 accepted R1-R5 from the C2 Architecture Review.
D2 excluded transaction persistence, resume, queue worker, async retry
   engine, C2 transaction engine, URL routing change, object storage cutover,
   and public archive URL redesign from the first C2 round.
D3 authorized drafting the Phase 3C-2 Storage Backend Externalization
   Specification.
```

New artifact:

```text
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
```

Specification draft contents:

```text
- Backend Interface: copy, write, exists, describe, publicUrl; publicUrl
  reserved with no first-round URL change.
- Dual-write Policy: local leg primary/authoritative; external leg optional
  for the first C2 round; local failure fails archiveThread(); optional
  external failure is recorded and may still allow archiveThread() success
  when all local requirements pass.
- Manifest Policy: per-artifact per-leg recording of backend role, required
  state, attempted/success state, path, size, sha256, verification, and
  failure fields, with no secrets.
- Transport Decision: B2 mount rejected for first round; B3 SSH/SFTP push
  selected for the specification; timeout, retry, and remote sha256
  verification requirements drafted.
- Local Consumer Preservation: purgeArchive(), featureThread(),
  deleteFeatured(), buildArchiveIndex(), nginx public read path, and the
  local archive tree remain first-round source of truth.
- Rollback: disable external leg; local behavior must remain unaffected.
- Security: SSH credentials/secrets not in docs repo or git; manifests may
  record paths and hashes but not keys or secrets.
- Patch Series Proposal: C2-RI-01 through C2-RI-06, all small, reviewable,
  rollbackable, and independently verifiable; proposal only.
```

Updated artifacts:

```text
.ai/DECISIONS.md
.ai/PROJECT_MAP.md
.ai/SESSION_LOG.md
.ai/NEXT_ACTIONS.md
```

Not performed:

```text
production modification
archive.php modification
NAS modification or NAS write
Local Filesystem replacement
nginx / Docker / DB schema change
public URL change
C2 implementation
transaction persistence / resume / queue / async retry implementation
C3 or object storage work
```

Next required action: reviewer decision on the specification draft. C2
implementation remains blocked until the specification is frozen and a
separate patch START gate is granted.

## 2026-07-03 Phase 3C-2 Specification Review: APPROVED / FROZEN

Reviewer reviewed:

```text
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
```

Review verdict:

```text
APPROVED
Status: FROZEN
Specification ID: P3C2-STORAGE-BACKEND-SPEC-20260703-001
Next Stage: C2 Reference Implementation Patch Series
Implementation Authorization: NOT GRANTED
```

Findings:

```text
No blocking contract contradiction found.
No scope violation found.
D1-D3 are incorporated.
Local archive tree remains primary and authoritative.
External leg is optional in the first C2 round.
SSH/SFTP push is the first specified transport shape.
Public URLs, DB schema, nginx, Docker, NAS state, and object storage remain
outside first-round C2 implementation scope.
```

Reviewer resolutions before freeze:

```text
Q-C2-1 Timeout defaults accepted:
  connect 5s, per-file transfer 30s, remote sha256 15s,
  overall per-artifact 45s.
Q-C2-2 Zero immediate retries in first C2 round.
Q-C2-3 C2-RI-04 starts as a disabled SSH/SFTP backend harness against a
  non-production target; real dependency choice is reviewed inside that gate.
Q-C2-4 Manifest schema vNext remains C2-RI-03, after local backend selection
  wiring and before external backend harness work.
```

Frozen C2 Reference Implementation Patch Series proposal:

```text
C2-RI-01 Backend Interface + LocalFilesystemBackend
C2-RI-02 Local Backend Selection Wiring
C2-RI-03 Manifest Schema vNext For Legs
C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
C2-RI-05 Optional External Dual-Write, Disabled By Default
C2-RI-06 Optional External Dual-Write Rehearsal
```

Updated artifacts:

```text
.ai/PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md
.ai/DECISIONS.md
.ai/PROJECT_MAP.md
.ai/SESSION_LOG.md
.ai/NEXT_ACTIONS.md
```

Not performed:

```text
production modification
archive.php modification
NAS modification or NAS write
Local Filesystem replacement
nginx / Docker / DB schema change
public URL change
C2 implementation
transaction persistence / resume / queue / async retry implementation
C3 or object storage work
```

Next required action: request a separate START gate for C2-RI-01. Until that
gate is granted, Current Active Patch remains None.

## 2026-07-03 C2-RI-01 Backend Interface + LocalFilesystemBackend

Authorization:

```text
User formally authorized C2-RI-01 Backend Interface + LocalFilesystemBackend.
Discipline: one patch only; complete, review, PASS, then return to
Current Active Patch: None before any C2-RI-02 authorization.
```

Scope:

```text
Production file changed:
  /srv/majeur/inc/archive.php

Patch boundary:
  Add ArchiveStorageBackend interface.
  Add LocalFilesystemBackend implementing copy/write/exists/describe/publicUrl.
  Keep ArchivePublisher public static methods and delegate to local backend.
  Do not change archiveThread(), manifest schema, backend selection, external
  leg, NAS, public URLs, DB, nginx, Docker, featureThread(), purgeArchive(),
  deleteFeatured(), or buildArchiveIndex().
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri01-20260703
pre-edit sha256: fdc1eb5386d6ef594148d2185204c0836618030549f7bfaef43825b4e2d7ad55
```

Work artifact:

```text
staging/archive.php.phase3c2-ri01.work
sha256: 724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc
```

Implementation notes:

```text
The work file was patched first and verified before installing.
sudo cp was attempted but unavailable because sudo required a password.
Direct cp to /srv/majeur/inc/archive.php succeeded under existing file and
directory permissions.
Production owner/group/mode after install: nobody:nogroup 775.
```

Verification:

```text
php -l staging/archive.php.phase3c2-ri01.work:
  No syntax errors detected
staging boundary behavior test:
  C2-RI-01 boundary behavior PASS
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
production boundary behavior test:
  C2-RI-01 production boundary behavior PASS
class Archive section unchanged byte-for-byte from backup:
  PASS
production sha256:
  724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc
```

Review verdict:

```text
C2-RI-01: PASS
Reviewer Confirmation: PASS approved by user/reviewer on 2026-07-03
Declared Functional Change: Zero
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: C2-RI-02 Local Backend Selection Wiring
Next Patch Authorization: NOT GRANTED
```

Not performed:

```text
C2-RI-02
backend selection wiring
manifest schema vNext
external backend
dual-write
NAS write
public URL change
DB/nginx/Docker change
transaction persistence / resume / queue / async retry
C3 or object storage work
```

Reviewer follow-up confirmation:

```text
User/reviewer explicitly approved: C2-RI-01 PASS.
No additional implementation authorized.
C2-RI-02 remains NOT GRANTED.
```

## 2026-07-03 C2-RI-02 Local Backend Selection Wiring

Authorization:

```text
Reviewer Decision: C2-RI-02 START
Patch: Local Backend Selection Wiring
Status: AUTHORIZED
Scope: backend selection wiring only; default LocalFilesystemBackend;
zero functional change; no archiveThread() change; no external backend.
```

Scope:

```text
Production file changed:
  /srv/majeur/inc/archive.php

Patch boundary:
  Add ArchivePublisher::BACKEND_LOCAL.
  Add ArchivePublisher::selectedBackendName().
  Add ArchivePublisher::createBackend($backend_name).
  Keep default and only active backend as LocalFilesystemBackend.
  Accept local and local-filesystem as local backend names.
  Fall back to local for unauthorized values such as ssh-sftp.
```

Forbidden scope preserved:

```text
No SSH/SFTP backend.
No NAS write.
No dual-write.
No manifest vNext.
No timeout/retry/remote sha256.
No nginx/Docker/DB/public URL change.
No C2-RI-03 or later work.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri02-20260703
pre-edit sha256: 724539692f7165b2c09099d72a5d374e051d1a64fcb73dda03b534344db65cdc
```

Work artifact:

```text
staging/archive.php.phase3c2-ri02.work
sha256: cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719
```

Verification:

```text
php -l staging/archive.php.phase3c2-ri02.work:
  No syntax errors detected
staging selection behavior tests:
  default local selection PASS
  explicit local selection PASS
  invalid backend fallback PASS
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
production selection behavior tests:
  production default local selection PASS
  production explicit local selection PASS
  production invalid backend fallback PASS
class Archive section unchanged byte-for-byte from backup:
  PASS
production sha256:
  cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719
production owner/group/mode after install:
  nobody:nogroup 775
```

Review verdict:

```text
C2-RI-02: PASS
Declared Functional Change: Zero
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: C2-RI-03 Manifest Schema vNext For Legs
Next Patch Authorization: NOT GRANTED
```

Not performed:

```text
C2-RI-03
manifest schema vNext
SSH/SFTP backend
NAS write
dual-write
timeout/retry/remote sha256
nginx/Docker/DB/public URL change
C3 or object storage work
```

## 2026-07-03 C2-RI-02 Reviewer Confirmation And C2-RI-03 Authorization

Reviewer decision:

```text
C2-RI-02: PASS
Verified:
  Backend selection abstraction established.
  Default backend remains LocalFilesystemBackend.
  Invalid backend safely falls back to local.
  archiveThread() unchanged.
  No behavior change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-03 Manifest Schema vNext For Legs
```

## 2026-07-03 C2-RI-03 Manifest Schema vNext For Legs

Authorization:

```text
Reviewer authorized C2-RI-03 Manifest Schema vNext For Legs as the next
patch after C2-RI-02 PASS.
```

Scope:

```text
Production file changed:
  /srv/majeur/inc/archive.php

Patch boundary:
  Advance manifest schema version to p3c2-storage-backend-manifest-v1.
  Set attempt phase to Phase 3C-2.
  Add artifacts[].legs[0] local primary leg records in addArtifact().
  Preserve existing top-level artifact fields for cleanup/evidence.
```

Leg fields verified:

```text
artifact_type
logical_target_path
leg_name = local
backend_type = local-filesystem
backend_role = primary
required
attempted = true
success = true
path_or_remote_path
public_url
size_bytes
sha256
verification_method
verification_success = true
failure_stage = null
failure_reason = null
duration_ms = null
verified_utc
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri03-20260703
pre-edit sha256: cd6cf600edfb9bffee05f46509fa5ec2086525e5f26c15c23c0635867e107719
```

Work artifact:

```text
staging/archive.php.phase3c2-ri03.work
sha256: 85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13
```

Verification:

```text
php -l staging/archive.php.phase3c2-ri03.work:
  No syntax errors detected
staging manifest lifecycle test:
  C2-RI-03 manifest vNext local leg PASS
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
production manifest lifecycle test:
  production C2-RI-03 manifest vNext local leg PASS
class Archive section unchanged byte-for-byte from backup:
  PASS
production sha256:
  85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13
production owner/group/mode after install:
  nobody:nogroup 775
```

Review package status:

```text
C2-RI-03: IMPLEMENTED - VERIFICATION PASS - AWAITING REVIEWER CONFIRMATION
Declared Functional Change: Manifest shape only
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
Next Patch Authorization: NOT GRANTED
```

Not performed:

```text
C2-RI-04
SSH/SFTP backend
NAS write
dual-write
timeout/retry/remote sha256
nginx/Docker/DB/public URL change
C3 or object storage work
```

## 2026-07-03 C2-RI-03 Reviewer Confirmation And C2-RI-04 Authorization

Reviewer decision:

```text
C2-RI-03: PASS
Verified:
  Manifest schema successfully evolved to leg model.
  Local primary leg established.
  Legacy compatibility preserved.
  archiveThread() unchanged.
  No behavior change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
```

## 2026-07-03 C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default

Authorization:

```text
Reviewer authorized C2-RI-04 SSH/SFTP Backend Harness, Disabled By Default
as the next patch after C2-RI-03 PASS.
```

Scope:

```text
Production file changed:
  /srv/majeur/inc/archive.php

Patch boundary:
  Add SshSftpBackendHarness implementing ArchiveStorageBackend.
  Keep harness disabled by default and fail-closed.
  Do not add ssh-sftp to ArchivePublisher::createBackend().
  Keep storage_backend=ssh-sftp falling back to local.
  Do not execute SSH/SFTP commands.
  Do not write NAS paths.
  Do not add dual-write.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri04-20260703
pre-edit sha256: 85cdcf9cab7397ed314a2cd3d3f2e2e8ea3ae70c41de70b6d6e5bbaef7369f13
```

Work artifact:

```text
staging/archive.php.phase3c2-ri04.work
sha256: 30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6
```

Verification:

```text
php -l staging/archive.php.phase3c2-ri04.work:
  No syntax errors detected
staging tests:
  selection remains local PASS
  disabled harness fail-closed PASS
  timeout and remote sha256 helper PASS
  secret redaction PASS
  class Archive section unchanged in work file
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
production tests:
  production selection remains local PASS
  production disabled harness fail-closed PASS
  production timeout and remote sha256 helper PASS
  production secret redaction PASS
  class Archive section unchanged
production sha256:
  30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6
production owner/group/mode after install:
  nobody:nogroup 775
```

Review package status:

```text
C2-RI-04: IMPLEMENTED - VERIFICATION PASS - AWAITING REVIEWER CONFIRMATION
Declared Functional Change: Zero in production/default path
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: C2-RI-05 Optional External Dual-Write, Disabled By Default
Next Patch Authorization: NOT GRANTED
```

Not performed:

```text
C2-RI-05
dual-write policy path
external leg enablement
NAS write
nginx/Docker/DB/public URL change
C3 or object storage work
```

## 2026-07-03 C2-RI-04 Reviewer Confirmation And C2-RI-05 Authorization

Reviewer decision:

```text
C2-RI-04: PASS
Verified:
  SSH/SFTP backend abstraction established.
  Harness implemented.
  Fail-closed by default.
  No backend activation.
  No NAS writes.
  No dual-write.
  archiveThread() unchanged.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-05 Optional External Dual-Write, Disabled By Default
```

Reviewer warning recorded for C2-RI-05 gate:

```text
C2-RI-05 is the first C2 patch that can change production behavior when
explicitly configured. Reviewer gate changes from Zero Functional Change to:
Declared Functional Change == Frozen C2 Specification.
Required verification:
  Local PASS -> External FAIL -> Archive SUCCESS -> Manifest records external failure.
  Local PASS -> External PASS -> Manifest records both legs PASS.
```

## 2026-07-03 C2-RI-05 Optional External Dual-Write, Disabled By Default

Authorization:

```text
Reviewer authorized C2-RI-05 Optional External Dual-Write, Disabled By Default
as the next patch after C2-RI-04 PASS.
```

Scope:

```text
Production file changed:
  /srv/majeur/inc/archive.php

Patch boundary:
  Add external_dual_write_enabled policy, disabled by default.
  Attempt manifest records external_dual_write policy.
  After local publish success, optionally attempt external replica publish.
  External leg is non-authoritative and required=false.
  External failure does not make ArchivePublisher::copy/write return false
  after local success.
  addArtifact() appends external leg result only when it matches the current
  final path.
  Manifest/evidence writes under .stage/.evidence are not externalized.
```

Rollback artifact:

```text
backups/archive.php.bak-phase3c2-ri05-20260703
pre-edit sha256: 30214c591e5362eb7223c03c1c1e4843f148b886927c288bf730884be20b86e6
```

Work artifact:

```text
staging/archive.php.phase3c2-ri05.work
sha256: 5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
```

Verification:

```text
php -l staging/archive.php.phase3c2-ri05.work:
  No syntax errors detected
staging tests:
  disabled policy local-only manifest PASS
  local PASS external FAIL archive SUCCESS manifest failure PASS
  local PASS external PASS manifest both legs PASS
  class Archive section unchanged in work file
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
production tests:
  production disabled policy local-only manifest PASS
  production local PASS external FAIL archive SUCCESS manifest failure PASS
  production local PASS external PASS manifest both legs PASS
  class Archive section unchanged
production sha256:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
production owner/group/mode after install:
  nobody:nogroup 775
```

Review package status:

```text
C2-RI-05: IMPLEMENTED - VERIFICATION PASS - AWAITING REVIEWER CONFIRMATION
Declared Functional Change: Optional external dual-write when explicitly configured
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: C2-RI-06 Optional External Dual-Write Rehearsal
Next Patch Authorization: NOT GRANTED
```

Not performed:

```text
C2-RI-06
NAS write
nginx/Docker/DB/public URL change
C3 or object storage work
```

## 2026-07-03 C2-RI-05 Reviewer Confirmation And C2-RI-06 Authorization

Reviewer decision:

```text
C2-RI-05: PASS
Verified:
  Declared Functional Change matches the Frozen Specification.
  Local remains the primary leg.
  Optional external leg behaves according to policy.
  Manifest correctly records both success and failure per leg.
  archiveThread() unchanged.
  No unauthorized infrastructure change.
  No Implementation Evidence.
Current Active Patch: None
Next Authorized Patch: C2-RI-06 Optional External Dual-Write Rehearsal
```

Reviewer positioning recorded for C2-RI-06:

```text
C2-RI-06 must not add any functionality.
C2-RI-06 is rehearsal only.
Pipeline to verify:
  Local PASS
  External PASS
  Manifest
  Evidence
  Rollback
  Verification
```

## 2026-07-03 C2-RI-06 Optional External Dual-Write Rehearsal

Authorization:

```text
Reviewer authorized C2-RI-06 Optional External Dual-Write Rehearsal as the
next patch after C2-RI-05 PASS.
```

Scope:

```text
Rehearsal only.
No production code change.
No new architecture.
No NAS write.
Use existing C2-RI-05 optional external dual-write implementation.
Use non-production local and external roots under /tmp.
```

Artifacts:

```text
Rehearsal script:
  staging/phase3c2-ri06-rehearsal.php
Summary evidence:
  staging/phase3c2-ri06-rehearsal/evidence.json
Non-production local root:
  /tmp/phase3c2-ri06-rehearsal/local/
Non-production external root:
  /tmp/phase3c2-ri06-rehearsal/external/
```

Verification:

```text
php -l staging/phase3c2-ri06-rehearsal.php:
  No syntax errors detected
Rehearsal execution:
  PASS
Production archive.php hash before/after rehearsal:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
Success manifest:
  status=completed
  legs=2
  external_success=true
Failure evidence:
  reason=ri06_rehearsal_forced_failure
  cleanup_attempted=true
Rollback manifest:
  external_dual_write.enabled=false
  legs=1
```

Review package status:

```text
C2-RI-06: PASS
Declared Functional Change: None; rehearsal only
Specification: APPROVED / FROZEN
Implementation Evidence: None
Architecture Expansion: None
Current Active Patch: None
Next Patch: None authorized
```

Not performed:

```text
production archive.php modification
NAS write
SSH/SFTP production activation
nginx/Docker/DB/public URL change
transaction persistence / resume / queue / async retry
C3 or object storage work
```

## 2026-07-03 Phase 3C-2 Reference Implementation Closure

Reviewer final decision:

```text
Phase 3C-2 Reference Implementation: COMPLETE
Decision: PASS
Status: CLOSED
Implementation Status: IMPLEMENTATION VERIFIED
Current Active Patch: None
```

Reviewer verified:

```text
C2-RI-01 Backend Interface: PASS
C2-RI-02 Backend Selection: PASS
C2-RI-03 Manifest vNext: PASS
C2-RI-04 SSH/SFTP Harness: PASS
C2-RI-05 Optional Dual-write: PASS
C2-RI-06 Rehearsal: PASS
```

Closure findings:

```text
Reference Implementation completed without requiring Specification
modification.
No Implementation Evidence requiring Architecture Review was discovered.
C2-RI-06 verified the Local -> External -> Manifest -> Evidence -> Rollback
pipeline without adding functionality.
Rollback verification returned external_dual_write_enabled=false to local-only
manifest behavior.
/srv/majeur/inc/archive.php hash unchanged:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
```

Next phase note:

```text
Remaining work is Deployment Engineering, not Reference Implementation.
Proposed next phase:
  Phase 3D Production Rollout
Expected scope:
  Cutover Planning
  Pilot Deployment
  Feature Flag Activation
  Observation Window
  Rollback Plan
  Production Evidence
```

Not performed:

```text
production activation
NAS write
nginx/Docker/DB/public URL change
C3 or object storage work
```

## 2026-07-03 Phase 3D Production Rollout Planning

Authorization:

```text
User approved executing the next stage according to current governance:
Phase 3D Production Rollout Planning.
```

Boundary:

```text
Planning only.
Phase 3D is Deployment Engineering, not Reference Implementation.
No production external backend activation.
No NAS write.
No SSH/SFTP production write.
No archive.php implementation change.
No nginx/Docker/DB/public URL change.
No C3/object storage work.
No rollout execution.
```

New artifact:

```text
.ai/PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md
```

Plan contents:

```text
3D-G0 Rollout Plan Review
3D-G1 Readiness Audit
3D-G2 Production Transport Patch Plan
3D-G3 Non-Production Production-Like Pilot
3D-G4 Limited Production Pilot
3D-G5 Observation Window
3D-G6 Rollout Expansion Decision
```

Readiness finding:

```text
C2-RI-04 implemented a disabled SSH/SFTP harness only.
The current production code cannot produce a true external PASS through a
production transport without a separately reviewed deployment patch/gate.
If external_dual_write_enabled is enabled with only the current harness, local
publish may still succeed but the manifest will record external failure.
```

Updated artifacts:

```text
.ai/DECISIONS.md
.ai/NEXT_ACTIONS.md
.ai/PROJECT_MAP.md
.ai/SESSION_LOG.md
```

Next required action:

```text
Reviewer decision on PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md:
  APPROVED / ADJUST / REJECT

If APPROVED, 3D-G1 Readiness Audit still requires a separate START gate.
```

## 2026-07-03 Phase 3D-G1 Readiness Audit

Authorization:

```text
Reviewer approved and authorized 3D-G1 Readiness Audit.
```

Boundary:

```text
Read-only audit only.
No config write.
No archive.php change.
No NAS write.
No SSH/SFTP production write.
No external backend activation.
No nginx/Docker/DB/public URL change.
No rollout execution.
```

New artifact:

```text
.ai/PHASE3D_G1_READINESS_AUDIT_20260703.md
```

Verification:

```text
/srv/majeur/inc/archive.php sha256:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
php -l /srv/majeur/inc/archive.php:
  No syntax errors detected
Externalization config keys:
  archive.storage_backend absent
  archive.external_dual_write_enabled absent
  archive.external_backend absent
Archive directories:
  observed board archive directories contain res/src/thumb
  observed board archive directories currently lack .stage/.evidence
```

Readiness finding:

```text
3D-G1 Readiness Audit: COMPLETE
Production external activation: NOT READY
Reason:
  production-capable SSH/SFTP transport is not implemented/activated
  external backend config is absent
  secret storage path and operator ownership are not approved
  no production pilot target has been selected
  first-pilot .stage/.evidence creation must be observed
```

Next required action:

```text
Reviewer decision on PHASE3D_G1_READINESS_AUDIT_20260703.md:
  PASS / ADJUST / REJECT

If PASS, 3D-G2 Production Transport Patch Plan still requires separate START
authorization.
```

## 2026-07-03 Phase 3D-G1 PASS And 3D-G2 Production Transport Patch Plan

Reviewer decision:

```text
Phase 3D-G1: PASS
Readiness Audit: COMPLETE
Production External Activation: NOT READY
Blockers: Confirmed
Current Active Patch: None
Next Authorized Work: 3D-G2 Production Transport Patch Plan
No rollout authorization granted.
```

New artifact:

```text
.ai/PHASE3D_G2_PRODUCTION_TRANSPORT_PATCH_PLAN_20260703.md
```

3D-G2 decision options:

```text
Option A: planning-only, no production external activation.
Option B: implement production-capable SSH/SFTP backend as a separately
          authorized deployment-engineering patch.
Option C: reject SSH/SFTP for rollout and return to architecture review.
```

Recommendation:

```text
Option B, as a separately authorized patch series only.
```

Proposed patch series:

```text
3D-T01 Secret Path And Config Contract
3D-T02 Production SSH/SFTP Backend Implementation
3D-T03 Backend Selection For External Leg
3D-T04 Non-Production Production-Like Transport Pilot
3D-T05 Limited Production Pilot Preparation
```

Not performed:

```text
production rollout
production external backend activation
NAS write
SSH/SFTP production write
archive.php implementation change
nginx/Docker/DB/public URL change
C3/object storage work
```

## 2026-07-03 Phase 3D-G2 Reviewer Verdict

Reviewer verdict:

```text
Phase 3D-G2 Production Transport Patch Plan: PASS
Status: APPROVED
Current Active Patch: None
Production Rollout: NOT GRANTED
Implementation: NOT GRANTED
```

Implication:

```text
3D-G2 is approved as a planning artifact.
No 3D-T01 implementation is authorized.
No rollout authorization is granted.
Next possible work: 3D-T01 Secret Path And Config Contract.
3D-T01 requires separate START authorization before any file/config/code
change.
```

## 2026-07-03 Phase 3D-T01 Secret Path And Config Contract

Authorization:

```text
3D-T01 Secret Path And Config Contract authorized.
Production Rollout: NOT GRANTED
External Activation: NOT GRANTED
```

Implemented artifacts:

```text
.ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md
staging/phase3d-t01/validate_archive_external_config.php
```

Contract summary:

```text
secret file: /etc/majeur/archive-external-backend.php
secret file ownership/mode: root:nogroup 0640
secret parent ownership/mode: root:nogroup 0750
feature flag: archive.external_dual_write_enabled
default/rollback: local-only, external_dual_write_enabled=false
inline secret values in application config: forbidden
```

Verification:

```text
php -l staging/phase3d-t01/validate_archive_external_config.php: PASS
validator self-tests: PASS
rollback sample: PASS, local-only
/srv/majeur/inc/archive.php sha256 unchanged:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
php -l /srv/majeur/inc/archive.php: PASS
```

Not performed:

```text
production config write
secret creation
archive.php transport behavior change
SSH/SFTP enablement
NAS write
external backend activation
dual-write activation
production rollout
nginx/Docker/DB/public URL change
Architecture Review or Specification reopening
```

Result:

```text
3D-T01 implementation complete.
Implementation Evidence requiring Architecture Review: None.
Current Active Patch: None.
STOP: Await Reviewer Gate before authorizing 3D-T02.
```
