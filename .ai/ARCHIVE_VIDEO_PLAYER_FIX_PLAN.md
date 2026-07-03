# Archive Video Player Fix Plan

Date: 2026-06-16

Author: Claude Code (claude-sonnet-4-6)

Governance status: Planning document only. No production PHP, HTML, nginx configuration, symlinks, or media files were modified. This plan describes what to do; actual implementation requires explicit authorisation.

Related documents:

- `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md`
- `ARCHIVE_TRAFFIC_AND_VIDEO_IMPACT_ASSESSMENT.md`
- `ARCHIVE_MIGRATION_MASTER_PLAN.md`

---

## 問題摘要

`Archive::archiveThread()` 在封存串時正確改寫 `src="/..."` 與 `href="/..."` 前綴，但未改寫藏在 query parameter 內的媒體路徑。

結果：

```
# 圖片直接連結（正確）
href="/virtuelles/archive/src/1715776902457.png"   ← ✅ 已正確改寫

# 影片直接連結（正確）
href="/virtuelles/archive/src/1715776902457.mp4"   ← ✅ 已正確改寫

# 影片播放器連結（錯誤）
href="/player.php?v=/virtuelles/src/1715776902457.mp4"  ← ❌ 未改寫
                     ^^^^^^^^^^^^^^^^^^^^
                     仍指向 live 媒體路徑
```

目前觀察到的受影響數量：

- 封存 HTML 總數：825 個
- 含 `player.php?v=/virtuelles/src/`：197 個（23.9%）
- 含 `player.php?v=/virtuelles/archive/src/`：0 個

---

## 1. 最小修補位置

**檔案：** `/srv/majeur/inc/archive.php`

**插入位置：** 緊接在現有的 `src`/`href` rewrite 之後，`file_put_contents` 寫出 HTML 之前。

根據 `ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md` 中的行號記錄：

```
archive.php:46  → 讀入 live thread HTML（$thread_file_content）
archive.php:49  → str_replace: src="/{board}/" → src="/{board}/archive/"
archive.php:50  → str_replace: href="/{board}/" → href="/{board}/archive/"
               ← ★ 修補應插入此處
archive.php:68  → file_put_contents: 寫出 archive/res/{thread}.html
```

重要提醒：實際行號以 production 檔案的現狀為準，需在 staging 中確認後再插入。

---

## 2. 建議修改 Archive::archiveThread() 的方式

### 方案 A：最小字串替換（推薦）

在 `archive.php:50` 的 `href` rewrite 之後，立即加入：

```php
// Fix video player links: player.php?v= query param is not caught by the
// src/href prefix rewrites above. Replace live src path with archive src path.
$thread_file_content = str_replace(
    'player.php?v=/virtuelles/src/',
    'player.php?v=/virtuelles/archive/src/',
    $thread_file_content
);
```

**優點：**

- 改動極小（3 行），不觸及任何其他邏輯
- 字串 `player.php?v=/virtuelles/src/` 在 HTML 中具有唯一性（不會誤觸圖片連結）
- 不需要讀取 `$config` 變數，降低因設定值差異導致失敗的風險

**缺點：**

- Hardcode 了路徑片段 `/virtuelles/src/` 與 `/virtuelles/archive/src/`
- 若未來 board URI 或媒體路徑設定變動，需同步更新

### 方案 B：使用 config 變數（備選）

若需要對應多板面或可設定路徑：

```php
// 需先確認 $config 變數名稱與 $board['uri'] 的實際值
$live_img_prefix    = '/' . $board['uri'] . '/' . ltrim($config['dir']['img'], '/');
$archive_img_prefix = '/' . $board['uri'] . '/archive/' . ltrim($config['dir']['img'], '/');

$thread_file_content = str_replace(
    'player.php?v=' . $live_img_prefix,
    'player.php?v=' . $archive_img_prefix,
    $thread_file_content
);
```

**注意：** 方案 B 需要先在 staging 確認 `$config['dir']['img']`、`$config['dir']['archive']`、`$board['uri']` 的實際值，以確保 replace string 完全吻合 HTML 中的內容。錯誤的 config 變數名會讓 replace 靜默失敗（不報錯但不替換）。

**推薦：先用方案 A 在 staging 驗證，若需要多板面設定再考慮方案 B。**

---

## 3. 如何只影響未來 Archive 生成

方案 A 與 B 均只在 `Archive::archiveThread()` 函數內操作 `$thread_file_content`（記憶體中的字串）。

影響範圍分析：

