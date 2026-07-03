# Archive Traffic and Video Player Impact Assessment

Date: 2026-06-16

Author: Claude Code (claude-sonnet-4-6)

Governance status: Created following mandatory Project Governance Policy. All evidence is sourced from the existing handoff package. No production code, nginx configuration, archive PHP, symlinks, or media files were modified.

Related documents:

- `ARCHIVE_MIGRATION_MASTER_PLAN.md`
- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`
- `STORAGE_MIGRATION_AUDIT.md`
- `CURRENT_STATUS.md`

---

## 1. 如何量測 Archive 流量

### 1.1 nginx Access Log（首選）

nginx access log 是最直接、最精確的流量來源，不受 Cloudflare cache 影響，可看到 origin 實際承受的請求。

**log 位置：**

```
/var/log/nginx/          ← 約 2.2G，為 root FS 最大消費者之一
```

**建議 log format（若尚未設定）：**

確認 nginx `log_format` 含 `$request`、`$status`、`$body_bytes_sent`、`$upstream_cache_status`（若有 proxy cache）。

**量測指令（唯讀，不修改任何設定）：**

```bash
# archive HTML 頁面請求數
grep -c 'GET /virtuelles/archive/res/' /var/log/nginx/access.log

# archive 原始媒體請求數（圖片/影片）
grep -c 'GET /virtuelles/archive/src/' /var/log/nginx/access.log

# live 媒體請求數（對比用）
grep -c 'GET /virtuelles/src/' /var/log/nginx/access.log

# player.php 所有請求
grep -c 'GET /player.php' /var/log/nginx/access.log

# player.php 指向 archive/src 的請求（修復後才會有）
grep -c 'player\.php?v=/virtuelles/archive/src/' /var/log/nginx/access.log

# player.php 指向 live src 的請求（含被 archive 頁面錯誤觸發的）
grep -c 'player\.php?v=/virtuelles/src/' /var/log/nginx/access.log

# 傳輸位元組數（archive/src）
awk '/GET \/virtuelles\/archive\/src\//{bytes+=$10} END{print bytes}' /var/log/nginx/access.log

# 依檔案類型細分（mp4, webm, png, jpg）
grep 'GET /virtuelles/archive/src/' /var/log/nginx/access.log | grep -oP '\.\w+(?=\s)' | sort | uniq -c | sort -rn
```

**Gotcha：** `/var/log/nginx/` 約 2.2G，可能含多個 rotated log 檔（access.log、access.log.1、access.log.2.gz 等）。若要完整 30 天數據，需讀取所有 rotate 檔。`zgrep` 可處理 `.gz`。

**Gotcha 2：** nginx access log 記錄的是 origin 命中，亦即 Cloudflare cache miss 後才打到 VPS 的請求。若 Cloudflare cache-hit rate 高，log 數量遠低於實際使用者請求數。

---

### 1.2 Cloudflare Analytics

Cloudflare Analytics 提供使用者端視角（含 cached 請求），可補充 nginx log 的不足。

**可取得的數據：**

| 指標 | 用途 |
|---|---|
| Total Requests（依 URL pattern） | archive 實際使用者請求量 |
| Cached vs Uncached Requests | 推算 cache-hit rate，決定 R2 request 費用 |
| Bandwidth（依 URL path） | 評估是否有大量影片/圖片下載 |
| Cache Status breakdown | HIT / MISS / EXPIRED / BYPASS 比例 |

**限制：**

- Cloudflare Free/Pro 的 Analytics 精細度有限（無 per-URL path breakdown），需 Enterprise 或 Cloudflare Workers Analytics。
- 若用 Cloudflare Cache Rules 或 Page Rules 排除某些路徑，數字可能不準。

**使用場景：** 用 Cloudflare Analytics 確認整體 archive 流量量級，再用 nginx log 確認實際 origin 壓力。

---

### 1.3 Archive HTML 請求

Archive HTML 請求（`/virtuelles/archive/res/` 或 board 下的 `/archive/res/`）代表「使用者瀏覽封存頁面」的行為。

```bash
# nginx log 中 archive 頁面請求（確認 URL pattern）
grep 'archive/res/' /var/log/nginx/access.log | head -20

