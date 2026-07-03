# Bazukachan Notes

## Identity

- Project line: Zawarudo Board / Bazukachan
- Local path: `/srv/majeur`
- Public name may be `Zawarudo Board`.
- The deployment path is not currently a Git repository.

## Existing API

Bazukachan has an existing 4chan-compatible JSON API.

Observed implementation points:

- `/srv/majeur/inc/api.php` defines an `Api` class for translating local post and thread data to 4chan-style JSON fields.
- `/srv/majeur/inc/route.php` routes:
  - `/%b/%d.json` to `sb_api_board`
  - `/%b/threads.json` to `sb_api`
  - `/%b/catalog.json` to `sb_api`
- `/srv/majeur/inc/controller.php` contains API controller functions.
- `/srv/majeur/inc/functions.php` generates JSON pages, catalog JSON, threads JSON, and thread JSON.
- `/srv/majeur/post.php` supports `json_response` partially in posting flows.

Known generated JSON:

- `catalog.json`
- `threads.json`
- `res/{thread_id}.json`
- board page JSON such as `0.json`, `1.json`, etc.

Not confirmed:

- Standalone `post/{id}` endpoint.
- Public search JSON API.
- `boards.json` implementation.

## Future API Direction

Possible future read-only endpoints:

- `GET /api/boards`
- `GET /api/latest`
- `GET /api/post/{board}/{id}`
- `GET /api/thread/{board}/{id}`

Avoid:

- `GET /api/post/{id}` unless cross-board ID uniqueness is solved.

Expected implementation constraint:

- Database schema changes are not expected for these read-only endpoints.

## Audit Notes

Before changing Bazukachan code, audit:

- route registration
- controller behavior
- generated JSON schemas
- board discovery/configuration
- post lookup performance
- deleted or hidden post behavior
- cache and rebuild behavior

## 2026-06-26 Moderator Post Cookie ID Display

Goal: show the first 8 characters of each post's unique user cookie beside the moderator-visible
IP address in post headers.

Production target:

- `/srv/majeur/templates/post/ip.html`

Prepared plan directory:

- `/home/linne056/codex-test/staging/bazukachan-post-cookie-id-20260626`

Prepared files:

- `work/ip.html`
- `install.sh`
- `rollback.sh`
- `README.md`

Implementation intent:

- Existing guard remains unchanged:
  `post.mod && (show_ip permission || sitewide_post_info permission)`.
- Existing IP display remains unchanged.
- Adds `[cookieprefix]` only when `post.cookie` exists.
- Uses explicit escaping because Bazukachan Twig has `autoescape=false`:
  - `title="{{ post.cookie|e }}"`
  - `{{ post.cookie|slice(0,8)|e }}`

Install behavior:

- Creates backup:
  `/srv/majeur/templates/post/ip.html.bak.post-cookie-id-20260626`
- Installs prepared `work/ip.html`.
- Clears Twig compiled cache under `/srv/majeur/templates/cache`.

Rollback behavior:

- Restores the backup to `/srv/majeur/templates/post/ip.html`.
- Clears Twig compiled cache again.

Status:

- Codex prepared and reviewed the plan files.
- Codex could not install from the sandbox because `/srv/majeur/templates/post/ip.html` is not
  writable by `linne056`, and `sudo` requires an interactive password in this environment.
- Requester should run `install.sh` directly in a terminal, then verify moderator-visible post
  headers on a thread page and in Report queue.

Important operational note:

- Template changes may not appear until Twig compiled cache is cleared. This was also observed
  during the Report queue thread-title change: production template source was updated, but the
  web view still used stale compiled templates from `/srv/majeur/templates/cache`.

## 2026-06-26 Report Queue Thread Title Display

Goal: show the source thread title in the moderator Report queue metadata block, under `Board:`
and above `Reason:`.

Production targets:

- `/srv/majeur/inc/mod/pages.php`
- `/srv/majeur/templates/mod/report.html`

Plan directory:

- `/home/linne056/codex-test/staging/bazukachan-report-thread-title-20260626`

Behavior:

- `mod_reports()` now reads the reported post's OP subject:
  - OP report: uses the reported post's `subject`.
  - Reply report: uses the reply's `thread` field as the OP id and queries that OP's `subject`.
- Template displays `Thread: {{ report.thread_subject|e }}` only when the value is present.

Observed production follow-up:

- Requester installed this change and Report queue continued working.
- Initial web view did not show `Thread:` because Twig compiled cache still contained the old
  `mod/report.html`.
