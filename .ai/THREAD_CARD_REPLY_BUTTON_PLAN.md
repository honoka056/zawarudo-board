# Thread Card Reply Button Plan

Date: 2026-06-22
Status: COMPLETE — applied to production (00/02/64) and verified live by requester.
The bottom `[回應]` link renders after each thread's reply summary on list pages
(`index.htm` / `N.htm`); single-thread (`?res=xxxx`) and AJAX expansion unaffected.
See SESSION_LOG entry "2026-06-22 Thread Card Reply Button v2 — VERIFIED LIVE".

## Objective

Readers browse the generated list pages:

- `https://2cha.org/00/index.htm` (and pagination `1.htm` … `10.htm`)

not the single-thread page:

- `https://2cha.org/00/pixmicat.php?res=xxxx`

Each thread's opening post (OP) card already shows a `[回應]` (reply) link in the
post head. The request is to render `[回應]` a **second time** at the bottom of the
thread card so a reader who has finished the card does not have to scroll back up.

This task is intentionally scoped to the `THREAD` template block + `{$REPLYBTN}`.
It deliberately excludes the previously discussed `thread-bottom-reply` /
`THREADSEPARATE` + `{$RESTO}` / `MAIN` approaches.

## Read-Only Analysis

### 1. Which template block outputs a single thread on `index.htm`

`inc_pixmicat.tpl`, block `<!--&THREAD--> … <!--/&THREAD-->`.
It renders the OP card (`<div class="post threadpost">`). Replies render through a
separate `<!--&REPLY-->` block. The per-thread wrapper `<div class="thread">` and the
trailing `</div>` are emitted by PHP in `pixmicat.php`, not by the template.

Per-thread HTML shape:

```
<div class="thread" data-no="NO">   ← pixmicat.php:415
  [THREAD block]   = OP card        ← inc_pixmicat.tpl:182-190
  [REPLY block] × N = reply summary ← inc_pixmicat.tpl:192-200
  [THREADSEPARATE] = <hr />         ← inc_pixmicat.tpl:212-214 / pixmicat.php:551
</div>                              ← pixmicat.php:552
```

### 2. THREAD block start / end

- Start: `inc_pixmicat.tpl:182` `<!--&THREAD-->`
- End:   `inc_pixmicat.tpl:190` `<!--/&THREAD-->`
- OP card closing `</div>` is on line 189.

### 3. Can `{$REPLYBTN}` be output again inside the THREAD block

Yes. `{$REPLYBTN}` is a valid label for the THREAD block (it is in `$arrLabels`
at `pixmicat.php:543`) and is already printed once at line 186. It can be printed a
second time inside the same block.

It must be guarded with the existing template `&IF` construct
(see `lib/lib_pte.php:EvalIF`, regex `<!--&IF\(([\$&].*),'(.*)','(.*)'\)-->`),
exactly like the existing `&IF($IMG_BAR,…)` and `&IF($CATEGORY,…)` lines:

```
<!--&IF($REPLYBTN,'<div class="rlink thread-reply-bottom">{$REPLYBTN}</div>','')-->
```

`EvalIF` treats `''`, `false`, `null` as the false branch, so the bottom button only
appears when `{$REPLYBTN}` is non-empty.

### 4. Does the change only affect the home page and pagination

Yes (visible output). `{$REPLYBTN}` is assigned in `pixmicat.php:481-483`:

```php
if (!$resno && !$i) {
    $REPLYBTN = '[<a href="'.PHP_SELF.'?res='.$no.'">'._T('reply_btn').'</a>]';
}
```

- List generation (`index.htm` + `N.htm`): `$resno` is falsy and the OP has `$i == 0`,
  so `{$REPLYBTN}` is the `[回應]` link → the bottom button renders.
- `reply_btn` label in zh_TW = `回應` (`lib/lang/zh_TW.php:23`).

### 5. Is the single-thread page unaffected

Yes (visually). On `pixmicat.php?res=xxxx`, `$resno` is truthy, so the
`if (!$resno && !$i)` guard fails and `{$REPLYBTN}` stays `''` for every post,
including the OP. The same THREAD block is reused there, but the `&IF($REPLYBTN,…)`
guard resolves to the empty false branch, so nothing is added.