# 唯一 archive URL 數（估算有多少不同封存串被瀏覽）
grep 'archive/res/' /var/log/nginx/access.log | awk '{print $7}' | sort -u | wc -l
```

---

### 1.4 Archive/src 媒體請求

這是最重要的量測指標，直接影響 NAS vs R2 的選擇。

```bash
# 總請求數
grep 'GET /virtuelles/archive/src/' /var/log/nginx/access.log | wc -l

# 每日請求數（快速趨勢）
grep 'GET /virtuelles/archive/src/' /var/log/nginx/access.log \
  | awk '{print $4}' | cut -d: -f1 | tr -d '[' | sort | uniq -c

# 依回應碼分類（200, 206 Range, 304, 404）
grep 'GET /virtuelles/archive/src/' /var/log/nginx/access.log \
  | awk '{print $9}' | sort | uniq -c

# 傳輸總位元組（估算月流量）
grep 'GET /virtuelles/archive/src/' /var/log/nginx/access.log \
  | awk '{sum+=$10} END{printf "%.2f GB\n", sum/1024/1024/1024}'
```

---

### 1.5 Player.php 請求

Player.php 請求量決定影片播放行為的使用比例。

```bash
# 所有 player.php 請求
grep 'GET /player.php' /var/log/nginx/access.log | wc -l

# 指向 archive/src 的（正確的）
grep 'player\.php.*v=/virtuelles/archive/src/' /var/log/nginx/access.log | wc -l

# 指向 live src 的（含被 archive 頁面錯誤觸發）
grep 'player\.php.*v=/virtuelles/src/' /var/log/nginx/access.log | wc -l

# Referrer 為 archive 頁面的 player.php 請求（判斷多少是來自封存串）
grep 'player\.php' /var/log/nginx/access.log | grep 'archive' | wc -l
```

---

## 2. 需要哪些數據才能做決策

### 2.1 必要數據（Decision Gate）

以下數據是做 NAS vs R2 vs 保留 Linode 決策的必要條件。缺少任一項，決策都會有盲區。

| 數據項目 | 來源 | 用途 |
|---|---|---|
| archive/src origin 請求數/月 | nginx log | R2 Class B 費用估算基礎 |
| archive/src origin 傳輸位元組/月 | nginx log | 頻寬需求與 home NAS 上行壓力 |
| Cloudflare cache-hit rate（archive/src） | Cloudflare Analytics | R2 實際請求量 = origin miss 請求數 |
| player.php 請求中來自 archive 頁面的比例 | nginx log + Referer | 影片播放器 bug 的實際影響面 |
| archive HTML 頁面瀏覽數/月 | nginx log | 封存串被使用者實際使用的頻率 |

### 2.2 NAS Origin 決策所需額外數據

| 數據項目 | 用途 |
|---|---|
| home 上行 sustained throughput（Mbps） | 確認 cache miss 延遲與頻寬承受力 |
| home ISP 月流量上限 | 確認不會超額 |
| home UPS 保護狀況 | 評估可用性 SLA |
| NAS target 路徑可用容量 | Phase 1 先決條件 |

**NAS Origin 決策門檻（建議）：**

- Cloudflare cache-hit rate ≥ 80%（意即 origin 只承受 ≤20% 的請求）
- home 上行 ≥ 20 Mbps sustained
- 月流量 origin 側 ≤ home ISP 限制的 50%

### 2.3 Cloudflare R2 Origin 決策所需額外數據

| 數據項目 | 用途 |
|---|---|
| archive/src Cloudflare cache-miss 請求數/月 | R2 Class B 費用計算（$0.36/百萬次） |
| archive/src 傳輸位元組（origin side） | R2 egress 費用（目前 R2→Internet 免費，但需確認） |
| 預估月費用上限（可接受） | 作為 R2 go/no-go 門檻 |

**R2 費用估算公式：**

```
R2 storage cost = (40 GB - 10 GB free tier) × $0.015 = $0.45/月

