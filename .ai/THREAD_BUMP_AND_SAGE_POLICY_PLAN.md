# Thread Bump & Sage Policy Redesign — Read-Only Analysis

Date: 2026-06-22
Status: Phase 2 (Option A, autosage) APPLIED to production on boards 00/02/64 (after a
permission fix on 64/config.php); all 9 files pass `php -l`. Manual `mode=remake` per board
still pending to surface the new ordering. See SESSION_LOG "Phase 2 — APPLIED".
Scope: Konomi / Pixmicat!-PIO boards `00`, `02`, `64` (`/var/www/konomi/0X`).
Backend: PDO SQLite3 (`pio.sqlite3.php`), per-board DB `/var/yonkoma/data/0X/data.db3`.

## Data Model (confirmed)

Single table per board (`PIO Structure V3`, `pio.sqlite3.php:68-90`). Relevant columns:

- `no` INTEGER PK — post number.
- `resto` INTEGER — 0 = OP/thread root; otherwise the parent thread's `no`.
- `root` TIMESTAMP (string `Y-m-d H:i:s`, UTC) — **thread sort key**. For an OP it holds the
  thread's last-bump time; for replies it is `0`.
- `time` INTEGER — post creation unix time (every row, OP and replies).
- Indexes exist on `resto`, `root`, `time` (`pio.sqlite3.php:91`).

The three boards' `pio.sqlite3.php` are byte-identical (md5 `75fafcd2…`); `pixmicat.php`
differs per board only outside `arrangeThread()`/bump logic (the bump path is the same).

## Q1–Q9 Findings

### 1. Where thread bump is implemented
- Decision: `pixmicat.php:984-992`. The `$age` flag is set true only when replying
  (`$resto`) and `!stristr($email,'sage')` and `postCount($resto) <= MAX_RES` (or MAX_RES==0)
  and not past `MAX_AGE_TIME`.
- Action: `pio.sqlite3.php:429-434` in `addPost()`. When `$age` is true on a reply:
  `UPDATE <table> SET root = :now WHERE no = :resto` (sets OP `root` to current UTC time).
  Reply rows are always inserted with `root = '0'`.

### 2. Where sage is judged
- Primary: `pixmicat.php:987` `stristr($email, 'sage')` (case-insensitive, substring).
- Secondary: `pixmicat.php:420-422` strips a leading `sage` from email when `CLEAR_SAGE`
  is on (`config.php:72`, currently `CLEAR_SAGE = 0`).

### 3. Thread sort field
- Column `root`. `fetchThreadList()` (`pio.sqlite3.php:289-295`):
  `SELECT no ... WHERE resto = 0 ORDER BY root DESC` (front page / pagination).
  The `isDESC` variant orders by `no` instead (used for some admin/listing paths).

### 4. Reply-limit code
- `config.php:11` `MAX_RES = 500`, `config.php:12` `MAX_AGE_TIME = 0`.
- Enforced at `pixmicat.php:987-988`. NOTE: `MAX_RES` only stops *bumping* past 500 replies;
  it does not block posting. There is no separate hard reply cap that rejects posts.

### 5. Does deleting a reply recalculate bump time?
- **No.** `removePosts()` (`pio.sqlite3.php:364-381`) only runs
  `DELETE ... WHERE no IN(...) OR resto IN(...)`. It never touches the OP's `root`.
- Consequence: deleting the reply that bumped a thread leaves the OP `root` stale, so the
  thread keeps its inflated front-page position. This is exactly the "bump then delete"
  and "delete-to-manipulate-exposure" sorting abuse.
- Also: user-facing delete (`usrdel()`, `pixmicat.php:1166`) calls `removePosts` +
  `deleteCache` but does **not** call `updatelog()`, so static list pages are not even
  regenerated until the next post/remake.

### 6. Minimal change for "recalculate sort after deletion"
Recompute the affected thread's `root` from surviving rows, inside `removePosts()`:
1. Before DELETE: collect affected thread ids = `SELECT DISTINCT resto ... WHERE no IN(...) AND resto<>0`.
2. After DELETE: for each affected id whose OP still exists,
   `root = gmdate('Y-m-d H:i:s', MAX(time) of remaining OP+replies)`.