AJAX thread expansion (`module/mod_ajax.php:229-252`) also reuses the THREAD block but
never assigns `$REPLYBTN` (passed as `isset($REPLYBTN) ? $REPLYBTN : ''`), so the guard
is empty there too — no breakage, no duplicate button.

### 6. Proposed diff

Single-line change in each board's `inc_pixmicat.tpl` at line 189, inside the THREAD
block, before the OP card closing `</div>`:

```diff
--- a/inc_pixmicat.tpl
+++ b/inc_pixmicat.tpl
@@ -186,7 +186,7 @@
 <div class="post-head"><input type="checkbox" name="{$NO}" value="delete" /><span class="title">{$SUB}</span><span class="name">{$NAME}</span><span class="now">{$NOW}</span> <span class="qlink" data-no="{$NO}">{$QUOTEBTN}</span><span class="rlink">{$REPLYBTN}</span></div>
 <div class="quote">{$COM}</div>
 <!--&IF($CATEGORY,'<div class="category">{$CATEGORY_TEXT}{$CATEGORY}</div>','')-->
-{$WARN_OLD}{$WARN_BEKILL}{$WARN_ENDREPLY}{$WARN_HIDEPOST}</div>
+{$WARN_OLD}{$WARN_BEKILL}{$WARN_ENDREPLY}{$WARN_HIDEPOST}<!--&IF($REPLYBTN,'<div class="rlink thread-reply-bottom">{$REPLYBTN}</div>','')--></div>
 <!--/&THREAD-->
```

Affected boards: `00`, `02`, `64`.

## Assembly Order — CONFIRMED (2026-06-22)

`arrangeThread()` builds `$thdat` in this exact order:

| Step | Code | Output |
|------|------|--------|
| 1 | `pixmicat.php:415` | `<div class="thread" data-no="NO">` (first iteration only) |
| 2 | `:548` (`$i==0`) | THREAD block = OP card |
| 3 | `:541` (`$i>=1`) | REPLY block × N = reply summaries |
| 4 | `:551` | THREADSEPARATE block = `<hr />` |
| 5 | `:552` | `</div>` (closes wrapper) |

**Therefore the previously proposed THREAD-block diff produces:**

```
OP → [回應] → reply summaries
```

i.e. the button lands ABOVE the replies. This does **NOT** satisfy the stated goal
(`~/codex-test/THREAD_CARD_REPLY_BUTTON_PLAN.md`): the reader wants the link AFTER the
reply summaries:

```
OP → reply summaries → [回應]
```

So the THREAD-block insertion (staging `thread-card-reply-bottom-20260622`) is the WRONG
position for this goal and should not be applied.

### Correct position to achieve `OP → replies → [回應]`

Template-only is insufficient: `{$REPLYBTN}` is not a label of the `REPLY` or
`THREADSEPARATE` blocks, and on list pages `THREADSEPARATE` receives an empty label array
(`pixmicat.php:551`), so a conditional reply link cannot be built there without code.

The minimal correct change is in `arrangeThread()`, after the post loop ends (after
`:549`) and before the THREADSEPARATE append (`:551`), gated to list mode only:

```php
if (!$resno) { // list pages only (index.htm / N.htm); single-thread page unaffected
    $thdat .= '<div class="rlink thread-reply-bottom">[<a href="'.PHP_SELF.'?res='.$tree[0].'">'._T('reply_btn').'</a>]</div>';
}
```

- `$tree[0]` = OP post number (already used at `:451`).
- `!$resno` ensures it appears only on list pages, never on `pixmicat.php?res=xxxx`.
- This is a PHP change to production `pixmicat.php`, not template-only.

Per the current task constraints (no production change, no apply/rollback script, no
staging), this is recorded as the confirmed target position only. Implementation awaits
requester confirmation.

## v2 — Position Approved + Cross-Board Audit (2026-06-22)

Requester (`~/codex-test/THREAD_CARD_REPLY_BUTTON_PLAN_v2.md`) approved the position:
`OP → reply summaries → [回應] → THREADSEPARATE`. Read-only audit answers:

