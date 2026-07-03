# Handoff: Archive Src NAS Mirror-First Plan

Date: 2026-06-27

Scope: design and handoff only. No production PHP, nginx configuration, symlink, media file, database, rsync job, service, cron job, or reload was modified.

## 2026-07-01 Update — Phase 3C-1 Rollback Plan Revision

Phase 3C-1 Volume Dependency Test started by operator exposed a rollback-plan gap: after `/srv/majeur/virtuelles/archive/src` was disabled as a symlink, the path was observed to be automatically recreated as an empty directory owned by `nobody:nogroup`.

The original single-step rollback plan was revised.

Current adopted rollback plan:

```text
P3C1-ROLLBACK-v2
```

Rules:

1. If `/srv/majeur/virtuelles/archive/src` does not exist, rename `src.disabled-phase3c-test-20260701T193751Z` back to `src`.
2. If `/srv/majeur/virtuelles/archive/src` is an empty directory, rename it to `src.empty-dir-phase3c-rollback-evidence-{timestamp}`, then rename `src.disabled-phase3c-test-20260701T193751Z` back to `src`.
3. If `/srv/majeur/virtuelles/archive/src` is a non-empty directory, symlink, regular file, or other type, HOLD. Do not overwrite, delete, or merge.

This update is documentation only. Codex did not execute rollback, verification, cleanup, Phase 3C-2, Batch03, or production modification during this revision.

## 1. 本次工程目標

本次工程目標只限於：

```text
/srv/majeur/virtuelles/archive/src
```

也就是 Bazukachan / Zawarudo Board 的 `virtuelles` board archive 原始靜態媒體大檔。

本次不處理：

- `demande`
- `random`
- PHP 主流程重構
- PHP Archive Storage Backend
- MariaDB
- `archive/res` HTML 遷移
- `archive/thumb` 遷移
- live media `/srv/majeur/virtuelles/src`
- featured / mod_archive media 遷移
- 其他板面

目標方向是：

```text
NAS mirror-first + nginx local-first fallback + NAS remote origin
```

Archive HTML URL 必須維持：

```text
/virtuelles/archive/src/{filename}
```

## 2. 目前實際狀態

### nginx

Production site file:

```text
/etc/nginx/sites-available/majeur.zawarudo.org
```

Observed current server shape:

```nginx
root /srv/majeur;

location / {
    try_files $uri $uri/ /index.html;
}

location ~* \.html$ {
    try_files $uri =404;
}

location ~* \.webm$ {
    access_log /var/log/nginx/zawarudo_webm.log;
    add_header Content-Type video/webm;
}
```

There is currently no dedicated production location for:

```text
/virtuelles/archive/src/
```

Implication: a future prototype should use a higher-priority location:

```nginx
location ^~ /virtuelles/archive/src/
```

This is needed so archive media requests do not fall through to the generic `location /` or the regex `.webm` location.

### Archive src path

Observed symlink:

```text
/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src
```

Resolved real path:

```text
/mnt/debian3/virtuelles/archive/src
```

Observed ownership/mode:

```text
/srv/majeur/virtuelles/archive/src  symlink  nobody:nogroup
/mnt/debian3/virtuelles/archive/src directory nobody:nogroup
```

Observed mount from the Codex sandbox:

```text
TARGET       SOURCE   FSTYPE OPTIONS
/mnt/debian3 /dev/sdc ext4   ro,nosuid,nodev,relatime
```

Observed filesystem capacity:

```text
/dev/sdc  79G total  62G used  13G available  84%  /mnt/debian3
```

Note: the sandbox view showed `/mnt/debian3` as read-only. Production runtime write behavior should be rechecked from the real production shell before any cutover assumption is made.

### Archive src size/count

Fresh read-only observation on 2026-06-27:

```text
file count: 58,593
logical bytes: 42,822,331,067
latest observed mtime: 2026-06-20 16:03 UTC
```

This means the archive source tree is not purely historical; it still had recent additions in June 2026.

Sample recently modified files:

```text
1722775262380.png
1722775302884.png
1722775318272.png
1722775334557.png
1722775346557.png
```

### Archive player link repair status

Earlier handoff documents recorded a player-link bug:

```text
player.php?v=/virtuelles/src/
```

should be:

```text
player.php?v=/virtuelles/archive/src/
```

Current production `/srv/majeur/inc/archive.php` now contains the future-generation fix inside `Archive::archiveThread()`:

```php
$thread_file_content = str_replace(
    sprintf('player.php?v=/' . $config['board_path'] . $config['dir']['img'], $board['uri']),
    sprintf('player.php?v=/' . $config['board_path'] . $config['dir']['archive'] . $config['dir']['img'], $board['uri']),
    $thread_file_content
);
```

Diff against the production backup confirms the only archive-player-path change:

```text
/srv/majeur/inc/archive.php.bak.archive-player-path-20260626
-> /srv/majeur/inc/archive.php
```

Current archive HTML count check:

```text
formal *.html containing player.php?v=/virtuelles/src/: 0
formal *.html containing player.php?v=/virtuelles/archive/src/: 197
```

Therefore:

- Future archive player link repair has landed.
- Existing formal `virtuelles/archive/res/*.html` files have been repaired.
- The current blocker is no longer the player link bug.
- The current problem is archive original media storage location and future serving architecture.

### Backup files under archive/res

There are currently:

```text
197 files matching:
/srv/majeur/virtuelles/archive/res/*.html.bak.archive-player-links-20260626
```

These files live under the web root. They may be publicly accessible unless blocked by nginx or moved outside the served tree. This is outside the `archive/src` migration scope, but should be handled as a separate hardening item before or during nginx staging.

## 3. 已完成判斷

The player link issue has been handled for the formal archive HTML and future archive generation:

- `Archive::archiveThread()` now rewrites `player.php?v=/{board}/src/` to `player.php?v=/{board}/archive/src/`.
- Formal `virtuelles/archive/res/*.html` files no longer contain `player.php?v=/virtuelles/src/`.
- Formal archive HTML files now contain the expected `player.php?v=/virtuelles/archive/src/` where applicable.
- The remaining `.bak.archive-player-links-20260626` files are backup artifacts, not formal archive HTML.

Current engineering focus:

```text
Move or reduce VPS dependency for /srv/majeur/virtuelles/archive/src static media.
```

Not current focus:

```text
Fixing player links.
Rewriting Archive::archiveThread() into a storage backend.
Changing archive HTML URL format.
```

## 4. 方案評估摘要

### 方案一：PHP Archive Storage Backend

Model:

```text
Archive::archiveThread()
  -> local archive generation
  -> remote storage backend upload
  -> verification
  -> local delete
```

Required module changes:

- `/srv/majeur/inc/archive.php`
  - `Archive::archiveThread()`
  - `Archive::purgeArchive()`
  - `Archive::featureThread()`
  - `Archive::deleteFeatured()`
- `/srv/majeur/inc/functions.php`
  - board/archive directory creation assumptions
  - archive trigger flow assumptions
- config
  - storage backend settings
  - credentials or endpoint references
  - verification mode
  - delete/retention policy
- operational scripts or queue worker
  - async upload
  - retry
  - manifest
  - integrity verification

Pros:

- Clean long-term abstraction if Bazukachan later supports multiple storage backends.
- Can explicitly model remote success/failure and archive media state.
- Future expansion to R2/SFTP/SSH could be centralized.

Cons:

- Bazukachan currently has no storage abstraction.
- Direct remote write from PHP request path is risky.
- Requires robust retry, verification, rollback, and partial-failure semantics.
- Must handle archive, purge, featured, mod_archive, and deletion flows.
- Higher blast radius than needed for cold static archive media.

Assessment:

Do not use this as Phase 1. It is a possible future refactor only after the low-risk serving/mirror path is proven.

### 方案二：Web Server 層 proxy/cache

Model:

```text
client
  -> Cloudflare
  -> VPS nginx /virtuelles/archive/src/{file}
  -> proxy/cache
  -> NAS origin
```

Pros:

- Bazukachan/PHP remains almost unchanged.
- Archive HTML URL can remain unchanged.
- Can be staged with nginx only.
- Rollback is simple while VPS local copy remains.
- Better aligned with current static-file serving model.

Cons:

- If implemented as full proxy, every archive media path depends on NAS/cache behavior.
- Range request and video seek must be tested carefully.
- NAS uptime/uplink affects cache misses.
- Requires nginx cache, timeout, 404, and offline behavior design.

Assessment:

Better than PHP storage backend for the current goal, but the safer version is local-first fallback instead of full proxy.

### 方案三：NAS mirror-first + nginx local-first fallback

Current recommended mainline.

Model:

```text
1. Bazukachan/PHP still writes archive media locally on VPS.
2. NAS periodically pulls /mnt/debian3/virtuelles/archive/src/.
3. nginx serves /virtuelles/archive/src/{file}:
   - local file exists: serve from VPS
   - local file missing: fallback/proxy to NAS origin
4. Archive HTML URLs remain unchanged.
5. VPS local copy is retained through at least a 30-day observation period.
6. Only after stable observation should local deletion or volume reduction be considered.
```

Pros:

- Lowest application risk.
- Preserves current URL shape.
- Local-first behavior means current files still serve at VPS speed.
- NAS fallback can be tested before deleting any local copy.
- Rollback can be as simple as disabling the dedicated nginx location.
- The design supports gradual migration: mirror first, fallback second, deletion much later.

Cons:

- Does not save VPS storage immediately.
- Requires NAS mirror monitoring.
- Requires nginx staging and Range/206 testing.
- Long-term delete policy must be explicit before local copies are removed.

Assessment:

Use this as the active plan.

## 5. 下一步 Phase 計畫

### Phase 0：環境確認

Confirm on the NAS:

- Final target path, recommended:

  ```text
  /srv/ssd-public/zawarudo/virtuelles/archive/src/
  ```

- Available capacity:

  ```bash
  df -h /srv/ssd-public
  df -hi /srv/ssd-public
  ```

- Whether the NAS will run nginx as a private/static origin.
- Whether the NAS origin is reached by public IP, WireGuard, Tailscale, Cloudflare Tunnel, or another private path.
- Whether NAS has enough stable uptime, disk health monitoring, and power reliability.

Confirm SSH:

- Dedicated NAS-side pull key.
- VPS account with read-only access to:

  ```text
  /mnt/debian3/virtuelles/archive/src/
  ```

- SSH must work non-interactively:

  ```bash
  ssh -o BatchMode=yes VPS_USER@VPS_HOST 'test -d /mnt/debian3/virtuelles/archive/src && echo OK'
  ```

Confirm VPS nginx:

- No current production `/virtuelles/archive/src/` dedicated location exists.
- Prototype should use `location ^~ /virtuelles/archive/src/`.
- Decide whether to block public access to:

  ```text
  *.bak.archive-player-links-20260626
  ```

### Phase 1：Mirror dry-run

First phase must be dry-run only.

Rules:

- Do not use `--delete`.
- Do not use `--remove-source-files`.
- Source path must end in `/src/`.
- Destination path must end in `/src/`.
- Review dry-run output before any real sync.
- Generate count, bytes, mtime manifest.
- Perform sample checksums.
- Log all runs.
- Must be safe to rerun.
- Must resume interrupted transfers.

Dry-run command draft, to run from NAS:

```bash
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  --dry-run \
  VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/ \
  /srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Real sync command draft, do not execute until dry-run is reviewed:

```bash
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/ \
  /srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Verification commands:

```bash
# NAS count + total bytes
find /srv/ssd-public/zawarudo/virtuelles/archive/src -maxdepth 1 -type f \
  -printf '%s\n' | awk '{b+=$1;c++} END {print c,b}'

# NAS mtime manifest
mkdir -p /srv/ssd-public/zawarudo/manifests
find /srv/ssd-public/zawarudo/virtuelles/archive/src -maxdepth 1 -type f \
  -printf '%P\t%s\t%T@\n' | sort \
  > /srv/ssd-public/zawarudo/manifests/archive-src.nas.tsv

# Sample set
find /srv/ssd-public/zawarudo/virtuelles/archive/src -maxdepth 1 -type f \
  -printf '%P\n' | sort | awk 'NR % 100 == 0' \
  > /srv/ssd-public/zawarudo/manifests/archive-src.sample.txt

# NAS sample checksum
while read -r f; do
  sha256sum "/srv/ssd-public/zawarudo/virtuelles/archive/src/$f"
done < /srv/ssd-public/zawarudo/manifests/archive-src.sample.txt \
  > /srv/ssd-public/zawarudo/manifests/archive-src.sample.nas.sha256
```

Rollback for mirror-only:

```text
Stop the NAS timer/cron or stop running the rsync command.
Production serving remains unchanged.
Do not delete the VPS source.
```

### Phase 2：nginx staging

Goal:

```text
/virtuelles/archive/src/{file}
  -> try local VPS file first
  -> if missing, proxy/fallback to NAS origin
```

VPS nginx prototype draft:

```nginx
# http {} scope
proxy_cache_path /var/cache/nginx/archive_nas
    levels=1:2
    keys_zone=archive_nas:50m
    max_size=10g
    inactive=30d
    use_temp_path=off;

upstream archive_nas_origin {
    server NAS_HOST_OR_IP:8080;
    keepalive 16;
}

# server {} scope
location ^~ /virtuelles/archive/src/ {
    try_files $uri @archive_nas_origin;
}

location @archive_nas_origin {
    proxy_pass http://archive_nas_origin;

    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header Connection "";

    proxy_set_header Range $http_range;
    proxy_set_header If-Range $http_if_range;

    proxy_cache archive_nas;
    proxy_cache_valid 200 206 30d;
    proxy_cache_valid 404 5m;
    proxy_cache_lock on;

    add_header X-Archive-Origin nas always;
    add_header X-Archive-Cache $upstream_cache_status always;
}
```

NAS nginx origin draft:

```nginx
server {
    listen 8080;
    server_name _;

    access_log /var/log/nginx/zawarudo-archive-origin.log;
    error_log  /var/log/nginx/zawarudo-archive-origin-error.log;

    location ^~ /virtuelles/archive/src/ {
        alias /srv/ssd-public/zawarudo/virtuelles/archive/src/;
        try_files $uri =404;

        types {
            image/jpeg jpg jpeg;
            image/png png;
            image/gif gif;
            image/webp webp;
            video/mp4 mp4;
            video/webm webm;
        }

        add_header Accept-Ranges bytes always;
    }
}
```

Important staging note:

The `alias` + `try_files` form must be tested. If `$uri` does not map correctly with `alias`, adjust the NAS origin config before production use.

Suggested non-production staging methods:

- Use a separate test hostname.
- Use a separate test server block bound to internal/VPN-only access.
- Use a staging-only path, not the production URL.
- Run `nginx -t` against a copied config, but do not reload production.

Test commands:

```bash
# Existing local image should be served from VPS local path
curl -I https://STAGING_HOST/virtuelles/archive/src/1657377375016.jpg

# Existing local mp4
curl -I https://STAGING_HOST/virtuelles/archive/src/1654604561145.mp4

# Range request
curl -sS -D - -o /dev/null \
  -H 'Range: bytes=0-1023' \
  https://STAGING_HOST/virtuelles/archive/src/1654604561145.mp4

# Expected for video/range:
# HTTP 206
# Content-Range: bytes 0-1023/...
# Accept-Ranges: bytes

# Missing file
curl -I https://STAGING_HOST/virtuelles/archive/src/__definitely_missing__.jpg

# NAS offline behavior
# 1. Local file should still return 200.
# 2. NAS-only uncached file may return 502/504 or designed fallback.
# 3. NAS-only cached file should return HIT if proxy cache has it.
```

Must test:

- jpg/png/gif/webp
- mp4
- webm
- HTTP 200
- HTTP 206
- HTTP 404
- NAS offline
- cache HIT/MISS
- seek behavior in browser, not only curl

### Phase 3：production cutover plan

Do not execute yet.

Preconditions:

- NAS mirror validated.
- dry-run output reviewed.
- file count/bytes/manifest checked.
- sample checksum checked.
- staging nginx local-first fallback tested.
- Range/206 tested.
- mp4/webm seek tested.
- 404 tested.
- NAS offline tested.
- rollback tested in staging.
- VPS local copy still complete.

Cutover plan:

1. Add production `location ^~ /virtuelles/archive/src/` local-first fallback.
2. Run `nginx -t`.
3. Reload nginx only during approved maintenance.
4. Observe logs.
5. Keep VPS local archive source for at least 30 days.
6. During the 30-day period, do not delete local archive media.
7. Track:
   - 200
   - 206
   - 404
   - 5xx
   - cache HIT/MISS
   - upstream timeout
   - NAS origin log
   - video seek behavior

Rollback:

```text
Disable the dedicated /virtuelles/archive/src/ location.
nginx -t.
reload nginx.
Serving returns to root /srv/majeur + symlink behavior.
```

## 6. 明確禁止事項

Currently forbidden:

- Do not delete `/srv/majeur/virtuelles/archive/src`.
- Do not delete `/mnt/debian3/virtuelles/archive/src`.
- Do not run `rsync --delete`.
- Do not run `rsync --remove-source-files`.
- Do not reload production nginx.
- Do not modify production nginx config.
- Do not switch production serving.
- Do not modify PHP Storage Backend.
- Do not refactor `Archive::archiveThread()` into remote storage.
- Do not delete the VPS local archive media copy.
- Do not modify `demande`.
- Do not modify `random`.
- Do not move `archive/res`.
- Do not move `archive/thumb`.
- Do not touch MariaDB.

## 7. 建議目錄結構

NAS target:

```text
/srv/ssd-public/zawarudo/
  virtuelles/
    archive/
      src/
  manifests/
    archive-src.nas.tsv
    archive-src.sample.txt
    archive-src.sample.nas.sha256
  logs/
    rsync-YYYY-MM-DD.log
```

Optional VPS cache for nginx prototype:

```text
/var/cache/nginx/archive_nas
```

Only allocate this after deciding cache size and confirming disk space.

## 8. rsync script draft

Run from NAS. Do not install yet.

```bash
#!/bin/sh
set -eu

SRC='VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/'
DST='/srv/ssd-public/zawarudo/virtuelles/archive/src/'
LOG_DIR='/srv/ssd-public/zawarudo/logs'
LOCK='/run/zawarudo-archive-rsync.lock'
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

mkdir -p "$LOG_DIR"

exec flock -n "$LOCK" rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  "$SRC" "$DST" \
  > "$LOG_DIR/rsync-$STAMP.log" 2>&1
```

Dry-run version:

```bash
#!/bin/sh
set -eu

SRC='VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/'
DST='/srv/ssd-public/zawarudo/virtuelles/archive/src/'
LOG_DIR='/srv/ssd-public/zawarudo/logs'
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

mkdir -p "$LOG_DIR"

rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  --dry-run \
  "$SRC" "$DST" \
  > "$LOG_DIR/rsync-dry-run-$STAMP.log" 2>&1
```

## 9. Test checklist

Mirror:

- [ ] NAS target path exists.
- [ ] NAS target filesystem has enough space.
- [ ] SSH BatchMode works.
- [ ] rsync dry-run path is correct.
- [ ] dry-run does not create nested `src/src`.
- [ ] no `--delete`.
- [ ] no source deletion option.
- [ ] count/bytes captured.
- [ ] mtime manifest generated.
- [ ] sample checksum generated.
- [ ] log saved.

nginx staging:

