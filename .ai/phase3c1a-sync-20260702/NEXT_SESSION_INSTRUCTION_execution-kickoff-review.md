# Next Session Instruction — Execution Kickoff Review

**Project:** Zawarudo Board archive storage migration
**Phase:** Phase 3C-1A
**Rule ID:** P3C1A-SYNC-v1
**Gate ID:** P3C1A-REAL-SYNC-APPROVAL-20260702-001
**Instruction ID:** P3C1A-NEXT-SESSION-KICKOFF-REVIEW-v1
**Status:** ADOPTED — for the next session
**Created:** 2026-07-02 (revised from operator draft; incorporates Window
Validity terminology fix and cross-session approval boundary)

```text
========================================================
下一次 Session 指示 — Execution Kickoff Review
========================================================

請不要重新設計 Phase 3C-1A，不得修改任何已審查文件
（gate / runbook / dry-run evidence）與治理文件。

閱讀順序：
.ai/handoff_2026-06-27_archive_src_nas_mirror_plan.md
.ai/PROJECT_MAP.md
.ai/SESSION_LOG.md
.ai/PHASE3C1A_PROGRESS_BRIEF_20260702.md
.ai/phase3c1a-sync-20260702/real-sync-execution-package.md   ← 入口文件
.ai/phase3c1a-sync-20260702/approval-validity-policy.md
.ai/phase3c1a-sync-20260702/execution-time-checklist.md

閱讀完成後：

1. 回報工程狀態（Phase / Gate / Status / Safe Resume Point）。
2. 確認仍為 READY_FOR_EXECUTION_APPROVAL，
   且 Gate 文件未被修改（R2）。
3. 執行 Stage 1 唯讀基準檢查 E1–E8（此為本 session 的 Clock A 起點）：
   - E1 五個 evidence baseline SHA256
   - E2 命令檔 SHA256 =
     7ab800f33ec8f39c3a77a21ddb9154f57bc1b77c5d2dc3da9b3415a37409d02d
     （approved-real-sync-command.txt）
   - E3 file count = 67
   - E4 total bytes = 80168019
   - E5 latest mtime <= 2026-07-01 23:49:52Z（確認無新 archive output）
   - E6 NAS：67 檔全數仍 MISSING、0 mismatch、0 type conflict
   - E7 SSH transport 測試
4. 執行 Stage 2 Reviewer 確認 R1–R5。
5. 只提出一個決定：GO / HOLD / NO-GO。
   - GO 之語意 = 「可接受 Operator 批准」（R5），不是執行。
   - HOLD / NO-GO：依 Failure Matrix F1–F3 與 Validity Policy §3
     指出 Stop Point、Evidence、Restart Point。
6. 將 Review 結果寫入
   .ai/phase3c1a-sync-20260702/execution-kickoff-review-<date>.md
   （E1–E8 / R1–R5 逐項結果 + 決定 + 時間戳 UTC）。

重要邊界：
- 本次 GO 不攜帶 baseline 新鮮度。未來的執行 session 必須
  重跑 Stage 1，且 Stage 4 批准與 Stage 5 執行必須同 session
  完成（W1），Clock B 上限 24h（W3）。
- 若 Operator 於本 session 內即發出最終批准：批准後依 W1
  規則，執行必須在本 session 內進行；但本指示已禁止執行，
  因此 Operator 批准請留待執行 session 發出，避免批准
  一發出即因 session 結束而 EXPIRED。

不得執行：
Real Sync / rsync / cron+systemd timer / Freeze / Rollback /
Cleanup / Phase 3C-2 / Batch03 /
Production・PHP・nginx・Docker・Cloudflare・NAS 修改
========================================================
```

## Revision Notes (vs operator draft)

```text
1. 「重新確認 Approval 是否仍有效」改為「執行 Stage 1（E1–E8）」：
   目前無已發出之 Approval，Window Validity 無驗證對象；
   正確動作是建立本 session 的 Clock A 基準。
2. 明示跨 session 批准斷點：Kickoff GO 不攜帶新鮮度；
   批准與執行必須同 session（W1）；引導 Operator 批准延後至
   執行 session 發出，避免批准即發即失效。
3. 檢查項目綁定 checklist 條目編號（E1–E8 / R1–R5），
   並補齊命令檔 hash（E2）、gate 未修改（R2）、SSH 測試（E7）。
4. 閱讀清單加入 approval-validity-policy.md 與
   execution-time-checklist.md。
5. 要求留下 Review 記錄檔（Evidence Chain 不中斷）。
6. HOLD / NO-GO 指定出口（F1–F3 / Validity §3 re-entry point）。
7. 禁止清單明列 cron/systemd timer 與已審查文件之修改。
```

## Authorization Statement

```text
Real sync authorized by this instruction: NO
Freeze / Rollback / Cleanup / Phase 3C-2 / Batch03 authorized: NO
```
