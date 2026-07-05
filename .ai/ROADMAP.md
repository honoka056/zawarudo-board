# ROADMAP

> 狀態：**大綱版（OUTLINE）**。依 `PIXMICAT_MODERNIZATION_CHARTER.md` 建立。
> 分期路線圖骨架；每個工作項待主人勾選後展開為（效益／風險／遷移路徑／回滾）四要件。
> 撰寫日期：2026-06-23。僅文件，未改動 production。

---

## 0. 原則

- 漸進、可逆、低干擾；每個重大項目都要有 Benefits / Risks / Migration / Rollback。
- 每階段「先量測、先 staging、再 production」；production 變更需主人明確核可。
- 對映技術債編號見 `TECHNICAL_DEBT.md`（D1–D15）。
- 對映長期藍圖目標見 `PIXMICAT_LONG_TERM_BLUEPRINT.md`（A–H）。

## 0.1 藍圖目標 A–H ↔ Phase ↔ 技術債 對映

| 目標 | 藍圖標題 | 主要落地階段 | 相關債 |
|---|---|---|---|
| A | Unified Multi-Board Platform | Phase 1（→2 持續） | D3, D4, D5, D11, D12 |
| B | Modern Administration System（帳號/角色/稽核） | Phase 3 | D1, D2 |
| C | Database Modernization（MariaDB） | Phase 3（量測後） | D6 |
| D | Catalog Modernization | Phase 1→2→3 | D7 |
| E | Public API Layer | Phase 2 | D15 |
| F | Version Control & Deployment | Phase 1（→持續） | D9, D10, D4, D5, D12, D13 |
| G | Moderation Infrastructure（soft-hide/quarantine） | Phase 3→4（跨 nginx 線） | D2 |
| H | Storage & Archive Sustainability | Phase 4（先量測） | D8, D14 |

> 藍圖明示：C（DB）與 H（儲存）皆「先量測再決策、不可倉促」；G 預設可逆（soft-hide 優先於刪除）。

---

## Phase 1 — 穩定化（Stabilization）

目標：不改使用者體驗下，收斂不一致、補齊基本觀測與版本控管。

- [ ] **檔案權限正規化**（D3/D5）：三板 owner/group/mode 統一為 `linne056:www-data 664`，apply 前置檢查改為「同時驗證內容與寫入權限」。
- [ ] **Catalog Mode Phase 1**（D7）：`mod_catalog.php` 的 `<a>` 加 `class="file-thumb"` 繼承隱圖模式；**勿**加 `class="img"`（會破壞格狀排版）；改 tpl 才需 `mode=remake`。
- [ ] **error.log 權限修復**（D10）：消除 `lib_simplelogger` 寫入警告。
- [ ] **Cache/remake 一致性**（D4）：整理 cache-bust 與 remake SOP（沿用 `REMAKE_RUNBOOK_20260622.md`）。
- [ ] **日誌/觀測基線**（D13）：nginx log 輪替策略、錯誤集中。
- [ ] **Git baseline 啟動**（D9）：依 `GIT_MIGRATION_PLAN.md` 先做唯讀 inventory（不在 production `git init`）。
- 驗收：三板行為一致、靜態頁可重生且可驗證、log 不再噴權限錯。

## Phase 2 — 現代化（Modernization）

目標：在既有架構上補功能與一致性。

- [ ] **Catalog 現代化續作**：格狀 RWD、`css/catalog-mode.css` 取代 inline CSS。
- [ ] **Markdown 回歸測試**（D12）：URL/錨點/實體/CJK/巢狀/多行語法測試套件。
- [ ] **API 層 Phase 1**（D15）：Pixmicat 唯讀端點（`/00/api/latest|thread|post`），schema 對齊 4chan / Bazukachan 擇一並記入 DECISIONS。
- [ ] **行動端/漸進增強**：隱圖模式、回應按鈕等行動互動測試。
- [ ] **部署流程改善**：staging→production 的可重現步驟與備份慣例。
- 驗收：API 唯讀可用且有契約文件；catalog 在桌機/行動皆驗證。

## Phase 3 — 平台演進（Platform Evolution）

目標：動到資料與權限的較大改變，全部需遷移/回滾設計。

- [ ] **帳號制 + 角色制審核**（D1）：參考 vichan admin/mod/janitor，取代純密碼制。
- [ ] **稽核日誌**（D2）：記錄 who/when/resource/action/result/source-IP，WORM 防竄改、職責分離。
- [ ] **MariaDB 遷移評估**（D6）：SQLite 限制量測 → schema 標準化 → 遷移/回滾演練。
- [ ] **多板管理**：跨板一致設定與工具。
- 驗收：審核動作可回溯且可還原；DB 遷移有可回滾路徑與資料校驗。

## Phase 4 — 長期可持續（Long-Term Sustainability）

目標：成本、容量、災難復原與搜尋。

- [ ] **Archive 媒體儲存策略**（D14）：先量測 `/virtuelles/archive/src/` 真實流量 → NAS rsync 鏡像（先不 `--delete`）→ 視情況 nginx proxy/cache 或 R2；先修 archive player 路徑 bug（D8）再考慮搬遷或刪除 Linode 副本。
- [ ] **災難復原計畫**：備份目標/保留策略、還原演練。
- [ ] **搜尋基礎建設**：評估是否需要公開搜尋 API。
- [ ] **服務拆分/跨板管理**：nginx 跨板審核（Phase 1 觀測→Phase 4 application soft-hide）。
- 驗收：有可演練的 DR、archive 成本下降且服務不中斷。

---

## 跨線備註

- `nginx-cross-board-moderation` 是橫跨 Pixmicat 與 Bazukachan 的基礎設施線，其自身 4 階段計畫見該專案 `HANDOFF.md`；本路線圖只在 Phase 1（觀測/限流）與 Phase 4（application soft-hide）引用，不混入 Pixmicat 內部債。
- Bazukachan API 與 Git 遷移為**另一條線**，本檔不展開，見 `API_PLAN_BAZUKACHAN.md`、`GIT_MIGRATION_PLAN.md`。

## 開放決策（待主人定）

- API schema 相容目標：4chan / Bazukachan / Pixmicat-native？
- MariaDB 是否進入正式排程，或維持「量測後再議」？
- Archive 媒體：NAS-only 鏡像 / NAS-origin proxy / R2 / 混合？
- 帳號制審核的範圍：單板還是跨板統一身分？
