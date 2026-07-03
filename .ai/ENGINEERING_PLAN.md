# ENGINEERING_PLAN — Pixmicat Modernization Engineering Plan v1

> 定位：介於 `PROJECT_VISION.md`（願景）與 `ROADMAP.md`（分期）之間的**戰術執行計畫**，
> 涵蓋未來 6–12 個月。**不重複**願景哲學、技術債清單、交接紀錄；以引用代替複製
> （願景→VISION §／目標→藍圖 A–H／技術債→`TECHNICAL_DEBT.md` D1–D15／落地階段→ROADMAP §0.1）。
> 建立日期：2026-06-23。僅文件，未改動任何 production。

---

## 1. Executive Summary

- **系統狀態**：三塊活躍板 `00/02/64` 線上穩定運作；近期數項前端/排序現代化已上線並驗收。架構仍為 PHP + 靜態 HTML 生成 + 模組（PIO/SQLite），符合藍圖「保留可用、漸進演進」立場。
- **近期方向**：先把**地基**（版控 F、權限一致 A、部署可重現 F）補好，再推**低風險高槓桿**前端收斂（Catalog D），之後才進入需要量測或動資料/權限的中長期項目（API E、帳號制 B、DB C、儲存 H）。
- **本計畫用途**：給出明確的**優先序、相依關係、90 天具體計畫、延後清單與成功指標**，作為後續工程決策依據。它本身不批准任何 production 變更——動 production 仍需主人逐項核可。

## 2. Current Modernization Status（已完成、已上線）

> 細節見 `CURRENT_STATUS.md` / `SESSION_LOG.md`，此處僅列里程碑，不展開。

- Thread Ordering Rework Phase 2（Autosage）— 三板 `MAX_RES=300`、`MAX_AGE_TIME=0`、`removePosts()` rank-based 重算。
- Frontend SAGE UI Removal（保留 honeypot）。
- Thread Card 底部 [回應] 按鈕。
- Thumbnail Hide Mode v3（關閉／看板娘／模糊／黑圖 選單）。
- 國旗架構遷移（emoji→`.country-flag` PNG，Phase A 驗收；Phase B 僅草案）。
- Markdown 模組 1.6.0-palette。
- Governance / Documentation 框架（含本輪 VISION/TECHNICAL_DEBT/ROADMAP/藍圖對映）。

→ 含意：**前端體驗層與排序邏輯已現代化一輪**；尚未觸及的是地基（版控/部署/權限一致）與後端（API/帳號/DB/儲存）。

## 3. Engineering Priorities

排序原則：**先降風險與不一致 → 再補一致性與工具 → 最後動資料與權限**；每升一級，破壞風險與相依複雜度提高。

### Priority 0 — 立即（低風險、地基、可快速見效）
- **P0-1 Git baseline（唯讀 inventory 起步）** — D9 / 目標 F。先盤點、`.gitignore`、staging 建 repo；**不**在 production `git init`。
- **P0-2 檔案權限正規化** — D3/D5 / 目標 A,F。三板 owner/group/mode 統一 `linne056:www-data 664`；apply 前置檢查改為「同時驗證內容＋寫入權限」。
- **P0-3 Catalog `.file-thumb` 繼承** — D7 / 目標 D。`mod_catalog.php` 的 `<a>` 加 `class="file-thumb"`（**勿**加 `class="img"`）。
- **P0-4 error.log 權限修復** — D10 / 目標 F。消除 `lib_simplelogger` 寫入警告。

排序原因：這四項風險最低、互不阻擋、且為後續一切提供「可追溯、可重現、一致」的地基。

### Priority 1 — 近期（一致性與工具，1–3 個月）
- **P1-1 Catalog Modernization Phase 1 全做** — D7 / 目標 D。`css/catalog-mode.css` 取代 inline、RWD 格狀。
- **P1-2 Cache/remake SOP 標準化** — D4 / 目標 A,F。沿用 `REMAKE_RUNBOOK_20260622.md` 收斂流程。
- **P1-3 Markdown 回歸測試套件** — D12 / 目標 A。URL/錨點/實體/CJK/巢狀/多行。
- **P1-4 觀測性基線** — D13 / 目標 F。nginx log 輪替、錯誤集中。