- Read-only verification showed the current queue SQL could resolve an OP subject, so the likely
  fix is clearing `/srv/majeur/templates/cache`, not changing SQL or controller logic.

## 2026-06-26 Archive Video Player Path Fix

Goal: fix future archived thread HTML so MP4/WebM player links point to archive media paths.

Problem:

- Existing archive generation rewrites direct `src="/{board}/...` and `href="/{board}/...` links.
- It does not rewrite media paths inside `player.php?v=/virtuelles/src/...`.
- Existing archived HTML examples still contain `player.php?v=/virtuelles/src/...` while direct
  file links point to `/virtuelles/archive/src/...`.

Production target:

- `/srv/majeur/inc/archive.php`

Prepared plan directory:

- `/home/linne056/codex-test/staging/bazukachan-archive-player-path-20260626`

Prepared files:

- `work/archive.php`
- `install.sh`
- `rollback.sh`
- `tests/player_rewrite_test.php`
- `README.md`

Implementation intent:

- In `Archive::archiveThread()`, immediately after existing `src` and `href` archive rewrites,
  add a dynamic `str_replace()` for:
  - from `player.php?v=/{board}/src/`
  - to `player.php?v=/{board}/archive/src/`
- Uses `$config['board_path']`, `$config['dir']['archive']`, `$config['dir']['img']`, and
  `$board['uri']`; no hardcoded `virtuelles` path.
- Affects future archive generation only.
- Does not modify existing `/srv/majeur/virtuelles/archive/res/*.html`.
- Does not change `player.php`, nginx, symlinks, media files, or archive database rows.

Validation performed:

- `php -l work/archive.php`: pass.
- `bash -n install.sh`: pass.
- `bash -n rollback.sh`: pass.
- `tests/player_rewrite_test.php` against
  `/srv/majeur/virtuelles/archive/res/1596600.html`: pass
  (`before_live=1`, `after_live=0`, `after_archive=1`).
- Diff against production contains only the intended one-line player path rewrite.

Install behavior:

- Runs `php -l` on `work/archive.php`.
- Creates backup:
  `/srv/majeur/inc/archive.php.bak.archive-player-path-20260626`
- Installs prepared `work/archive.php`.

Status:

- Codex prepared and tested the plan files.
- Codex could not install from the sandbox because `/srv/majeur/inc/archive.php` is not writable
  by `linne056`, and `sudo` requires an interactive password in this environment.
- Requester should run `install.sh` directly in a terminal.

## 2026-06-26 Existing Archive Player Link Repair Plan

Goal: repair existing archived HTML that still contains live media player paths.

Problem:

- Existing archive HTML under `/srv/majeur/*/archive/res/` can contain:
  - `player.php?v=/{board}/src/`
- These should point to archived media paths:
  - `player.php?v=/{board}/archive/src/`

Prepared plan directory:

- `/home/linne056/codex-test/staging/bazukachan-archive-player-link-repair-20260626`

Prepared files:

- `work/repair_archive_player_links.php`
- `install.sh`
- `rollback.sh`
- `README.md`

Script behavior:

- Supports `--dry-run`.
- Supports `--execute`.
- Supports optional `--board=BOARD`.
- Scans `/srv/majeur/*/archive/res/*.html` by default, or one board when `--board` is supplied.
- Before modifying each HTML file, creates:
  - `{file}.bak.archive-player-links-20260626`
- Replaces only the exact board-specific string:
  - from `player.php?v=/{board}/src/`
  - to `player.php?v=/{board}/archive/src/`
- After each modified file, immediately reloads the file and verifies that
  `player.php?v=/{board}/src/` no longer exists.
- If backup creation, write, or verification fails, stops immediately, reports
  `failed_file`, and keeps backups.

Dry-run results:

- All boards:
  - `scanned_files=2821`
  - `modified_files=427`
  - `modified_occurrences=573`
- `demande`:
  - `scanned_files=1990`
  - `modified_files=228`
  - `modified_occurrences=254`
- `random`:
  - `scanned_files=4`
  - `modified_files=2`
  - `modified_occurrences=2`
- `virtuelles`:
  - `scanned_files=827`
  - `modified_files=197`
  - `modified_occurrences=317`

Validation performed:

- `php -l work/repair_archive_player_links.php`: pass.
- `bash -n install.sh`: pass.
- `bash -n rollback.sh`: pass.
- `install.sh`: pass; it only prepares/lints the staging script and does not install to production.

Status:

- Codex created the staging repair plan only.
- Codex did not run `--execute`.
- Production files under `/srv/majeur` were not modified by this repair plan.
