# Milestone — Phase 1 Completion Report

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS mirror-first migration
**Phase:** Phase 1 — First full migration (VPS push → NAS SSD) + verification
**Date:** 2026-06-28
**Status:** ✅ COMPLETE — ALL VERIFICATION PASSED

---

## 1. 摘要

`virtuelles` board 的 archive 原始靜態媒體（`archive/src`）已首次完整複製到 NAS SSD origin 路徑，並通過全套一致性驗證。production serving 尚未切換，VPS 仍保留完整副本，此為 mirror-first 架構的第一個可驗證里程碑。

- 方向：**VPS push → NAS SSD**
- 來源：`/mnt/debian3/virtuelles/archive/src/`
- 目的：`linne056@100.64.141.13:/srv/ssd-public/zawarudo/virtuelles/archive/src/`

## 2. 同步數據

| 指標 | 數值 |
|---|---|
| 同步時間 | 約 **85 分鐘**（2026-06-28 01:51:50Z → 03:16:49Z） |
| 平均速度 | 約 **8.4 MB/s** |
| 檔案數 | **58,593** 檔（created 58,593，deleted 0） |
| 容量 | **42,822,331,067 bytes（約 42.82 GB）** |
| rsync exit code | **0** |
| 傳輸方式 | rsync `-a --numeric-ids --partial --partial-dir=.rsync-partial --delay-updates --timeout=60 --mkpath`，SSH 金鑰 `~/.ssh/konomi_sftp`（Tailscale） |
| log error/warning | 無 |

## 3. 驗證流程

依工程 handoff 第 15 節「Migration 驗證方案」逐項執行：

1. **file count** — 兩端 `find -maxdepth 1 -type f` 計數比對。
2. **total logical bytes** — 兩端 `%s`（logical bytes，非 `du`）加總比對。
3. **mtime manifest** — 兩端產生 `name + size + mtime(整數秒)` 排序清單後 `diff`。
4. **re-dry-run 權威複驗** — 再跑一次 `rsync --dry-run`，殘餘待傳檔須為 0（等同 rsync 自身逐檔複核）。
5. **sample SHA256** — 排序後每 100 檔抽 1（n=585），兩端計算 SHA256 後比對。
6. **差集偵測** — `comm` 比對 NAS-only / VPS-only。

## 4. 驗證結果 — 全部 PASS

| 驗證項 | 結果 | 判定 |
|---|---|---|
| count VPS = NAS | 58593 = 58593 | ✅ PASS |
| logical bytes VPS = NAS | 42822331067 = 42822331067 | ✅ PASS |
| manifest diff（name+size+mtime秒） | 空 | ✅ PASS |
| re-dry-run 殘餘待傳 | 0 | ✅ PASS |
| sample SHA256（n=585） | mismatch = 0 | ✅ PASS |
| NAS-only 檔 | 0 | ✅ |
| VPS-only 檔（NAS 缺檔） | 0 | ✅ PASS |

**總裁決：PASS**（7 項標準全數符合）

NAS 同步後：`/srv/ssd-public` 234G 總 / 117G used / **106G 可用** / 53%；`.rsync-partial` 殘留 0。

## 5. 目前狀態

- ⚠️ **nginx 尚未切換** — production serving 仍走 `root /srv/majeur` + symlink，未新增 `/virtuelles/archive/src/` location，未改/裝/reload nginx。
- ✅ **VPS 仍保留完整副本** — `/mnt/debian3/virtuelles/archive/src/` 原封不動（全程無 `--delete`、無 `--remove-source-files`、無刪檔）。NAS 為新增的第二份副本，VPS 仍為 source of truth。
- ✅ PHP、production serving、`demande`、`random`、MariaDB 均未更動。

## 6. 下一階段目標

**Phase 2 — nginx staging（local-first + NAS origin fallback）**

目標：在**非 production、隔離環境**驗證

```
/virtuelles/archive/src/{file}
  -> 先試 VPS 本地檔
  -> 本地缺檔時 fallback / proxy 到 NAS origin
```

Phase 2 前置（尚未開始）：

- NAS 安裝並設定 nginx 作為 archive origin（目前 NAS 僅有 `/etc/nginx` 目錄、無 binary）。
- VPS 端 `location ^~ /virtuelles/archive/src/` 之 staging 雛型（隔離 host / VPN-only，不碰 production）。
- 測試 200 / 206 / 404、Range/seek（mp4/webm）、NAS 離線行為、cache HIT/MISS。

> Phase 2 尚未獲授權開始；本里程碑僅標記 Phase 1 完成。

## 7. 參考

- Migration Journal：`~/codex-test/tmp/zawarudo-migration/journal/run-20260628T015136Z.md`
- 驗證工作區（manifest / sample hash / rsync log）：`~/codex-test/tmp/zawarudo-migration/`
- 工程 handoff：`projects/zawarudo-board/.ai/handoff_2026-06-27_archive_src_nas_mirror_plan.md`（第 15、16 節）
