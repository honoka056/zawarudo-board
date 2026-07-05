# Archive Migration Master Plan

Date: 2026-06-16

Author: Claude Code (claude-sonnet-4-6)

Governance status: This document was created following the mandatory Project Governance Policy. All referenced evidence is sourced from the existing handoff package. No production code, nginx configuration, archive PHP, symlinks, or media files were modified.

Related documents:

- `STORAGE_MIGRATION_AUDIT.md`
- `ARCHIVE_NAS_MIGRATION_ASSESSMENT.md`
- `ARCHIVE_RSYNC_MIRROR_PLAN.md`
- `NAS_INFRASTRUCTURE_ASSESSMENT.md`
- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`
- `ARCHIVE_STORAGE_ARCHITECTURE_REVIEW.md`

---

## 1. 現況摘要

### 儲存目標

| 項目 | 數值 |
|---|---|
| 對象路徑 | `/mnt/debian3/virtuelles/archive/src/` |
| 公開路徑 | `/srv/majeur/virtuelles/archive/src -> /mnt/debian3/virtuelles/archive/src` |
| 邏輯大小 | `39.824 GiB` / `42,760,238,655` bytes |
| 檔案數 | `58,545` |
| 平均檔案大小 | 約 `713 KiB` |
| 最大單檔 | 約 `10 MiB` |
| 近 30 日新增 | `484` 檔，`0.739 GiB` |
| 近 90 日新增 | `1,373` 檔，`1.341 GiB` |
| 最後觀察 mtime | `2026-06-08 22:59:52 UTC` |

### VPS 整體儲存狀況

| 裝置 | 掛載點 | 大小 | 已用 | 可用 | 使用率 |
|---|---|---|---|---|---|
| `/dev/sda` | `/` | `25G` | `20G` | `3.8G` | `84%` |
| `/dev/sdc` | `/mnt/debian3` | `79G` | `62G` | `13G` | `83%` |

`/mnt/debian3` 內容明細：

- `/mnt/debian3/virtuelles/src`：`18G`（live media）
- `/mnt/debian3/virtuelles/archive/src`：`40G`（archive 原始媒體，本計畫對象）
- `/mnt/debian3/konomi/69/src`：`3.9G`

### VPS root FS 上的 archive 相關資料

| 路徑 | 大小 | 性質 |
|---|---|---|
| `/srv/majeur/virtuelles/archive/res` | `1.2G` | 封存 HTML/JSON（root FS） |
| `/srv/majeur/virtuelles/archive/thumb` | `1.1G` | 縮圖（root FS） |
| `/srv/majeur/virtuelles/archive/src` | symlink | → `/mnt/debian3/virtuelles/archive/src` |

### 現有月費用

| 項目 | 估計費用/月 |
|---|---|
| Akamai/Linode Block Storage（79G 整塊） | 約 `$7.90–$8.00` |

---

## 2. 現有架構圖

```
Internet
  │
  ▼
Cloudflare (CDN)
  │
  ▼
VPS (Linode)  /dev/sda  root=/  25G
  │
  ├─ nginx (root: /srv/majeur)
  │    └─ /virtuelles/archive/src/  ←── 實際由 symlink 服務
  │
  ├─ /srv/majeur/virtuelles/archive/
  │    ├─ res/        (1.2G, root FS) ← archived HTML/JSON
  │    ├─ thumb/      (1.1G, root FS) ← archived thumbnails
  │    └─ src/  ────────────────────────────────────────────┐
  │                                                          │
  └─ /mnt/debian3/  (Linode Block Storage, /dev/sdc, 79G)  │
       └─ virtuelles/                                        │
            ├─ src/            (18G, live media)             │
            └─ archive/src/   (40G, archive 媒體) ◄──────────┘
                                   symlink target
