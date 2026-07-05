# TECHNICAL_DEBT

> 狀態：**大綱版（OUTLINE）**。依 `PIXMICAT_MODERNIZATION_CHARTER.md` 建立。
> 本檔盤點技術債並分級，條目待主人勾選後再逐項展開（含修復方案、遷移/回滾）。
> 撰寫日期：2026-06-23。僅文件，未改動 production。
> 證據來源：`.ai/` 既有交接文件與 `CATALOG_MODE_PHASE1_ANALYSIS_20260623.md`、`SESSION_LOG.md`。

---

## 0. 分級方法（Ranking Method）

每項以四維評分（L=低 / M=中 / H=高）：
- **Severity**（嚴重度：對使用者/資料/營運的衝擊）
- **Complexity**（修復技術複雜度）
- **Risk**（修復過程的破壞風險）
- **Effort**（估計工時）

## 1. 技術債登記表（Debt Register，摘要）

`Obj` = 對映 `PIXMICAT_LONG_TERM_BLUEPRINT.md` 的長期目標 A–H。

| # | 項目 | 類別 | Obj | Sev | Cmplx | Risk | Effort | 證據 |
|---|---|---|---|---|---|---|---|---|
| D1 | Password-based 管理、無帳號/角色制 | 安全/審核 | B | H | H | M | H | OVERVIEW、charter |
| D2 | 無稽核日誌（誰刪了什麼無法回溯） | 審核/透明 | B,G | H | M | M | M | nginx HANDOFF |
| D3 | 板間檔案漂移（owner/mode/設定不一致） | 維護性 | A | M | L | M | M | SESSION_LOG（64/config.php www-data 644 阻擋 apply） |
| D4 | 靜態頁 + thread cache 一致性（remake/cache 手動易漏） | 營運 | A,F | M | M | H | M | CURRENT_STATUS（國旗/隱圖多次 cache-bust） |
| D5 | 檔案權限模型混亂（`nobody:nogroup` 目錄、perl -i 失敗） | 營運/維護 | A,F | M | L | M | L | SESSION_LOG |
| D6 | SQLite 限制（並發寫入、跨板查詢、備份） | 資料庫 | C | M | H | H | H | charter、PIXMICAT_NOTES |
| D7 | mod_catalog 未用 `.file-thumb` 縮圖契約 | 維護性/UX | D | L | L | L | L | CATALOG 分析（最小修復：加 class） |
| D8 | Archive 影片 player 路徑 bug（197 檔指向 /virtuelles/src/） | 正確性 | H | M | L | M | M | ARCHIVE_VIDEO_PLAYER_*、DECISIONS |
| D9 | 無 Git 版本控管（/srv/majeur 與 konomi 皆非 repo） | 維護/復原 | F | H | M | M | M | GIT_MIGRATION_PLAN |
| D10 | error.log 權限警告（lib_simplelogger 寫入失敗） | 營運/觀測 | F | L | L | L | L | SESSION_LOG remake 警告 |
| D11 | 2cha-core 半完成整合分支（懸置） | 維護性 | A | L | M | L | M | CURRENT_STATUS |
| D12 | Markdown 模組已長出多語法，缺回歸測試 | 維護性 | A,F | L | M | M | M | NEXT_ACTIONS |
| D13 | 觀測性不足（無集中日誌/告警、nginx log 2.2G 無輪替策略） | 營運 | F | M | M | L | M | STORAGE_AUDIT |
| D14 | 儲存架構：archive 媒體 ~40G 綁 Linode block storage | 成本/營運 | H | M | H | H | H | ARCHIVE_* 系列 |
| D15 | API 缺口（Pixmicat 無 mod_api，schema 未定） | 功能/架構 | E | M | M | M | M | API_PLAN_*、OPEN_QUESTIONS |

> 表為大綱；每列待展開為獨立小節（現況→根因→修復選項→遷移→回滾→驗收）。

## 2. 依類別分組（待展開）

### 2.1 Legacy 架構（Legacy Architecture）
- D6 SQLite、D11 2cha-core、靜態生成模型的耦合點、模組載入機制。

### 2.2 安全（Security）
- D1 密碼制管理、D2 缺稽核、honeypot 反垃圾現況、CAPTCHA 模組、nginx 跨板濫用事件（123.98.38.172）。

### 2.3 維護性（Maintainability）
- D3 板間漂移、D5 權限、D7 catalog 契約、D9 無 Git、D12 缺測試。

### 2.4 營運風險（Operational Risk）
- D4 cache/remake 一致性、D10 log 權限、D13 觀測性、備份/還原缺口。

### 2.5 效能瓶頸（Performance）
- thread cache 重建成本、靜態頁 remake 全量重生、D14 媒體儲存 I/O 與頻寬。

## 3. 優先處理建議（Top Picks，待主人確認）

- **先低風險高槓桿**：D7（catalog 加 class，1 行）、D3/D5（權限正規化）、D10（log 權限）。
- **高價值需規劃**：D9（Git baseline）、D2（稽核日誌設計）、D1（帳號/角色制）。
- **需先量測再決策**：D14（archive 流量量測後選 NAS/R2）、D6（MariaDB 遷移）。

## 4. 與 ROADMAP 對映

- Phase 1 收 D3/D5/D7/D10/D4/D13；Phase 2 收 D7/D12/D15/UX；Phase 3 收 D1/D2/D6；Phase 4 收 D14/搜尋/DR。
- 詳見 `ROADMAP.md`。