- [ ] local jpg/png/webp/gif returns 200.
- [ ] local mp4/webm returns 200.
- [ ] Range request returns 206.
- [ ] browser seek works for mp4/webm.
- [ ] missing file returns expected 404.
- [ ] NAS-only file proxies successfully.
- [ ] NAS offline local file still works.
- [ ] NAS offline uncached NAS-only file behavior is understood.
- [ ] cache HIT/MISS headers visible.
- [ ] no production reload was performed during staging.

## 10. Rollback checklist

Mirror-only rollback:

- [ ] Stop NAS timer/cron.
- [ ] Stop manual rsync runs.
- [ ] Leave VPS source untouched.
- [ ] Production serving unchanged.

nginx staging rollback:

- [ ] Remove staging config or disable test server block.
- [ ] No production reload needed if staging was isolated.

production cutover rollback, future only:

- [ ] Disable dedicated `/virtuelles/archive/src/` location.
- [ ] `nginx -t`.
- [ ] reload nginx during approved maintenance.
- [ ] Confirm serving returns to `/srv/majeur` root + symlink.
- [ ] Confirm local image/mp4/webm works.

## 11. 仍需人工確認

- NAS final hostname/IP.
- NAS final target path.
- NAS available capacity and inode capacity.
- NAS filesystem type and health monitoring.
- NAS power/UPS situation.
- NAS nginx availability.
- VPS-to-NAS network route: public, WireGuard, Tailscale, Cloudflare Tunnel, or other.
- SSH account name and key.
- Whether VPS source read-only access should use existing user or dedicated restricted account.
- Whether to block or move `.bak.archive-player-links-20260626`.
- Whether nginx cache path and size are acceptable.
- Whether cache should store 206 responses or only full-file responses after testing.
- Observation window metric collection method.

## 12. 下一次開工提示

請先閱讀本 handoff，確認目前目標是：

```text
virtuelles/archive/src 的 NAS mirror-first + nginx local-first fallback 設計
```

本階段不要改 production，不要刪檔，不要 reload nginx。下一次請先完成 Phase 0 檢查與 Phase 1 rsync dry-run 腳本草案：確認 NAS path、NAS 容量、SSH pull 權限、dry-run rsync 路徑斜線、manifest、file count/bytes、sample checksum 與 log 設計。

## 13. Phase 0 完成紀錄 (2026-06-28)

本節為 Phase 0 環境確認的實測結果。全程唯讀，未建立任何目錄、未安裝 nginx、未執行 rsync、未修改任何設定。

### VPS 端（production，唯讀核對）

與本 handoff 描述一致：

- `archive/src` 檔案數 = 58,593，logical bytes = 42,822,331,067，latest mtime = 2026-06-20 16:03。
- symlink `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src`。
- `/dev/sdc` 79G 總量、13G 可用、84% used。
- nginx site `majeur.zawarudo.org` 無 `/virtuelles/archive/src/` 專屬 location；未來 `location ^~ /virtuelles/archive/src/` 會正確優先於 `~* \.webm$` 與 `~* \.html$` regex，無衝突。
- `inc/archive.php:51` 已含 player-link 修正；formal archive HTML 舊路徑 0、新路徑 197；`.bak.archive-player-links-20260626` 197 個。

唯一差異（handoff 已預期）：

- `/mnt/debian3` 在 production 為 **rw** 掛載（sandbox 視圖曾為 ro）。已於 production shell 確認為可寫，符合 PHP 寫入 archive 的需求。

### NAS 端（唯讀核對）

- SSH：VPS → NAS 可連線。Tailscale IP `100.64.141.13`，user `linne056`，可用金鑰 **`~/.ssh/konomi_sftp`**（BatchMode 非互動）。`debian9_migration` 與預設金鑰被拒。
- hostname `debian`，uname Linux 6.12.74+deb13（Debian 13 / trixie），x86_64。
- nginx：**binary 未安裝**（不在 PATH），但 `/etc/nginx` 目錄存在。Phase 2 origin 需另行安裝（目前禁止）。
- 磁碟現況：
  - `/`（sdd2）110G，僅 32G 可用 → **不足以容納 ~42.8GB，不可作為目標**。
  - `/srv/ssd-public`（sdb1, SSD）234G，**146G 可用**，inode 2% used，屬 `linne056:linne056` 且對 `linne056` 可寫。
  - HDD：`/mnt/hgst4t` 3.6T/2.1T free、`/mnt/sas4tb` 3.6T/1.6T free、`/mnt/nas-hdd2t` 1.8T/283G free。

### Phase 0 決策（已確認）

1. **正式 Archive Storage Origin 固定為 NAS SSD**：

   ```text
   /srv/ssd-public/zawarudo/virtuelles/archive/src/
   ```

   理由：SSD 容量足夠（146G 可用 vs 42.8G 需求）；Origin 之後要承擔 nginx 靜態檔服務，優先讀取效能而非最大容量。HDD 僅作為未來備份/其他用途，**不**作為正式 Origin。

2. 目標目錄尚未建立（`/srv/ssd-public/zawarudo` 不存在）；建立時 `linne056` 有寫入權限，無需 sudo。

3. **rsync 方向待定（Phase 1 第一個決策）**：

   - 目前唯一已驗證的 SSH 方向為 **VPS → NAS**（konomi_sftp）。
   - handoff 原草案為「NAS pull」（NAS → VPS），需要 NAS 對 VPS 的 SSH 與對 `/mnt/debian3` 的唯讀權限，**尚未驗證**。
   - 因此 Phase 1 dry-run 建議改採 **VPS push（VPS → NAS SSD）**，沿用已驗證的 konomi_sftp 金鑰；或先補驗證 NAS→VPS 反向 SSH 再採 pull。此為 Phase 1 待確認項。

### Phase 0 狀態

- VPS 端：完成。
- NAS 端：完成（SSD 目標、容量、SSH、nginx 現況、磁碟掛載皆已確認）。
- 待後續（非 Phase 0 阻擋項）：NAS origin nginx 安裝（Phase 2）、rsync 推/拉方向定案（Phase 1）。

## 14. Phase 1 dry-run 紀錄 (2026-06-28)

方向定案：**VPS Push → NAS SSD**（沿用已驗證之 konomi_sftp；不引入未驗證的 NAS→VPS pull）。

### 草案修正
- 原 handoff 指令含 `--contimeout=30`，在 SSH 傳輸模式下**不合法**（僅限 rsync daemon），會導致 `syntax or usage error (code 1)`。已從所有指令草案移除，改以 ssh `-o ConnectTimeout=30` 取代。第 5、8 節指令已同步更新。

### 實際執行（dry-run，VPS 端，零寫入）
log 置於 VPS `/tmp/`（非 production 專案目錄）。指令：

```bash
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  --dry-run \
  /mnt/debian3/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

### 結果（rsync exit=0）
- `deleting`：**0**（無）。
- `src/src` 巢狀：**0**（無）。目的路徑解析為單層 `created directory /srv/ssd-public/zawarudo/virtuelles/archive/src`。
- 待同步檔數：**58,593** regular files（+1 dir）= 來源全量，與 VPS 端 58,593 一致。
- 待同步總量：**42.82G**（42,822,331,067 bytes）。
- 權限 / ACL / 路徑問題：**無**。itemize 全為 `<f+++++++++`（新檔），無 error/warning/denied/skipping。
- 結論：dry-run 乾淨，**可安全進入下一階段**（實際 rsync）。實際同步尚未執行，待核可。

## 15. Migration 驗證方案設計 (2026-06-28)

本節為「實際 rsync 完成後」的驗證設計與旗標評估。設計階段，未執行真正 rsync。

共用變數（VPS 端執行）：

```bash
VPS_SRC=/mnt/debian3/virtuelles/archive/src
NAS=linne056@100.64.141.13
NAS_DST=/srv/ssd-public/zawarudo/virtuelles/archive/src
SSH='ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30'
W=~/codex-test/tmp/zawarudo-migration      # 驗證工作區（非 production、非 NAS）
```

### 15.1 完整驗證流程（rsync 完成後）

順序（每一步寫入 Migration Journal）：

1. 記錄 rsync exit code 與 `--stats` 摘要。
2. **快照一致性**：在同一時間窗對 VPS 與 NAS 各產生 manifest（name+size+mtime）。
3. file count 比對（15.2）。
4. total bytes 比對（15.3）。
5. mtime/size manifest 比對（15.4）。
6. **權威複驗**：再跑一次 `rsync --dry-run`，殘餘待傳檔必須為 0（無 `<f` 行）。這等同於 rsync 自身對 count+size+mtime 的逐檔複核。
7. sample SHA256 抽樣比對（15.5）。
8. NAS-only / VPS-only 差集偵測（15.9）。
9. 依判定標準（15.7）裁決 PASS / FAIL，寫入 Journal。

### 15.2 file count 驗證

```bash
# VPS
find "$VPS_SRC" -maxdepth 1 -type f -printf '.' | wc -c
# NAS
$SSH "$NAS" "find '$NAS_DST' -maxdepth 1 -type f -printf '.' | wc -c"
```

判定：兩數相等（同步快照時 = 58,593；數字會隨 VPS 新增而成長，故兩端需同一時間窗取樣）。

### 15.3 total bytes 驗證

```bash
# VPS
find "$VPS_SRC" -maxdepth 1 -type f -printf '%s\n' | awk '{b+=$1} END{print b}'
# NAS
$SSH "$NAS" "find '$NAS_DST' -maxdepth 1 -type f -printf '%s\\n' | awk '{b+=\$1} END{print b}'"
```

判定：兩數相等（快照時 = 42,822,331,067）。
注意：使用 `%s`（logical/apparent bytes），**不可用 `du`**——跨檔案系統（HDD↔SSD ext4）block 配置不同，只有 logical bytes 才是不變量。

### 15.4 mtime manifest 驗證

```bash
mkdir -p "$W"
# VPS manifest（mtime 取整數秒，避免 ns 跨 fs 捨入誤判）
find "$VPS_SRC" -maxdepth 1 -type f -printf '%P\t%s\t%T@\n' \
  | awk -F'\t' '{printf "%s\t%s\t%d\n",$1,$2,$3}' | LC_ALL=C sort > "$W/vps.manifest.tsv"
# NAS manifest
$SSH "$NAS" "find '$NAS_DST' -maxdepth 1 -type f -printf '%P\t%s\t%T@\n'" \
  | awk -F'\t' '{printf "%s\t%s\t%d\n",$1,$2,$3}' | LC_ALL=C sort > "$W/nas.manifest.tsv"
diff -u "$W/vps.manifest.tsv" "$W/nas.manifest.tsv"   # 空 = PASS
```

判定：diff 為空（每檔 name+size+mtime(秒) 全等）。
補充：第 6 步的 re-dry-run 為更強的權威複驗，manifest 主要供 Journal 留證與差異定位。

### 15.5 sample SHA256 驗證（抽樣，不全檔）

```bash
# 抽樣：排序後每 100 檔取 1（約 586 檔）
find "$VPS_SRC" -maxdepth 1 -type f -printf '%P\n' | LC_ALL=C sort | awk 'NR%100==0' > "$W/sample.txt"
# VPS 端 hash
while read -r f; do printf '%s  %s\n' "$(sha256sum "$VPS_SRC/$f" | cut -d' ' -f1)" "$f"; done \
  < "$W/sample.txt" | LC_ALL=C sort > "$W/vps.sample.sha256"
# NAS 端 hash（把同一份 sample.txt 餵進去）
$SSH "$NAS" "while read -r f; do printf '%s  %s\\n' \"\$(sha256sum '$NAS_DST/'\"\$f\" | cut -d' ' -f1)\" \"\$f\"; done" \
  < "$W/sample.txt" | LC_ALL=C sort > "$W/nas.sample.sha256"
diff "$W/vps.sample.sha256" "$W/nas.sample.sha256"   # 空 = PASS
```

判定：diff 為空（抽樣 100% 相符）。樣本固定可重現；如需更高信心可調整取樣率（NR%50 等）。

### 15.6 Migration Journal 格式

每次實際 rsync + 驗證寫一筆，存於 `$W/journal/`（非 production、非 NAS）：

```markdown
# Migration Journal — zawarudo archive/src
## Run: <UTC ISO8601>  id=<stamp>
- direction:        VPS push -> NAS SSD
- src:              /mnt/debian3/virtuelles/archive/src/
- dst:              linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
- rsync version:    3.4.1
- command:          <完整指令>
- rsync exit code:  <n>
- stats:            files=<>, created=<>, deleted=<>, total_size=<>, literal=<>
### Verification
- count   VPS=<> NAS=<>            -> PASS/FAIL
- bytes   VPS=<> NAS=<>            -> PASS/FAIL
- manifest diff:                  empty? yes/no -> PASS/FAIL
- re-dry-run residual <f lines:   <n> -> PASS(=0)/FAIL
- sample sha256 (n=<>):           mismatches=<> -> PASS/FAIL
- NAS-only files:                 <n>（保留，不刪）
- VPS-only files:                 <n>（必須=0）
### Decision
- result:  PASS / FAIL / CONDITIONAL
- notes:   <>
- rollback performed: yes/no
```

### 15.7 成功 / 失敗判定標準

PASS（須全部成立）：

- rsync exit code = 0。
- NAS count = VPS count（同快照）。
- NAS total bytes = VPS total bytes。
- manifest diff = 空。
- re-dry-run 殘餘 `<f` 待傳 = 0。
- sample SHA256 mismatch = 0。
- VPS-only（NAS 缺檔）= 0。

FAIL（任一成立）：

- 上述任一不符；或出現非預期錯誤；或 SHA256 不符；或 NAS 缺少 VPS 既有檔。

CONDITIONAL（需人工判讀後再裁決）：

- rsync exit 24（source 檔在掃描中消失，因 source 為 live；對 write-once 媒體屬低風險，重跑即補）。
- rsync exit 23（部分傳輸/部分屬性無法設定，例如非 root push 無法 chown）。本案以 linne056 push，owner 必然落為 linne056:linne056，屬預期；只要 count/bytes/checksum 過關即可視為 PASS，並在 Journal 註記 owner 差異。

### 15.8 中斷後重跑安全性與恢復流程

安全。理由：本案 rsync 為 `-a --partial --partial-dir=.rsync-partial --delay-updates`、**無** `--delete`、**無** `--remove-source-files`：

- 冪等：重跑只補缺檔/變更檔，已完整且 size+mtime 相符者跳過。
- `--delay-updates`：更新檔在全部就緒前不落到最終路徑，避免半寫檔被 nginx 服務到；in-flight 檔留在 `.rsync-partial`。
- source 永不被改動；dest 只增不減。

恢復流程：

1. 直接重跑同一條實際 rsync 指令。
2. rsync 重建檔案清單、跳過完成檔、續傳 partial。
3. 重跑 15.1 全套驗證。
4. 清理殘留 partial（如有）：確認同步完成後，`.rsync-partial` 應為空；不需手動刪，rsync 完成會自行收尾。

### 15.9 NAS 比 VPS 多檔（未來情況）的處理（目前仍禁用 --delete）

- 不帶 `--delete` 時，NAS 上多出的檔會被**保留**（NAS 為超集），對「mirror 先增量」階段可接受。
- 偵測：

  ```bash
  cut -f1 "$W/vps.manifest.tsv" | LC_ALL=C sort > "$W/vps.names"
  cut -f1 "$W/nas.manifest.tsv" | LC_ALL=C sort > "$W/nas.names"
  comm -13 "$W/vps.names" "$W/nas.names"   # 只在 NAS（extras）-> Journal 記錄，保留不刪
  comm -23 "$W/vps.names" "$W/nas.names"   # 只在 VPS（NAS 缺檔）-> 同步後必須為空
  ```

- 處置原則：NAS-only 一律**記錄保留、不刪**。若日後確認為陳舊/不需要，須另案、明確核可後才處理（屆時才討論是否引入 `--delete`）。VPS 目前為 source of truth。

### 15.10 旗標評估（實際 rsync 用）

| 旗標 | 採用 | 理由 |
|---|---|---|
| `--checksum` | ❌ 例行不用 | 會逐檔讀取兩端全部 42G、極慢，且對 write-once 媒體 size+mtime 已足夠。深度信心改由 sample SHA256 + re-dry-run 提供；如要可一次性 `-n --checksum` 深比對（可選、昂貴）。 |
| `--inplace` | ❌ 不適合 | 直接原地覆寫、失去 atomic rename，與 `--delay-updates`/`--partial-dir` 衝突；中斷會在正式路徑留半寫檔，會被 nginx origin 服務到。首傳 dest 為空也無效益。 |
| `--compress` | ❌ 不採用 | 媒體（jpg/png/gif/webp/mp4/webm）已壓縮，`-z` 只耗 CPU 無實益；Tailscale 亦自有處理。 |
| `--mkpath` | ✅ 採用 | rsync 3.4.1 支援，可自動建立 `…/zawarudo/virtuelles/archive/src/` 缺失父目錄，免手動 mkdir。 |
| `--info=progress2` | ✅（互動監看） | 顯示整體 %/速率/ETA，利於 42G 首傳監看，不影響結果。寫入 log 時會有 CR 雜訊，建議：互動執行用 `--info=progress2`，留證用 `--stats`+`--itemize-changes` 導入 log。 |

實際 rsync 指令草案（**尚未執行**）：

```bash
rsync -a --numeric-ids --human-readable --stats --itemize-changes \
  --partial --partial-dir=.rsync-partial --delay-updates \
  --timeout=60 --mkpath \
  -e "ssh -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
  /mnt/debian3/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