```

---

## 3. Archive 運作流程

### 封存觸發

Archive 由三條路徑觸發：

1. `/srv/majeur/inc/functions.php:1915` — 版面超出上限，自動封存溢出串
2. `/srv/majeur/inc/functions.php:1942` — 早期 404 串自動封存
3. `/srv/majeur/inc/mod/pages.php:3880` — 管理員手動封存

### `Archive::archiveThread()` 流程

```
1. 讀取 live thread HTML：{board}/res/{thread}.html
2. 字串替換 src="/{board}/..." → src="/{board}/archive/..."
3. 字串替換 href="/{board}/..." → href="/{board}/archive/..."
4. 移除表單/投稿控件
5. 寫入 archive/res/{thread}.html
6. 複製原始媒體：src/{file} → archive/src/{file}
7. 複製縮圖：thumb/{file} → archive/thumb/{file}
8. 複製 JSON（含 res/ 路徑替換）
9. 寫入 DB archive_{board} 資料表
10. 重建 archive/index.html
```

### Live 頁面的 MP4/WebM 連結生成

`templates/post/image.html` 產生：

```
href="/player.php?v={config.uri_img}{post.file}&t=..."
```

`player.php` 直接將 `$_GET['v']` 輸出為 `<video src="{v}">`，本身不知道 live/archive 脈絡。

---

## 4. 已知問題與 Blocker

### Blocker 1：Archive video player 路徑錯誤（高優先）

| 項目 | 數值 |
|---|---|
| archive HTML 總數 | `825` 個 |
| 含 `player.php?v=/virtuelles/src/` | `197` 個（約 24%） |
| 含 `player.php?v=/virtuelles/archive/src/` | `0` 個 |

**根本原因：**
`Archive::archiveThread()` 的字串替換只處理 `src="/board/..."` 與 `href="/board/..."` 前綴。`player.php?v=` 的媒體路徑藏在 query parameter 內，不符合現有正規式，因此未被替換。

**影響：**
若 `/mnt/debian3/virtuelles/src/`（live media）被移除或重定向，197 個封存串的影片播放功能將損壞，即使 archive/src 下的對應檔案存在。

**最小修復方向（僅供未來實施，本計畫不修改 production）：**
在 `Archive::archiveThread()` 現有替換後加入：

```php
$thread_file_content = str_replace(
    'player.php?v=/virtuelles/src/',
    'player.php?v=/virtuelles/archive/src/',
    $thread_file_content
);
```

此修復只影響未來新封存的串；現有 197 個 HTML 需另行 batch 修復。

**此問題是 Phase 3 以後所有媒體路徑變更的硬性前提。**

### Blocker 2：`/mnt/debian3/virtuelles/src` live media 高度耦合

Live media（`18G`）由應用程式直接寫入並由 nginx 服務，遷移前需完整重設計上傳、刪除、生成 URL 流程。本計畫不處理 live media；本計畫僅針對 archive/src。

### Blocker 3：生產流量數據缺失

目前沒有 `/virtuelles/archive/src/` 實際請求數與位元組數的量測值。在選擇公開服務 origin 前，此數據為必要前提。

### Blocker 4：home NAS 網路條件未確認

以下 home NAS 條件尚未記錄：

- 上行頻寬（sustained throughput）
- ISP 限制與月流量上限
- 靜態 IP / DDNS / VPN tunnel 方案
- UPS / 電源可靠性
- NAS 可用容量（目前sandbox 可見 `/mnt/nas-hdd2t`、`/mnt/sas4tb`、`/mnt/hgst4t`，但與本專案的對應關係未確認）

---

## 5. 各方案比較

| 方案 | 技術可行性 | 風險 | Rollback 複雜度 | 月費用影響 | 運營負擔 |
|---|---|---|---|---|---|
| NAS rsync 備份 only | 高 | 低 | 極低 | 無立即節省 | 低–中 |
| NAS as origin（VPS nginx proxy） | 中高（有條件） | 中 | 低–中（Linode 保留中） | 潛在 ~$4/月（archive-only） | 中高 |
| Cloudflare R2 | 高（sync）/ 中高（serving） | 中 | 中 | ~$0.45/月（archive，不含 request） | 中 |
| NAS + R2 Hybrid | 高（分段） | 低–中（backup階段）/ 中（cutover後） | 低（backup）/ 中（cutover後） | 最佳長期彈性 | 中 |

### 方案說明

**方案 A：NAS rsync 備份 only**

最低風險的起步。Production 完全不動，NAS 只是恢復用備份。不減少 Linode 費用，但為後續遷移奠基。

**方案 B：NAS as archive origin via nginx proxy**

```
client → VPS nginx /virtuelles/archive/src/... → proxy/cache → home NAS
```

URL 保持同源，不需改寫既有 archive HTML。需要 home 網路可靠、tunnel/proxy 設計、Range request 支援。

**方案 C：Cloudflare R2**

```
VPS archive source → sync tool → R2 bucket → (Cloudflare CDN) → public
```

儲存費用大幅降低；關鍵在於 request charge 管控（需要 CDN cache-hit 夠高）。

**方案 D：NAS + R2 Hybrid（建議長期方向）**

```
NAS：本地恢復用 mirror
R2：offsite 儲存 + 可能的 production serving
VPS nginx：提供 same-origin proxy/cache（過渡期）
```

---

## 6. 成本分析

### 現況

| 項目 | 月費用 |
|---|---|
| Linode Block Storage 79G（整塊） | ~$7.90–$8.00 |

### 各方案費用估算

#### NAS rsync 備份 only

| 項目 | 費用 |
|---|---|
| Linode volume | 不變，~$8.00/月 |
| NAS hardware/power | 另計（家用） |
| 淨費用變化 | $0/月（無節省，僅增加恢復能力） |

#### Cloudflare R2（archive only）

| 項目 | 計算 | 月費用 |
|---|---|---|
| R2 storage（40G archive） | (40G – 10G free) × $0.015 | ~$0.45 |
| R2 Class A（寫入/遷移，one-time） | ~58,545 物件，在 1M 免費額度內 | ~$0 一次性 |
| R2 Class B（讀取，需量測） | 視 CDN cache-hit 而定 | 未知（關鍵） |
| **R2 請求費估算** | 若 CDN cache-hit 低，100M reads/月 | ~$32.40 額外 |

#### Linode volume 縮減潛力

| 情境 | 可節省 |
|---|---|
| 僅移除 archive/src（40G） | ~$4.00/月（若整塊可縮減） |
| 移除全部 `/mnt/debian3` 依賴 | ~$7.90–$8.00/月 |

**注意：** Linode Block Storage 通常需縮減或刪除整塊 volume 才能實際節費；archive/src 佔 40G 但 volume 總共 79G，直接節費需先確認 volume resize 政策。

### 成本分析結論

- 短期（Phase 1）：無節費，專注建立恢復能力
- 中期（Phase 3 R2 offsite）：儲存費用從 $8 → $0.45+請求費，節費幅度取決於 CDN cache-hit rate
- 長期（volume 退役）：最多節省 ~$8/月，需完整替換 live media + archive media 的服務路徑

---

## 7. 風險分析

### 高風險

| 風險 | 說明 | 緩解措施 |
|---|---|---|
| 在 archive player bug 修復前移除 live media | 導致 197 個封存串影片損壞 | 將 player bug fix 列為 Phase 3 硬性前提 |
| 過早刪除 Linode volume | 無法 rollback | 保留 Linode 複本至新路徑穩定運行後 |
| NAS 直接作為 public redirect 目標 | home 網路不穩定直接影響使用者 | 禁止作為第一設計；僅透過 VPS nginx proxy |
| R2 request charge 超出預期 | 未量測流量下無法預估 | 先測量再 cutover |

### 中風險

| 風險 | 說明 | 緩解措施 |
|---|---|---|
| nginx proxy cache 無法正確處理 Range request | 影響 MP4/WebM 影片 seek | 在 staging 完整測試 Range/partial-content |
| rsync 路徑斜線錯誤 | 產生 `archive/src/src/` 巢狀路徑 | 強制 dry-run，雙端路徑均加 `/` |
| NAS 磁碟空間不足 | 初始 sync 中斷 | 預留 ≥80 GiB，啟用前確認可用空間 |
| home NAS 磁碟故障 | mirror 資料遺失 | NAS 備份不等於唯一複本；Linode 為主 |

### 低風險

| 風險 | 說明 | 緩解措施 |
|---|---|---|
| 增量 sync 中斷 | 下次 timer 繼續 | `--partial --delay-updates` + flock |
| numeric-id 不匹配 | 檔案 owner 不同 | `--numeric-ids` |
| NAS 未掛載時 timer 觸發 | sync 失敗 | 腳本中先確認掛載點存在 |

---

## 8. 回復方案（Rollback）

### Phase 1（NAS mirror only）

Rollback 極簡單：

1. 停止 NAS 上的 systemd timer / cron job。
2. Production 完全不受影響，因為 nginx 仍服務 Linode volume。
3. 不需要任何 VPS 端的操作。

### Phase 2（nginx proxy/cache staging）

若 staging 測試不通過：

1. 在 VPS nginx config 中移除或停用 proxy location block（原本僅在測試環境，不影響 production）。
2. Production nginx 不應在 staging 通過前被修改。

### Phase 3（R2 offsite sync）

若 R2 sync 出問題：

1. 停止 R2 sync job。
2. R2 的資料只是 offsite 副本，Linode 仍為 source of truth。
3. 不影響 production serving。

### Phase 4（Production cutover to R2 or NAS）

這是最複雜的 rollback：

1. 必須在 cutover 前保留 Linode archive media 複本。
2. Rollback 步驟：
   a. 還原 VPS nginx location 為本地 symlink 服務。
   b. 確認 `/srv/majeur/virtuelles/archive/src` symlink 仍指向 `/mnt/debian3/virtuelles/archive/src`。
   c. 確認 Linode volume 仍掛載（`/mnt/debian3`）。
3. Linode volume 在 cutover 後最短保留期：**至少 30 天穩定運行後**。

**規則：不得在 rollback 未測試前刪除 Linode archive media。**

---

## 9. 建議實施順序

以下為整體建議順序，每個步驟均為獨立可停止的里程碑。

### Pre-Phase：決策與準備（無 production 影響）

1. 確認 home NAS 目標路徑與可用容量。
2. 確認 home 上行頻寬、ISP 限制、IP/tunnel 方案。
3. 決定刪除/保留策略（backup-preserving 或 exact mirror）。
4. 建立 NAS-dedicated SSH key，設定 VPS 端 read-only 存取。
5. 量測生產流量：`/virtuelles/archive/src/` 的日/月 request 數與 bytes。

### Phase 1：NAS rsync Mirror（備份）

步驟：

1. 準備 NAS 目標路徑（建議 `≥80 GiB` 預留）。
2. Dry-run：

   ```
   rsync -a --numeric-ids --human-readable --stats --itemize-changes \
     --partial --partial-dir=.rsync-partial --delay-updates \
     --timeout=60 --contimeout=30 \
     -e "ssh -o BatchMode=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=4" \
     --dry-run \
     VPS_USER@VPS_HOST:/mnt/debian3/virtuelles/archive/src/ \
     /srv/archive-mirror/zawarudo/virtuelles/archive/src/
   ```

3. 確認 dry-run 輸出路徑正確後，執行初次 sync（不加 `--delete`）。
4. 驗證：檔案數、總 bytes、最新 mtime、sample checksum。
5. 設定 systemd timer（建議初期每 6 小時）。
6. 觀察數天，確認 stale-sync alert 機制正常。

**Phase 1 完成標準：** NAS mirror 已驗證，timer 已穩定運行 ≥7 天，alert 有效。

### Phase 2：Archive Video Player Bug 修復（staging）

步驟：

1. 在非 production 複本中，於 `Archive::archiveThread()` 加入 `player.php?v=` 替換。
2. 封存一個含 MP4/WebM 的測試串。
3. 確認產生的 archive HTML 中 `player.php?v=/virtuelles/archive/src/` 出現，`player.php?v=/virtuelles/src/` 不出現。
4. 備份現有 `/srv/majeur/virtuelles/archive/res/*.html`（825 個檔案）。
5. 在 staging 中 batch 修復現有 197 個受影響的 HTML 並驗證。

**Phase 2 完成標準：** staging 測試通過，backup 存在，batch 修復腳本驗證完畢。（Production 修復在 Phase 3+ 前執行，本計畫不觸碰 production code。）

### Phase 3：Cloudflare R2 Offsite Sync（備份）

步驟：

1. 建立 R2 bucket，設定最小權限 credentials。
2. 選擇同步工具（rclone 或 Wrangler）。
3. Dry-run 同步並確認物件數與大小。
4. 執行初始 sync（backup-preserving 模式，不刪除）。
5. 設定定期 sync job。
6. 量測 R2 Class A/B 操作數，確認費用在可接受範圍。
7. **此階段 R2 僅為 offsite 備份，不提供 production serving。**

**Phase 3 完成標準：** R2 bucket 已驗證（物件數 ≥58,545，bytes 匹配），定期 sync 穩定，費用量測完成。

### Phase 4：Production Serving 評估與 Cutover

先決條件（全部滿足才進入此 Phase）：

- Phase 1 NAS mirror 穩定 ≥30 天。
- Phase 2 player bug 修復已在 staging 驗證（production 修復視時程排定）。
- Phase 3 R2 有實際 sync 記錄。
- 已量測 `/virtuelles/archive/src/` production 流量數據。
- 已確認 CDN cache-hit rate 與 R2 request 費用估算。

步驟（若選擇 R2 serving）：

1. 在 R2 bucket 啟用 Cloudflare CDN（或 Cloudflare Worker/Transform Rules）。
2. 在非 production nginx location block 測試 same-origin proxy 至 R2。
3. 測試：直接圖片、MP4/WebM、Range request、cache miss、cache hit、missing file、timeout。
4. 決定 public URL 策略：same-origin proxy 或 media subdomain。
5. 在 production nginx 中以 feature-flag 方式限量切流測試。
6. 穩定後全量切換，保留 Linode archive media ≥30 天備用。

**Phase 4 完成標準：** Production serving 已從 Linode volume 切換至新 origin，錯誤率在正常範圍，rollback 測試完成，player 連結正確，Linode 保留備份期過後可安排退役。

---

## 10. Phase 1 ~ Phase N Roadmap

```
Phase 0（現在）：決策準備
  ├─ 確認 NAS 容量、頻寬、路徑
  ├─ 決定 delete policy
  ├─ 設定 SSH key
  └─ 量測 production 流量
     ▼
Phase 1：NAS rsync Mirror（備份）
  ├─ Dry-run → Initial sync
  ├─ Validation（count, bytes, manifest, checksum）
  ├─ systemd timer 每 6h
  └─ 穩定觀察 ≥7 天
     ▼
Phase 2：Player Bug 修復（staging）
  ├─ 非 production 複本中修改 archive.php
  ├─ 測試新封存串
  ├─ Backup 現有 825 個 archive HTML
  └─ Staging batch 修復 + 驗證
     ▼
Phase 3：R2 Offsite Sync（備份）
  ├─ R2 bucket 建立 + credentials
  ├─ Dry-run sync → Initial sync
  ├─ 驗證物件數/bytes
  ├─ 定期 sync job
  └─ 量測費用（Class A/B operations）
     ▼
Phase 4：Production Serving Cutover（擇一）
  ├─ 選項 A：R2 + Cloudflare CDN
  │    ├─ staging nginx proxy 測試
  │    ├─ Range request 測試
  │    ├─ 限量切流測試
  │    └─ 全量切換
  ├─ 選項 B：NAS behind VPS nginx proxy/cache
  │    ├─ 確認 home 網路條件
  │    ├─ 設計 tunnel / DDNS
  │    ├─ staging proxy/cache 測試
  │    └─ 全量切換
  └─ 選項 C：NAS + R2 Hybrid（建議）
       ├─ NAS 為 recovery
       ├─ R2 為 offsite + serving
       └─ VPS nginx 同源 proxy/cache（過渡）
          ▼
Phase 5（視需求）：Linode Volume 退役
  ├─ 確認 Phase 4 serving 穩定 ≥30 天
  ├─ 確認 rollback 已測試
  ├─ 確認 player bug 已在 production 修復
  └─ 刪除 /mnt/debian3/virtuelles/archive/src
     （保留整塊 volume 直到其他依賴也移除）
```

---

## 11. 成功驗收條件

### Phase 1 驗收

- [ ] NAS mirror 檔案數 ≥58,545
- [ ] NAS mirror 總 bytes ≥42,760,238,655
- [ ] Manifest diff（source vs destination）無差異
- [ ] Sample checksum（1% 抽樣）通過
- [ ] systemd timer 連續 ≥7 天無失敗
- [ ] Stale-sync alert 在模擬 NAS 離線時正確觸發

### Phase 2 驗收

- [ ] 新封存含 MP4/WebM 的測試串
- [ ] 封存後 HTML 含 `player.php?v=/virtuelles/archive/src/`
- [ ] 封存後 HTML 不含 `player.php?v=/virtuelles/src/`
- [ ] Backup 的 825 個 archive HTML 已完整保存
- [ ] Batch 修復後 `player.php?v=/virtuelles/src/` 計數 = 0

### Phase 3 驗收

- [ ] R2 物件數 ≥58,545
- [ ] R2 總 bytes ≥42,760,238,655
- [ ] 定期 sync 連續 ≥7 天無失敗
- [ ] R2 Class A/B 費用估算完成且在預算範圍

### Phase 4 驗收

- [ ] 直接圖片請求通過（HTTP 200，Content-Type 正確）
- [ ] MP4/WebM 直接下載通過（HTTP 200）
- [ ] Range request 通過（HTTP 206，Content-Range 正確）
- [ ] Cache miss（origin 在線）：回應時間在可接受範圍
- [ ] Cache hit（origin 離線）：仍能從 VPS cache 回應
- [ ] Missing file：HTTP 404，無錯誤頁面暴露 origin 資訊
- [ ] Timeout 行為可預期
- [ ] `player.php?v=/virtuelles/archive/src/...` 正確播放
- [ ] Production 錯誤率 < 正常基線的 1%
- [ ] Rollback 流程已實際測試並記錄

---

## 12. 尚未解決問題

### 前提確認類

1. Home NAS 的確切目標路徑與可用容量為何？（`/mnt/nas-hdd2t`、`/mnt/sas4tb`、`/mnt/hgst4t` 哪一個？）
2. Home ISP 的 sustained 上行頻寬與月流量限制？
3. Home host 是否有靜態 IP？若否，DDNS / Tailscale / Cloudflare Tunnel 哪個適用？
4. Home NAS 是否有 UPS 保護？
5. NAS mirror 的 delete 策略：backup-preserving 或 exact mirror with `--delete-delay`？

### 流量量測類

6. `/virtuelles/archive/src/` 的月 request 數（Cloudflare bypass 後的實際 origin 請求）？
7. `/virtuelles/archive/src/` 的月 bytes（origin 實際傳輸量）？
8. CDN cache-hit rate 目前大約多少？
9. 若選 R2，預估 Class B read operations/月？

### 遷移政策類

10. archive 媒體刪除/封存紀錄是否有法律或版權合規要求（影響 R2 delete 策略）？
11. `/var/www/konomi/69_stop` 是否仍公開運作？（影響 `/mnt/debian3/konomi/69/src` 的遷移優先序）
12. Linode Block Storage 的 resize / partial deletion 政策確認（影響能否分批節費）？

### 技術設計類

13. VPS-to-NAS 的 SSH transport：使用現有帳號，或建立 dedicated mirror 帳號？
14. R2 URL 策略：same-origin VPS proxy，還是獨立 media subdomain？
15. nginx proxy/cache 的 VPS 端快取大小規劃（影響 cache-hit 與 origin 請求量）？
16. Freshness 目標：NAS mirror 最長可容忍的延遲（recovery point objective）？

---

## Claude 的評估與意見

### 是否同意 Codex 目前的遷移方向？

**整體同意，但有三點補充建議。**

Codex 建議的核心方向是：

> NAS rsync mirror → R2 offsite sync → 量測流量 → 選擇 production serving origin → Linode volume 退役

這個方向在以下方面是正確的：

1. **先 mirror 再 cutover** 是正確的風險管控順序。
2. **不急於刪除 Linode volume** 是正確的 rollback 保護。
3. **在量測流量前不決定 serving origin** 是正確的，因為 R2 request 費用取決於 cache-hit rate。
4. **player bug 需要處理才能安全遷移** 的判斷是正確的。

### 補充建議

**建議一：以 R2 為首選 production serving origin，而非 NAS**

Codex 的文件將 NAS 和 R2 列為同等選項。建議將 R2 列為首選 production origin，理由：

- R2 可用性（Cloudflare infrastructure）遠高於 home NAS。
- R2 不依賴 home 網路 uplink 穩定性。
- R2 的 CDN 與 Cloudflare 整合更自然。
- NAS 更適合作為 recovery/local backup，而非 public serving。

若要降低 R2 serving 費用，關鍵是 Cloudflare cache-hit rate，而非選擇 NAS 替代。

**建議二：player bug 應列為 Phase 4 的硬性前提，而非「修復或補償」**

目前文件用「fix or account for」描述 player bug 處理方式。建議改為：

- Phase 2 完成（player bug 在 staging 驗證完畢）是進入 Phase 4 的硬性前提。
- 「補償」方案（如讓 player.php 容忍兩種路徑）雖然技術上可行，但會留下技術債。首選仍是正確修復 `Archive::archiveThread()`。

**建議三：Phase 0 的流量量測應更早啟動**

量測 nginx access log 中 `/virtuelles/archive/src/` 的請求量是無需等 NAS mirror 完成的獨立任務，建議在 Phase 1 並行啟動，不要等到 Phase 3 才開始，以免 Phase 4 因缺少數據而延遲。

### 結論

Codex 的遷移方向是保守、分段、可 rollback 的好設計。本計畫採納其框架，並在上述三點上做出強化。