排序原因：地基穩了之後，先消除「每次改版手動 cache-bust 易漏」「無回歸測試」這類維護性風險。

### Priority 2 — 中期（需先決策或審計，3–6 個月）
- **P2-1 Pixmicat 唯讀 API Phase 1** — D15 / 目標 E。`/00/api/latest|thread|post`；**前置**：API schema 目標拍板（4chan/Bazukachan/native）＋ Pixmicat 路由/模組審計。
- **P2-2 Catalog Phase 2** — 目標 D。現代呈現、行動體驗、可選 thread metadata。

### Priority 3 — 長期（動資料/權限，需遷移+回滾設計，6–12 個月+）
- **P3-1 帳號制 + 角色制審核** — D1 / 目標 B。
- **P3-2 稽核日誌** — D2 / 目標 B,G（who/when/resource/action/result/source-IP，WORM）。
- **P3-3 Moderation Infrastructure（soft-hide/quarantine）** — 目標 G，與 `nginx-cross-board-moderation` 線銜接。
- **P3-4 MariaDB 評估與遷移** — D6 / 目標 C（先量測）。
- **P3-5 Archive 儲存永續** — D8（先修 player 路徑）→ D14 / 目標 H（先量測流量）。

## 4. Dependency Graph

```
              ┌────────────────────────────┐
              │  P0-1 Git baseline (F/D9)   │  ← 一切變更的可追溯前提
              └──────────────┬─────────────┘
                             │
              ┌──────────────▼─────────────┐
              │ P0-2 權限正規化 (A,F/D3,D5) │  ← 安全可重現的 apply 前提
              └──────────────┬─────────────┘
            ┌────────────────┼────────────────────┐
            ▼                ▼                     ▼
   P0-3/P1-1 Catalog   P1-2 remake SOP      P1-4 觀測性
     (D/D7)              (A,F/D4)             (F/D13)
            │                                      │
            ▼                                      ▼
   ┌───────────────────────┐          ┌───────────────────────┐
   │ P2-1 API Layer (E/D15)│          │ P3-3 Moderation Infra │
   │  前置：schema 決策 +   │          │  (G) ← 跨 nginx 線     │
   │       Pixmicat 審計    │          └───────────┬───────────┘
   └───────────┬───────────┘                      │
               ▼                                   ▼
   ┌───────────────────────┐          ┌───────────────────────┐
   │ P3-1 帳號/角色 (B/D1)  │─────────▶│ P3-2 稽核日誌 (B,G/D2) │
   └───────────────────────┘          └───────────────────────┘

   獨立軌（不阻擋上列，但各有前置量測）：
   P3-4 MariaDB (C/D6)        ← 前置：SQLite 限制量測
   P3-5 Archive (H/D14)       ← 前置：D8 player 修復 + 真實流量量測
```

關鍵相依：**Git（P0-1）→ 權限正規化（P0-2）→ 其餘一切**；**稽核日誌（P3-2）依賴帳號制（P3-1）**；**API（P2-1）依賴 schema 決策**；**Archive 遷移依賴 D8 修復 + 流量量測**。

## 5. Next 90 Days Plan

> 工時為粗估 person-day（PD），含 staging 與驗證；標 ⚠ 者觸及 production，需主人逐項核可後才執行。

| 項目 | 工時 | 風險 | 驗收標準 |
|---|---|---|---|
| P0-1 Git baseline inventory（唯讀→staging repo） | 2–3 PD | 低（唯讀起步，不碰 production） | 產出 `.ai/git-migration-inventory-YYYYMMDD.md`；staging repo 可 build；production 未 init |
| P0-2 ⚠ 權限正規化（三板 9 檔 → 664） | 1–2 PD | 中（需 sudo；曾因 64/config.php 受阻） | 9 檔 owner/group/mode 一致；`php -l` 全過；apply 前置檢查含寫入測試 |
| P0-3 ⚠ Catalog `.file-thumb`（00/02，64 視情況） | 0.5–1 PD | 低（單行 class；改 tpl 才需 remake） | catalog 縮圖被隱圖模式命中；格狀排版不變；桌機/行動皆驗 |
| P0-4 ⚠ error.log 權限修復 | 0.5 PD | 低 | CLI `mode=remake` 不再噴 `lib_simplelogger` 權限警告 |
| P1-2 Cache/remake SOP 文件化 | 1 PD | 低（純文件） | SOP 涵蓋何時 remake、何時清 thread cache、cache-bust 慣例 |
| P1-3 Markdown 回歸測試套件 | 2–3 PD | 低（非 production） | 測試覆蓋 URL/錨點/實體/CJK/巢狀/多行；可重跑 |
| P1-4 ⚠ nginx log 輪替策略 | 1–2 PD | 低–中 | `/var/log/nginx` 有 logrotate；磁碟占用回穩 |
| （決策）API schema 目標確認 | — | — | DECISIONS 記下 4chan/Bazukachan/native 擇一 |