1. **Are 00/02/64 `pixmicat.php` identical?** No — the whole files differ (in `regist()`
   posting flow, `DISP_ID`/GeoIP country-flag/user-ID logic, and a cache `fopen` guard),
   md5 `c7bff7a…` / `c0ad160…` / `a199744…`.
2. **Is `arrangeThread()` shared/identical?** Yes — the function is byte-identical on all
   three boards (md5 `7e1405ea…`), only at different line offsets (02 is +2 lines).
   The patch is logically identical for all three.
3. **Does the change affect `index.htm` / `1.htm` / `2.htm` / `mode=remake`?** Yes.
   All are produced by `updatelog()` with `$resno == 0` (`pixmicat.php:63` `if (!$resno)`,
   remake = `page_num == -1` branch at `:99`), which calls `arrangeThread(...,$resno=0,...)`
   (`:218`). The `!$resno` guard is true → bottom `[回應]` is emitted on every thread.
4. **Does it affect `pixmicat.php?res=xxxx` / `mod_ajax.php` reply expansion?** No.
   - res page: `updatelog($resno=xxx)` → `arrangeThread` with truthy `$resno` → guard
     false → no button.
   - AJAX expansion: `mod_ajax.php` does NOT call `arrangeThread` (it uses its own
     `parsePost()` + `ParseBlock('REPLY'/'THREAD')`), so it is structurally unaffected.
   - Side note: `searchCategory()` (`:1573`) also calls `arrangeThread`, but always with a
     truthy thread-id as `$resno`, so the category listing is unaffected too.

`$tree[0]` (OP number) is only evaluated under `!$resno`, where `$tree` is the array from
`$PIO->fetchPostList($tID)` (`:215`); same usage as the existing `?res='.$tree[0]` at `:451`.

### Confirmed diff (all three boards, after the post loop, before THREADSEPARATE)

```diff
             $thdat .= $PTE->ParseBlock('THREAD', $arrLabels);
         }
     }
+    if (!$resno) { // 首頁/分頁/remake 列表模式才輸出；單串頁 (res=xxxx) $resno 為真不顯示
+        $thdat .= '<div class="rlink thread-reply-bottom">[<a href="'.PHP_SELF.'?res='.$tree[0].'">'._T('reply_btn').'</a>]</div>';
+    }
     $thdat .= $PTE->ParseBlock('THREADSEPARATE', ($resno)?array('{$RESTO}'=>$resno):array());
     $thdat .= '</div>';
     return $thdat;
```

### Artifacts (staging only — NOT applied to production)

`~/codex-test/projects/zawarudo-board/staging/reply-after-summary-20260622/`

- `original/pixmicat.php.{00,02,64}` — pristine production copies (rollback source).
- `patched/pixmicat.php.{00,02,64}` — patched copies, each passes `php -l`.
- `diff/pixmicat.php.{00,02,64}.diff` — unified diffs.
- `rollback_reply_after_summary.sh` — restores originals to production (no sudo needed).

No apply script was produced (per task). Production `pixmicat.php` on all three boards
still contains 0 occurrences of `thread-reply-bottom`. After any future apply, run
`mode=remake` to regenerate `index.htm` / `N.htm` and verify a res page shows no button.

Note: the earlier template-based staging `thread-card-reply-bottom-20260622` is the WRONG
position (OP → button → replies) and is superseded by this PHP-based approach.

## Staging

A staged copy of this change already exists (read-only, not applied to production):

- `~/codex-test/projects/zawarudo-board/staging/thread-card-reply-bottom-20260622/`
  - `original/{00,02,64}/inc_pixmicat.tpl`
  - `patched/{00,02,64}/inc_pixmicat.tpl`

Production `inc_pixmicat.tpl` on all three boards currently has **0** occurrences of
`thread-reply-bottom` (a prior apply at 00:55 was rolled back at 00:56), so production
is on the clean baseline.

## Safety Notes

- No production files modified by this analysis.
- No new apply script produced (per task instruction).
- The change is template-only; no PHP or DB change.
- After any future apply, generated pages must be regenerated/verified
  (`index.htm`, `1.htm`–`10.htm`) and a single-thread page checked to confirm the bottom
  button does not appear there.
