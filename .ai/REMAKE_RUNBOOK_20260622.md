# Thread Ordering Rework Phase 2 — mode=remake Runbook (2026-06-22)

本文件範圍:**唯讀確認 + 三板 `mode=remake` 手動執行流程規劃**。
本回合不修改 production、不執行 remake、不清 cache、不產生 patch、不回滾。

對象板:Pixmicat / Konomi `00`、`02`、`64`(`/var/www/konomi/{00,02,64}`)。
背景:今日已套用 Thread Ordering Rework Phase 2 — Autosage(詳見 `SESSION_LOG.md` 2026-06-22 條目)。

---

## 1. 唯讀確認結果(2026-06-22)

確認方法:`grep` / `sed` / `stat` / `ls` / `php -l`(純讀取與語法檢查,未執行 app、未改檔)。

| 確認項目 | 00 | 02 | 64 | 結論 |
|---|---|---|---|---|
| `config.php` `MAX_RES=300` | ✅ L11 | ✅ L11 | ✅ L10 | 三板一致 300 |
| `config.php` `MAX_AGE_TIME=0` | ✅ L12 | ✅ L12 | ✅ L11 | 三板一致 0 |
| `pixmicat.php` autosage bump | ✅ L987 | ✅ L995 | ✅ L993 | `postCount($resto) <= MAX_RES \|\| MAX_RES==0`,含 `[autosage-rework]` 標記 |
| sage 不再 gate bump | ✅ | ✅ | ✅ | bump 判斷移除 sage 條件;`config` 的 e-mail `sage` 字串清理(L421/423)保留但不影響 bump |
| `removePosts()` rank-based 重算 | ✅ | ✅ | ✅ | 三板 `pio.sqlite3.php` 各含 2 處 `autosage-rework` 標記 |
| `php -l` 語法 | ✅ clean | ✅ clean | ✅ clean | 9 個目標檔皆無語法錯誤 |

**結論:三板皆為完整套用,無半套用跡象。**

`removePosts()` 重算邏輯(三板一致):刪文前以
`SELECT DISTINCT resto ... WHERE no IN(...) AND resto<>0` 記錄 affected 串 → 刪除 →
對每個 affected 串取 `rank = min(MAX_RES+1, count)`(MAX_RES==0 時取最新),
以該篇 `time` 回寫 OP 的 `root`(免新增欄位)。

---

## 2. 檔案權限現況

```
目錄 /var/www/konomi/{00,02,64}   drwxr-xr-x www-data:www-data   ← 目錄不可由 linne056 寫
00/config.php   -rw-rw-r-- linne056:www-data (664)
00/pixmicat.php -rw-r--r-- linne056:www-data (644)
02/config.php   -rw-r--r-- linne056:www-data (644)
02/pixmicat.php -rw-rw-r-- linne056:www-data (664)
64/config.php   -rw-r--r-- linne056:www-data (644)
64/pixmicat.php -rw-rw-r-- linne056:www-data (664)
三板 lib/pio/pio.sqlite3.php 皆 -rw-rw-r-- (664)
```

- 與「預期 linne056 664」有出入(部分為 644),但**不影響維護**:owner 皆 `linne056`,owner 的 `rw` 永遠在;644/664 差別僅在「同群組 www-data 能否寫」。
- **關鍵限制**:板目錄屬 `www-data` 755,`linne056` **不能在板目錄內新建/覆寫 `.htm`**。
  → `mode=remake` 必須由 **www-data(經網頁 PHP-FPM)** 執行,本機 CLI 無法產生靜態頁。

---

## 3. remake 前靜態頁基準 mtime

```
00: index.htm / 1.htm / 2.htm  → 2026-06-22 18:12:44
02: index.htm / 1.htm / 2.htm  → 2026-06-22 17:51:36
64: index.htm / 1.htm / 2.htm  → 2026-06-22 17:52:22
```

觀察:這些時間皆晚於今日 02:27 程式套用,且靜態頁已含 `thread-reply-bottom`
(00/02 各 15 串、64 為 10 串),代表至少 index/1/2 已被自然發文重生過。
手動 remake 的價值在於**一次性強制重生全部分頁、確保整體排序一致**,並非完全未套用。

---

## A. 三板 remake URL + 觸發方式建議

```
https://2cha.org/00/pixmicat.php?mode=remake
https://2cha.org/02/pixmicat.php?mode=remake
https://2cha.org/64/pixmicat.php?mode=remake
```

