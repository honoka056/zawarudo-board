Backup of pre-patch /var/www/konomi/{00,02,64}/pixmicat.php
Captured before applying "reply-after-summary" (bottom [回應] link) on 2026-06-22.
These are byte-identical to staging/reply-after-summary-20260622/original/.

Note: a co-located *.bak could NOT be created next to production because
/var/www/konomi/{00,02,64}/ directories are not writable by linne056
(only the existing pixmicat.php files are writable). These copies + the
rollback script are the recovery path.

Rollback:
  ~/codex-test/projects/zawarudo-board/staging/reply-after-summary-20260622/rollback_reply_after_summary.sh