90 天總估：約 **9–15 PD**，集中於 P0 全部 + P1 文件/測試類；production 觸及項全部需核可。

## 6. Deferred Work（暫不建議啟動，附原因）

- **MariaDB 遷移（C/D6）** — 延後原因：SQLite 目前穩定；藍圖明示「量測後再遷移、不倉促」。前置未完成：並發/查詢/備份量測、schema 標準化、遷移+回滾演練。
- **Archive 媒體遷移（H/D14）** — 延後原因：依藍圖須「依真實流量量測決策」；且**硬前置 D8 player 路徑修復**未做。先做 NAS rsync 鏡像（唯讀備份、先不 `--delete`）即可，不急於改 serving。
- **Cross-board Identity / 跨板統一身分（B/G）** — 延後原因：依賴帳號制（P3-1）先落地；跨板身分範圍尚未拍板。
- **2cha-core 模組整合（D11）** — 延後原因：半完成、已懸置，非現行目標。
- **國旗 Phase B（server 白名單 fallback）** — 延後原因：涉及 thread cache 一致性風險，Phase A 已滿足現況。
- **看板娘素材 / Tomari Guruguru 首頁整合** — 延後原因：素材授權與 React 整合風險，屬體驗加值非地基。

## 7. Success Metrics

| 維度 | 現況基準 | 目標訊號 |
|---|---|---|
| 維護成本 | 多為手動、板間需逐板同步 | 三板可由單一流程同步；新進維護者可循文件上手 |
| 部署流程 | 無版控、手動 cp/sudo、易漏 remake | Git 管理、staging→production 可重現、SOP 化 |
| 回滾能力 | 靠 backups 目錄人工還原 | 每次 production 變更有 backup + rollback 腳本，可一鍵還原 |
| 板間一致性 | owner/mode/設定曾漂移（64 例） | 三板權限/設定/模組版本一致且可驗證 |
| 審核透明度 | 密碼制、無稽核、刪除即消失 | 帳號/角色制 + 稽核日誌；soft-hide 可還原 |
| 技術債趨勢 | D1–D15 登記中 | 每階段關閉的 D 項數量持續 > 新增 |

## 8. Recommended Execution Order

| 階段 | 項目 | 對映 |
|---|---|---|
| **Now** | P0-1 Git baseline、P0-2 權限正規化、P0-3 Catalog `.file-thumb`、P0-4 error.log 修復 | F,A,D / D9,D3,D5,D7,D10 |
| **Next** | P1-1 Catalog Phase 1 全做、P1-2 remake SOP、P1-3 Markdown 測試、P1-4 觀測性；並拍板 API schema | D,A,F / D7,D4,D12,D13,D15 |
| **Later** | P2-1 唯讀 API Phase 1、P2-2 Catalog Phase 2、啟動帳號/角色制設計（P3-1） | E,D,B / D15,D1 |
| **Future** | P3-2 稽核日誌、P3-3 Moderation infra、P3-4 MariaDB（量測後）、P3-5 Archive（D8 後+量測後） | B,G,C,H / D2,D6,D8,D14 |

> 此排序為工程決策依據；任一 production 變更仍以主人逐項核可為準，並遵守
> 「設計→風險→遷移→回滾→驗證」五要件（見 `PIXMICAT_LONG_TERM_BLUEPRINT.md` Documentation First）。