**建議用瀏覽器逐一手動開啟(首選),不建議 curl:**
1. `mode=remake` 多屬管理功能,需 admin 登入 cookie;瀏覽器自動帶 session,curl 預設無 cookie 可能被導登入頁(看似成功實則未重生)。
2. 瀏覽器可直接看到回應/錯誤。
3. 便於一次一板、做完即驗證。

curl 僅在確定端點免登入或願帶 admin cookie 時使用:
```bash
curl -sS -o /tmp/remake_00.html -w '%{http_code}\n' --cookie "admin_cookie" \
  'https://2cha.org/00/pixmicat.php?mode=remake'
```

---

## B. 執行前檢查指令(唯讀)

```bash
# B1 config
for b in 00 02 64; do echo "== $b =="; grep -nE 'define\("MAX_RES|define\("MAX_AGE_TIME' /var/www/konomi/$b/config.php; done
# B2 pixmicat autosage bump
for b in 00 02 64; do echo "== $b =="; grep -nE 'autosage-rework|postCount\(\$?resto\) <= MAX_RES' /var/www/konomi/$b/pixmicat.php; done
# B3 removePosts 重算
for b in 00 02 64; do echo "== $b =="; grep -nE 'autosage-rework|MAX_RES\+1|SET root' /var/www/konomi/$b/lib/pio/pio.sqlite3.php; done
# B4 靜態頁 mtime（基準）
for b in 00 02 64; do ls -l --time-style='+%Y-%m-%d %H:%M:%S' /var/www/konomi/$b/index.htm /var/www/konomi/$b/1.htm /var/www/konomi/$b/2.htm; done
# B5 權限
for b in 00 02 64; do stat -c '%A %U:%G %n' /var/www/konomi/$b/config.php /var/www/konomi/$b/pixmicat.php /var/www/konomi/$b/lib/pio/pio.sqlite3.php; done
# B6 語法（純 lint）
for b in 00 02 64; do php -l /var/www/konomi/$b/pixmicat.php; php -l /var/www/konomi/$b/config.php; php -l /var/www/konomi/$b/lib/pio/pio.sqlite3.php; done
```

remake 前存基準快照到 /tmp(非 production):
```bash
SNAP=/tmp/remake-baseline-$(date +%Y%m%d-%H%M%S); mkdir -p "$SNAP"
for b in 00 02 64; do
  stat -c '%Y %n' /var/www/konomi/$b/index.htm /var/www/konomi/$b/1.htm /var/www/konomi/$b/2.htm >> "$SNAP/mtimes.txt"
  grep "thread-reply-bottom" /var/www/konomi/$b/index.htm | grep -oE 'res=[0-9]+' > "$SNAP/order_$b.txt"
done
echo "baseline saved to $SNAP"; cat "$SNAP/mtimes.txt"
```

---

## C. mode=remake 手動執行流程(逐板、失敗即停)

鐵則:一次一板;做完先驗證(D);00 過了才做 02,02 過了才做 64;任一板異常立刻停止。

1. 板 00:瀏覽器(已登入後台)開 `.../00/pixmicat.php?mode=remake` → 跑 D(b=00)→ mtime 更新 / 頁面可讀 / log 無新錯 → 才繼續。
2. 板 02(僅 00 成功後):開 `.../02/...mode=remake` → 驗證 02。
3. 板 64(僅 02 成功後):開 `.../64/...mode=remake` → 驗證 64。
4. 任一板出現 5xx / PHP 錯誤頁 / mtime 未更新 / 破版 → 停止,改走 G。

---

## D. 執行後驗證指令(唯讀)

```bash
b=00   # 改成剛做完的板
# D1 mtime 是否更新
ls -l --time-style='+%Y-%m-%d %H:%M:%S' /var/www/konomi/$b/index.htm /var/www/konomi/$b/1.htm /var/www/konomi/$b/2.htm
# D2 可讀且非空
for f in index 1 2; do echo -n "$f.htm bytes: "; wc -c < /var/www/konomi/$b/$f.htm; tail -c 40 /var/www/konomi/$b/$f.htm; echo; done
# D3 thread(OP)順序
grep "thread-reply-bottom" /var/www/konomi/$b/index.htm | grep -oE 'res=[0-9]+'
# D4 與基準比對（$SNAP 為 B 印出的路徑）
diff <(grep "thread-reply-bottom" /var/www/konomi/$b/index.htm | grep -oE 'res=[0-9]+') "$SNAP/order_$b.txt" && echo "順序未變" || echo "順序有變動（確認是否符合預期）"
# D5 error log（需 sudo 唯讀）
sudo tail -n 30 /var/log/nginx/2cha_error.log
sudo tail -n 30 /var/log/php8.4-fpm.log 2>/dev/null || sudo journalctl -u php8.4-fpm --since "5 min ago" --no-pager
```