# 互動監看時另加 --info=progress2（且輸出至終端，非 log）
```

註：`--mkpath` 會建立目的父目錄；驗證工作區 `$W`（`~/codex-test/tmp/...`）屬本機非 production/非 NAS，建立其目錄不在現行禁令範圍，但仍待你確認後才動。本節純設計，未執行任何 rsync。

## 16. Phase 1 實際 rsync + 驗證結果 (2026-06-28)  ✅ PASS

第一次正式 migration 已執行並通過全部驗證。**未動 production serving、未改/裝/reload nginx、未改 PHP、未刪 VPS 本地檔、未用 --delete/--remove-source-files、未進入 Phase 2。**

- 方向：VPS push -> NAS SSD
- 來源：`/mnt/debian3/virtuelles/archive/src/`
- 目的：`linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/`
- 區間：2026-06-28T01:51:50Z → 03:16:49Z（~85 分），平均 8.40 MB/s
- 指令：含 `-a --numeric-ids --partial --partial-dir=.rsync-partial --delay-updates --timeout=60 --mkpath`，金鑰 `~/.ssh/konomi_sftp`

### 結果
| 項目 | 值 | 判定 |
|---|---|---|
| rsync exit code | 0 | PASS |
| 傳輸檔數 | 58,593（created 58,593, deleted 0） | — |
| 總 bytes | 42,822,331,067 (42.82G) | — |
| count VPS=NAS | 58593 = 58593 | PASS |
| logical bytes VPS=NAS | 42822331067 = 42822331067 | PASS |
| manifest diff（name+size+mtime秒） | 空 | PASS |
| re-dry-run 殘餘 `<f` | 0 | PASS |
| sample SHA256（n=585，每 100 檔） | mismatch=0 | PASS |
| NAS-only | 0 | — |
| VPS-only | 0 | PASS（NAS 無缺檔） |
| log error/warning | 無 | PASS |

### NAS 同步後
- `/srv/ssd-public`：234G 總 / 117G used / **106G 可用** / 53%
- `.rsync-partial` 殘留：0（無半傳檔）
- NAS 端 owner：linne056:linne056（非 root push；對唯讀 origin 可接受）

### 總裁決：**PASS**

- Migration Journal：`/home/linne056/codex-test/tmp/zawarudo-migration/journal/run-20260628T015136Z.md`
- 驗證工作區（manifest / sample hash / log）：`/home/linne056/codex-test/tmp/zawarudo-migration/`

### 工程進度
- Phase 0：✅ 完成
- Phase 1（dry-run + 實際 rsync + 驗證）：✅ 完成、PASS
- Phase 2（nginx local-first + NAS origin）：⏸ 尚未開始（依指示停止）

## 17. Phase 2A — Nginx 唯讀架構評估 (2026-06-28)

嚴格唯讀完成。未改任何 nginx、未建 staging、未 reload、未產生 patch、未安裝套件。

### 17.1 Production nginx 架構（VPS）

- binary：`/usr/sbin/nginx`，**nginx/1.26.3**，編譯含：`http_ssl` `http_realip` `http_v2` `http_v3` `http_slice` `--with-threads` `http_mp4`。
- include 鏈：
  - `nginx.conf` → `http{}` → `include mime.types` + `include conf.d/*.conf`（空）+ `include sites-enabled/*`。
  - sites-enabled：`majeur.zawarudo.org`、`2cha.org`、`test123.2cha.org`、`default`。
  - `majeur.zawarudo.org` 內含：`snippets/cloudflare-only.conf`（geo→`$cloudflare_ip`）、`snippets/cloudflare-realip.conf`（`real_ip_header CF-Connecting-IP`）、`snippets/ssl-zawarudo.conf`、`snippets/php84-majeur.conf`（`location ~ \.php$` → php8.4-fpm）。
- http-level：`sendfile on`、`tcp_nopush on`、`gzip on`（未設 `gzip_types`，預設僅 text/html；媒體不壓縮）、`default_type application/octet-stream`、**無** `aio`/`directio`/自訂 `output_buffers`。
- server（majeur）：
  - `root /srv/majeur;` `index index.htm index.html index.php;`
  - 入口 geo 閘：`if ($cloudflare_ip != 1) { return 403; }` → **只接受 Cloudflare 來源**。
  - `location /` → `try_files $uri $uri/ /index.html;`
  - `location ~* \.html$` → `try_files $uri =404;` + Link preload header。
  - `location ~* \.webm$` → 僅 `add_header Content-Type video/webm;`（無 try_files；靜態由 root 提供。註：此 add_header 設 Content-Type 屬既有小瑕疵，新 location 不應沿用，改靠 mime.types）。
  - `location ~ \.php$`（來自 snippet）。
  - `error_page 404 /404.html;`（root /var/www/html, internal）。
- proxy_pass / alias：**目前 production 完全沒有**。無任何 proxy、無 alias。
- MIME：mime.types 已涵蓋 `image/jpeg|png|gif|webp`、`video/mp4`、`video/webm` 等，archive 媒體型別齊全。
- Range Request：靜態檔由 nginx 原生支援 `Accept-Ranges: bytes` / 206；媒體不經 gzip，故 Range 不受影響。目前無任何 `max_ranges 0` 或會停用 range 的設定。
- archive/src 現況路徑：無專屬 location。`/virtuelles/archive/src/{file}` 之請求：jpg/png/mp4 落 `location /` → try_files → 經 symlink `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/...` 在本地提供；webm 落 `~* \.webm$` 同樣由 root（symlink）本地提供。**即目前全部本地服務、皆正常。**

### 17.2 NAS nginx 狀態

- host 無 `/usr/sbin/nginx` binary；`/etc/nginx` 為未使用 stock（sites-enabled 僅 `default`）。
- 但 **:80 與 :8081 皆有 `Server: nginx/1.28.2` 在服務**（回應含 `Accept-Ranges: bytes`、`ETag`、`Last-Modified`）→ 研判 nginx **跑在 Docker 容器**內（非 host 套件）。
- **:8080 空閒**，可作為 archive origin 埠。
- 結論：NAS 已具備可用之 nginx（1.28.2），range/206/ETag/Last-Modified 皆正常。**未來只需「新增一個 origin server block / 容器」並把 SSD 路徑 `/srv/ssd-public/zawarudo/...` 對應進去**，無需安裝 host nginx。
- ⚠️ 待人工確認（唯讀無法以非 root 取得）：現役 nginx 是否為 Docker、容器名稱與 mount、要「在現有容器加 vhost」或「另起一個 :8080 靜態 origin 容器」、SSD 路徑如何掛入容器。

### 17.3 Archive URL 資料流

目前（all local）：

```text
Browser → Cloudflare → VPS nginx (majeur, root /srv/majeur)
         → location / (try_files) → symlink → /mnt/debian3/virtuelles/archive/src/{file}
         → 200 / 206 本地檔
```

未來（local-first + NAS origin fallback）：

```text
Browser
  → Cloudflare (edge cache: 命中則直接回，未命中回源)
    → VPS nginx (majeur)
        location ^~ /virtuelles/archive/src/
          try_files $uri @archive_nas
            ├─ 本地存在 → 直接本地提供 (sendfile, 原生 Range/206)   [Local hit]
            └─ 本地缺檔 → @archive_nas → proxy_pass → NAS origin     [NAS fallback]
                              (Tailscale 100.64.141.13:8080)
                              → NAS nginx → /srv/ssd-public/zawarudo/virtuelles/archive/src/{file}
                              → 200/206 → 經 VPS 回傳 → Cloudflare → Browser
```

要點：URL 形態 `/virtuelles/archive/src/{filename}` 不變；回源走 Tailscale 私網，NAS origin 不需公開。

### 17.4 local-first 機制比較

| 方案 | 可行 | 優 | 缺 / 風險 | 採用 |
|---|---|---|---|---|
| `try_files $uri @named` | ✅ | 最乾淨；本地命中走原生靜態（sendfile+Range）；缺檔才跳 named location 回源；單一指令表達 local-first | 需搭配一個 named location | **採用（主線）** |
| `error_page 404 = @named` | ✅ | 也能 fallback | 把「真 404」與「本地缺檔回源」混為一談，語意不清、除錯困難 | 不採用 |
| internal redirect（`internal;` + rewrite） | △ | 可組合 | 相對 try_files 無額外好處，較繞 | 不採用 |
| `proxy_pass`（直接全代理，無本地優先） | ✅ | 設定最短 | 失去 local-first，每個請求都打 NAS，違背「本地仍 VPS 速度」目標 | 不採用（除非未來刪本地副本） |
| `X-Accel-Redirect` | ✅ | 由上游決定內部轉址、可隱藏真實路徑 | **需要上游程式（PHP）回 header 決策** → 引入 PHP 依賴，違背「不改 PHP」原則；過度設計 | 不採用 |

**結論：`location ^~ /virtuelles/archive/src/ { try_files $uri @archive_nas; }` + `location @archive_nas { proxy_pass http://<nas>:8080; ... }`。** `^~` 前綴優先於 `~* \.webm$`、`~* \.html$` regex，archive 影片/圖片皆由此 location 統一處理，無衝突。

### 17.5 影片 / Range / 驗證標頭評估

- **本地命中（靜態）**：nginx 原生支援 `Range`→`206`、`HEAD`、`Accept-Ranges: bytes`，`ETag`（由 mtime+size 衍生）、`Last-Modified`（由 mtime）。**無需特殊設定**。
- **mp4 / webm seek**：瀏覽器以 HTTP Range 拖曳即可，nginx 靜態原生支援。`--with-http_mp4_module`（`mp4;` 偽串流）**非必要**，不需啟用。
- **NAS fallback（proxy）**：未啟用 proxy_cache 時，nginx **預設會把 `Range`/`If-Range` 透傳** upstream，NAS nginx 回 206；HEAD 亦透傳。建議 `proxy_http_version 1.1; proxy_set_header Connection "";` 維持 keepalive。
- **驗證標頭一致性（關鍵）**：因 Phase 1 已驗證 VPS 與 NAS 兩端**每檔 mtime(秒)+size 完全相同**，nginx 產生的 `ETag`（hex(mtime)-hex(size)）與 `Last-Modified` 在「本地命中」與「NAS 回源」兩條路徑**會一致** → Cloudflare/瀏覽器的條件式快取（If-None-Match / If-Modified-Since → 304）在 fallback 前後保持連貫，不會因換路徑而快取破裂。

### 17.6 Cache 評估

- **Cloudflare（edge）**：archive 媒體為靜態、檔名以 timestamp 命名近乎不變 → 應在 CF 設長 TTL 快取規則（針對 `/virtuelles/archive/src/`）。CF 命中時 VPS 與 NAS 皆不被打到，為主要卸載層。
- **Browser**：`Cache-Control` + `ETag`/`Last-Modified` → 304 條件式驗證。建議 archive 媒體加長 `Cache-Control`（immutable）。
- **nginx proxy_cache（VPS）**：**Phase 2 不建議加入**。理由：30 天本地保留期內**本地副本完整**，fallback 幾乎不會觸發，proxy_cache 形同閒置且增加複雜度與磁碟用量。
- **是否完全不需要 proxy cache**：在「本地完整 + Cloudflare 在前」階段，**實質不需要**。待未來真的縮減/刪除本地副本、NAS 回源流量上升時再評估；屆時亦可優先靠 Cloudflare 邊緣快取，而非在 VPS 引入 proxy_cache（若要，再用 `http_slice_module` 做 range 切片快取）。

### 17.7 Rollback 評估

**可以——移除單一 location 即完全恢復目前 production。**

- Phase 2 對 production 的唯一變更 = 在 majeur server 內新增一個 `location ^~ /virtuelles/archive/src/`（+ 其 `@archive_nas` named location，必要時一個 upstream）。
- 移除該 location 後，`/virtuelles/archive/src/` 請求回到 `location /` → try_files → symlink → `/mnt/debian3/...`，與現況完全相同（因 symlink 與本地檔自始未動）。
- 風險極小：即使該 location 啟用，只要本地檔存在，行為與現在**逐位元組相同**（同樣本地提供）；唯一新增行為是「本地缺檔才回源」。
- Rollback 步驟：刪除該 location 區塊 → `nginx -t` → 維護窗 reload → 確認 image/mp4/webm 本地正常。單區塊還原、blast radius 最小。

### 17.8 Phase 2 詳細施工計畫（待逐步核可，本階段不執行）

> Phase 2A（本節，唯讀評估）已完成。以下 2B 起皆需另外明確核可；每步維持 small steps / verifiable / rollback。

**Phase 2B — NAS origin 建置（NAS 端）**
1. 先確認現役 nginx 1.28.2 的承載方式（Docker?容器名?mount?）→ 需人工提供。
2. 規劃 origin：在 :8080 提供 `alias /srv/ssd-public/zawarudo/virtuelles/archive/src/;`（或等效容器 vhost），含 `types`（mp4/webm/圖片）、`try_files $uri =404;`、`add_header Accept-Ranges bytes always;`。
3. 僅綁內網/Tailscale，不公開。
4. 驗證（NAS 本機 curl，唯讀）：200、206（Range）、404、HEAD、ETag/Last-Modified。
5. Rollback：移除該 origin server block / 停該容器；不影響 :80/:8081 既有服務與 SSD 資料。

**Phase 2C — VPS staging（隔離，不碰 production majeur）**
1. 以**獨立 test server_name 或內部埠**建立 local-first 雛型（`try_files $uri @archive_nas` + `proxy_pass http://100.64.141.13:8080`），不寫入 majeur 站台。
2. `nginx -t`（僅測試語法，於核可窗）；不 reload production。
3. 測試矩陣（curl + 瀏覽器）：jpg/png/gif/webp 200；mp4/webm 200；Range→206；mp4/webm 瀏覽器 seek；缺檔→404；NAS 離線時本地檔仍 200、NAS-only 未命中之行為；ETag/Last-Modified 在 local 與 fallback 一致。
4. Rollback：移除 staging server block / 停用 test 埠（隔離環境，無需動 production）。

**Phase 2D — Production cutover（獨立核可 + 維護窗）**
1. 於 majeur server 加入 `location ^~ /virtuelles/archive/src/ { try_files $uri @archive_nas; }` + `location @archive_nas { ... }`。
2. `nginx -t` → 維護窗 `reload`。
3. 觀察 log：200/206/404/5xx、upstream timeout、NAS origin log、影片 seek。
4. 保留 VPS 本地副本 ≥ 30 天；期間不刪本地媒體。
5. Rollback：移除該 location → `nginx -t` → reload（見 17.7）。

**Cloudflare（搭配，獨立評估）**：為 `/virtuelles/archive/src/` 設長 TTL 快取規則，卸載 VPS/NAS。

### 17.9 Phase 2A 結論

- local-first + NAS origin fallback **技術上可行且低風險**：採 `try_files + @named proxy_pass`、`^~` 前綴避免 regex 衝突、Range/206/HEAD/ETag/Last-Modified 皆原生支援且兩端一致、rollback 為單 location 還原。
- Phase 2 不需在 VPS 加 proxy_cache（本地完整 + Cloudflare 在前）。
- 主要未決項：NAS nginx（1.28.2，疑為 Docker）的 origin 建置方式與 SSD mount——需人工確認後才進 Phase 2B。
- 本階段未改任何設定。

## 18. Architecture Proposal v2 (2026-06-28)

依 Review 意見修訂 Phase 2A 方案，非重新設計。本節為純文件，未改任何 nginx/容器/設定。v2 取代 v1（§17.4 / §17.8）中與下列相左之處。

### 18.1 [Review 1] proxy_pass 第一版直接用 Tailscale IP

- Phase 2 第一版固定使用已驗證之 **`proxy_pass http://100.64.141.13:8080;`**（literal IP，非 hostname/upstream）。
- 理由：literal IP 由 nginx 啟動時解析、**不觸發 runtime resolver**，不引入 DNS / `/etc/hosts` / `resolver` 等新變數；且此 IP 已於 Phase 1 rsync 驗證可達。
- 取捨：literal IP 不經 `upstream{}`，故第一版**無 keepalive 連線池**（每次回源新建 TCP）。在「本地完整、fallback 罕見」階段影響可忽略。
- 後續（架構穩定後再評估，非第一版）：抽成 `upstream archive_nas_origin { server 100.64.141.13:8080; keepalive 16; }` 或改 hostname。**v1 先不做。**

### 18.2 [Review 2] NAS Origin：獨立 archive-origin（不共用既有 nginx/Docker）

採 **B：獨立 Archive Origin Server**（不動 NAS 上服務 :80/:8081 的既有 nginx 1.28.2 / Docker stack）。

| 維度 | A. 共用既有 nginx | B. 獨立 archive-origin |
|---|---|---|
| 對現有服務影響 | 改既有 config，誤動風險波及 :80/:8081 | **零**：既有 stack 完全不碰 |
| log 隔離 | 與現有混雜或需多開 log 指令 | **獨立** access/error log |
| 設定隔離 | 寄生於現有 config tree | **獨立** config，與現有解耦 |
| rollback | 須在現有 config 內回退，影響面大 | **停掉/移除 archive-origin 即可**，現有服務不受影響 |
| 未來可替換性 | 綁死現有 nginx 版本/容器 | **可整包替換**（換版本、換 caddy、換主機）不影響其他 |
| 維護成本 | 表面少一個服務，但耦合高、變更風險高 | 多一個輕量服務，但邊界清楚、心智負擔低 |
| port | 需在既有實例加 listen :8080 | 獨立綁 :8080（目前空閒） |

結論：**B 勝出**，符合 Review 目標（不影響現有服務、獨立 log/設定、rollback 容易、未來可直接替換）。實作形式（獨立容器 / 獨立 nginx 實例 / 其他輕量靜態 server）留待 Phase 2B 決定；本 v2 僅定方向，**現在不建立任何容器/服務**。archive-origin 僅綁 Tailscale/內網，不公開。

### 18.3 [Review 3] Configuration Diff Review（對 production nginx 的實際修改量）

對象：`/etc/nginx/sites-available/majeur.zawarudo.org` 之 `server{}`。下為**統計用示意（非 patch、不套用）**：

```diff
     location ~* \.webm$ {
         access_log /var/log/nginx/zawarudo_webm.log;
         add_header Content-Type video/webm;
     }
+
+    location ^~ /virtuelles/archive/src/ {
+        try_files $uri @archive_nas;
+    }
+
+    location @archive_nas {
+        proxy_pass http://100.64.141.13:8080;
+        proxy_http_version 1.1;
+        proxy_set_header Host $host;
+        proxy_set_header Connection "";
+        add_header X-Archive-Origin nas always;
+    }

     include /etc/nginx/snippets/php84-majeur.conf;
```

統計：

- 新增 location：**2 個**（`^~ /virtuelles/archive/src/`、`@archive_nas`）。
- 修改 include：**0**（不改任何 include 行）。
- 變動 server block：**1**（僅 majeur；其餘 2cha/test123/default 不動）。
- 行數：**+12**（含 2 行空白排版；實際指令行 +10），**-0**。
- 既有 directive（root / `location /` / `~* \.html$` / `~* \.webm$` / `~ \.php$` / error_page / snippets）修改量：**0**。

→ **Minimal Production Diff：純新增、零刪除、零修改既有設定。**

唯一行為層級的變化（非設定行修改）：`^~ /virtuelles/archive/src/` 之前綴優先於 regex `~* \.webm$`，故 **archive 目錄下的 webm** 改由新 location 處理；**live src 的 webm**（不在此前綴下）仍由 `~* \.webm$` 處理，無回歸。

### 18.4 [Review 4] Bazukachan 完全不修改 / Storage 與 Application 解耦

- **Bazukachan / PHP：完全不修改。** `Archive::archiveThread()` 等仍照舊把 archive 媒體寫到本地 `/mnt/debian3/virtuelles/archive/src/`（source of truth）。PHP 不知道、也不需知道 NAS 的存在。
- **Storage Layer 是否可純靠 nginx 完成：可以。**
  - 實體擺放/鏡像：rsync（VPS push → NAS SSD），與 PHP 無關。
  - 服務決策（本地命中 / NAS 回源）：nginx `try_files + @named proxy_pass`，與 PHP 無關。
  - 穩定介面：URL 契約 `/virtuelles/archive/src/{filename}` 不變，作為兩層之間的唯一邊界。
- **結論：Storage Layer 已與 Application Layer 解耦。** Application Layer（PHP：產生 archive HTML、寫入媒體至本地路徑）為「生產者」，對實體儲存位置與服務來源無感知；Storage/Serving Layer（rsync + nginx）獨立決定 bytes 實際存放與來源，兩者僅以 URL 契約耦合。未來變更儲存來源（NAS、刪本地、換 origin）皆不需動 PHP。

### 18.5 v2 後續施工計畫修訂（沿用 §17.8 之 2B–2D，僅以下覆寫）

- **2B NAS origin**：建立**獨立 archive-origin**（綁 :8080、獨立 log/config、僅內網），`alias /srv/ssd-public/zawarudo/virtuelles/archive/src/` + types + `Accept-Ranges`；**不碰** NAS 既有 nginx :80/:8081。
- **2C VPS staging**：proxy_pass 目標寫死 `http://100.64.141.13:8080`（literal IP，無 upstream）。
- **2D Production cutover**：套用 §18.3 之 Minimal Diff（純新增 2 個 location）；rollback = 移除該 2 個 location（見 §17.7）。
- proxy_cache：維持 v1 結論——Phase 2 不加（§17.6）。

> v2 僅為設計修訂；本階段未改任何 nginx、未建容器、未產 patch、未 reload、未 `nginx -t`、未安裝。

## 19. Architecture Proposal v3 — Final Design Review (2026-06-28)

以 v2 為基礎之最後審查，目標：Implementation Ready。純文件、唯讀。未改 nginx、未建 container/compose、未產 patch、未 reload、未 `nginx -t`、未安裝、未建設定檔/目錄。

### 19.1 [Review 1] Origin Reliability — Failure Strategy

前提：30 天保留期內**本地副本完整**，故 `try_files $uri` 一律本地命中，`@archive_nas` 幾乎不被觸發；下列僅在「本地缺檔且回源」時發生（Phase 2 期間實質 ≈ 0 真實流量）。

| 失效情境 | nginx 預設行為 | v1 設定 | 回客端 |
|---|---|---|---|
| NAS 停機 / Docker 停 / Tailscale 中斷 | TCP connect 被拒/不可達，等 `proxy_connect_timeout` 60s | **`proxy_connect_timeout 2s`** | **502**（快速） |
| TCP connect timeout | 60s | 2s | 502/504（快速） |
| proxy read 停滯（串流中斷） | 等 `proxy_read_timeout` 60s | **`proxy_read_timeout 30s`**、`proxy_send_timeout 10s` | 504 |
| origin 回 404（NAS 也沒此檔） | 透傳 | — | 404 |
| retry | 無（單一 origin） | **不設 `proxy_next_upstream`** | n/a |

策略要點：

- **Fail-fast：是。** 以 `proxy_connect_timeout 2s` 確保死掉的 NAS 不會讓使用者請求卡 60s（Tailscale RTT 低，2s 足夠）。
- **Retry：v1 不做。** literal IP 單一 origin，`proxy_next_upstream` 無第二台可試；對同一台死 origin 重試只是加倍延遲。待未來抽 `upstream{}`（多台/健康檢查）再議。
- **回應碼：v1 維持 nginx 自然的 502（connect 失敗）/ 504（timeout）**，誠實且最少設定。日後若要對客端/CF 更友善，可加 `proxy_intercept_errors on; error_page 502 504 = @archive_unavailable;` 回 503 + `Retry-After`——**v1 不加**。
- **安全網**：本地完整期間，origin 全失效對真實使用者**零影響**（全部本地命中）；此策略主要為「未來縮減本地副本後」服務。

### 19.2 [Review 2] Logging

設計（log 分離即可區分 Local Hit vs NAS Hit，因最終處理 location 決定 access_log）：

- VPS `location ^~ /virtuelles/archive/src/`（本地命中才會記此）：`access_log /var/log/nginx/zawarudo_archive.log archive;`
- VPS `location @archive_nas`（fallback 才會記此）：`access_log /var/log/nginx/zawarudo_archive_fallback.log archive;`
- NAS archive-origin：獨立 `access_log .../archive-origin.access.log archive;` + `error_log .../archive-origin.error.log;`

是否需要獨立 log format：**建議是（`archive`）**，因為 upstream 計時與 Range 標頭在內建 `combined` 取不到。最重要欄位：

```nginx
log_format archive '$time_iso8601 $status $request_method "$uri" '
                   'range="$http_range" sent=$body_bytes_sent rt=$request_time '
                   'ust=$upstream_status uct=$upstream_connect_time urt=$upstream_response_time '
                   'ua="$http_user_agent"';
```

重點欄位理由：`status`（200/206/404/502/504）、`request_method`（GET/HEAD）、`uri`（哪個檔）、`http_range`（是否 Range）、`body_bytes_sent`、`request_time`（總耗時）、`upstream_status/connect_time/response_time`（回源健康與延遲）。

> 註：`log_format archive` 屬 `http{}` 範疇，為 §18.3 Minimal Diff **之外的可選增強**（+1 directive）。核心切換不需它（可暫用內建 `combined` 或站台既有 log）；觀測增強可獨立、後置套用，不影響服務切換或 Freeze 判定。

### 19.3 [Review 3] Metrics — 最低成本（不用 Prometheus）

全部由上述 log 以 `grep`/`awk` 取得（`A=zawarudo_archive.log`、`F=zawarudo_archive_fallback.log`、`O=archive-origin.access.log`）：

| 指標 | 取法 |
|---|---|
| Local Hit | `wc -l "$A"`（本地命中專屬 log） |
| NAS Hit | `awk '$2~/^20[06]$/' "$F" \| wc -l`（fallback 且 200/206） |
| Origin Timeout | `awk '$2==504' "$F" \| wc -l` |
| Origin 404 | `awk '$2==404' "$F" \| wc -l` |
| Origin 5xx | `awk '$2~/^5/' "$F" \| wc -l` |
| Range Request | `grep -c 'range="bytes' "$A" "$F"` |
| 206 | `awk '$2==206' "$A" "$F" \| wc -l` |
| 平均 Response Time | `awk -F'rt=' '{split($2,a," ");s+=a[1];c++}END{print s/c}' "$F"` |

最低成本方案：一支唯讀 shell（讀 log 印表格）；可選每日 cron 將上述計數 append 到 `metrics.tsv`。**零額外服務、零 exporter。**

### 19.4 [Review 4] Operational Runbook（最小維運流程）

**NAS 維護（archive-origin 更新）**——本地完整時對使用者零影響、通常免 production 維護窗：

1. 停止 archive-origin（:8080 之獨立服務）。
2. 更新（補 rsync 新檔 / 升級 origin / 換設定）。
3. 啟動 archive-origin。
4. 驗證：NAS 本機 `curl -I 127.0.0.1:8080/...`（200/206/404/HEAD/ETag）→ 再由 VPS `curl` 經 Tailscale `100.64.141.13:8080` 確認可達。
   - 期間：VPS local-first 仍對所有本地檔回 200；僅 NAS-only 檔（保留期內為 0）會 502 fast。

**Production Rollback**：移除 2 個 location → `nginx -t` → 維護窗 `reload` → 確認 image/mp4/webm 本地 200/206（見 §17.7）。

**Maintenance Window**：

- NAS 維護：因 local-first，多數**不需** production 窗。
- Production 設定變更（加/移 location）：需短維護窗執行 `reload`（graceful，不中斷既有連線）。建議低流量時段、預先 `nginx -t` 通過後再 reload。

### 19.5 [Review 5] Phase 2 Readiness 重新確認

| 項目 | 狀態 |
|---|---|
| PHP 完全不修改 | ✅ 確認 |
| URL 完全不修改（`/virtuelles/archive/src/{file}`） | ✅ 確認 |
| Cloudflare 不需修改（切換用；長 TTL 規則為可選增強） | ✅ 確認 |
| Bazukachan 不需修改 | ✅ 確認 |
| Production nginx 切換 = 僅新增 `location ^~ /virtuelles/archive/src/` + `@archive_nas` | ✅ 確認（核心切換 2 個 location，純新增；log_format/CF 規則皆為可選、可後置） |

### 19.6 [Review 6] Phase 2B Implementation Checklist（逐步、每步可驗證/可停止/可 rollback）

| 步 | 內容 | 可驗證 | 可停止 | Rollback |
|---|---|---|---|---|
| **2B-1** | 確認 archive-origin 形式（獨立容器/獨立 nginx 程序）與 SSD mount 對應；產出決策（仍純文件） | 決策文件 | 是 | 無變更 |
| **2B-2** | 建立 archive-origin 獨立設定，綁 `:8080` 僅內網（**先不啟動**） | 設定存在、語法 | 是 | 刪設定 |
| **2B-3** | 啟動 archive-origin；NAS 本機 `curl` 樣本檔：200/206(Range)/404/HEAD/ETag/Last-Modified | curl 結果 | 是 | 停服務 |
| **2B-4** | 由 VPS 經 Tailscale `curl http://100.64.141.13:8080/...` 驗可達與 206 | curl 結果 | 是 | 無（唯讀測試） |
| **2C-1** | VPS **隔離 staging**（獨立 test server_name/埠，非 majeur）建 local-first 雛型：`try_files $uri @archive_nas` + `proxy_pass http://100.64.141.13:8080`（含 §19.1 timeout） | 設定存在 | 是 | 移除 staging 區塊 |
| **2C-2** | `nginx -t`（僅語法、核可窗）；**不 reload production** | `nginx -t` ok | 是 | 移除 staging 區塊 |
| **2C-3** | Staging 測試矩陣：jpg/png/gif/webp 200；mp4/webm 200；Range→206；瀏覽器 seek；缺檔→404；**停 origin** 測 fail-fast(502@2s) 與本地仍 200；ETag/Last-Modified 一致 | 測試報告 | 是 | 移除 staging 區塊 |
| **2C-4** | 驗證 fallback log 分離與 §19.3 metrics 可取得 | log/awk 結果 | 是 | 移除 staging 區塊 |
| **2D-1（可選）** | Cloudflare 對 `/virtuelles/archive/src/` 設長 TTL 快取規則 | CF dashboard | 是 | 移除規則 |
| **2D-2** | **Production cutover**：majeur 套用 §18.3 Minimal Diff（2 個 location）→ `nginx -t` → 維護窗 `reload` | `nginx -t` ok、reload ok | 是 | 移除 2 location→`nginx -t`→reload |
| **2D-3** | 切換後觀測：200/206/404/5xx、upstream timeout、seek、origin log；本地副本保留 ≥30 天 | log 觀測 | 是 | 同 2D-2 rollback |

原則：不一次完成；每步通過驗證才進下一步；任一步可立即停止並 rollback。

### 19.7 [Review 7] Architecture Freeze 判定

**判定：YES — 可 Freeze。**

Architecture Freeze Checklist（皆已滿足）：

- [x] Migration 已驗證（Phase 1 PASS，count/bytes/manifest/re-dry-run/sample sha256 全 PASS）。
- [x] 服務模型定案：local-first `try_files $uri @archive_nas`。
- [x] Origin 傳輸定案：Tailscale literal IP `100.64.141.13:8080`（v1 不用 hostname/upstream）。
- [x] Origin 獨立性定案：B（獨立 archive-origin，不共用既有 nginx/Docker）。
- [x] Origin Failure Strategy 定案：fail-fast（connect 2s）、502/504、v1 不 retry。
- [x] Logging 定案：本地/fallback/origin 三組 log 分離；`archive` 格式（可選增強）。
- [x] Metrics 定案：純 log + awk，無 Prometheus。
- [x] Runbook 定案：NAS 維護 / rollback / 維護窗。
- [x] Production Diff 定案且最小：純新增 2 個 location、−0、既有設定 0 修改。
- [x] Rollback 定案：單區塊還原、可預演。
- [x] 層級解耦確認：PHP/URL/Cloudflare/Bazukachan 皆不需改，Storage 與 Application 以 URL 契約解耦。

實作層級待確認項（屬 tuning/實作，非架構缺口、不阻擋 Freeze）：

- NAS archive-origin 封裝形式（容器 vs nginx 程序）與 SSD mount 方式（2B-1 定）。
- timeout 最終值於 2C staging 微調確認。
- 是否套用 `log_format archive` 增強（可後置）。

### 19.8 結論

**Architecture Ready for Implementation.**

架構凍結。後續僅依 §19.6 Checklist 逐步施工（2B-1 起），每步可驗證/可停止/可 rollback。本階段未施工、未改任何 nginx、未建 origin、未寫 Docker/compose、未產 patch。

## 20. 2B-2 Refined Deployment Spec (2026-06-28)

**架構不變**（local-first try_files + literal-IP proxy 100.64.141.13:8080 + 獨立 origin + 無 proxy_cache + URL/PHP/Bazukachan/CF 不動）。本節僅精修 2B-2 部署細節，使其更貼合實際儲存結構、易維護、易重建。純文件；未建容器/compose/設定/目錄。

### 20.1 2B-1 實測前提（已確認）

- NAS 既有 nginx 皆為 Docker `nginx:stable` 容器（`nginx-public` :80/:443、`nginx-selene` :8081）；image 已在本機。
- docker 29.3.0；:8080 FREE；Tailscale `100.64.141.13`；curl 8.14.1。
- SSD `/srv/ssd-public/zawarudo/virtuelles/archive/src` 存在可讀、58,593 檔、owner linne056。
- host 無 ufw/nft CLI → 存取控管採「容器綁 Tailscale IP」。

### 20.2 精修重點（v 對照 2B-1 初版）

| 項目 | 2B-1 初版 | 2B-2 精修 | 目的 |
|---|---|---|---|
| 掛載對位 | 掛深層 `.../archive/src` → `/usr/share/nginx/html/...` | 掛**板根** `zawarudo/virtuelles` → 容器 `/srv/web/virtuelles`，`root /srv/web;` | URL 與磁碟結構 1:1；未來 archive/thumb、res 只需加 location，不改 mount |
| 容器內路徑 | 借用 image 預設 html dir | 顯式 `/srv/web`（鏡像磁碟語意） | 自說明、與 image 解耦、重建直覺 |
| 資料掛載 | `:ro` | `:ro`（維持） | origin 不可改 archive bytes（安全） |
| log | 容器內（隨容器消失） | **bind 持久化** `zawarudo/logs/archive-origin/` → `/var/log/nginx` | log 跨重建留存（配合 §19.2/§19.3） |
| 設定/重建 | 臨時 conf | **canonical `deploy/archive-origin/`**（compose + conf + REBUILD.md） | 重建＝單一 `docker compose up -d`，可版本控管 |
| image | `nginx:stable`（移動 tag） | **pin `nginx:1.28`**（對齊現役 1.28.2） | 重建決定性、與現役一致 |
| 健康檢查 | 無 | `location = /healthz { return 200; }` | runbook/監控低成本 liveness |
| 存取控管 | 綁 Tailscale IP | 綁 Tailscale IP（維持） | 內網限定、取代缺席 host firewall |

### 20.3 建議 NAS 部署目錄（2B-2 執行時建立，本節不建）

```text
/srv/ssd-public/zawarudo/
  virtuelles/archive/src/            # 資料（served, :ro），既有
  logs/archive-origin/              # 持久 log（2B-2 建）
  deploy/archive-origin/            # canonical 部署（2B-2 建）
    docker-compose.yml
    nginx/archive-origin.conf
    REBUILD.md
```

`logs/`、`deploy/` 為 `virtuelles/` 的**同層 sibling**，不在 web root 內 → 不會被服務。

### 20.4 origin nginx 設定草案（2B-2 落為 `deploy/archive-origin/nginx/archive-origin.conf`）

```nginx
server {
    listen 80 default_server;
    server_name _;
    root /srv/web;

    access_log /var/log/nginx/archive-origin.access.log;
    error_log  /var/log/nginx/archive-origin.error.log warn;

    location = /healthz {
        add_header Content-Type text/plain;
        return 200 "ok\n";
    }

    location ^~ /virtuelles/archive/src/ {
        try_files $uri =404;
        add_header Accept-Ranges bytes always;
    }

    location / { return 404; }   # default-deny
}
```

- `root /srv/web` + 掛載 `virtuelles` → `/virtuelles/archive/src/{file}` 直接命中 `/srv/web/virtuelles/archive/src/{file}`，**無 alias**（避開 alias+try_files 邊角）。
- `nginx:1.28` 內建 mime.types 已含 mp4/webm/圖片 → 不需自訂 types。
- Range/206/HEAD/ETag/Last-Modified 由 nginx 靜態原生提供。

### 20.5 canonical compose 草案（2B-2 落為 `deploy/archive-origin/docker-compose.yml`；2B-3 才 `up`）

```yaml
services:
  archive-origin:
    image: nginx:1.28
    container_name: archive-origin
    restart: unless-stopped
    ports:
      - "100.64.141.13:8080:80"     # Tailscale-only
    volumes:
      - /srv/ssd-public/zawarudo/virtuelles:/srv/web/virtuelles:ro
      - /srv/ssd-public/zawarudo/logs/archive-origin:/var/log/nginx
      - ./nginx/archive-origin.conf:/etc/nginx/conf.d/default.conf:ro
```

**重建程序（未來）**：`cd /srv/ssd-public/zawarudo/deploy/archive-origin && docker compose up -d`。
**移除/rollback**：`docker compose down`（資料 :ro 不受影響；logs 保留）。

### 20.6 2B-2 範圍與不變式

- 2B-2 = 建立 `deploy/archive-origin/`（compose + conf + REBUILD.md）與 `logs/archive-origin/` 目錄；**不 `up`、不啟動、不開 port**。
- 驗證：檔案/目錄存在 + `docker compose config` 語法（不啟動）。
- 可停止：是。Rollback：刪 `deploy/`、`logs/archive-origin/`（皆新建、與既有服務無關）。
- 架構不變式維持：VPS 端仍只新增 2 個 location（§18.3 Minimal Diff），proxy 目標仍 `100.64.141.13:8080`；本精修只動 NAS origin 的封裝/掛載/落地方式，不改 VPS、不改 URL、不改 PHP/CF。

### 20.7 2B-2 執行完成紀錄 (2026-06-28)

已建立（NAS）：

- 目錄：`/srv/ssd-public/zawarudo/deploy/archive-origin/`、`.../deploy/archive-origin/nginx/`、`/srv/ssd-public/zawarudo/logs/archive-origin/`
- 檔案：`docker-compose.yml`(374B)、`nginx/archive-origin.conf`(460B)、`REBUILD.md`(1550B)

驗證：

- `docker compose config` **通過（exit 0）**；normalized 輸出確認：image `nginx:1.28`、`host_ip 100.64.141.13` `published 8080`（Tailscale-only）、data `/srv/ssd-public/zawarudo/virtuelles → /srv/web/virtuelles` **read_only:true**、logs bind `→ /var/log/nginx`（持久）、conf bind read_only。
- archive-origin 容器**未啟動**（`docker ps` 無）；**:8080 仍 FREE**。

未執行（依限制）：未 `up`/未 `docker run`/未啟動/未綁 port/未改 VPS nginx/未 reload/未改 PHP/CF/未刪 data/未 rsync/未進入 2B-3。

Rollback：`rm -rf /srv/ssd-public/zawarudo/deploy/archive-origin /srv/ssd-public/zawarudo/logs/archive-origin`（皆本次新建、與既有服務及 archive data 無關；archive data 在 `virtuelles/archive/src`，未觸碰）。

進度：Phase 2B-2 ✅ 完成。下一步 2B-3（啟動 origin + NAS 本機 curl 驗證）**待核可，未自行進入**。

收尾（2026-06-28）：`REBUILD.md` 補強為完整 **Verification（Phase 2B-3）** 章節，含步驟 0–8：`docker compose up -d` → `docker ps` 確認 running → `/healthz` 200 → jpg/png/webp 200 → mp4/webm 200 → Range 206（驗 Content-Range/Accept-Ranges）→ missing 404 → 檢查 `logs/archive-origin/` access/error log 寫入；並將 `docker compose down` 明列為 Stop/Rollback 測試。補強後容器仍**未啟動**、:8080 仍 **FREE**。

## 21. Phase 2B-3 Archive Origin Verification Complete (2026-06-29)

Phase 2B-3 已完成。archive-origin 依既定 Architecture Freeze 維持 Tailscale-only 綁定：

```text
100.64.141.13:8080:80
```

### 21.1 REBUILD.md Verification 修正

2B-3 初次執行時發現 `REBUILD.md` 使用 `127.0.0.1:8080`，但 compose 綁定為 `100.64.141.13:8080:80`。處理方式：

- 未修改 `docker-compose.yml`。
- 未修改 `nginx/archive-origin.conf`。
- 未修改 Architecture。
- 僅修正 NAS 上 `/srv/ssd-public/zawarudo/deploy/archive-origin/REBUILD.md` 的 Verification 流程，改為：

```bash
TS_IP="$(tailscale ip -4 | head -1)"
test -n "$TS_IP"
curl "http://${TS_IP}:8080/healthz"
```

圖片、影片、Range、404 驗證同樣改用 `http://${TS_IP}:8080`。

### 21.2 Verification 結果

Verification 從 Step 2 續跑，未重新 `docker compose up`，未 `docker compose down`，容器保持 running。

- `docker compose config`：PASS (`COMPOSE_CONFIG_OK`)。
- `docker ps`：PASS，`archive-origin Up ... 100.64.141.13:8080->80/tcp`。
- `/healthz`：PASS，`TS_IP=100.64.141.13 HTTP=200`。
- 圖片：PASS
  - jpg：`1580575318418.jpg` -> `200 image/jpeg`
  - png：`1580575379790.png` -> `200 image/png`
  - webp：`1657991403239.webp` -> `200 image/webp`
- 影片：PASS
  - mp4：`1581751908869.mp4` -> `200 video/mp4`
  - webm：`1581539410298.webm` -> `200 video/webm`
- Range Request：PASS
  - file：`1581751908869.mp4`
  - result：`HTTP/1.1 206 Partial Content`
  - headers：`Accept-Ranges: bytes`, `Content-Range: bytes 0-1023/436611`
- Missing File：PASS，`__definitely_missing__.jpg` -> `404`
- access log：PASS，`archive-origin.access.log` 寫入 healthz、圖片、影片、206、404 請求。
- error log：PASS，`archive-origin.error.log` 存在且為 0 bytes。

### 21.3 Current Status

- Phase 2B archive-origin 已 ready。
- NAS archive-origin 容器目前 running。
- 尚未修改 VPS nginx。
- 尚未進入 Phase 2C。
- 下一步需等待明確指示後，才可進入 Phase 2C（VPS staging，隔離、不碰 production reload）。

## 22. Phase 2C-1 VPS nginx Patch Preparation (2026-06-29)

Phase 2C 已核可進入，但本次僅執行 **Phase 2C-1：VPS nginx Patch Preparation**。

本階段只讀 production nginx 設定並在 workspace 產生 patch。未寫入 `/etc/nginx`，未執行 `nginx -t`，未 reload，未使用 `systemctl`/`service`，未修改 PHP 或 Cloudflare。

### 22.1 Read-only Observations

Production file:

```text
/etc/nginx/sites-available/majeur.zawarudo.org
```

Current server block shape confirmed:

- top-level include：`/etc/nginx/snippets/cloudflare-only.conf`
- server includes：`cloudflare-realip.conf`、`ssl-zawarudo.conf`、`php84-majeur.conf`
- `root /srv/majeur`
- existing locations:
  - `location /`
  - `location ~* \.html$`
  - `location ~* \.webm$`
  - PHP location from `php84-majeur.conf`
  - `location = /404.html`

Patch insertion point is after `client_max_body_size 20M;` and before existing `location /`, so the new `^~ /virtuelles/archive/src/` prefix is evaluated before generic and regex archive media handling.

### 22.2 Patch Artifact

Generated patch:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/majeur.zawarudo.org.phase2c-1.patch
```

Unified diff:

```diff
--- /etc/nginx/sites-available/majeur.zawarudo.org
+++ /etc/nginx/sites-available/majeur.zawarudo.org.phase2c-1
@@ -23,6 +23,22 @@
 
     client_max_body_size 20M;
 
+    location ^~ /virtuelles/archive/src/ {
+        try_files $uri @archive_nas;
+    }
+
+    location @archive_nas {
+        proxy_pass http://100.64.141.13:8080;
+        proxy_http_version 1.1;
+        proxy_set_header Host $host;
+        proxy_set_header Connection "";
+        proxy_set_header Range $http_range;
+        proxy_set_header If-Range $http_if_range;
+        proxy_connect_timeout 2s;
+        proxy_read_timeout 30s;
+        proxy_send_timeout 10s;
+        add_header X-Archive-Origin nas always;
+    }
+
     location / {
         try_files $uri $uri/ /index.html;
     }
```

### 22.3 Diff Scope Confirmation

- Added location blocks: **2**
  - `location ^~ /virtuelles/archive/src/`
  - `location @archive_nas`
- Existing directive modifications: **0**
- Existing directive deletions: **0**
- Existing include modifications: **0**
- Existing location modifications: **0**

Line statistics:

- Added lines: **15**
- Modified lines: **0**
- Deleted lines: **0**

Architecture remains unchanged:

- NAS origin remains `archive-origin` on `100.64.141.13:8080`.
- VPS fallback uses literal IP `proxy_pass http://100.64.141.13:8080;`.
- No `upstream{}` block, no resolver, no proxy_cache.
- Phase 2C-2 has not started.

## 23. Phase 2C-2 Production Patch Apply Attempt Blocked (2026-06-29)

Phase 2C-2 was approved to write the reviewed Phase 2C-1 patch into production nginx, but the production write did not complete.

Attempted first required operation:

```bash
sudo cp -p /etc/nginx/sites-available/majeur.zawarudo.org \
  /etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629
```

Result:

```text
sudo: a terminal is required to read the password
sudo: a password is required
```

Status after stopping:

- Production nginx file remains unchanged.
- Production backup file was not created.
- Reviewed patch remains prepared in workspace:
  `projects/zawarudo-board/staging/archive-origin-phase2c-20260629/majeur.zawarudo.org.phase2c-1.patch`
- Local patched candidate remains in workspace:
  `projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/majeur.zawarudo.org.after`
- `nginx -t` was not executed.
- nginx was not reloaded.
- No `systemctl` / `service` command was executed.
- PHP, Cloudflare, and NAS archive-origin were not modified.

Phase 2C-2 is blocked on sudo/write permission for `/etc/nginx/sites-available/majeur.zawarudo.org`.
Phase 2C-3 must not start until Phase 2C-2 is successfully applied and confirmed.

## 24. Phase 2C-2 Manual Sudo Script Prepared (2026-06-29)

Implementation workflow adjusted: future steps that require sudo/root or production system config writes must be extracted into explicit host-targeted shell scripts and run manually by the operator. Non-sudo preparation and verification remains automated.

For Phase 2C-2, the sudo-required production write has been extracted into:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-2-production-vps.sh
```

Companion markdown runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-2-production-vps.md
```

Script checks:

- `bash -n` passed.
- Script has `set -euo pipefail`.
- Script is explicitly marked for **Execution Host: VPS (Production)**.
- Script requires manual root execution via `sudo bash`.
- Script creates production backup before writing:
  `/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629`
- Script writes the reviewed patched candidate:
  `projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/majeur.zawarudo.org.after`
- Script writes final diff:
  `projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/production-final.diff`
- Script does **not** run `nginx -t`.
- Script does **not** reload nginx.
- Script does **not** call `systemctl` or `service`.

Manual execution required:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-2-production-vps.sh
```

Expected impact:

- Host: VPS (Production)
- Modifies production: yes, writes `/etc/nginx/sites-available/majeur.zawarudo.org`
- Reload: no
- Rollback available: yes, restore the generated `.bak.phase2c-1-20260629` file

After manual execution, Phase 2C-2 verification can continue by reading the final production file and `production-final.diff`. Phase 2C-3 (`nginx -t`) must wait for explicit approval after Phase 2C-2 is confirmed.

## 25. Phase 2C-3 nginx -t Attempt Failed Due To Non-root Certificate Read (2026-06-29)

Phase 2C-2 was manually completed by the operator before this step. Read-only confirmation:

- Production nginx now contains:
  - `location ^~ /virtuelles/archive/src/`
  - `location @archive_nas`
- Backup exists:
  `/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629`
- Final diff exists:
  `projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/production-final.diff`

Phase 2C-3 command executed:

```bash
/usr/sbin/nginx -t
```

Result: **FAIL**.

Output:

```text
2026/06/29 14:17:07 [warn] 559111#559111: the "user" directive makes sense only if the master process runs with super-user privileges, ignored in /etc/nginx/nginx.conf:1
2026/06/29 14:17:07 [emerg] 559111#559111: cannot load certificate "/srv/ssl/cloudflare/2cha.crt": BIO_new_file() failed (SSL: error:8000000D:system library::Permission denied:calling fopen(/srv/ssl/cloudflare/2cha.crt, r) error:10080002:BIO routines::system lib)
nginx: configuration file /etc/nginx/nginx.conf test failed
```

Analysis:

- Failure occurred because `nginx -t` was run without super-user privileges and could not read `/srv/ssl/cloudflare/2cha.crt`.
- This failure does **not** indicate that the Phase 2C nginx patch syntax is invalid.
- No reload was performed.
- No curl verification was performed.
- No nginx/PHP/Cloudflare/NAS file was modified during Phase 2C-3.

Per workflow, stopped immediately after `nginx -t` failure. Await instruction. A future sudo-required `nginx -t` should be prepared as a manual VPS script instead of being attempted directly.

### 25.1 Manual sudo nginx -t Completed

Operator manually ran on VPS (Production):

```bash
sudo nginx -t
```

Reported result:

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

Phase 2C-3 is therefore complete. No reload was performed by Codex during Phase 2C-3.

## 26. Phase 2C-4 Production Reload Script Prepared (2026-06-29)

Phase 2C-4 is approved, but sudo-required production reload is prepared for manual execution only.

Reload script:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4-production-vps-reload.sh
```

Companion runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4-production-vps-reload.md
```

Script checks:

- `bash -n` passed.
- Script has `set -euo pipefail`.
- Script is explicitly marked for **Execution Host: VPS (Production)**.
- Script requires manual root execution via `sudo bash`.
- Script verifies Phase 2C config blocks are present.
- Script runs `/usr/sbin/nginx -t`.
- Script reloads via `/usr/sbin/nginx -s reload`.
- Script does **not** use `systemctl` or `service`.
- Script does **not** run curl verification.
- Script does **not** modify PHP, Cloudflare, or NAS archive-origin.

Manual execution required:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4-production-vps-reload.sh
```

Expected impact:

- Host: VPS (Production)
- Modifies production: yes, reloads production nginx to activate the already-written config.
- Reload: yes, graceful nginx reload.
- Rollback available: yes, restore `/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629`, then `nginx -t`, then reload.

After manual reload completes, Functional Verification must be performed. Required matrix:

- Local-first hit test.
- NAS fallback hit test.
- Range Request -> 206.
- Missing File -> 404.
- `X-Archive-Origin` header verification.
- VPS access log verification.
- NAS access log verification.

Do not enter any next phase after Functional Verification unless explicitly instructed.

## 27. Phase 2C-4B Functional Verification Partial (2026-06-29)

Operator reported Phase 2C-4A production reload completed:

- `nginx -t`: PASS
- graceful reload: PASS
- Production is now using the new Phase 2C nginx config.

Functional Verification started. No nginx/PHP/Cloudflare/NAS config was modified.

### 27.1 Curl Results

Public production URL tested through Cloudflare:

```text
https://majeur.zawarudo.org/virtuelles/archive/src/
```

Results:

- Local-first image:
  - URL: `/virtuelles/archive/src/1580575318418.jpg?phase2c4b=local`
  - Result: `HTTP/2 200`
  - Headers: `content-type: image/jpeg`, `content-length: 181968`, `accept-ranges: bytes`
  - `X-Archive-Origin`: absent, as expected for local-first hit.
- Range request:
  - URL: `/virtuelles/archive/src/1581751908869.mp4?phase2c4b=range`
  - Header: `Range: bytes=0-1023`
  - Result: `HTTP/2 206`
  - Headers: `content-type: video/mp4`, `content-length: 1024`, `content-range: bytes 0-1023/436611`
- Missing file / fallback:
  - URL: `/virtuelles/archive/src/__phase2c4b_missing_1782744061.jpg?phase2c4b=missing`
  - Result: `HTTP/2 404`
  - Header: `x-archive-origin: nas`
  - This confirms the request entered `@archive_nas` and reached NAS origin.

VPS/NAS archive file diff check:

- VPS file count: `58593`
- NAS file count: `58593`
- NAS-only files: `0`
- VPS-only files: `0`

Implication: a fallback 200 test is not possible without modifying either VPS or NAS files, because every NAS archive file currently also exists locally. Under the no-modification constraint, fallback was verified by missing-file fallback path (`404` + `X-Archive-Origin: nas` + NAS access log).

### 27.2 NAS Access Log

NAS archive-origin access log contains the fallback request:

```text
172.22.0.1 - - [29/Jun/2026:14:41:01 +0000] "GET /virtuelles/archive/src/__phase2c4b_missing_1782744061.jpg?phase2c4b=missing HTTP/1.1" 404 153 "-" "curl/8.14.1"
```

NAS `archive-origin.error.log` remains `0 bytes`.

### 27.3 VPS Access Log Pending Manual Read

VPS access log `/var/log/nginx/zawarudo.log` is `nobody:nogroup 640` and cannot be read by the non-root Codex user. Per updated workflow, a read-only manual sudo script was prepared instead of attempting sudo directly:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4b-vps-log-verify.sh
```

Runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4b-vps-log-verify.md
```

Manual command:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4b-vps-log-verify.sh
```

Script checks:

- `bash -n` passed.
- Script has `set -euo pipefail`.
- Script is read-only.
- Script does not run `nginx -t`.
- Script does not reload.
- Script does not run curl.

Phase 2C is **not yet marked complete**. Await manual VPS access log verification output.

### 27.4 VPS Access Log Manual Output Inconclusive

Operator ran `phase2c-4b-vps-log-verify.sh` and reported output:

```text
[phase2c-4b-log] checking execution privileges
[phase2c-4b-log] checking log file
[phase2c-4b-log] latest archive/src log lines
```

This is **not sufficient to mark PASS**. The original script would print a final line:

```text
[phase2c-4b-log] PASS: expected archive/src requests found in VPS access log
```

if all expected log checks succeeded. Since the reported output contains neither the key log lines nor the final PASS line, Phase 2C remains incomplete.

The script has been improved to print explicit `PASS` / `FAIL` for each expected pattern and the matching log lines:

```text
projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4b-vps-log-verify.sh
```

`bash -n` passed after the change. Manual rerun required:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4b-vps-log-verify.sh
```

Phase 2C must not be marked complete until the improved script reports PASS.

## 28. Phase 2C Complete (2026-06-29)

Operator reran the improved VPS access log verification script and reported:

- Local-first log: PASS
- Range log: PASS
- Fallback log: PASS
- Overall: PASS

Phase 2C Functional Verification is complete.

Final Phase 2C status:

- Production nginx patch applied: PASS
- `sudo nginx -t`: PASS
- graceful reload: PASS
- Local-first hit test: PASS
- NAS fallback path test: PASS via missing-file fallback (`404` + `X-Archive-Origin: nas`)
- Range Request: PASS (`206`)
- Missing File: PASS (`404`)
- `X-Archive-Origin` header verification: PASS on fallback
- VPS access log verification: PASS
- NAS access log verification: PASS

Milestone created:

```text
projects/zawarudo-board/.ai/milestone_2026-06-29_phase2c_nginx_local_first_fallback.md
```

Architecture summary created:

```text
projects/zawarudo-board/.ai/ARCHIVE_STORAGE_ARCHITECTURE_SUMMARY_20260629.md
```

Phase 2C is formally complete. No Phase 3 work has started.

## 29. Phase 3A Single File Cutover Test Prepared (2026-06-29)

Phase 3A started with canonical test asset:

```text
1723784211493.jpg
```

Purpose: verify production fallback 200 when the VPS local archive file is absent but the NAS archive-origin copy exists.

### 29.1 Read-only Asset Confirmation

VPS:

```text
/srv/majeur/virtuelles/archive/src/1723784211493.jpg
```

Resolved VPS real path:

```text
/mnt/debian3/virtuelles/archive/src/1723784211493.jpg
```

NAS:

```text
/srv/ssd-public/zawarudo/virtuelles/archive/src/1723784211493.jpg
```

Verification:

- VPS exists: yes
- NAS exists: yes
- Size: `714850` bytes on both sides
- SHA256: `3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501` on both sides

No files were modified during read-only confirmation.

### 29.2 Manual VPS Cutover Script

Prepared script:

```text
projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh
```

Runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.md
```

Script checks:

- `bash -n` passed.
- Script has `set -euo pipefail`.
- Script is explicitly marked for **Execution Host: VPS (Production)**.
- Script requires manual root execution via `sudo bash`.
- Script only renames one file:
  - from `1723784211493.jpg`
  - to `1723784211493.jpg.phase3a.bak`
- Script does not delete files.
- Script does not batch move files.
- Script does not run rsync.
- Script does not modify nginx/PHP/Cloudflare/NAS.
- Script does not reload nginx.
- Script has rollback mode to rename `.phase3a.bak` back to the original filename.

Manual cutover command:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh cutover
```

Manual rollback command, do not run until after Functional Verification and explicit operator decision:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-single-file-cutover-vps.sh rollback
```

Phase 3A is waiting for manual cutover execution. Functional Verification has not started.

## 30. Phase 3A Functional Verification Partial (2026-06-29)

Operator manually completed Phase 3A cutover:

- rename: PASS
- local VPS file hidden: PASS
- rollback retained

Codex did **not** run rollback.

### 30.1 Local File State

After cutover:

- Original path hidden:
  `/srv/majeur/virtuelles/archive/src/1723784211493.jpg`
- Backup exists:
  `/srv/majeur/virtuelles/archive/src/1723784211493.jpg.phase3a.bak`
- Backup size: `714850`
- Backup owner/mode: `nobody:nogroup 644`

### 30.2 HTTP Functional Verification

Request:

```text
https://majeur.zawarudo.org/virtuelles/archive/src/1723784211493.jpg?phase3a=fallback
```

Result:

- HTTP status: `HTTP/2 200`
- `X-Archive-Origin`: `nas`
- `Content-Length`: `714850`
- `Content-Type`: `image/jpeg`
- Body bytes: `714850`
- Body SHA256: `3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`

Conclusion:

- Local-first is not serving this request because the local canonical filename is hidden.
- Request was served through `@archive_nas`.
- NAS fallback returned the complete expected content.

### 30.3 NAS Access Log

NAS archive-origin access log contains:

```text
172.22.0.1 - - [29/Jun/2026:15:39:31 +0000] "GET /virtuelles/archive/src/1723784211493.jpg?phase3a=fallback HTTP/1.1" 200 714850 "-" "curl/8.14.1"
```

NAS `archive-origin.error.log`: `0 bytes`.

### 30.4 VPS Access Log Pending Manual Read

VPS access log remains root-readable only. Prepared read-only manual script:

```text
projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-vps-log-verify.sh
```

Runbook:

```text
projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-vps-log-verify.md
```

Script checks:

- `bash -n` passed.
- Script has `set -euo pipefail`.
- Script is read-only.
- Script does not reload.
- Script does not run curl.
- Script does not modify nginx/PHP/Cloudflare/NAS.

Manual command:

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3a-20260629/phase3a-vps-log-verify.sh
```

Phase 3A is not fully complete until VPS access log verification is reported PASS. Do not rollback automatically.

## 31. Phase 3A Complete (2026-06-29)

Operator completed VPS access log verification:

- Canonical Test Asset: PASS
- VPS access log: PASS

Canonical Test Asset:

```text
1723784211493.jpg
```

Phase 3A final verification:

- Pre-check VPS/NAS existence: PASS
- Size match: PASS (`714850` bytes)
- SHA256 match: PASS (`3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`)
- Manual cutover rename: PASS
- Local VPS file hidden: PASS
- HTTP 200: PASS
- `X-Archive-Origin: nas`: PASS
- `Content-Length: 714850`: PASS
- `Content-Type: image/jpeg`: PASS
- Body SHA256: PASS
- NAS access log: PASS (`200 714850`)
- VPS access log: PASS

Operator also completed rollback:

```text
[phase3a] checking execution privileges
[phase3a] action=rollback
[phase3a] checking backup exists
[phase3a] checking original does not already exist
[phase3a] restoring backup to original
[phase3a] verifying rollback state
[phase3a] PASS: local VPS file restored
```

Post-rollback read-only confirmation:

- `/srv/majeur/virtuelles/archive/src/1723784211493.jpg` exists.
- Size: `714850`
- Owner/mode: `nobody:nogroup 644`
- SHA256: `3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501`
- `.phase3a.bak` no longer exists.

Milestone created:

```text
projects/zawarudo-board/.ai/milestone_2026-06-29_phase3a_single_file_cutover.md
```

Phase 3B design draft created:

```text
projects/zawarudo-board/.ai/PHASE3B_BULK_CUTOVER_DESIGN_20260629.md
```

Phase 3A is formally complete. Phase 3B has not been implemented.

## 32. CTS-1 Minimal Implementation Complete (2026-06-29)

CTS-0.5 Architecture Freeze was approved. CTS-1 implemented the minimal reusable Canonical Test Suite under:

```text
projects/zawarudo-board/.ai/CTS/
```

Created:

```text
README.md
canonical-assets.json
verify.sh
verify-lib.sh
reports/
```

Canonical asset added:

```text
id: phase3a-canonical-jpg
filename: 1723784211493.jpg
content_type: image/jpeg
size: 714850
sha256: 3a459bb2276890dee91da1f697455017c0918e63403f6051f2e57759b1897501
roles: local, fallback, content
range_required: false
```

Implemented minimal commands:

```bash
verify.sh --version
verify.sh --mode local --asset <id>
verify.sh --mode fallback --asset <id>
verify.sh --mode range --asset <id>
```

CTS-1 behavior:

- Uses `canonical-assets.json` as the asset metadata source.
- Produces `report.json` and `report.txt`.
- Emits explicit result statuses: `PASS`, `FAIL`, `MANUAL_REQUIRED`, `BLOCKED`, `SKIPPED`.
- Does not attempt sudo.
- Does not cutover, rollback, rename, move, delete, rsync, reload nginx, or modify nginx/PHP/Cloudflare/Docker.
- Root-only VPS access log check is reported as `MANUAL_REQUIRED`.

Self-test:

- `bash -n verify.sh`: PASS
- `bash -n verify-lib.sh`: PASS
- `canonical-assets.json` parse via PHP: PASS (`version=1`, `assets=1`)
- `verify.sh --version`: PASS (`CTS 1.0.0-minimal`)
- `range` mode on `phase3a-canonical-jpg`: PASS as `SKIPPED` because `range_required=false`
- `local` mode on `phase3a-canonical-jpg`: completed with overall `MANUAL_REQUIRED`
  - VPS file exists: PASS
  - HTTP 200: PASS
  - `Content-Type: image/jpeg`: PASS
  - `Content-Length: 714850`: PASS
  - `X-Archive-Origin` absent: PASS
  - Body SHA256: PASS
  - VPS access log: `MANUAL_REQUIRED`

Local mode report:

```text
projects/zawarudo-board/.ai/CTS/reports/20260629-161336-local-phase3a-canonical-jpg/
```

Note: an earlier local-mode attempt was blocked by sandbox DNS before curl failure handling was added, leaving an incomplete report directory:

```text
projects/zawarudo-board/.ai/CTS/reports/20260629-160845-local-phase3a-canonical-jpg/
```

No CTS-2 work has started.

## 33. CTS-1.5 Framework Validation & Integration Review (2026-06-29)

CTS-1.5 was performed as read-only architecture/integration review. No production files, nginx, PHP, Cloudflare, Docker, cutover state, rollback state, rsync, or reload were modified. CTS code was not changed.

### 33.1 Phase Coverage

Current CTS can replace parts of existing validation:

- Phase 3A local/fallback HTTP/content checks: mostly replaceable by CTS.
- Phase 3A canonical asset metadata: now represented by `canonical-assets.json`.
- Phase 2C local-first content check: replaceable if the target asset is promoted to canonical assets.
- Phase 2C range check: not yet replaceable until a video asset is promoted and range mode is fully implemented.

Still dependent on legacy/manual scripts:

- Phase 1 mirror verification: manifest diff, re-dry-run, bulk count/bytes, sample SHA256 are not covered by CTS.
- Phase 2B archive-origin direct NAS checks: not covered by CTS minimal implementation.
- Phase 2C VPS/NAS access log verification: CTS currently reports root/NAS log checks as `MANUAL_REQUIRED`.
- Phase 3A cutover/rollback: intentionally outside CTS boundary.

### 33.2 Duplicate Verification Logic

Remaining duplicated patterns:

- `curl -D - -o ...` header capture.
- `grep` header/log checks.
- `sha256sum` body/file checks.
- ad hoc VPS/NAS log parsing scripts.
- manual report wording in phase-specific handoffs/scripts.

Convergence plan:

- Move HTTP/header/body checks into CTS modes.
- Promote reusable assets into `canonical-assets.json`.
- Keep state-changing cutover/rollback scripts outside CTS.
- Replace phase-specific verification scripts with CTS calls plus manual log result ingestion.
- Add direct-origin and manifest/mirror modes only if explicitly approved later.

### 33.3 verify-lib.sh Coverage Gaps

Current covered capabilities:

- JSON field reads through PHP.
- Role checks.
- Report directory creation.
- Header value extraction.
- HTTP status extraction.
- Check JSONL append.
- Overall status resolution.
- Text/JSON report writing.

Missing reusable functions for CTS-2+:

- `cts_curl_capture` wrapper with consistent timeout/error report behavior.
- `cts_assert_equal` / `cts_assert_absent` helpers to reduce repeated inline shell.
- `cts_sha256_file` and `cts_body_sha256`.
- `cts_assert_vps_file_exists` / `cts_assert_vps_file_absent`.
- `cts_assert_content_type`, `cts_assert_content_length`, `cts_assert_x_archive_origin`.
- Range-specific helpers: status 206, `Content-Range`, requested length.
- Manual-check helper for root-only VPS logs and NAS logs.
- Optional report index writer.

### 33.4 Single Verification Framework Assessment

CTS is aligned with Single Verification Framework principles, but not yet complete enough to be the only verifier.

Blockers:

- Only one canonical asset exists.
- No promoted video/range canonical asset.
- Fallback mode depends on external state but has no standard state preflight report beyond local file absent/present.
- Log checks are `MANUAL_REQUIRED` and not integrated back into CTS reports.
- Phase 1 mirror verification and Phase 2B origin-direct verification are outside CTS.

### 33.5 Report Adequacy

Current `report.json` and `report.txt` are adequate for human review and minimal automation:

- versioned report
- timestamp
- mode
- asset id
- filename
- result
- structured checks
- notes

Gaps before CI/Maintenance/Regression use:

- no environment/host metadata
- no URL field
- no CTS script version in report
- no artifacts map beyond implicit files in report dir
- no duration/timing
- no report index
- no explicit manual follow-up schema

### 33.6 canonical-assets.json Extensibility

Current schema is enough for archive media assets but not yet general enough for `thumb`, `res`, `icon`.

Needed fields for broader resource types:

- `resource_class`: `archive_src`, `thumb`, `res_html`, `icon`, etc.
- `url_path` or `prefix` override.
- `content_kind`: `binary`, `html`, `json`, `text`.
- optional `expected_contains` for HTML/text resources.
- optional `body_sha256_required`.
- optional per-resource root paths.

### 33.7 Schema Validation

Schema validation is recommended for CTS-2 before adding many assets.

Design:

- `schemas/canonical-assets.schema.json`
- validate required root fields and asset fields
- validate role/mode names
- validate status enum in reports
- implement validation without external dependencies if `jq` is unavailable, likely through PHP

### 33.8 Suitability For Phase 3B / Phase 4 / Maintenance

Phase 3B:

- Suitable as the verification entrypoint for promoted assets.
- Not sufficient for batch manifests or log completion yet.

Phase 4:

- Suitable after origin-direct and possibly maintenance modes are added.

Maintenance:

- Suitable directionally, but needs report index, environment metadata, and more canonical assets.

### 33.9 CTS-2 Recommended Scope

Required:

- Add shared assertion helpers.
- Add script version into report JSON/text.
- Add URL and artifact paths to reports.
- Add schema validation for `canonical-assets.json`.
- Add at least one video/range canonical asset.
- Implement true range verification.
- Add manual-check representation for log verification with stable IDs.

Recommended:

- Add report index `reports/index.jsonl`.
- Add `origin-direct` mode for NAS archive-origin direct checks.
- Add batch input format referencing canonical asset IDs.
- Add report finalization workflow to merge operator-provided manual PASS/FAIL.

Optional:

- Add CI-friendly `--json-only`.
- Add duration/timing metrics.
- Add HTML report.
- Add maintenance profile presets.

### 33.10 Final Review Answer

CTS is **not yet fully ready** to be the only verification framework, but it is ready to become the central framework that new verification work should integrate into.

Recommendation:

- Start gradual Integration into CTS.
- Do not delete old phase scripts yet.
- New verification logic should be added to CTS first where it fits.
- Phase-specific scripts should only handle state changes or privileged/manual operations.

Architecture blockers:

- No schema validation yet.
- Range mode has no real video asset coverage.
- Log verification remains manual/out-of-band.
- Phase 1 and Phase 2B verification classes are not represented as CTS modes.

## 34. Phase 3B-1 Micro Batch Cutover Preparation

Date: 2026-06-29

Status: **PREPARED — awaiting manual review. No cutover executed.**

### 34.1 Input Manifest

Phase 3B-1 is based on the completed Batch 0001 manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Manifest summary:

- files: 100
- total bytes: 34,514,171
- formats: image-only (`jpg`, `jpeg`, `png`, `webp`, `gif`)
- videos: excluded (`mp4` / `webm` count 0)
- VPS/NAS size verification: PASS
- VPS/NAS SHA256 verification: PASS
- manifest SHA256: `af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83`

### 34.2 Prepared Construction Artifacts

Created:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-cutover-vps.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-rollback-vps.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/OBSERVATION_CHECKLIST.md
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/CTS_VERIFICATION_RUNBOOK.md
projects/zawarudo-board/.ai/milestone_2026-06-29_phase3b_batch0001_prepared.md
```

The cutover and rollback scripts are for manual execution on:

```text
Execution Host: VPS (Production)
Execution user: root via sudo
```

They include:

- explicit execution host metadata
- `set -euo pipefail`
- non-interactive progress `echo`
- root privilege check
- preflight checks
- rollback manifest creation/use
- PASS/ERROR output

### 34.3 Cutover / Rollback Design

Cutover script action:

- reads Batch 0001 manifest
- verifies each source VPS file exists and size matches manifest
- creates quarantine directory:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01
```

- moves each local VPS file into quarantine using `mv`
- writes rollback manifest:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01/rollback-manifest.tsv
```

- verifies original paths are absent and quarantine files exist with expected size

Rollback script action:

- reads the rollback manifest
- verifies each quarantine file exists
- refuses to overwrite if an original path already exists
- moves each file back to its original VPS path
- verifies restored paths exist and quarantine files are absent

No delete operation is used in either script.

### 34.4 Static Validation

Completed static checks:

- `bash -n phase3b-batch01-cutover-vps.sh`: PASS
- `bash -n phase3b-batch01-rollback-vps.sh`: PASS

Command-scope review:

- cutover script contains `mkdir -p` and `mv`
- rollback script contains `mv`
- no `rm`
- no `rsync`
- no `nginx`
- no `reload`
- no `service`
- no `systemctl`
- no `docker`
- no `php`
- no Cloudflare operation

### 34.5 Phase Boundary

Not executed:

- cutover
- rename/move of production archive files
- rollback
- reload
- nginx change
- PHP change
- Cloudflare change
- NAS archive-origin change
- rsync

Next permitted action is manual review of the prepared artifacts. Do not enter Phase 3B-2 / actual cutover until explicitly approved.

## 35. Phase 3B-1 Observation / Post-Cutover Verification

Date: 2026-06-29

Status: **POST-CUTOVER SAMPLE PASS / LOG CHECKS MANUAL_REQUIRED**

Operator reported:

- Batch01 cutover script: PASS
- 100 Batch01 local VPS archive files moved to quarantine
- nginx reload: not executed
- rollback manifest created
- rollback script available

### 35.1 Observation Report

Created:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-observation-report.md
```

### 35.2 Local State Verification

Batch01 manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Result:

```text
total=100 local_absent=100 quarantine_present=100 quarantine_size_mismatch=0
```

Conclusion:

- All 100 original VPS local files are absent.
- All 100 quarantine files are present.
- Quarantine file sizes match the manifest.

### 35.3 Rollback Manifest Verification

Rollback manifest:

```text
/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01/rollback-manifest.tsv
```

Result:

```text
rollback_manifest_readable=YES lines=101 entries=100
```

Conclusion:

- Rollback manifest is readable.
- It contains the expected 100 entries plus header.

### 35.4 HTTP Fallback Sample Verification

Production base URL:

```text
https://majeur.zawarudo.org
```

Sample strategy:

- one representative file per extension from Batch01
- covers `jpg`, `png`, `jpeg`, `gif`, `webp`
- body SHA256 checked against manifest

Results:

| Ordinal | Filename | Type | HTTP | X-Archive-Origin | Content-Type | Content-Length | SHA256 | Result |
| --- | --- | --- | --- | --- | --- | ---: | --- | --- |
| 1 | `1580575318418.jpg` | jpg | 200 | nas | image/jpeg | 181968 | match | PASS |
| 2 | `1580575379790.png` | png | 200 | nas | image/png | 147936 | match | PASS |
| 46 | `1584776389950.jpeg` | jpeg | 200 | nas | image/jpeg | 421611 | match | PASS |
| 52 | `1585079204597.gif` | gif | 200 | nas | image/gif | 590395 | match | PASS |
| 96 | `1657991403239.webp` | webp | 200 | nas | image/webp | 342310 | match | PASS |

Conclusion:

- sampled Batch01 files still return HTTP 200
- `X-Archive-Origin: nas` confirms fallback path
- Content-Type is reasonable for each extension
- Content-Length matches manifest
- body SHA256 matches manifest
- sampled responses are served by `@archive_nas`, not local-first

### 35.5 CTS Status

CTS-1 does not yet support batch manifests, so Batch01 verification used manifest-driven checks with CTS status semantics.

CTS local sanity check was run for existing canonical asset:

```text
bash projects/zawarudo-board/.ai/CTS/verify.sh --mode local --asset phase3a-canonical-jpg
```

Result:

```text
MANUAL_REQUIRED
```

Report:

```text
projects/zawarudo-board/.ai/CTS/reports/20260629-171239-local-phase3a-canonical-jpg/report.txt
```

CTS HTTP/content checks passed; status is `MANUAL_REQUIRED` only because VPS access log is root-only and CTS does not attempt sudo.

### 35.6 Log Verification

VPS logs:

```text
/var/log/nginx/zawarudo.log
/var/log/nginx/zawarudo_error.log
```

Status: **MANUAL_REQUIRED**

Reason:

- files exist but are not readable by the non-root Codex user
- no sudo was attempted

NAS archive-origin logs:

```text
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
```

Status: **MANUAL_REQUIRED**

Reason:

- NAS log path is not present on the current VPS filesystem
- verify on NAS host or through approved read-only access

Manual log checklist:

- VPS access log contains sampled Batch01 URLs
- NAS archive-origin access log contains sampled Batch01 URLs with 200 responses
- NAS archive-origin error log has no relevant new errors
- VPS error log has no relevant fallback/upstream errors

### 35.7 Phase Boundary

Not executed by Codex:

- rollback
- Batch02
- reload
- nginx modification
- rsync
- delete
- Cloudflare modification
- PHP modification

Next step: complete/accept manual log checks and observation window before considering Batch02.

## 36. Phase 3B Batch01 Acceptance Review

Date: 2026-06-29

Status: **ACCEPTED_WITH_MONITORING**

Created:

```text
projects/zawarudo-board/.ai/milestone_2026-06-29_phase3b_batch0001_acceptance.md
```

This was a documentation and evidence review only. No production changes, rollback, reload, rename, rsync, Docker, PHP, Cloudflare, nginx, CTS, or new cutover script work was performed.

### 36.1 Acceptance Criteria Results

| Criterion | Result | Notes |
| --- | --- | --- |
| Manifest Integrity | PASS | rollback manifest exists, 100 entries, manifest checksum recorded, quarantine path recorded |
| Cutover Integrity | PASS | 100 VPS files absent and 100 quarantine files present; no delete workflow; rollback path documented |
| Functional Verification | PASS | sampled `jpg/png/jpeg/gif/webp` returned 200, `X-Archive-Origin: nas`, matching length/type/SHA256 |
| CTS Compatibility | PASS | CTS canonical asset checks pass except root-only log check correctly marked `MANUAL_REQUIRED` |
| Log Verification | MANUAL_REQUIRED | VPS logs root-only; NAS logs require NAS-side/approved read-only access |
| Rollback Readiness | PASS | rollback script and manifest exist; script refuses overwrite and verifies size |
| Observation Window | READY_WITH_CAUTION | functional evidence strong, but manual log checks and final window acceptance are not yet recorded |
| Architecture Review | PASS | stable URLs, local-first file absent, fallback through `@archive_nas`, NAS-origin content returned |

### 36.2 Final Acceptance

Final acceptance: **ACCEPTED_WITH_MONITORING**

Reason:

- Manifest and rollback state are deterministic.
- Cutover state is verified.
- Representative functional fallback verification passed.
- CTS semantics are consistent with Phase verification.
- Rollback readiness is acceptable.

Monitoring / follow-up required before Batch02:

- operator confirms VPS access/error log evidence
- operator confirms NAS archive-origin access/error log evidence
- operator confirms no user-visible failures during the observation window
- rollback path remains intact until monitoring is accepted

### 36.3 Risks

Critical:

- None identified from reviewed evidence.

Major:

- Log verification remains `MANUAL_REQUIRED`.
- CTS-1 cannot directly consume Batch01 manifests yet.

Minor:

- HTTP verification sampled one file per extension rather than all 100 files.
- Observation window acceptance has not been recorded as a final PASS.

Phase boundary: **Do not begin Batch02 without explicit approval after monitoring evidence is accepted.**

## 37. Phase 3B Monitoring Framework

Date: 2026-06-29

Status: **READ-ONLY MONITORING FRAMEWORK ESTABLISHED**

Created:

```text
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
```

Read-only helper scripts:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-error-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-error-log.sh
```

Static validation:

- `bash -n phase3b-monitor-vps-access-log.sh`: PASS
- `bash -n phase3b-monitor-vps-error-log.sh`: PASS
- `bash -n phase3b-monitor-nas-access-log.sh`: PASS
- `bash -n phase3b-monitor-nas-error-log.sh`: PASS

### 37.1 Framework Scope

The monitoring framework covers:

- Batch01 monitoring and final acceptance promotion
- Batch02 gate
- Batch03+ monitoring reuse
- maintenance observation
- future CTS integration
- future storage migration monitoring

No production changes were performed. No rollback, reload, rename, rsync, nginx change, Docker change, PHP change, Cloudflare change, CTS feature change, or Batch02 work was performed.

### 37.2 Monitoring Timeline

Batch observation checkpoints:

- T+0 immediate
- T+1 hour
- T+6 hours
- T+24 hours

The framework defines required checks at each checkpoint, including HTTP fallback, `X-Archive-Origin: nas`, Content-Length, SHA256 where practical, VPS/NAS access logs, VPS/NAS error logs, user-visible issue review, rollback manifest state, and quarantine state.

### 37.3 Acceptance Rule

`ACCEPTED_WITH_MONITORING` may be promoted to `ACCEPTED` only when:

- functional verification is PASS
- rollback readiness is PASS
- T+24h observation checklist is PASS
- VPS access/error log verification is PASS
- NAS access/error log verification is PASS
- no unresolved Critical or Major risk remains

If any required log check remains `MANUAL_REQUIRED`, the batch remains `ACCEPTED_WITH_MONITORING`.

### 37.4 Batch02 Gate

Required before Batch02:

- Batch01 T+24h observation accepted
- VPS access/error log verification PASS for Batch01
- NAS archive-origin access/error log verification PASS for Batch01
- no user-visible Batch01 media failures
- rollback manifest and quarantine state remain intact
- explicit operator approval to plan Batch02
- Batch02 manifest generated read-only and verified for VPS/NAS size and SHA256 before cutover prep

Recommended:

- CTS batch-manifest support or stable CTS-compatible wrapper before scaling
- verify all files for small image-only batches under 100 files
- keep Batch02 size close to Batch01 until at least one full 24h cycle is accepted
- record monitoring evidence in a dedicated Batch02 observation report

Optional:

- response timing summaries
- monitoring report index
- structured JSON output for scripts
- dashboard or daily metrics rollup after multiple batches

Phase boundary remains: **Do not begin Batch02 without explicit approval after monitoring evidence is accepted.**

## 38. Phase 3B Monitoring Framework Review — Request-Aware Model

Date: 2026-06-29

Status: **MONITORING MODEL UPDATED — REQUEST-AWARE CLASSIFICATION**

Reason:

- First real Batch01 observation showed that the previous access-log helper treated every manifest entry absent from logs as failure.
- Observed output shape was `total=100 seen=5 missing=95 FAIL`.
- This was a false failure because most Batch01 assets simply had not been requested by users during the observation window.

Updated:

```text
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh
```

Static validation:

- `bash -n phase3b-monitor-vps-access-log.sh`: PASS
- `bash -n phase3b-monitor-nas-access-log.sh`: PASS

### 38.1 Architecture Decision

Monitoring now separates the batch manifest from the set of assets actually requested during an observation window.

Access-log classification states:

- `REQUESTED_PASS`: request occurred and status was acceptable, normally `200` or `206`
- `NOT_REQUESTED`: no request occurred in the reviewed log/window
- `REQUESTED_FAIL`: request occurred but no acceptable status was observed
- `ERROR`: request occurred but monitoring could not classify it, usually parse ambiguity

`NOT_REQUESTED` is informational and does not fail a batch.

### 38.2 Updated Metrics

Access-log reports now summarize:

- `total_assets`
- `requested_assets`
- `requested_pass`
- `requested_fail`
- `not_requested`
- `error`

The old `seen` / `missing` model is deprecated.

### 38.3 Updated Acceptance Logic

Monitoring validates only requests that actually occurred.

If a request exists:

- verify observed HTTP status
- verify fallback behavior through separate HTTP/header verification or NAS access evidence
- verify log consistency

If no request exists:

- record `NOT_REQUESTED`
- do not count as failure

Batch acceptance should depend on the success rate of requested assets, not the percentage of manifest entries appearing in access logs.

For access-log helpers:

- PASS when `requested_fail=0` and `error=0`
- FAIL when any requested asset is `REQUESTED_FAIL` or `ERROR`

### 38.4 Phase Boundary

No production changes were performed.

Not performed:

- Batch02
- rollback
- reload
- nginx modification
- production modification
- CTS feature modification
- Docker/PHP/Cloudflare modification

## 39. Phase 3B Batch01 T+0 Request-Aware Monitoring

Date: 2026-06-29T19:21:29Z

Status: **MANUAL_REQUIRED**

Report:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-t0-monitoring-report.md
```

Manifest:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Manifest state:

```text
lines=101
entries=100
sha256=af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83
```

Executed read-only scripts:

```text
phase3b-monitor-vps-access-log.sh
phase3b-monitor-vps-error-log.sh
phase3b-monitor-nas-access-log.sh
phase3b-monitor-nas-error-log.sh
```

Results:

- VPS access log: `MANUAL_REQUIRED`, `/var/log/nginx/zawarudo.log` not readable without elevated privileges
- VPS error log: `MANUAL_REQUIRED`, `/var/log/nginx/zawarudo_error.log` not readable without elevated privileges
- NAS access log: `MANUAL_REQUIRED`, `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log` not readable on this host/path
- NAS error log: `MANUAL_REQUIRED`, `/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log` not readable on this host/path

Request-aware metrics:

- `total_assets`: 100
- `requested_assets`: MANUAL_REQUIRED
- `requested_pass`: MANUAL_REQUIRED
- `requested_fail`: MANUAL_REQUIRED
- `not_requested`: MANUAL_REQUIRED
- `error`: MANUAL_REQUIRED

Interpretation:

- This is not a production failure.
- Scripts followed the framework rule by not attempting sudo.
- Request classification requires manual log review in an environment where logs are readable.

Phase boundary:

- Batch02 not started.
- No rollback.
- No reload.
- No production modification.

## 40. Phase 3B Manual Evidence Collection Scripts

Date: 2026-06-29

Status: **SUDO READ-ONLY EVIDENCE COLLECTION PREPARED**

Reason:

- `MANUAL_REQUIRED` must not be the monitoring endpoint.
- When non-sudo monitoring cannot read root-only logs, an operator should run host-specific sudo read-only evidence scripts and paste the output back for acceptance.

Created:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-nas-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/MANUAL_EVIDENCE_COLLECTION.md
```

Updated:

```text
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
```

Static validation:

- `bash -n phase3b-collect-vps-evidence-sudo.sh`: PASS
- `bash -n phase3b-collect-nas-evidence-sudo.sh`: PASS
- safety scan found no write/reload/rollback/destructive command in the evidence scripts

### 40.1 VPS Evidence Script

Execution Host:

```text
VPS (Production)
```

Manual command:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh \
  /home/linne056/codex-test/projects/zawarudo-board/.ai/phase3b-planning-20260629/batch01-manifest.tsv
```

Reads:

```text
/var/log/nginx/zawarudo.log
/var/log/nginx/zawarudo_error.log
```

### 40.2 NAS Evidence Script

Execution Host:

```text
NAS (Debian)
```

Manual command:

```bash
sudo bash phase3b-collect-nas-evidence-sudo.sh /path/to/batch01-manifest.tsv
```

Reads:

```text
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
```

### 40.3 Evidence Semantics

Both scripts output request-aware metrics:

- `total_assets`
- `requested_assets`
- `requested_pass`
- `requested_fail`
- `not_requested`
- `error`

Monitoring can proceed beyond `MANUAL_REQUIRED` after operator-provided evidence shows:

- script result: PASS
- `requested_fail=0`
- `error=0`

`NOT_REQUESTED` remains informational and does not block acceptance.

Phase boundary:

- scripts were not executed with sudo by Codex
- no production changes
- no rollback
- no reload
- Batch02 not started

## 41. Monitoring Evidence Script Review — Archive-Specific Error Filtering

Date: 2026-06-29

Status: **ERROR LOG FILTER CORRECTED**

Issue:

- `phase3b-collect-vps-evidence-sudo.sh` treated unrelated nginx/PHP/FastCGI errors as archive migration failures.
- Real evidence showed access-log request-aware metrics were healthy:
  - `requested_assets=5`
  - `requested_pass=5`
  - `requested_fail=0`
  - `not_requested=95`
  - `error=0`
- The script still failed because it scanned the whole nginx error log for broad terms like `upstream`, `timed out`, or `50x`, catching unrelated PHP application errors such as `/back.php`.

Updated:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-nas-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/MANUAL_EVIDENCE_COLLECTION.md
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
```

### 41.1 New Error Log Rule

Error log evaluation is now archive-specific.

Unrelated PHP/FastCGI/application errors are ignored unless the same log line also contains archive migration context.

Relevant archive context includes:

- `/virtuelles/archive/src/`
- `archive-origin`
- `@archive_nas`
- `proxy_pass`
- `100.64.141.13:8080`
- NAS archive-origin static file paths

Examples ignored without archive context:

- `back.php`
- `php-fpm`
- unrelated FastCGI upstream failures
- unrelated application route errors

If no archive-related error is found, scripts print:

```text
ERROR_LOG: PASS
NO_RELEVANT_ERRORS
```

### 41.2 Validation

Static checks:

- `bash -n phase3b-collect-vps-evidence-sudo.sh`: PASS
- `bash -n phase3b-collect-nas-evidence-sudo.sh`: PASS
- safety scan found no write/reload/rollback/destructive command

Synthetic filter validation:

- unrelated `/back.php` FastCGI/php-fpm error: no match, treated as no relevant archive error
- archive upstream error containing `/virtuelles/archive/src/` and `100.64.141.13:8080`: match, would affect monitoring

Phase boundary:

- no production changes
- no reload
- no rollback
- Batch02 not started

## 42. Phase 3B Packaging Review — Self-Contained Staging Bundle

Date: 2026-06-29

Status: **STAGING PACKAGE SELF-CONTAINED**

Issue:

- Monitoring/evidence scripts required `batch01-manifest.tsv`.
- The engineering source manifest lived under `.ai/phase3b-planning-20260629/`.
- Operational scripts lived under `staging/archive-origin-phase3b-20260629/`.
- Copying the staging bundle to another host would omit the manifest unless copied separately.

Decision:

- Keep the `.ai` manifest as the engineering source record.
- Add a staging copy so the operational bundle is self-contained.
- Update operational scripts and runbooks to use the staging copy by default.

Created:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/batch01-manifest.tsv
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/PACKAGE_README.md
```

Updated:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/phase3b-batch01-cutover-vps.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-vps-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-monitor-nas-access-log.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-vps-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/phase3b-collect-nas-evidence-sudo.sh
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/OBSERVATION_CHECKLIST.md
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/batch01/CTS_VERIFICATION_RUNBOOK.md
projects/zawarudo-board/staging/archive-origin-phase3b-20260629/monitoring/MANUAL_EVIDENCE_COLLECTION.md
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
```

Verification:

```text
.ai manifest sha256:     af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83
staging manifest sha256: af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83
line count: 101 each
```

Static checks:

- `bash -n` passed for cutover, rollback, monitoring, and evidence scripts.
- `rg` found no remaining `.ai/phase3b` manifest dependency inside `staging/archive-origin-phase3b-20260629/`.

Operational default:

- Scripts now resolve the manifest relative to their own bundle location:

```text
../batch01/batch01-manifest.tsv
```

Phase boundary:

- no production changes
- no monitoring execution
- no cutover
- no rollback
- no reload
- Batch02 not started

## 43. Phase 3B Batch01 Manual Evidence Acceptance

Date: 2026-06-29

Status: **BATCH01 ACCEPTED**

Operator reported:

- VPS evidence collection: PASS
- NAS evidence collection: PASS

Evidence review:

- Batch01 manifest integrity: PASS
- Cutover integrity: PASS
- Functional fallback sample verification: PASS
- Rollback readiness: PASS
- VPS monitoring evidence: PASS
- NAS monitoring evidence: PASS
- Archive-specific error log review: PASS by operator-provided evidence

Updated:

```text
projects/zawarudo-board/.ai/milestone_2026-06-29_phase3b_batch0001_acceptance.md
projects/zawarudo-board/.ai/PHASE3B_MONITORING_FRAMEWORK.md
projects/zawarudo-board/.ai/PROJECT_MAP.md
```

Decision:

- Batch01 can be promoted from `ACCEPTED_WITH_MONITORING` to `ACCEPTED`.
- `MANUAL_REQUIRED` is resolved for Batch01.
- Batch02 remains blocked until explicit approval.

Phase boundary:

- no production changes by Codex
- no rollback
- no reload
- Batch02 not started

## 44. Phase 3B Batch02 Planning

Date: 2026-06-30

Status: **PLANNING COMPLETE — READY FOR CUTOVER GATE REVIEW**

Batch02 planning was authorized after Batch01 was confirmed `ACCEPTED`.

Allowed scope:

- candidate selection
- Batch02 manifest creation
- VPS/NAS size and SHA256 verification
- planning documentation

Explicitly not allowed and not performed:

- no cutover script
- no rollback script
- no production modification
- no cutover
- no rollback
- no reload
- no nginx/PHP/Docker/Cloudflare/NAS service changes

Created:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-manifest.tsv
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-planning-report.md
projects/zawarudo-board/.ai/milestone_2026-06-30_phase3b_batch0002_planning.md
```

Batch02 manifest:

```text
sha256=a7b563788bf64faac67345b18ef831f23854829e559416eee7f4cfb0bcc65860
lines=101
entries=100
total_bytes=35,528,881
```

Candidate policy:

- image-only
- no `mp4`
- no `webm`
- each file <= 1 MiB
- Batch01 filenames excluded
- extension distribution mirrors Batch01:
  - `jpg`: 40
  - `png`: 40
  - `jpeg`: 10
  - `gif`: 5
  - `webp`: 5

Verification:

```text
total=100
missing=0
size_mismatch=0
sha_mismatch=0
```

Result:

- VPS/NAS size match: PASS
- VPS/NAS SHA256 match: PASS
- manifest integrity: PASS

Current status:

```text
Batch02 READY FOR CUTOVER GATE REVIEW
Batch02 is not READY FOR CUTOVER
```

Next required action:

- Run a separate Gate Review before any cutover preparation.

Phase boundary remains:

- do not create Batch02 cutover/rollback scripts without explicit approval
- do not execute cutover
- do not modify production

## 45. Phase 3B Batch02 Cutover Package / Observation / Acceptance Review

Date: 2026-06-30

Status: **BATCH02 HOLD — T+24 OBSERVATION WINDOW NOT SATISFIED**

After Batch02 planning, the following package was prepared:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260630/batch02/
```

Package contents:

```text
batch02-manifest.tsv
phase3b-batch02-cutover-vps.sh
phase3b-batch02-rollback-vps.sh
OBSERVATION_CHECKLIST.md
CTS_VERIFICATION_RUNBOOK.md
PACKAGE_README.md
```

Static gate review result:

- manifest checksum matched planning source
- `bash -n` passed for cutover and rollback scripts
- no Batch01 / 20260629 residual references
- no destructive or out-of-scope commands in scripts
- gate decision: GO for manual operator cutover

Batch02 post-cutover observation report:

```text
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-observation-report.md
```

Observed cutover state:

```text
total=100
local_absent=100
quarantine_present=100
quarantine_size_mismatch=0
rollback_lines=101
rollback_entries=100
```

HTTP fallback sample verification:

- sampled `jpg`, `jpeg`, `png`, `gif`, `webp`
- HTTP 200: PASS
- `X-Archive-Origin: nas`: PASS
- Content-Length: PASS
- body bytes: PASS
- body SHA256: PASS

Batch02 monitoring/evidence package was created:

```text
projects/zawarudo-board/staging/archive-origin-phase3b-20260630/monitoring/
```

It was copied from the validated Batch01 monitoring framework and defaults to:

```text
../batch02/batch02-manifest.tsv
```

Static validation:

- `bash -n` passed for all monitoring/evidence scripts
- no Batch01 / 20260629 residual references
- monitoring/evidence scripts were not executed

Acceptance review milestone:

```text
projects/zawarudo-board/.ai/milestone_2026-06-30_phase3b_batch0002_acceptance_review.md
```

Initial acceptance review decision:

```text
HOLD — NOT ACCEPTED
```

Reason:

- Batch02 functional fallback evidence is PASS.
- Batch02 cutover state and rollback manifest evidence are PASS.
- However, required VPS/NAS access/error log evidence is not recorded.
- Request-aware metrics are not recorded.
- T+24h observation acceptance is not recorded.
- Under the Phase 3B Monitoring Framework, missing log evidence is not an acceptance endpoint.

Operator later provided Batch02 manual evidence:

```text
VPS evidence: PASS
NAS evidence: PASS
requested_fail=0
error=0
ERROR_LOG PASS
NO_RELEVANT_ERRORS
```

Interim acceptance review decision after operator evidence:

```text
ACCEPTED
```

Updated:

```text
projects/zawarudo-board/.ai/milestone_2026-06-30_phase3b_batch0002_acceptance_review.md
projects/zawarudo-board/.ai/phase3b-planning-20260629/batch02-observation-report.md
projects/zawarudo-board/.ai/PROJECT_MAP.md
```

Timeline-aware re-review:

```text
2026-06-30 18:15:25 UTC
```

This review reconstructed the Batch02 operator timeline from the current conversation rather than using milestone/report dates as proof of T+24.

Known sequence:

- static package gate returned GO
- operator manually executed `phase3b-batch02-cutover-vps.sh`
- Batch02 observation ran after operator cutover
- operator later reported VPS/NAS evidence PASS
- timeline-aware acceptance review reran at `2026-06-30 18:15:25 UTC`

Earliest possible cutover bound from local artifacts:

```text
2026-06-30 16:52:51 UTC
```

This is only the package script mtime, not the true operator cutover timestamp. Actual cutover was later than this bound.

Elapsed time using that earliest possible bound:

```text
1h 22m 34s
```

Remaining time before T+24 can possibly be satisfied:

```text
at least 22h 37m 26s
```

Updated timeline-aware acceptance review decision:

```text
HOLD — NOT ACCEPTED
```

Current Batch02 status:

```text
ACCEPTED_WITH_MONITORING_CANDIDATE
```

Reason:

- Batch02 functional fallback evidence is PASS.
- Batch02 cutover state and rollback manifest evidence are PASS.
- Operator-provided VPS evidence is PASS.
- Operator-provided NAS evidence is PASS.
- Request-aware metrics report `requested_fail=0` and `error=0`.
- Error-log review reports `ERROR_LOG PASS` and `NO_RELEVANT_ERRORS`.

Batch02 cannot yet be promoted to:

```text
ACCEPTED
```

Reason:

- Operator-provided VPS evidence is PASS.
- Operator-provided NAS evidence is PASS.
- Request-aware metrics report `requested_fail=0` and `error=0`.
- Error-log review reports `ERROR_LOG PASS` and `NO_RELEVANT_ERRORS`.
- But T+24 observation has not elapsed from operator cutover.

Phase boundary:

- Batch03 not started
- no monitoring executed by Codex during the acceptance review
- no rollback
- no reload
- no production modification by the acceptance review

## 46. Phase 3B Batch02 Session Close — 2026-06-30

Status: **BATCH02 HOLD — SESSION CLOSED AT T+24 OBSERVATION ACCEPTANCE GATE**

Session close timestamp:

```text
2026-06-30 18:42:03 UTC
```

Today completed:

- Batch02 Planning completed with 100 image-only candidates.
- Batch02 manifest created and VPS/NAS size plus SHA256 verification passed.
- Batch02 planning report and planning milestone created.
- Batch02 cutover package created under `staging/archive-origin-phase3b-20260630/batch02/`.
- Batch02 package static gate passed: `bash -n` PASS, no destructive commands, no `rsync`, no nginx reload, no PHP/Docker/Cloudflare changes, and no Batch01 residual references.
- Operator manually executed the Batch02 cutover package after GO.
- Batch02 post-cutover observation recorded local absence, quarantine presence, rollback manifest consistency, HTTP 200 fallback, `X-Archive-Origin: nas`, Content-Length, and SHA256 PASS across sampled `jpg`, `jpeg`, `png`, `gif`, and `webp`.
- Batch02 monitoring/evidence package created under `staging/archive-origin-phase3b-20260630/monitoring/`.
- Monitoring/evidence package defaults updated to `../batch02/batch02-manifest.tsv`.
- Monitoring/evidence package static validation passed; Codex did not execute monitoring.
- Operator provided VPS/NAS manual evidence PASS:

```text
VPS evidence: PASS
NAS evidence: PASS
requested_fail=0
error=0
ERROR_LOG PASS
NO_RELEVANT_ERRORS
```

Timeline-aware acceptance review:

- Review time: `2026-06-30 18:15:25 UTC`.
- Review reconstructed the operator timeline from this session instead of using only document creation times.
- Earliest possible cutover bound from local artifacts: `2026-06-30 16:52:51 UTC`.
- Elapsed time from that earliest possible bound: `1h 22m 34s`.
- Remaining time before T+24 could possibly be satisfied at review time: at least `22h 37m 26s`.
- Actual remaining time may be longer because the true operator cutover happened after package availability and static gate GO.

Historical Batch02 stop point at this section's original close:

```text
Current Phase: Phase 3B Batch02
Current Gate: T+24 Observation Acceptance Gate
Current Status: ACCEPTED_WITH_MONITORING_CANDIDATE
Decision: HOLD — NOT ACCEPTED
```

Reason:

- Functional fallback evidence is PASS.
- Operator-provided VPS evidence is PASS.
- Operator-provided NAS evidence is PASS.
- Request-aware metrics report `requested_fail=0` and `error=0`.
- Archive-related error-log review reports PASS.
- T+24 observation window has not elapsed from the actual operator cutover timeline.

Artifact completeness:

- Batch02 planning artifacts: present.
- Batch02 staging cutover package: present.
- Batch02 observation report: present.
- Batch02 monitoring/evidence package: present.
- Batch02 acceptance review milestone: present.
- Batch02 session close milestone: present.
- Batch03 artifacts: none found.

No missing Batch02 engineering artifact is known for the current gate.

Tomorrow's only task:

```text
After T+24 has elapsed from the actual Batch02 operator cutover timestamp, rerun Batch02 Acceptance Review using existing observation and operator VPS/NAS evidence. If all criteria still hold and no new archive-related errors are found, promote Batch02 from ACCEPTED_WITH_MONITORING_CANDIDATE to ACCEPTED.
```

Do not start Batch03 before Batch02 is accepted.

Current global stop point as of the latest Phase 3C-1A session close:

```text
Current Phase: Phase 3C-1A
Current Gate: Real Sync Execution Approval
Current Status: READY_FOR_EXECUTION_APPROVAL
Next Required Action: Real Sync Execution Approval Review
```

## 47. Phase 3C-1 Volume Dependency Test — Execution, Acceptance, and Documentation Session Close (2026-07-01)

This section records the full Phase 3C-1 chain through execution acceptance and the documentation session close. It supersedes nothing above; it continues the record. No Freeze was started, and no rollback / Phase 3C-2 / cleanup / Batch03 / production configuration change was performed during this documentation work.

### 47.1 What Phase 3C-1 is

Phase 3C-1 is the Volume Dependency Test. Its engineering question:

```text
Can production serve archive/src media through the existing NAS fallback path when the VPS local archive/src symlink is temporarily unavailable?
```

It is a serving dependency test, not a space reclamation action. Batch01/Batch02 quarantine cleanup, Batch03, and Linode Volume retirement are explicitly out of scope.

### 47.2 Execution approval

- Gate: `GATE-P3C1-EXEC-APPROVAL-20260701`, reviewer decision `GO`, scope `Phase 3C-1 Volume Dependency Test only`.
- Production Configuration ID: `CFG-P3C1-20260701-001`.
- Pre-execution Configuration Fingerprint: `CFGFP-P3C1-20260701-001 / 53cde05cbe01816e50b955a80216377d848f3e05624182c52b6d939f40133d91`.
- Cloudflare rule revision/export: `MANUAL_REQUIRED`, recorded as an accepted fingerprint caveat (visible for Freeze / post-implementation review), not a blocker for ACCEPTED_FOR_FREEZE.

### 47.3 Execution

- Start: `2026-07-01 19:37:51 UTC`, operator-reported.
- Method: operator-performed temporary symlink rename.

  ```text
  sudo mv -T /srv/majeur/virtuelles/archive/src \
    /srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
  ```

- Observed after execution: `/srv/majeur/virtuelles/archive/src` present as an empty directory (`nobody:nogroup drwxr-xr-x`, auto-recreated), while the disabled symlink was preserved and still resolved to `/mnt/debian3/virtuelles/archive/src`.

### 47.4 Rollback plan revision (P3C1-ROLLBACK-v2)

The auto-recreated empty directory made the original single-step rollback ambiguous. Failure criterion `rollback path becomes ambiguous` was TRIGGERED and then addressed by adopting `P3C1-ROLLBACK-v2` (also recorded near the top of this handoff):

1. If `src` does not exist, rename the disabled symlink back to `src`.
2. If `src` is an empty directory, first rename it to `src.empty-dir-phase3c-rollback-evidence-{timestamp}`, then rename the disabled symlink back to `src`.
3. If `src` is a non-empty directory, symlink, regular file, or other type, HOLD. Do not overwrite, delete, or merge.

Rollback remains available and has NOT been used.

### 47.5 Verification result (PASS)

After `P3C1-ROLLBACK-v2` adoption, functional verification passed:

```text
HTTP image samples (Batch01/Batch02 jpg/jpeg/png/gif/webp, non-Batch old, recent): 200
mp4 / webm direct: 200
missing object: 404
Range mp4/webm: 206, valid Content-Range
cache-busting fallback: X-Archive-Origin: nas, CF-Cache-Status: MISS
SHA256 (known samples): match
Content-Length (known samples): match
latency / repeated request (10x per class): bad=0, fail=0, no repeated timeout, no repeated 5xx
NAS archive-origin access/error log: PASS
VPS access/error log: PASS (operator-provided revised read-only sudo evidence, RESULT: PASS)
```

- Reviewer decision: `GO` at `2026-07-01 20:25:29 UTC`; resulting state: `ACCEPTED_FOR_FREEZE`.
- Accepted Evidence Package version: `P3C1-EVIDENCE-v1.0-20260701`.
- Evidence Package immutable from `EXECUTION_ACCEPTANCE_FOR_FREEZE`; corrections via addenda only.

Status naming convention: keep Decision and State as separate fields — `Decision = GO | HOLD | ROLLBACK`, `State = ACCEPTED_FOR_FREEZE | ...`. Do not merge them into a single token such as `GO_ACCEPTED_FOR_FREEZE`; the combined display form `GO — ACCEPTED_FOR_FREEZE` is acceptable. The immutable Evidence Package's `Result: GO_ACCEPTED_FOR_FREEZE` predates this convention and is not rewritten; read it as Decision `GO` plus State `ACCEPTED_FOR_FREEZE`.

### 47.6 Current production state (still in test topology)

The Phase 3C-1 test topology is still live and has NOT been rolled back:

```text
Client
   │
Cloudflare
   │
VPS nginx
   │
try_files miss
   │
@archive_nas
   │
NAS archive-origin   (Tailscale 100.64.141.13:8080)
```

Local path state:

```text
/srv/majeur/virtuelles/archive/src
    empty directory (nobody:nogroup, drwxr-xr-x)

/srv/majeur/virtuelles/archive/src.disabled-phase3c-test-20260701T193751Z
    symlink -> /mnt/debian3/virtuelles/archive/src (preserved for rollback)
```

```text
Local archive/src symlink
Status: Disabled (Phase 3C-1 Test)
```

Effect: `/virtuelles/archive/src/*` is currently served through the NAS archive-origin fallback (Tailscale `100.64.141.13:8080`), not the VPS local Linode Volume path. This is the intended test state.

### 47.7 Freeze intentionally NOT started

Per operator instruction during this documentation session, entry into the Phase 3C-1 Freeze / Observation Window is being held until the operator formally approves it in a later session.

- Evidence Package `§13 Freeze Observation Log`: `NOT_STARTED`.
- Evidence Package `§14 Freeze Final Review`: `NOT_STARTED`.

### 47.8 Documentation session artifacts (2026-07-01)

- `.ai/milestone_2026-07-01_phase3c1_session_close.md`
- `.ai/EXECUTIVE_PROGRESS_BRIEF_20260701.md`
- This handoff section.
- `.ai/PROJECT_MAP.md` index update.
- `.ai/SESSION_LOG.md` entry.

### 47.9 Next session task

Do not start Freeze automatically. When the operator formally approves Freeze:

1. Re-confirm the fingerprint still matches `CFGFP-P3C1-20260701-001`; if changed, Freeze is invalid.
2. Run the 24h Freeze with read-only checks only; rollback only on failure criteria.
3. Record observations as Evidence Package addenda; do not rewrite accepted execution evidence.
4. After 24h, perform Freeze Final Review.

Do not proceed to Phase 3C-2 cleanup, Space Reclamation, Batch03, Linode Volume retirement, or ADVS Approved promotion without separate explicit approval.

## 48. Phase 3C-1A Writer Path / New Archive Output Sync — Session Close (2026-07-02)

This section records the Phase 3C-1A session close. No real rsync was executed, no cron/systemd timer was created, no production/PHP/nginx/Docker/Cloudflare/NAS configuration was modified, no rollback or cleanup was performed, Freeze was not started, Phase 3C-2 was not started, and Batch03 was not started.

### 48.1 Current Phase / Gate / Status

```text
Current Phase: Phase 3C-1A
Current Gate: Real Sync Execution Approval
Current Status: READY_FOR_EXECUTION_APPROVAL
Next Required Action: Real Sync Execution Approval Review
```

Gate chain:

```text
Phase 3C-1A Design/Artifact Gate: PASS
P3C1A Dry Run Evidence: PASS
Real Sync Gate Review: PASS
Real Sync Execution Approval: READY — NOT YET APPROVED
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
```

### 48.2 Problem discovery

Phase 3C-1 Freeze Entry Review found `/srv/majeur/virtuelles/archive/src` was no longer empty. It contained 67 regular files totaling `80168019` bytes with mtimes clustered around `2026-07-01 23:49:51Z` to `23:49:52Z`.

Sample behavior showed this was not a NAS fallback failure:

```text
sample: 1724326897531.png
public URL: 200
X-Archive-Origin: absent
NAS source: missing
classification: local hit
```

### 48.3 Root cause summary

The production archive writer / archive generation path still writes new archive output to:

```text
/srv/majeur/virtuelles/archive/src/
```

The Phase 3C-1 Freeze precondition was incomplete because it only proved old archive media could be served through NAS fallback after disabling the local symlink. It did not account for new archive media generated after the symlink was disabled.

### 48.4 Strategy summary

Phase 3C-1A selected a new archive output sync rule:

```text
P3C1A-SYNC-v1
```

This was chosen over changing the PHP writer path or starting cleanup. The rule remains manual and gated:

```text
Manifest
NAS pre-sync missing/mismatch report
Dry-run
Dry-run review
Real Sync Gate Review
Real Sync Execution Approval
Real Sync Execution
Post-sync verification
Fingerprint / rollback-boundary addenda
Freeze re-entry review
```

### 48.5 Dry-run evidence summary

Source manifest:

```text
files: 67
total bytes: 80168019
owner/group: nobody:nogroup
mtime window: 2026-07-01 23:49:51Z to 2026-07-01 23:49:52Z
```

NAS pre-sync report:

```text
missing: 67
mismatch: 0
type conflict: 0
copy candidates: 67
```

Refined dry-run:

```text
command refinement: --omit-dir-times
exit code: 0
file candidates: 67
directory metadata items: 0
delete items: 0
src/src nesting: 0
```

### 48.6 Reviewed command

Real Sync Gate Review passed for this command shape:

```bash
rsync -a \
  --omit-dir-times \
  --numeric-ids \
  --ignore-existing \
  --itemize-changes \
  --out-format='%i\t%n\t%l' \
  -e 'ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -i ~/.ssh/konomi_sftp -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4' \
  /srv/majeur/virtuelles/archive/src/ \
  linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

Review result:

```text
Real Sync Gate Review: PASS
Meaning: GO FOR EXECUTION APPROVAL
Real Sync Execution Approval: READY — NOT YET APPROVED
```

This review does not authorize execution.

### 48.7 Execution-time checklist

Before any real sync execution approval can be accepted:

```text
[ ] Source manifest SHA256 unchanged.
[ ] NAS pre-sync report unchanged.
[ ] Dry-run evidence unchanged.
[ ] Source file count still = 67.
[ ] Source total bytes still = 80168019.
[ ] NAS mismatch still = 0.
[ ] NAS type conflict still = 0.
[ ] Operator confirms no new archive generation since dry-run.
```

If any checklist item fails, HOLD and restart:

```text
Manifest
NAS pre-sync missing/mismatch report
Dry-run
Real Sync Gate Review
Real Sync Execution Approval
```

### 48.8 Documents and evidence

Session close milestone:

```text
.ai/milestone_2026-07-02_phase3c1a_session_close.md
```

Progress brief:

```text
.ai/PHASE3C1A_PROGRESS_BRIEF_20260702.md
```

Primary Phase 3C-1A artifacts:

```text
.ai/PHASE3C1A_WRITER_PATH_SYNC_STRATEGY.md
.ai/phase3c1a-sync-20260702/P3C1A-SYNC-v1_RUNBOOK.md
.ai/phase3c1a-sync-20260702/dry-run-evidence.md
.ai/phase3c1a-sync-20260702/real-sync-execution-approval-gate.md
.ai/phase3c1a-sync-20260702/local-new-archive-files-source-manifest.tsv
.ai/phase3c1a-sync-20260702/nas-pre-sync-missing-report.tsv
.ai/phase3c1a-sync-20260702/rsync-dry-run-omit-dir-times-output.raw.txt
```

### 48.9 Safe resume point

Resume at:

```text
.ai/phase3c1a-sync-20260702/real-sync-execution-approval-gate.md
```

Next required action:

```text
Real Sync Execution Approval Review
```

Do not start real sync, Freeze, Phase 3C-2, Batch03, cleanup, rollback, cron/systemd timer creation, or production/PHP/nginx/Docker/Cloudflare/NAS configuration changes without separate explicit approval.

## 49. Phase 3C-1A Execution Engineering Planning + Kickoff Review Instruction (2026-07-02)

Planning/documentation-only session series. No rsync executed; no cron/systemd
timer created; no production/PHP/nginx/Docker/Cloudflare/NAS change, rollback,
cleanup, Freeze, Phase 3C-2, or Batch03 work performed. All state checks were
read-only.

### 49.1 Resume Review

Re-established engineering state from handoff documents. Read-only freshness
verification: local source still 67 files / 80168019 bytes / mtime window
unchanged; NAS destination reachable; all 67 manifest filenames still MISSING
on NAS; evidence files internally consistent. Status confirmed
`READY_FOR_EXECUTION_APPROVAL`; no new blocker; no production state change
affecting the gate. Produced
`phase3c1a-sync-20260702/real-sync-execution-approval-review-plan.md`
(review scope/checklist/boundary/evidence/execution-time checks/failure
criteria/exit criteria/GO-HOLD-NO-GO), and recorded the five evidence baseline
SHA256 values (previously required "unchanged" but never recorded).

### 49.2 Execution Engineering Planning

Produced the execution governance layer in `phase3c1a-sync-20260702/`:

```text
EXECUTION_ENGINEERING_PLAN.md            master plan, sections A–I
approval-validity-policy.md              P3C1A-APPROVAL-VALIDITY-v1
execution-time-checklist.md              P3C1A-EXEC-CHECKLIST-v1 (6 stages,
                                         responsibility-separated)
real-sync-execution-package.md           P3C1A-EXEC-PACKAGE-v1 (entry document)
approved-real-sync-command.txt           immutable command reference, SHA256
  7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d
real-sync-execution-record.template.md   execution evidence template (chain gap 1)
freeze-reentry-review.template.md        freeze re-entry template (chain gap 2)
```

Failure Matrix F1–F9 defined with Stop Point / Evidence / Restart Point per
scenario (never bare HOLD). Evidence chain audited and closed end-to-end:
pre-execution → approval → execution → post verification → fingerprint →
rollback boundary → freeze re-entry. Reviewed artifacts (gate, runbook,
dry-run evidence) intentionally NOT modified. Engineering readiness 90/100
(engineering side 100%; remaining 10 = operator-only items by design).

### 49.3 Approval Validity rev 1.1 (reviewer feedback)

`approval-validity-policy.md` revised to 1.1, adding:

- §7 Execution Window Validity: dual clocks (Clock A = baseline check age,
  Clock B = approval age); W1 same-session; W2 mandatory baseline re-check
  past 6h even if files unchanged; W3 hard expiry at 24h ("approved
  yesterday, executed today" categorically forbidden); W4 window bounds
  execution start only.
- §8 Approval Consumption state machine: UNUSED → CONSUMED (at command
  invocation, outcome-independent) → ARCHIVED (after evidence filed+hashed);
  terminal side-states EXPIRED / VOID / WITHDRAWN; no return to UNUSED.

Checklist gained A4/A5 and X0; execution record template gained Window
Verification and State Transition blocks; package and master plan updated.

### 49.4 Next session instruction

Operator's draft next-session instruction was reviewed; 7 supplements adopted
(terminology fix: no approval exists yet, so the session runs Stage 1 E1–E8
as a fresh Clock A anchor; cross-session approval boundary made explicit;
checklist item IDs bound; missing baseline items added; governance docs added
to reading list; review record file required; HOLD/NO-GO exits specified).
Adopted instruction stored at:

```text
.ai/phase3c1a-sync-20260702/NEXT_SESSION_INSTRUCTION_execution-kickoff-review.md
```

### 49.5 Current state

```text
Current Phase: Phase 3C-1A
Current Gate: Real Sync Execution Approval
Current Status: READY_FOR_EXECUTION_APPROVAL
Real Sync Execution: NOT_STARTED
Freeze Re-entry: HOLD
Next Required Action: Execution Kickoff Review (per stored instruction)
Entry document: .ai/phase3c1a-sync-20260702/real-sync-execution-package.md
```

Safe resume point:

```text
.ai/phase3c1a-sync-20260702/NEXT_SESSION_INSTRUCTION_execution-kickoff-review.md
```

Do not start real sync, Freeze, Phase 3C-2, Batch03, cleanup, rollback,
cron/systemd timer creation, or production/PHP/nginx/Docker/Cloudflare/NAS
configuration changes without separate explicit approval.
