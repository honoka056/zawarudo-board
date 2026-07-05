# PROJECT_VISION

> 狀態：**大綱版（OUTLINE）**。本檔依 `PIXMICAT_MODERNIZATION_CHARTER.md` 建立。
> 章節為骨架＋重點條列，待主人勾選後再逐節展開為完整內容。
> 撰寫日期：2026-06-23。僅文件，未改動任何 production。

---

## 0. 文件目的

- 定義 Pixmicat / Konomi（`/var/www/konomi`，活躍板 `00/02/64`）的長期現代化北極星。
- 與 Bazukachan / Zawarudo Board（`/srv/majeur`）為**分離專案線**，本文件聚焦 Pixmicat，跨線項目（如 nginx 跨板審核）明確標註。
- 對齊憲章「保留體驗與社群文化、漸進現代化、避免重寫」的核心立場。

## 1. 長期目標（Long-Term Goals）

- 讓一個近 20 年的引擎能**可靠、可持續、可維護**地再運作多年。
- 維持既有使用者體驗與社群文化（看板娘、國旗、Markdown、隱圖模式等已成風格）。
- 降低營運風險、改善審核工具、提升透明度、統一板間行為。
- 待展開：量化的成功指標（onboarding 時間、部署可重現性、審核可回溯率）。

## 2. 核心原則（Core Principles）

- **漸進優於重寫**：以 Infinity Next（Laravel 重寫未完成而失敗）為反例。
- **靜態生成保留**：沿用「靜態 HTML + 動態 PHP 提交/審核」模型（與 vichan 同源），不輕易改為全動態渲染。
- **文件即真實來源**：延續既有 Governance Policy，所有決策進 `DECISIONS.md`。
- **可逆優先**：審核預設 soft-hide/quarantine 而非永久刪除（對齊 nginx 跨板審核 HANDOFF）。
- **板間一致**：`00/02/64` 同步維護，避免 board-specific 漂移。
- 待展開：每條原則對應的「禁止事項」清單。

## 3. 架構方向（Architectural Direction）

- 短期：保留 Pixmicat 模組機制（`module/mod_*.php`）與 PIO 資料層，**先補測試與文件邊界**再談結構調整。
- 中期：抽出一致的縮圖契約（`.file-thumb`）、標準化模板載入與 cache-bust、收斂 catalog/thumbnail 行為。
- 長期：評估 SQLite→MariaDB、API 層、帳號制審核、稽核日誌；但每步都要有遷移/回滾。
- 外部對照：LynxChan 的「JSON 化全功能 + 模組化前端」是參考方向，但**不作為替換目標**。
- 待展開：現況架構圖 vs 目標架構圖（ASCII）。

## 4. 使用者體驗哲學（UX Philosophy）

- 不破壞老使用者的肌肉記憶；新功能以「可選、可關閉」為主（如隱圖模式的多模式選單）。
- 行動裝置可用性與漸進增強（progressive enhancement）：JS 失效時頁面仍可讀。
- 視覺風格延續（國旗、ID 顏色、Markdown 調色盤）。
- 待展開：行動端、無障礙（a11y）、效能預算的具體標準。

## 5. 審核哲學（Moderation Philosophy）

- 從 password-based 走向 account-based + role-based（參考 vichan admin/mod/janitor 三級）。
- 預設可逆（soft-hide/quarantine），保留原文、IP、UA、檔案 metadata 供還原與風險回饋。
- 透明度：稽核日誌記錄「誰、何時、對什麼資源、做了什麼、結果、來源 IP」（WORM 防竄改原則）。
- nginx 作為**第一層請求級控制**（封鎖/限流/記錄），內容決策留在應用層或審核服務。
- 待展開：權限矩陣草案、跨板審核與單板審核的邊界。

## 6. 非目標（Non-Goals）

- 不把 Pixmicat 改造成另一個平台（不遷移到 LynxChan/vichan）。
- 不做大爆炸式重寫。
- 不為了現代化而破壞既有 URL、靜態頁、cache 契約。

## 6.1 長期目標 A–H（源自 `PIXMICAT_LONG_TERM_BLUEPRINT.md`）

頂層藍圖將方向收斂為 8 大目標；本文件哲學服務於這些目標，落地對映見 `ROADMAP.md` §0.1。

- **A. Unified Multi-Board Platform** — 板間一致行為/審核標準/工具/部署，仍容許 board-specific 客製。
- **B. Modern Administration System** — 帳號制、角色權限、稽核日誌、操作歷史、審核透明（參考 vichan/LynxChan，不照抄）。
- **C. Database Modernization** — SQLite→MariaDB，一致 schema、跨板管理；**量測後再遷移、不倉促**。
- **D. Catalog Modernization** — Phase 1 隱圖相容/RWD/縮圖一致 → Phase 2 現代呈現 → Phase 3 進階篩選排序；避免過重 JS。
- **E. Public API Layer** — 唯讀端點（boards/catalog/threads/posts/latest），API 穩定性視為長期相容契約。
- **F. Version Control & Deployment** — Git 管理、可重現部署、staging、自動備份、標準回滾；每次 production 變更可追溯。
- **G. Moderation Infrastructure** — soft-hide/quarantine/跨板審核/濫用追蹤/還原；**刪除不應為預設動作**。
- **H. Storage & Archive Sustainability** — NAS 鏡像/archive proxy/物件儲存/混合/DR；**依真實流量量測決策**。

## 7. 與其他文件的關係

- 頂層藍圖（top-level reference）→ `PIXMICAT_LONG_TERM_BLUEPRINT.md`
- 技術債細節 → `TECHNICAL_DEBT.md`
- 分期落地 → `ROADMAP.md`
- 既有決策 → `DECISIONS.md`、未解問題 → `OPEN_QUESTIONS.md`

---

## 附錄：外部 imageboard 研究摘要（2026-06-23）

| 引擎 | 技術棧 | DB | 狀態 | 對本案啟示 |
|---|---|---|---|---|
| LynxChan | NodeJS | MongoDB | 維護中 | 全功能 JSON-RPC、模組化前端；現代化方向參考，非替換目標 |
| vichan / lainchan | PHP | MySQL | 維護中 | 靜態生成 + 動態 PHP，與 Pixmicat 最相近；角色制審核 `mod.php` |
| Infinity Next | PHP/Laravel | RDBMS | 半棄置 | 重寫失敗反例（授權爭議＋CAPTCHA），佐證「避免重寫」 |
| meguca / doushio | Go / NodeJS | RethinkDB/Redis | 維護中 | 即時功能；非本案優先方向 |
| Nelliel | PHP | RDBMS | 維護中 | Futallaby 後裔，PHP 現代化路線可參考 |
| 4chan API | — | — | — | `catalog.json`/`threads.json`/`res/{id}.json` 唯讀 JSON，API 相容目標 |

> 來源：doxes/imageboards、vichan/lainchan DeepWiki、4chan/4chan-API、LynxChan 文件、Infinity Next repo/wiki。
> 憲章明示不以 Futaba（2chan）為主要架構參考。