3. Trigger a list-page regeneration after user deletes (add `updatelog()` to the
   `usrdel()` path, or rely on next post). Admin deletes re-render the admin list; the
   public pages still need a remake.

### 7. Is the DB sufficient to recompute?
- Under "always bump" (Plan A): **Yes.** `time` exists on every row, so
  `root = MAX(time)` of remaining posts is exact. No new column.
- Under sage retained: **No.** The schema does not record which replies bumped (reply rows
  are `root=0` regardless of sage), so the bumping history cannot be reconstructed.

### 8. New column needed?
- Plan A + C: **No new column.**
- Sage-retained + *accurate* recalc: **Yes** — a per-reply bump flag would be required.
  This is the main reason to prefer removing sage if accurate recalculation is wanted.

### 9. Cache impact
- Static `.htm` (index/N) are ordered by `root` and must be regenerated to reflect any
  bump/order change. Posting auto-regenerates (`updatelog()` at end of `regist()`).
  User delete does NOT currently regenerate list pages — Plan C must add this.
- Per-thread res cache: ETag is keyed on `{resno}-{page}-{tree_count}` (`pixmicat.php:152`),
  so a deletion (count change) invalidates it; `deleteCache()` (`pixmicat.php:1640`) also
  clears it. Low risk.
- Recompute cost is O(replies in the affected thread) with `time`/`no`/`resto` indexed —
  negligible. No schema migration for Plan A+C.

## Plan Comparison

### Plan A — Remove sage, always bump
- Change: `pixmicat.php:987` drop the `!stristr($email,'sage')` term; set `MAX_RES = 0`
  (and `MAX_AGE_TIME = 0`, already 0) to drop the reply-limit bump-stop.
- Risk: loses sage as a courtesy/no-bump tool; old threads can be necro-bumped; abusers can
  always bump (but that is the stated intent). No DB change. Low code risk. Reversible.
- Compatibility: `root` semantics unchanged, just always updated. Historical sage threads
  keep their old `root` until next reply.

### Plan B — Keep sage, admin can globally disable
- Change: add config flag (e.g. `FORCE_BUMP`/`DISABLE_SAGE`); `pixmicat.php:987` becomes
  `(FORCE_BUMP || !stristr($email,'sage'))`.
- Risk: minimal, fully admin-reversible. **By itself it does NOT fix the delete-based
  sorting abuse** (Q5) and does not enable accurate recalculation.

### Plan C — Recalculate thread sort on reply deletion
- Change: recompute `root` in `removePosts()` (Q6) + regenerate list pages after delete.
- Risk: correctness depends on the bump model — it is exact and column-free ONLY when sage
  is off (Plan A). With sage retained it would need a new column, or it degrades to
  "latest remaining post" (an approximation). Small added delete-path cost.
- Benefit: closes "bump-then-delete" and "delete-to-manipulate-exposure" vectors.

## Recommendation

