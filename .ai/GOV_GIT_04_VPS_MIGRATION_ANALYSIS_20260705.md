# GOV-GIT-04: VPS Repository Migration Analysis (2026-07-05)

## Scope

Analysis of integrating the VPS-local repository (`~/codex-test/projects/zawarudo-board`,
branch `master`, HEAD `312541db`) into the GitHub governance repository
(`github.com:honoka056/zawarudo-board`, branch `main`). Read-only analysis;
no history rewritten, no worktree files touched.

## Safety measures taken before analysis

- Full history backup: `~/zawarudo-vps-backup-20260705.bundle` (verified, complete)
- Full worktree backup (incl. uncommitted/untracked): `~/zawarudo-vps-worktree-20260705.tar.gz`
- Remote `origin` added and fetched (fetch does not touch worktree or local branches)

## Findings

### 1. Histories are unrelated (expected)

- `git merge-base master origin/main` → none.
- `master`: 3 commits, 787 tracked files, tag `phase3c1b-complete`.
- `origin/main`: 1 commit ("Initialize Zawarudo governance repository"), 53 tracked files.
- Any integration merge therefore requires `--allow-unrelated-histories`.

### 2. Tracked-path collisions: 37 paths, 36 byte-identical

Both branches track 37 common paths (`.ai/*`, `staging/archive-origin-phase3b-*`,
`.gitignore`). All are byte-identical **except `.gitignore`**:

- `master` version: 3 lines (excludes only the secrets tar under
  `backups/milestone-phase3c1b-complete-20260703/`).
- `origin/main` version: comprehensive governance ignore policy (secrets, logs,
  media, dumps, backups, archives).

→ A plain merge will produce **at most one conflict** (`.gitignore`).
Resolution: take `origin/main`'s version, but **re-add the secrets-tar comment/pin**
from master's version (the sha256 pin reference is documentation worth keeping;
the `*.tar.gz` pattern in main's version already covers the exclusion itself).

### 3. GitHub-only content: 16 files

Newer NAS-side governance docs (`GOV_GIT_*`, `NAS_R01_*`) and
`staging/nas-s01-20260704/` scripts. No conflict with VPS content.

### 4. Uncommitted VPS changes: fully safe

- 6 modified tracked files (`.ai/CURRENT_STATUS.md`, `DECISIONS.md`, etc.):
  **none exist in `origin/main`** → no overlap with incoming content.
- 25 untracked files; 8 collide with paths tracked in `origin/main`, and all 8 are
  **byte-identical** to the committed GitHub versions (they were hand-carried to the
  NAS and committed there). After integration these simply become tracked; no data loss possible.
- Remaining untracked files (`backups/archive.php.bak-phase3c2-*`, `staging/phase3c2-*`,
  etc.) exist nowhere in either history → untouched by any merge.

### 5. Governance flag (non-blocking): 222 tracked files match main's new ignore policy

`master` tracks 222 files matching `origin/main`'s `.gitignore` patterns — mostly
`backups/**/*.bak|.orig` and one tarball
(`backups/milestone-phase3c1b-complete-20260703/zawarudo-board-ai-docs-20260703.tar.gz`).
`.gitignore` does not untrack already-tracked files, so these survive the merge.
Decision needed later: keep them tracked (historical evidence) or `git rm --cached`
in a follow-up governance commit. Not a migration blocker.

## Recommended integration plan (Option A: direct merge)

Subtree merge is unnecessary — the two repositories are the same project with 97%
identical overlapping content.

1. **WIP snapshot** (master pointer unchanged):
   `git switch -c vps-wip && git add -A && git commit -m "WIP snapshot before migration"`
2. **Preserve both histories on GitHub** (non-destructive pushes to new refs):
   `git push origin master:vps/master vps-wip:vps/wip`
3. **Integration branch**:
   `git switch -c integrate-vps origin/main && git merge --allow-unrelated-histories vps/master`
   → resolve the single `.gitignore` conflict as described above; this analysis
   report is included in the merge commit or a follow-up commit.
4. **Push** `integrate-vps`, fast-forward `main` to it (via PR or direct merge).
5. **Cutover**: VPS switches to `main` tracking `origin/main`; replay `vps/wip`
   on top (`git cherry-pick` / `git rebase`); keep `master`, `vps/master`,
   `vps/wip` and the local backups until stability is confirmed.

Forbidden throughout: `git pull` across unrelated histories, any force push,
`reset --hard`, `checkout -- .`, `git clean`.