| 對象 | 是否受修補影響 |
|---|---|
| 未來新封存的串 | ✅ 受影響（正確產生 archive src 路徑） |
| 現有 825 個 archive HTML | ❌ 不受影響（已寫入磁碟，修補不回頭改寫） |
| Live 板頁面生成 | ❌ 不受影響（由 `buildThread()` 處理，非 `archiveThread()`） |
| player.php 行為 | ❌ 不受影響（player.php 照常讀 `$_GET['v']`） |
| 圖片/縮圖連結 | ❌ 不受影響（str_replace 字串具備選擇性） |
| JSON 封存檔 | ❌ 不受影響（player.php 連結不出現在 JSON） |

只有在下一次呼叫 `Archive::archiveThread()` 時（手動或自動觸發封存），才會套用修補邏輯。

---

## 4. 如何在 Staging/Copy Tree 測試

### 前提

測試必須在**不影響 production 路徑**的環境中進行。以下步驟在 staging 或本地 copy 中執行。

### 步驟 4.1：建立工作複本

```bash
# 在本地工作目錄建立測試複本（不在 production 路徑內）
mkdir -p ~/codex-test/projects/zawarudo-board/staging/inc
cp /srv/majeur/inc/archive.php \
   ~/codex-test/projects/zawarudo-board/staging/inc/archive.php
```

### 步驟 4.2：在複本中套用修補

手動在 `staging/inc/archive.php` 中，找到 `href` rewrite 之後（`archive.php:50` 附近），加入方案 A 的 3 行 str_replace。

驗證插入位置正確：

```bash
grep -n 'str_replace' ~/codex-test/projects/zawarudo-board/staging/inc/archive.php
# 應看到三個 str_replace：src rewrite、href rewrite、以及新增的 player.php rewrite
```

### 步驟 4.3：建立測試用 archive HTML 輸入

從現有 live thread HTML 中取一個含 MP4/WebM 的串作為測試輸入：

```bash
# 找一個含 player.php 連結的 live thread HTML
grep -l 'player\.php' /srv/majeur/virtuelles/res/*.html 2>/dev/null | head -5
# 或找 archive 封存前的 live copy（若尚存）
grep -rl 'player\.php.*v=/virtuelles/src/' /srv/majeur/virtuelles/res/ 2>/dev/null | head -3
```

複製一個 live thread HTML 到 staging 工作目錄：

```bash
cp /srv/majeur/virtuelles/res/THREAD_ID.html \
   ~/codex-test/projects/zawarudo-board/staging/test_input.html
```

### 步驟 4.4：撰寫最小測試腳本（模擬 archiveThread rewrite）

由於 `archiveThread()` 依賴資料庫和完整 bootstrap，最小驗證可改為只測試字串替換邏輯本身：

```php
<?php
// test_player_rewrite.php
// 唯讀測試：驗證 player.php?v= rewrite 邏輯
// 不連資料庫，不寫入任何 production 路徑

$input_file = $argv[1] ?? 'test_input.html';
if (!file_exists($input_file)) {
    die("Input file not found: $input_file\n");
}

$content = file_get_contents($input_file);

// 統計 rewrite 前的數量
$before_live    = substr_count($content, 'player.php?v=/virtuelles/src/');
$before_archive = substr_count($content, 'player.php?v=/virtuelles/archive/src/');

echo "=== Before rewrite ===\n";
echo "player.php?v=/virtuelles/src/         : $before_live\n";
echo "player.php?v=/virtuelles/archive/src/ : $before_archive\n\n";

// 套用修補邏輯（完全複製方案 A 的程式碼）
$content = str_replace(
    'player.php?v=/virtuelles/src/',
    'player.php?v=/virtuelles/archive/src/',
    $content
);

// 統計 rewrite 後的數量
$after_live    = substr_count($content, 'player.php?v=/virtuelles/src/');
$after_archive = substr_count($content, 'player.php?v=/virtuelles/archive/src/');

echo "=== After rewrite ===\n";
echo "player.php?v=/virtuelles/src/         : $after_live\n";
echo "player.php?v=/virtuelles/archive/src/ : $after_archive\n\n";

// 驗證
if ($before_live > 0 && $after_live === 0 && $after_archive === $before_live) {
    echo "✅ PASS: 所有 player.php live src 連結已改寫為 archive src\n";
} elseif ($before_live === 0) {
    echo "⚠️  SKIP: 此 HTML 不含 player.php live src 連結（無 MP4/WebM 或已正確）\n";
} else {
    echo "❌ FAIL: rewrite 不完整\n";
    echo "  Before live: $before_live, After live: $after_live, After archive: $after_archive\n";
}

// 確認圖片連結未被誤觸
$img_live_count = substr_count($content, 'href="/virtuelles/src/');
echo "\n=== 圖片連結保護確認 ===\n";
echo "href=/virtuelles/src/ 數量（應 = 0，因為應已被 href rewrite 改掉）: $img_live_count\n";
```