Adopt **A implemented as a reversible config flag (which also delivers B's admin control)
+ C**:

1. Add `define("FORCE_BUMP", 1)` to `config.php` (set 0 to fall back to legacy sage —
   this is B's global toggle for free).
2. `pixmicat.php:987`: `(FORCE_BUMP || !stristr($email,'sage'))`.
3. Set `MAX_RES = 0` in `config.php` to remove the reply-limit bump-stop (Q3 of the brief).
4. Add the `removePosts()` recompute (Q6) — exact and column-free because FORCE_BUMP makes
   every reply a bumper — and regenerate list pages after user delete.

Rationale: Plan B alone leaves the deletion abuse open; Plan C is only clean alongside
Plan A; so A+C is the coherent minimal redesign, and wrapping A in a config flag preserves
admin reversibility (B) at no extra cost. No new DB column, no schema migration.

## Implementation / Deployment Notes

- `config.php`, `pixmicat.php`, `lib/pio/pio.sqlite3.php` are all owned by and writable by
  `linne056` — **root is NOT required** to apply. (Their parent directories are not
  writable by `linne056`, so co-located `*.bak` cannot be created; back up into the project
  `backups/` instead.)
- Apply to all three boards (`00/02/64`); the bump/PIO code is identical across them.
- After applying, run `mode=remake` per board (as www-data, via the web) to regenerate
  list pages.
- Per the task, when implementation is approved, deliver as patched files + apply script
  (+ rollback) under `staging/`; do not edit production in place during analysis.

## Status / Next Step

Read-only analysis complete; no production changes made.
Plan selected by requester (`THREAD_ORDERING_REWORK_PHASE1.md`): full Plan A (no admin
toggle) + Plan C, no new column, no migration. Staging artifacts generated — see below.

## Phase 1 Implementation (staged 2026-06-22, NOT applied)

Selected spec: remove sage entirely / no admin toggle / all replies bump / `MAX_RES=0` /
recompute thread `root` on deletion / no new column / no schema migration.

Changes per board (00/02/64):

1. `config.php`: `MAX_RES → 0`; **`MAX_AGE_TIME → 0`**. (00 was already 0; 02 and 64 were
   `168` hours — they MUST go to 0, otherwise replies to threads older than 7 days would
   not bump and requirement "all replies always bump" would fail on 02/64.)
2. `pixmicat.php` (bump decision, board 00 line 987 / 02 995 / 64 993): drop the
   `!stristr($email,'sage')` term →
   `if ($PIO->postCount($resto) <= MAX_RES || MAX_RES==0) {`. With `MAX_RES=0` and
   `MAX_AGE_TIME=0`, every reply sets `$age=true`.
3. `lib/pio/pio.sqlite3.php` `removePosts()`: before DELETE capture affected thread ids
   (`DISTINCT resto` of deleted replies); after DELETE, for each surviving OP set
   `root = gmdate('Y-m-d H:i:s', MAX(time) of remaining OP+replies)`. Column-free and
   exact precisely because sage is gone (every reply bumps). Covers user delete, admin
   delete, and auto-prune (all call `removePosts`).

Notes / caveats:

- The `CLEAR_SAGE` email-strip block (`pixmicat.php:420-422`) is left untouched; it is
  config-gated (`CLEAR_SAGE=0`) and has no effect on bumping now that sage is ignored.
- Visible re-sort after a deletion appears on the next list-page regeneration (next post,
  or `mode=remake`); the DB `root` is corrected immediately. `usrdel()` still does not call
  `updatelog()` — left as-is to keep Phase 1 to the agreed scope; a follow-up could add a
  regen after user delete if immediate re-sort is required.
- All 9 patched files pass `php -l`; apply/rollback pass `bash -n`. Root NOT required.

Artifacts: `staging/thread-ordering-rework-phase1-20260622/`
- `original/{00,02,64}/...`, `patched/{00,02,64}/...`, `diff/{00,02,64}/*.diff`
- `apply_thread_ordering_rework_phase1.sh` (pre-flight integrity check + backup + apply)
- `rollback_thread_ordering_rework_phase1.sh`
- Apply/rollback remind to run `mode=remake` per board afterwards.

## Phase 2 — Autosage redesign (analysis 2026-06-22, supersedes "always bump")

Requester changed the design (`THREAD_ORDERING_REWORK_PHASE2.md`): NOT always-bump.
4chan-style autosage instead — remove user sage; replies bump by default; once a thread
reaches a reply-count limit it enters autosage (replies still allowed, but no more bump);
recompute sort on deletion; avoid bump-then-delete anomaly; no new DB schema.

### Key fact: this is essentially the ORIGINAL MAX_RES behavior
`MAX_RES` is already an autosage limit. Bump decision (`pixmicat.php:987`):
`!stristr($email,'sage') && ($PIO->postCount($resto) <= MAX_RES || MAX_RES==0)`.
`postCount($resto)` = OP + replies (`COUNT(replies)+1`, `pio.sqlite3.php:231-233`), evaluated
BEFORE inserting the new reply. So bumping stops once a thread has more than `MAX_RES`
posts, and posting is never blocked (no hard cap). The config comment literally reads
"回應筆數超過多少則不自動推文" = autosage. `MAX_RES` is referenced in exactly two places:
the bump check (`:987`) and the board-info panel (`:1724`, label `info_basic_bumpposts`).
No `AUTOSAGE_LIMIT` constant exists.

So Phase 2 = Phase 1 minus the "set MAX_RES=0" step, plus a corrected deletion recalc.
**Phase 1's `MAX_RES=0` and `MAX(time)` recalc are WRONG for Phase 2** — do not apply the
Phase 1 staging package as-is.

### Analysis answers
- **Can MAX_RES become AUTOSAGE_LIMIT directly?** Yes — same semantics already. Just keep
  it positive (don't zero it) and remove the sage term.
- **Best place to implement?** Same single decision point `pixmicat.php` (00:987/02:995/
  64:993): drop `!stristr($email,'sage')`, keep `postCount($resto) <= MAX_RES`. MAX_AGE_TIME
  is a separate age-based autosage; brief is count-based, so it may stay 0 (disabled).
- **Does `mode=remake` rebuild ordering correctly?** It rebuilds the page ORDER from the
  stored `root` (`arrangeThread` → `ORDER BY root DESC`); it does NOT recompute bump/autosage
  or `root`. So order is correct iff `root` is maintained correctly at post/delete time.
  remake cannot fix a stale `root` by itself — hence the recalc must live in `removePosts()`.
- **Does the `removePosts()` recalc still hold?** The CONCEPT yes, the FORMULA must change.
  Phase 1 used `root = MAX(time)` of survivors — correct only when every reply bumps. Under
  autosage that would re-bump an autosaged thread on deletion. Correct Phase 2 formula
  (column-free): order the thread's remaining posts by `no` ASC and take the post at rank
  `min(MAX_RES+1, remaining_count)`; its `time` is the new `root`. Derivation: post at
  no-ASC rank r was inserted with existing count r-1; replies bump while r-1 <= MAX_RES, i.e.
  rank <= MAX_RES+1; so the last bumping post is rank min(MAX_RES+1, count). This reconstructs
  the autosage cutoff exactly under the count rule, no new column.
  SQL shape: `SELECT time FROM t WHERE no=:tid OR resto=:tid ORDER BY no ASC LIMIT 1 OFFSET (min(MAX_RES+1,count)-1)`.
  Caveat: it retroactively reinterprets pre-existing threads (whose historical `root` was
  set under the old sage behavior) under the new count rule — acceptable and more consistent,
  but a visible-order change for some old threads on their first post-deploy deletion.
- **Need a new AUTOSAGE_LIMIT config param?** Not required — MAX_RES already fills the role.

### A vs B
- **A — repurpose MAX_RES as autosage limit.** Maintenance: lowest (one constant, already
  wired to the bump check and the info panel; just remove sage, keep MAX_RES>0, fix recalc,
  update the comment). Compatibility: highest (existing 500/100/300 become the thresholds;
  no config backfill; info panel keeps working). Downside: the constant name doesn't say
  "autosage" — mitigate with a comment, or add `define('AUTOSAGE_LIMIT', MAX_RES)` alias.
- **B — add AUTOSAGE_LIMIT, keep MAX_RES.** Maintenance: higher (two overlapping knobs;
  MAX_RES has no other purpose today, so it becomes dead or needs an invented new meaning
  such as a hard post cap; risk of drift; must edit 3 configs + bump check + info panel).
  Compatibility: lower (new constant must be added to all boards and reconciled with the
  existing MAX_RES references). Upside: explicit self-documenting name; cleanly separates a
  hard cap from the bump cutoff if both are ever needed.

**Recommendation: A** (repurpose MAX_RES; optionally add an `AUTOSAGE_LIMIT` alias + comment
for readability). MAX_RES is already exactly the autosage limit and already surfaced in the
UI — lowest maintenance, highest compatibility, no schema change. Choose B only if a
separate hard reply cap is also wanted (not in this brief).

### Phase 2 change set (when approved — analysis only for now)
1. `pixmicat.php` bump line: drop sage term, KEEP `postCount<=MAX_RES` (do NOT zero MAX_RES).
2. `config.php`: keep `MAX_RES` positive (current per-board values are fine as thresholds);
   optionally add `AUTOSAGE_LIMIT` alias + clarify comment. (MAX_AGE_TIME choice TBD.)
3. `lib/pio/pio.sqlite3.php` `removePosts()`: replace the Phase 1 `MAX(time)` recalc with the
   rank-based recalc above.
No new DB schema / no migration. Root not required (files writable by linne056).

## Phase 2 Implementation — Option A chosen (staged 2026-06-22, NOT applied)

Requester approved Option A (`THREAD_ORDERING_REWORK_PHASE3.md`): repurpose MAX_RES as the
autosage threshold; remove sage; replies bump by default; past MAX_RES → autosage (replies
still allowed, no bump); recompute root on deletion via the autosage formula; no new schema.

Changes staged (boards 00/02/64):

1. `pixmicat.php` (00:987/02:995/64:993): drop `!stristr($email,'sage')`, KEEP
   `postCount($resto) <= MAX_RES`. MAX_RES is left at its positive per-board value
   (500/100/300) and is now the autosage threshold.
2. `config.php`: `MAX_AGE_TIME → 0` on **02 and 64** (00 already 0); MAX_RES unchanged.
   Rationale: the autosage recalc only models the reply-count rule, and the design makes
   MAX_RES the sole bump gate — leaving the 168h age-stop would (a) contradict "replies bump
   by default" and (b) make the recalc inconsistent with an age-based stop. So zeroing
   MAX_AGE_TIME is a correctness requirement, not just preference.
3. `lib/pio/pio.sqlite3.php` `removePosts()`: rank-based autosage recompute — order remaining
   thread posts by `no` ASC, take rank `min(MAX_RES+1, count)` (or newest when MAX_RES==0),
   set OP `root` to that post's `time`. Positional `?` placeholders (no named-param reuse,
   safe regardless of PDO emulation). Column-free.

Verification: all 8 patched files pass `php -l`; apply/rollback pass `bash -n`. An in-memory
SQLite test reproduced the schema + bump rule and confirmed the recalc (see "700→499" below).
Production untouched (no `autosage-rework` marker). Root not required.

Artifacts: `staging/thread-ordering-rework-phase2-20260622/`
- `original/`, `patched/`, `diff/` (pixmicat+pio ×3, config ×2)
- `apply_thread_ordering_rework_phase2.sh` (data-driven; pre-flight integrity + backup + apply)
- `rollback_thread_ordering_rework_phase2.sh`

### Expected behaviour: 700 replies → delete down to 499 (the requester's question)

**Yes — the thread leaves autosage and is re-bumped.** With MAX_RES=500:
- At 700 replies the thread is autosaged; `root` is frozen at the 500th reply's time
  (post at no-ASC rank 501).
- Deleting down to 499 replies makes `count = 500 ≤ MAX_RES+1 = 501`, so the recalc rank
  becomes `min(501,500)=500` = the newest *remaining* post → `root` is set to that post's
  timestamp. The thread is no longer autosaged and subsequent replies bump again.
- Verified empirically: `root` moved from the 500th reply's time to the newest remaining
  reply's time; the 700→600 case (count 601 > 501) stayed frozen at the cutoff (still
  autosaged).

Important nuance: re-bump uses the newest *remaining* reply's existing (older) timestamp,
not "now", so a thread cannot be catapulted to the top by deletion — it re-enters the order
at that older time, and new replies then bump normally. This un-autosage-on-deletion is the
natural consequence of a stateless count-based rule with "no new schema". Making autosage
"sticky" (never un-sage after deletion) would require a persisted flag = a new column, which
is explicitly excluded.
