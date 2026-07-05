# Archive Video Player Path Review

Date: 2026-06-16

Scope: read-only review of archived MP4/WebM player links that still point at `/virtuelles/src/` instead of `/virtuelles/archive/src/`.

No production files were modified. No archive HTML, PHP code, nginx configuration, symlink, media file, or generated cache file was changed.

## Summary

The archived video player issue is real and reproducible.

Current observed counts:

- Archived HTML files under `/srv/majeur/virtuelles/archive/res`: `825`.
- Files containing `player.php?v=/virtuelles/src/`: `197`.
- Files containing `player.php?v=/virtuelles/archive/src/`: `0`.

The root cause is that `Archive::archiveThread()` rewrites only literal `src="/{board}/...` and `href="/{board}/...` attribute prefixes. Video player URLs store the media path inside the query parameter `player.php?v=/virtuelles/src/...`, so the current archive rewrite does not touch them.

For example, in `/srv/majeur/virtuelles/archive/res/1596600.html`, the same archived MP4 has:

```text
href="/virtuelles/archive/src/1715776902457.mp4"
player.php?v=/virtuelles/src/1715776902457.mp4
```

This means the direct file link was archived correctly, while the player link still points to the live media path.

## How Archive HTML Is Produced

Live thread HTML is produced by `buildThread()` in `/srv/majeur/inc/functions.php`.

Observed flow:

- `buildThread($id)` loads posts from the board database.
- It constructs `Thread` and `Post` objects.
- It renders `Element('thread.html', ...)`.
- If the JSON API is enabled, it writes thread JSON.
- It writes generated live thread HTML to:

```text
{board dir}/res/{thread}.html
```

Relevant observed lines:

- `/srv/majeur/inc/functions.php:2935` defines `buildThread()`.
- `/srv/majeur/inc/functions.php:2982` renders `thread.html`.
- `/srv/majeur/inc/functions.php:3023` writes the generated thread HTML.

Video/file link HTML comes through the post file template:

- `/srv/majeur/templates/post/fileinfo.html` includes `post/image.html`.
- `/srv/majeur/templates/post/image.html` emits special MP4/WebM links to `player.php`.

For MP4/WebM, `post/image.html` generates:

```text
{{ config.root }}player.php?v={{ config.uri_img }}{{ post.file }}&t=...
```

For normal image links, it generates direct media links using `config.uri_img`.

## How `Archive::archiveThread()` Rewrites Paths

`Archive::archiveThread($thread_id)` is defined in `/srv/majeur/inc/archive.php`.

Observed flow:

- It verifies the target is an OP/thread.
- It selects the thread and replies from `posts_{board}`.
- For the OP row, it reads the existing live thread HTML from:

```text
{board dir}/res/{thread}.html
```

- It rewrites broad HTML attribute prefixes:

```text
src="/{board}/"  -> src="/{board}/archive/"
href="/{board}/" -> href="/{board}/archive/"
```

- It changes `Posting mode: Reply` to `Archived thread`.
- It removes forms/post controls.
- It writes the result to:

```text
{board dir}/archive/res/{thread}.html
```

- It copies live originals from `src/` to `archive/src/`.
- It copies thumbnails from `thumb/` to `archive/thumb/`.
- It copies JSON with a narrower `res` path replacement.
- It inserts archive metadata and rebuilds the archive index.

Relevant observed lines:

- `/srv/majeur/inc/archive.php:46` reads generated live thread HTML.
- `/srv/majeur/inc/archive.php:49` rewrites `src="/...`.
- `/srv/majeur/inc/archive.php:50` rewrites `href="/...`.
- `/srv/majeur/inc/archive.php:68` writes archived HTML.
- `/srv/majeur/inc/archive.php:74` reads live JSON.
- `/srv/majeur/inc/archive.php:76` rewrites JSON `res` path references.
- `/srv/majeur/inc/archive.php:85` copies original media to archive `src/`.
- `/srv/majeur/inc/archive.php:86` copies thumbnails to archive `thumb/`.

Archive triggers observed:

- `/srv/majeur/inc/functions.php:1915` auto-archives overflow threads.
- `/srv/majeur/inc/functions.php:1942` auto-archives early-404 threads.
- `/srv/majeur/inc/mod/pages.php:3880` archives a thread through the moderation path.

## How `player.php` Parses Video Paths

`/srv/majeur/player.php` is intentionally simple.

Observed behavior:

- Reads `$_GET['v']` as a string.
- Reads `$_GET['t']` as title.
- Reads `$_GET['loop']`.
- Builds loop toggle links using the same `v` and `t`.
- Emits:

```html
<video controls src="{v}">
```

and a download link using the same `v`.

Relevant observed lines:

- `/srv/majeur/player.php:3` reads `v`.
- `/srv/majeur/player.php:7` rebuilds query params.
- `/srv/majeur/player.php:23` emits `<video ... src="{v}">`.
- `/srv/majeur/player.php:24` emits the download link.

`player.php` does not know whether it was reached from a live page, archive page, featured page, or mod archive page. It cannot infer archive context from the query string once `v` is already `/virtuelles/src/...`.

## Root Cause

The root cause is a mismatch between the archive rewrite strategy and the template shape for videos.

Normal direct links:

```text
href="/virtuelles/src/file.mp4"
```

are rewritten by `Archive::archiveThread()` because they start with `href="/virtuelles/`.

Player links:

```text
href="/player.php?v=/virtuelles/src/file.mp4&t=..."
```

have the board media path inside a query parameter. The current archive rewrite sees the outer `href="/player.php...`, not a `href="/virtuelles/...` prefix, so `/virtuelles/src/` inside `v=` remains unchanged.

Direct media links can therefore be correct while player links are stale in the same archived HTML.

## Minimal Fix for Future Archive Generation

The smallest code-level fix should be inside `Archive::archiveThread()` immediately after the existing `src` and `href` archive rewrites.

Conceptual patch shape only, not applied:

```php
$thread_file_content = str_replace(
    sprintf('player.php?v=/' . $config['board_path'] . $config['dir']['img'], $board['uri']),
    sprintf('player.php?v=/' . $config['board_path'] . $config['dir']['archive'] . $config['dir']['img'], $board['uri']),
    $thread_file_content
);
```

This preserves:

- the existing public `player.php` entrypoint;
- the existing `t=` query parameter;
- live page generation;
- normal image/direct file links;
- `player.php` behavior.

Why this is the minimum:

- No template change is needed for live pages.
- No `player.php` behavior change is needed.
- No URL-hostname decision is needed.
- No nginx change is needed.
- The fix affects only future archived HTML generated by `Archive::archiveThread()`.

Important follow-up:

- If featured or mod-archive pages can be created from affected archive HTML, their copy/feature rewrite path should also be reviewed. `featureThread()` rewrites `src`/`href` from archive to featured/mod_archive, but it also will not rewrite `player.php?v=/...` query parameters.

## Existing Archive Batch Repair

Batch repair is recommended eventually, but not before a backup and staging validation.

Reasons to repair existing archive HTML:

- `197` archived HTML files already contain stale player links.
- If live `/virtuelles/src/` media is removed, moved, or proxied differently, those archived player links can break even when `/virtuelles/archive/src/` media exists.
- Future storage migration work depends on archive media being self-contained under `/virtuelles/archive/src/`.

Reasons not to repair immediately:

- It modifies generated archive HTML in production.
- Existing archived HTML is minified onto very long lines, so review diffs may be noisy.
- A careless replacement could affect non-player text or unrelated URLs.
- Backup/restore and validation should exist first.

Recommended batch repair approach:

1. Back up `/srv/majeur/virtuelles/archive/res/*.html`.
2. In staging or a copied tree, replace only:

```text
player.php?v=/virtuelles/src/
```

with:

```text
player.php?v=/virtuelles/archive/src/
```

3. Verify counts:

```text
player.php?v=/virtuelles/src/          -> 0
player.php?v=/virtuelles/archive/src/  -> expected affected count
```

4. Spot-check representative MP4/WebM player pages.
5. Only then apply to production during a maintenance window.

Batch repair can be deferred while the Linode live media path remains available. It should be completed before deleting, moving, or changing `/mnt/debian3/virtuelles/src` in any way that would make archived player links depend on active media storage.

## Current Recommendation

Recommended order:

1. Implement the minimal future-generation fix in `Archive::archiveThread()` in a staging/non-production copy.
2. Test by archiving a thread with MP4/WebM and confirming the archived HTML contains `player.php?v=/virtuelles/archive/src/...`.
3. Back up existing archive HTML.
4. Batch-repair existing archived HTML only after staging validation.
5. Do not remove the Linode archive media copy or change media serving paths until both future generation and existing affected archive pages are handled.

Do not change `player.php` as the first fix. It is generic and currently has no archive context; changing it would risk live video playback.