執行測試：

```bash
cd ~/codex-test/projects/zawarudo-board/staging/
php test_player_rewrite.php test_input.html
```

### 步驟 4.5：若有 staging 環境（PHP + 資料庫）

若有完整 staging 環境，可直接：

1. 將修補後的 `archive.php` 複製到 staging 環境的 `inc/` 目錄。
2. 在 staging board 上觸發一次封存操作（mod 頁面或 PHP CLI）。
3. 檢查 staging 的 `archive/res/THREAD_ID.html` 是否含 `player.php?v=/virtuelles/archive/src/`。

---

## 5. 是否需要批次修復既有 197 個 HTML

**是，需要批次修復——但不是現在，且必須在備份後進行。**

### 為何需要修復

- 修補 `archive.php` 只影響**未來**封存的串，現有 197 個 HTML 不會自動更新。
- 若後續遷移移除 `/mnt/debian3/virtuelles/src/`（live 媒體），197 個 HTML 的播放器連結將全部失效，即使 archive/src 下有正確複本。
- 批次修復是 Phase 4 Cutover 的必要前置作業。

### 何時修復

```
時序：

1. archive.php 修補在 staging 驗證通過
2. Production archive.php 修補上線（未來封存串正確）
3. ← 批次修復在此時執行
4. Phase 4 Cutover（遷移媒體路徑）
```

批次修復應在步驟 3 執行，而非更早，以避免在修補邏輯未驗證前就改動生產 HTML。

---

## 6. 批次修復的 Dry-Run 指令

### 必要前置：備份

```bash
# 在執行任何修復前，先備份所有 archive HTML
# 建議備份到工作目錄，不放在 production 路徑
BACKUP_DIR=~/codex-test/projects/zawarudo-board/staging/archive_html_backup_$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"
cp -a /srv/majeur/virtuelles/archive/res/*.html "$BACKUP_DIR/"
echo "備份完成：$(ls "$BACKUP_DIR" | wc -l) 個 HTML 檔案"
echo "備份路徑：$BACKUP_DIR"
```

### Dry-Run 指令（不修改任何檔案）

```bash
# Dry-run：列出受影響的 HTML 及替換預覽（grep + sed -n）

# 1. 確認受影響檔案數
grep -l 'player\.php?v=/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：197（與已知數量相符）

# 2. 列出受影響檔案名稱
grep -l 'player\.php?v=/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/*.html

# 3. 確認替換字串正確（dry-run，只印出，不寫入）
grep -oh 'player\.php?v=/virtuelles/src/[^"&]*' \
  /srv/majeur/virtuelles/archive/res/*.html | head -20
# 確認格式與預期一致

# 4. sed dry-run（只印到 stdout，不修改檔案）
sed 's|player\.php?v=/virtuelles/src/|player.php?v=/virtuelles/archive/src/|g' \
  /srv/majeur/virtuelles/archive/res/SAMPLE_THREAD.html \
  | grep 'player\.php' | head -10
# 確認替換後的輸出正確

# 5. 確認非 player.php 的 src 路徑不受影響
grep 'src="/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/SAMPLE_THREAD.html | wc -l
# 預期：0（圖片連結應已被 archiveThread 正確改寫為 archive/src）

# 6. 替換後的驗證預覽
sed 's|player\.php?v=/virtuelles/src/|player.php?v=/virtuelles/archive/src/|g' \
  /srv/majeur/virtuelles/archive/res/SAMPLE_THREAD.html \
  | grep -c 'player\.php?v=/virtuelles/src/'
# 預期：0

sed 's|player\.php?v=/virtuelles/src/|player.php?v=/virtuelles/archive/src/|g' \
  /srv/majeur/virtuelles/archive/res/SAMPLE_THREAD.html \
  | grep -c 'player\.php?v=/virtuelles/archive/src/'
# 預期：原本含有的數量
```

### 實際執行指令（需明確授權後才執行）

```bash
# ★ 以下指令會修改 production HTML，需明確授權後才執行 ★
# 確保備份已完成再執行

# 批次替換全部受影響 HTML（in-place）
find /srv/majeur/virtuelles/archive/res/ -name "*.html" -exec \
  sed -i 's|player\.php?v=/virtuelles/src/|player.php?v=/virtuelles/archive/src/|g' {} \;

# 執行後立即驗證
grep -r 'player\.php?v=/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：0

grep -r 'player\.php?v=/virtuelles/archive/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：≥ 197（原本的數量）
```

