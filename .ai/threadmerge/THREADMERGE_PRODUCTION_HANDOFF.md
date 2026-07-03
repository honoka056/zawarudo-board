# Pixmicat /00 Thread Merge Production Handoff

## Scope

Board: `/var/www/konomi/00`

Do not deploy to `/02` or `/64` in this phase.

Production prerequisites already completed:

- Phase 1A PIO transaction support applied to `/00`.
- `/var/yonkoma/data/00/threadmerge_journal/` created.
- Deployment Gate Review returned `YES`.

## Deployment Artifacts

- PIO staging source: `/home/linne056/codex-test/staging/threadmerge-phase1a/work/lib/pio/pio.sqlite3.php`
- Module staging source: `/home/linne056/codex-test/staging/threadmerge-phase1c/work/module/mod_threadmerge.php`
- PIO prepare script: `/home/linne056/codex-test/staging/threadmerge-phase1c/prepare_phase1c_sudo.sh`
- Module deploy script: `/home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh`

## Module Deployment

Manual sudo commands only. Codex must not run them automatically.

```sh
sudo bash /home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh status
sudo bash /home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh apply
sudo bash /home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh smoke-test
```

`apply` performs:

- versioned backup of `/var/www/konomi/00/config.php`
- versioned backup of existing `/var/www/konomi/00/module/mod_threadmerge.php`, if present
- install staged `mod_threadmerge.php`
- add `$ModuleList[] = 'mod_threadmerge';` to config if absent
- write `/var/www/konomi/00/threadmerge_deployment.manifest`
- run PHP syntax checks

The script does not touch `/02`, `/64`, cache, journal data, or existing posts.

## Rollback

```sh
sudo bash /home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh rollback
```

Rollback restores module/config only if current files still match deployment manifest checksums. It preserves:

- `/var/yonkoma/data/00/threadmerge_journal/`
- `/var/www/konomi/00/threadmerge_deployment.manifest`
- deployment backups
- Pixmicat data

## Smoke Test

Script smoke test:

```sh
sudo bash /home/linne056/codex-test/staging/threadmerge-production/deploy_threadmerge_module_sudo.sh smoke-test
```

Checks:

- `mod_threadmerge.php` syntax
- `config.php` syntax
- `config.php` contains ModuleList entry
- PMS can `onlyLoad('mod_threadmerge')`
- AdminFunction hook registers ThreadMerge menu items
- Preview operation plan can be built with Fake PIO

This does not execute a merge.

## Production Acceptance Test

1. Login to `/00` admin interface.
2. Confirm ThreadMerge menu entries are visible:
   - `討論串合併：合併選取主串`
   - `討論串合併：設定搬移目標`
   - `討論串合併：搬移選取文章到目標`
   - `討論串合併：清除搬移目標`
   - `討論串合併：開啟預覽頁`
3. Preview only, do not execute:
   - select `398405`, `398406`, `398407`, `398408`
   - choose `ThreadMerge: Merge selected OPs`
   - confirm canonical by `ORDER BY time ASC, no ASC`
   - confirm affected posts, `resto/root` before/after, Display ID old/new, warnings, cache impact, remake required
4. Preview Move to Existing Thread:
   - set a move target OP
   - select a test source post/thread
   - choose `ThreadMerge: Move selected to target`
   - confirm preview only
5. Confirm no:
   - PHP Warning
   - Notice
   - Deprecated
   - Fatal
   - HTTP 500
   - Session Error
   - CSRF Error
   - Journal Error

## First Production Merge

Only after acceptance test passes:

1. Select OPs:
   - `398405`
   - `398406`
   - `398407`
   - `398408`
   - `398409`
   - `398410`
   - `398411`
   - `398412`
2. Choose `ThreadMerge: Merge selected OPs`.
3. Reconfirm preview.
4. Execute.
5. Verify:
   - canonical remains `resto=0`
   - source OPs become replies of canonical
   - source replies also move to canonical
   - affected moved posts have `root=0`
   - Display ID `now` values match preview
   - affected cache files are removed
   - remake is performed or explicitly completed manually
   - journal status is `completed`

## Rollback Acceptance

After first merge, test rollback from journal:

1. Use the completed journal `plan_id`.
2. Execute rollback from journal.
3. Verify:
   - `resto` restored
   - `root` restored
   - Display ID / `now` restored
   - rollback journal status is `completed`
   - affected cache is cleaned
   - remake is performed or explicitly completed manually

## Journal

Journal directory:

```text
/var/yonkoma/data/00/threadmerge_journal/
```

This is board data, not module code. It should be included in regular board data backups.

Journal lifecycle:

1. `prepared`
2. DB transaction
3. `committed`
4. cache cleanup
5. remake prompt/execution
6. `completed` or `partial_failed`

Rollback uses `reverse_operation` stored in the journal and does not rebuild preview.

## Troubleshooting

- `stale_plan`: preview is no longer valid; rebuild preview.
- `journal_failed_after_commit`: DB committed, but cache/remake did not start; inspect journal directory permissions before retrying cleanup/remake.
- `journal_failed_after_cleanup`: DB and cleanup/remake stage finished, but final journal write failed; inspect journal file and directory permissions.
- `rollback_precondition_failed`: current DB does not match journal forward `after` state; do not force rollback without manual inspection.
- `rollback_journal_failed_after_commit`: rollback DB committed, but cache/remake did not start.
- unsafe deploy rollback refused: module/config changed after deployment; inspect before restoring.

## Known Limitations

- Display ID recomputation uses DB `host`, which may not always equal original posting IP.
- Remake defaults to prompt/manual unless `THREADMERGE_AUTO_REMAKE` is explicitly enabled.
- Cache cleanup runs once after DB commit.
- Module deployment is scoped to `/00` only.

## Phase 1C.2 Backlog

- Run affected cache cleanup again after remake.
- Make Display ID warning more prominent in Preview UI.
- Add journal/manifest backup policy to normal operations.
- Add fully non-sudo status mode.