R2 Class B read cost = (monthly_origin_requests - 10,000,000 free) × $0.36/M
  ← 若 cache-hit 95%，origin requests = total_requests × 0.05
  ← 若 cache-hit 80%，origin requests = total_requests × 0.20
  ← 若 cache-hit 50%，origin requests = total_requests × 0.50

總月費 ≈ $0.45 + R2 Class B cost
```

**R2 決策門檻（建議）：**

- 預估 R2 總月費 < Linode volume 月費 50%（即 < ~$4）
- cache-hit rate ≥ 70% 才有明顯節費效果
- cache-hit rate < 50% 時，R2 費用可能高於 Linode

### 2.4 保留 Linode Volume 的判斷標準

若下列任一條件成立，短期保留 Linode 是合理選擇：

- home NAS 網路條件不滿足 NAS Origin 門檻
- R2 費用估算超出預算
- player bug 修復尚未在 staging 驗證
- 生產流量中 player.php + archive 請求量低（封存串幾乎無人使用，遷移優先度低）

---

## 3. Archive Video Player 問題分析

### 3.1 197 個受影響 HTML 的程度

| 統計項目 | 數值 |
|---|---|
| archive HTML 總數 | 825 個 |
| 含 `player.php?v=/virtuelles/src/` | 197 個（23.9%） |
| 含 `player.php?v=/virtuelles/archive/src/` | 0 個 |

**含義：** 近四分之一的封存串中，只要有影片，其播放器連結就指向 live 媒體路徑而非 archive 路徑。

但需要進一步確認：

```bash
# 確認 197 個受影響 HTML 中，每個 HTML 平均有幾個錯誤 player 連結
grep -l 'player\.php?v=/virtuelles/src/' /srv/majeur/virtuelles/archive/res/*.html | wc -l
grep -oh 'player\.php?v=/virtuelles/src/' /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 兩者之差 = 多個封存串有多個影片的情況
```

### 3.2 是否只有 MP4/WebM？是否影響圖片？

**回答：不，圖片不受此 bug 影響。**

分析原因：

`templates/post/image.html` 的連結生成邏輯分兩條路徑：

| 媒體類型 | 生成的 HTML 結構 | Archive 重寫結果 |
|---|---|---|
| 圖片（png/jpg/gif/webp） | `href="/virtuelles/src/file.png"` | ✅ 被 `href` rewrite 正確改為 `archive/src` |
| MP4/WebM 縮圖 | `href="/virtuelles/src/file.jpg"`（縮圖） | ✅ 被 `href` rewrite 正確改為 `archive/src` |
| MP4/WebM 直接連結 | `href="/virtuelles/src/file.mp4"` | ✅ 被 `href` rewrite 正確改為 `archive/src` |
| MP4/WebM **播放器連結** | `href="/player.php?v=/virtuelles/src/file.mp4"` | ❌ `href` 以 `/player.php` 開頭，不符合 `href="/virtuelles/` 前綴，**未被 rewrite** |

**結論：**

- 圖片的直接顯示與下載連結：**正常**（`src` 和 `href` 前綴皆正確重寫）
- MP4/WebM 的縮圖：**正常**（縮圖路徑被正確重寫）
- MP4/WebM 的直接檔案連結（`href="...archive/src/file.mp4"`）：**正常**
- MP4/WebM 的**播放器頁面**（`/player.php?v=...`）：❌ **197 個 HTML 中仍指向 live src**

### 3.3 對 Archive 遷移的影響

**如果移除 `/mnt/debian3/virtuelles/archive/src`（Linode 上的 archive 媒體）：**

| 功能 | 受影響程度 | 說明 |
|---|---|---|
| Archive HTML 頁面瀏覽 | ✅ 正常 | HTML 在 root FS，不在 Linode volume |
| Archive 縮圖顯示 | ✅ 正常 | thumb/ 在 root FS |
| Archive 圖片顯示與下載 | ❌ **全部 404** | 所有圖片連結指向 archive/src symlink target |
| Archive MP4/WebM 直接下載 | ❌ **全部 404** | 同上 |
| Archive player.php（正確改寫的） | ❌ **全部 404** | 同上（但 197 個錯誤改寫的除外） |
| Archive player.php（197 個錯誤）| ⚠️ **暫時正常** | 指向 live src（若 live src 仍存在） |

**如果同時移除 live `/mnt/debian3/virtuelles/src`：**

- 全部 archive player.php 連結（包含 197 個錯誤改寫的）均失效
- Live 板的所有媒體也全部 404

### 3.4 是否必須在 Cutover 前修復？

**是。Archive video player bug 是 Phase 4 Cutover 的硬性前提條件。**

詳細理由：

1. **Cutover 目標是移除 `/mnt/debian3/virtuelles/archive/src`**，或將其 serving 路徑改至 NAS/R2。
2. 移除後，197 個 archive HTML 中的 `player.php?v=/virtuelles/src/` 連結將依賴 live media（`/mnt/debian3/virtuelles/src`）繼續存在。
3. 若後續也移除或調整 live src（任何遷移計畫的自然延伸），197 個封存串的播放器將全部損壞。
4. 這 197 個錯誤是 archive 本身的資料完整性問題，不是可以「事後再修」的小事，因為每次媒體路徑有任何變動都是潛在觸發點。

**唯一的例外情境（不建議）：**

若 live `/mnt/debian3/virtuelles/src` 永遠不移動或重定向，則 197 個錯誤連結技術上仍可運作——但這讓 archive 的獨立性依賴 live 媒體的存在，是一個脆弱的長期設計。

---

## 4. 風險等級

### High（高風險，阻擋 cutover）

| 風險 | 觸發條件 | 後果 |
|---|---|---|
| 移除 archive/src 前未修復 player bug | 任何 Phase 4 前的意外 | 197 個封存串播放器損壞（即使直接下載仍可用） |
| 移除 archive/src 前無 rollback 計畫 | 切換後發現問題 | 無法立即恢復，archive 媒體全部 404 |
| R2 request 費用未量測就 cutover | CDN cache-hit 低於預期 | 月費超出 $8 Linode 成本，反而更貴 |
| home NAS 成為 production origin 但 home ISP 不穩定 | 停電/網路中斷 | Archive 媒體全部 404（對公開用戶） |

### Medium（中風險，需計劃管控）

| 風險 | 觸發條件 | 後果 |
|---|---|---|
| nginx proxy/cache Range request 設定不當 | MP4/WebM 在 proxy 模式下 seek | 使用者無法正常瀏覽影片進度條 |
| rsync trailing slash 錯誤 | 初次設定失誤 | NAS 端產生 `archive/src/src/` 巢狀路徑 |
| NAS 磁碟空間不足 | 初次 40G sync 中途 | Sync 中斷，partial files 佔用空間 |
| archive 使用率量測不完整就做決策 | 只看 1 天或 nginx log 欠完整 | 選錯 origin 方案，低估或高估流量 |
| featured/mod_archive 複製路徑也有同樣 player bug | 未確認 | 若 featureThread() 也不重寫 player.php?v=，問題範圍更大 |

### Low（低風險，已有緩解機制）

| 風險 | 觸發條件 | 緩解 |
|---|---|---|
| rsync 中途中斷 | 網路不穩 | `--partial --delay-updates`，下次繼續 |
| NAS user/group ID 不匹配 | VPS 與 NAS uid 不同 | `--numeric-ids` |
| Archive HTML 頁面在 cutover 後顯示損壞 | Cutover 時序錯誤 | 保留 Linode 複本至 serving 穩定 ≥30 天後 |

---

## 5. 如果今天直接移除 Archive/src 本地媒體會發生什麼？

**情境：立即執行 `rm -rf /mnt/debian3/virtuelles/archive/src`（嚴禁，本文件僅為分析）**

### 5.1 哪些功能最可能故障

**立即損壞（嚴重）：**

1. **所有 archive 圖片無法顯示**
   - 825 個 archive HTML 中所有圖片 `<img src="/virtuelles/archive/src/...">` → HTTP 404
   - 使用者看到封存頁面但圖片全部 broken image icon

2. **所有 archive MP4/WebM 無法下載**
   - 正確重寫的 `href="/virtuelles/archive/src/file.mp4"` → HTTP 404

3. **628 個封存串（有正確 player 連結的）的影片播放器損壞**
   - `player.php?v=/virtuelles/archive/src/file.mp4` → player.php 讀 `v` 後發出 `<video src="/virtuelles/archive/src/file.mp4">` → HTTP 404

**延遲損壞（暫時倖存但不穩定）：**

4. **197 個封存串的影片播放器暫時可用**
   - `player.php?v=/virtuelles/src/file.mp4` → 仍讀 live src（`/mnt/debian3/virtuelles/src`）
   - 只要 live src 不被移動，播放器頁面就可用
   - **這是一個虛假的「正常」，因為它依賴 live media 的存在**

### 5.2 哪些功能仍可正常運作

| 功能 | 狀態 | 說明 |
|---|---|---|
| Archive index 頁面瀏覽 | ✅ 正常 | `archive/index.html` 在 root FS |
| Archive 各串 HTML 頁面瀏覽 | ✅ 正常 | `archive/res/*.html` 在 root FS |
| Archive 縮圖顯示 | ✅ 正常 | `archive/thumb/` 在 root FS |
| Archive 頁面文字內容 | ✅ 正常 | 不依賴 media |
| Live 板（非 archive）所有功能 | ✅ 正常 | 不依賴 archive/src |
| 197 個錯誤 player 連結（短期） | ⚠️ 暫時正常 | 依賴 live src，一旦 live src 有任何變動即損壞 |

### 5.3 使用者體驗影響摘要

若今天立即移除 archive/src：

- 用戶仍能瀏覽封存串頁面和文字內容
- 封存串的所有圖片附件全部顯示為 broken image
- 封存串的影片有 23.9% 可用播放器（錯誤連結，暫時），76.1% 播放器 404
- 封存串的直接影片下載連結全部 404
- 封存串的縮圖仍可顯示
- 外觀上會像「存在但媒體已遺失的封存串」

---

## 6. 流量量測建議

### 6.1 最小成本量測方案

**完全不需要安裝任何新工具，只需讀取現有 nginx access log。**

建議腳本（唯讀，不修改任何系統設定）：

```bash
#!/bin/bash
# archive_traffic_snapshot.sh
# 唯讀分析，不修改任何檔案
# 輸出重導至 ~/codex-test/projects/zawarudo-board/assets/traffic_snapshot_$(date +%Y%m%d).txt

LOGFILE="/var/log/nginx/access.log"
OUT=~/codex-test/projects/zawarudo-board/assets/traffic_snapshot_$(date +%Y%m%d).txt

{
echo "=== Archive Traffic Snapshot ==="
echo "Date: $(date -u)"
echo "Log file: $LOGFILE"
echo ""

echo "--- archive/src requests (HTTP 200) ---"
grep 'GET /virtuelles/archive/src/' "$LOGFILE" | grep ' 200 ' | wc -l

echo "--- archive/src requests (HTTP 206 Range) ---"
grep 'GET /virtuelles/archive/src/' "$LOGFILE" | grep ' 206 ' | wc -l

echo "--- archive/src total bytes sent ---"
grep 'GET /virtuelles/archive/src/' "$LOGFILE" | awk '{sum+=$10} END{printf "%.2f GB\n", sum/1073741824}'

echo "--- archive/src by file type ---"
grep 'GET /virtuelles/archive/src/' "$LOGFILE" | grep -oP '\.\w+(?=\s)' | sort | uniq -c | sort -rn

echo "--- player.php total requests ---"
grep 'GET /player.php' "$LOGFILE" | wc -l

echo "--- player.php pointing to live src ---"
grep 'player\.php.*v=/virtuelles/src/' "$LOGFILE" | wc -l

echo "--- player.php pointing to archive/src ---"
grep 'player\.php.*v=/virtuelles/archive/src/' "$LOGFILE" | wc -l

echo "--- archive HTML page views ---"
grep '/archive/res/' "$LOGFILE" | grep ' 200 ' | wc -l

echo "--- live src requests (for comparison) ---"
grep 'GET /virtuelles/src/' "$LOGFILE" | grep -v 'archive' | wc -l

} > "$OUT"
echo "Snapshot written to $OUT"
```

此腳本不需要 sudo，只需讀取 access.log 的讀取權限。輸出寫至工作目錄，不寫入 production 路徑。

### 6.2 建議觀察時間

| 觀察時間 | 適用情境 | 資料可信度 |
|---|---|---|
| 7 天 | 快速確認量級（是否有流量）| 低，可能受週期性偏差影響 |
| 14 天 | 涵蓋兩個週末，初步趨勢可信 | 中 |
| **30 天（建議）** | **足以看出週期性、長尾請求** | **高** |
| 60–90 天 | 若 archive 使用率極低（幾乎無人用），需更長時間確認 | 最高 |

**建議：先取 7 天快照，判斷量級後再決定是否需要等 30 天。**

理由：若 7 天的 archive/src 請求數接近 0，表示 archive 媒體幾乎無人訪問，遷移優先度可降低；若有明顯流量，才需 30 天數據做精確費用估算。

### 6.3 NAS vs R2 決策所需數據集

以下所有數據齊備才應進入 Phase 4 cutover 決策：

| 數據項目 | 來源 | 必要性 |
|---|---|---|
| archive/src origin 請求數/月（HTTP 200+206） | nginx log（30 天） | 必要 |
| archive/src origin 傳輸位元組/月 | nginx log（30 天） | 必要 |
| Cloudflare cache-hit rate（archive/src） | Cloudflare Analytics | 必要（R2 費用計算） |
| player.php 請求數/月（archive context） | nginx log + Referer | 建議 |
| archive HTML 頁面瀏覽數/月 | nginx log（30 天） | 建議 |
| home NAS 上行頻寬量測值 | 實測（非估算） | NAS origin 必要 |
| R2 預估月費（含 Class B 請求） | 公式計算（基於上述數據） | R2 決策必要 |

**決策矩陣（待數據填入）：**

```
IF (monthly_origin_requests × (1 - cache_hit_rate)) > 10,000,000:
    R2 Class B cost > $0 → 計算確切數字
    IF R2 total cost > $4.00/月:
        → 評估 NAS origin 或保留 Linode
    ELSE:
        → R2 是合理選擇

IF home_uplink_mbps >= 20 AND home_monthly_transfer_ok:
    → NAS origin 技術上可行
    → 比較 NAS 運營成本 vs R2 費用

IF archive_origin_requests ≈ 0 (< 1000/月):
    → Archive 幾乎無人使用
    → 遷移可降優先度，保留 Linode 的 opportunity cost 很低
```

---

## 附錄：Featured/Mod-Archive 的 Player Bug 風險

`ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md` 指出 `featureThread()` 也執行類似的 src/href rewrite，但未確認是否同樣不處理 `player.php?v=` query parameter。

若 featureThread() 也有同樣問題，「精選串」中的影片播放器連結也可能指向 live src 而非 archive src。

**建議在 Phase 2 staging 測試中一併確認：**

```bash
grep -l 'player\.php?v=/virtuelles/src/' /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 確認受影響串的數量是否如紀錄的 197

# 若有 featured/mod_archive 路徑，也需確認
find /srv/majeur -name "*.html" -path "*/featured/*" \
  -exec grep -l 'player\.php?v=/virtuelles/src/' {} \;
```