---

## 7. 驗證方式

### 7.1 修補 archive.php 後的功能驗證（Staging）

**測試 A：最小字串替換腳本**

```bash
php test_player_rewrite.php test_input.html
# 預期輸出：✅ PASS
```

**測試 B：完整封存流程（若有 staging 環境）**

1. 在 staging 板上發一個含 MP4/WebM 附件的測試串。
2. 觸發封存。
3. 確認 `staging/archive/res/THREAD.html` 的狀態：

```bash
# 不應存在：
grep 'player\.php?v=/virtuelles/src/' staging/archive/res/THREAD.html
# 預期：no match（0 行）

# 應存在：
grep 'player\.php?v=/virtuelles/archive/src/' staging/archive/res/THREAD.html
# 預期：有結果
```

4. 在瀏覽器開啟 staging archive 頁面，確認 `player.php` 可正確載入影片（需 staging server 有對應路徑）。

### 7.2 批次修復後的驗證

```bash
# Step 1：確認 live src 連結已清零
grep -r 'player\.php?v=/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：0

# Step 2：確認 archive src 連結數量合理（≥197）
grep -r 'player\.php?v=/virtuelles/archive/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：≥ 197

# Step 3：抽樣確認替換後 HTML 的結構合理性（player 頁面存在）
SAMPLE=$(grep -l 'player\.php?v=/virtuelles/archive/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | head -3)
for f in $SAMPLE; do
  echo "=== $f ==="
  grep 'player\.php' "$f"
done

# Step 4：確認圖片連結未被誤觸（應無 /virtuelles/src/ 直接連結，因本來就已被改寫）
grep -r 'href="/virtuelles/src/' \
  /srv/majeur/virtuelles/archive/res/*.html | wc -l
# 預期：0（圖片本來就已被 archiveThread 正確改寫）

# Step 5：在瀏覽器開啟 2–3 個已修復的封存串，手動確認 player.php 能正確載入影片
# URL 形式：https://majeur.zawarudo.org/virtuelles/archive/res/THREAD.html
```

### 7.3 Production 上線後的驗證（archive.php 修補後，未來封存串）

```bash
# 封存一個含影片的串後，確認新的 archive HTML 正確
LATEST_ARCHIVE=$(ls -t /srv/majeur/virtuelles/archive/res/*.html | head -1)
grep 'player\.php' "$LATEST_ARCHIVE"
# 預期：player.php?v=/virtuelles/archive/src/... （不應含 /virtuelles/src/）
```

---

## 8. Rollback 方式

### 8.1 archive.php 修補的 Rollback

**前提：在修補前備份原始 archive.php。**

```bash
# 修補前備份（應在套用修補前執行）
cp /srv/majeur/inc/archive.php \
   ~/codex-test/projects/zawarudo-board/staging/archive.php.bak.$(date +%Y%m%d_%H%M%S)
```

若需 rollback：

```bash
# 還原原始 archive.php（需授權）
cp ~/codex-test/projects/zawarudo-board/staging/archive.php.bak.TIMESTAMP \
   /srv/majeur/inc/archive.php
```

**影響：** rollback 後，archive.php 恢復原狀，未來封存串再次產生錯誤的 player.php 路徑。已封存的串不受影響（修補不改寫已存在的 HTML）。

### 8.2 批次修復 HTML 的 Rollback

**前提：備份原始 HTML（第 6 節備份步驟）。**

```bash
# 從備份還原全部 archive HTML（需授權）
cp ~/codex-test/projects/zawarudo-board/staging/archive_html_backup_TIMESTAMP/*.html \
   /srv/majeur/virtuelles/archive/res/
```

**影響：** 還原後，197 個 HTML 重回錯誤的 player.php 路徑。若 rollback 觸發的原因是誤觸其他欄位，需重新確認替換字串的精確性。

### 8.3 Rollback 觸發條件

| 條件 | 處置 |
|---|---|
| archive.php 修補後，封存觸發 PHP Fatal Error | 立即還原 archive.php |
| archive.php 修補後，新封存串的 HTML 異常（非 player.php 連結被錯誤改寫） | 立即還原 archive.php，重新確認替換字串 |
| 批次修復後，某些 archive 頁面版面損壞 | 還原 HTML 備份，檢查是否有非 player.php 的路徑被誤觸 |
| 批次修復後，player.php 播放仍失敗（404） | 確認 archive/src 媒體檔案是否存在，若存在則問題不在 HTML |