---

## E. 確認 index.htm 更新時間

```bash
b=00
stat -c 'mtime: %y  epoch:%Y  %n' /var/www/konomi/$b/index.htm          # E1
ls -l --time-style='+%Y-%m-%d %H:%M:%S' /var/www/konomi/$b/index.htm    # E2
echo "基準:"; grep "/$b/index.htm" "$SNAP/mtimes.txt"; \
echo "現在:"; stat -c '%Y %n' /var/www/konomi/$b/index.htm              # E3 epoch 變大=已重生
```

---

## F. 安全抽測排序(不發文、不刪文、不改 DB)

1. index 前幾個 thread id(越上面 = root 越新,`ORDER BY root DESC`):
   ```bash
   grep "thread-reply-bottom" /var/www/konomi/00/index.htm | grep -oE 'res=[0-9]+' | head
   ```
2. 動態 vs 靜態:瀏覽器另開 `.../00/pixmicat.php`(不帶 mode),其順序 remake 後應與 `00/index.htm` 一致。
3. 前後排序:用 D4 的 `diff`;有變動逐串確認是否符合 autosage 預期。
4. >MAX_RES 串不應因新回覆 bump(純觀察,需先唯讀查 db 路徑與表名):
   ```bash
   for b in 00 02 64; do db=$(ls /var/www/konomi/$b/*.sqlite* 2>/dev/null | head -1); \
     echo "== $b ($db) =="; sqlite3 -readonly "$db" '.tables'; done
   # 確認表名後再以 -readonly 查 resto GROUP BY HAVING COUNT(*)>300，對照其在 index.htm 的位置
   ```
   `-readonly` 保證不寫 DB。此步可選。

---

## G. 風險與回復

風險:remake 期間 I/O/CPU 短暫升高;tpl 與輸出不符可能破版(本案未改 tpl,風險低);未登入時可能只回登入頁實際未重生。**remake 只重寫 `.htm`,不動 DB/貼文,可重跑、無資料破壞性。**

remake 後異常先查:
1. mtime 是否真更新(E)——沒更新多為未登入/權限/導頁,非程式壞。
2. `wc -c` 是否 0 或截斷(D2)。
3. PHP / nginx error log(D5)。
4. 動態 `pixmicat.php` 是否正常(F2)——動態正常、僅靜態破 → 問題在重生而非程式。

是否回滾 pixmicat.php / config.php:多半不需要(remake 異常通常與 autosage 邏輯無關)。
僅當動態輸出本身報錯才考慮,使用:
- `staging/thread-ordering-rework-phase2-20260622/rollback_thread_ordering_rework_phase2.sh`
- 回應鈕:`backups/reply-after-summary-20260622/`
回滾後需再 remake。**回滾屬另需明確授權的動作,不在本唯讀回合範圍。**

備份建議(備到 /tmp,安全;remake 可重跑故風險低,但保險):
```bash
BK=/tmp/htm-backup-$(date +%Y%m%d-%H%M%S); mkdir -p "$BK"
for b in 00 02 64; do mkdir -p "$BK/$b"; cp -p /var/www/konomi/$b/index.htm /var/www/konomi/$b/[0-9]*.htm "$BK/$b/" 2>/dev/null; done
echo "backed up to $BK"; ls -R "$BK" | head
```

---

## 主人可照著執行的最小安全流程

```
0. 備份 + 存基準（寫 /tmp，安全）：跑 B 的基準快照 + G 的 htm-backup，記下 $SNAP 與 $BK
1. 板 00：瀏覽器(已登入)開 .../00/pixmicat.php?mode=remake → 驗證 D(b=00)
2. 板 02（僅 00 成功後）：.../02/...mode=remake → 驗證 D(b=02)
3. 板 64（僅 02 成功後）：.../64/...mode=remake → 驗證 D(b=64)
4. 全部完成後抽測 F1 + F2：靜態 index.htm 順序 應與 動態 pixmicat.php 一致
任一板異常 → 立即停止，不做下一板，不回滾程式（除非動態輸出本身報錯且另行授權）。
```

---

## 待辦 / 後續

- 本文件為唯讀確認 + 流程規劃;remake 由主人親自於瀏覽器執行。
- 執行 remake 後,於 `SESSION_LOG.md` 補記結果(時間、各板 mtime、抽測結論)。
- 可選後續(仍唯讀):查出三板 SQLite db 路徑與資料表名,給出「找出 >300 回覆且未被 bump 的串」精準 SQL(不發文、不改 DB)。