---

## 9. 風險評估

### 高風險

| 風險 | 說明 | 緩解 |
|---|---|---|
| 批次修復前未備份 | HTML 損壞後無法回復 | 備份是強制前置步驟，未備份不得執行 sed |
| sed 字串誤觸非 player.php 連結 | 若 `/virtuelles/src/` 出現在其他脈絡中 | dry-run 第 5 步驗證；字串 `player.php?v=/virtuelles/src/` 在 HTML 中高度專一 |
| 修補未生效（靜默失敗） | 若 config 變數路徑與假設不符（方案 B 風險高） | 使用方案 A（hardcode 字串）；以 test 腳本驗證 |

### 中風險

| 風險 | 說明 | 緩解 |
|---|---|---|
| archive.php 行號與文件記錄不符 | Production 版本可能在文件記錄後有所更動 | 執行修補前以 `grep -n 'str_replace' archive.php` 確認插入位置 |
| featureThread() 有相同問題 | featured 或 mod_archive 串也可能含錯誤 player 路徑 | 在 staging 驗證階段同步確認（見附錄） |
| 批次修復後 player.php 仍 404 | HTML 已修復但 archive/src 媒體不存在 | 此問題不在本修補範圍，需另行確認 archive/src 複本完整性 |
| php CLI 版本與 nginx/fpm 版本不同 | test 腳本通過但 production PHP 行為不同 | staging 同時以 web request 測試 |

### 低風險

| 風險 | 說明 | 緩解 |
|---|---|---|
| archive.php rewrite 邏輯在未來 code 更新中被覆蓋 | 若有人更新 archive.php 但未保留此修補 | 將修補記錄在 DECISIONS.md；實施時加入簡短 comment 說明原因 |
| 測試串沒有 MP4/WebM | 無法觸發 player.php 連結測試路徑 | 明確選擇已知含影片的 live 串作為 staging 測試輸入 |

---

## 實施順序總結

```
Phase 2（對應 ARCHIVE_MIGRATION_MASTER_PLAN.md）：

Step 1  建立工作複本
        cp /srv/majeur/inc/archive.php staging/inc/archive.php

Step 2  套用修補（方案 A）至複本

Step 3  執行字串替換測試腳本，確認 PASS
        php test_player_rewrite.php test_input.html

Step 4  （若有 staging 環境）完整封存流程測試
        觸發封存 → 確認 archive HTML → 瀏覽器驗證

Step 5  ← 取得授權 → 備份 production archive.php
        cp /srv/majeur/inc/archive.php staging/archive.php.bak.DATE

Step 6  ← 取得授權 → 將修補套用到 production archive.php

Step 7  監控下一次封存觸發，確認新 HTML 正確

Step 8  ← 取得授權 → 備份現有 825 個 archive HTML
        cp -a /srv/majeur/virtuelles/archive/res/*.html BACKUP_DIR/

Step 9  執行 dry-run（第 6 節全部 dry-run 指令）

Step 10 ← 取得授權 → 執行 sed 批次修復

Step 11 驗證（第 7.2 節全部驗證指令）+ 瀏覽器抽樣確認

Phase 2 完成標準：
  ✅ grep -r 'player\.php?v=/virtuelles/src/' archive/res/*.html → 0 行
  ✅ grep -r 'player\.php?v=/virtuelles/archive/src/' archive/res/*.html → ≥ 197 行
  ✅ 新封存的串不再產生錯誤路徑
  ✅ 備份存在且可還原
```

---

## 附錄：featureThread() 的同類風險確認

`ARCHIVE_VIDEO_PLAYER_PATH_REVIEW.md` 指出 `featureThread()` 執行類似的路徑 rewrite，但未確認是否也漏掉 `player.php?v=`。

在 staging 測試時一併確認：

```bash
# 確認 featured 路徑（若存在）
find /srv/majeur -name "*.html" -path "*/featured/*" \
  -exec grep -l 'player\.php?v=/virtuelles/src/' {} \; 2>/dev/null

# 若有 mod_archive 路徑也一併確認
find /srv/majeur -name "*.html" -path "*/mod_archive/*" \
  -exec grep -l 'player\.php?v=/virtuelles/src/' {} \; 2>/dev/null
```

若 featured 或 mod_archive 頁面也受影響，需在 `featureThread()` 中加入相同的 str_replace，並納入批次修復範圍。此確認應在 Phase 2 Step 4 的 staging 驗證中一併完成。
