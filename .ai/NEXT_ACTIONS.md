# Next Actions

## NAS-S01 Manual Install Pending

NAS-S01 Archive Serving Cutover is prepared but not installed because Codex
does not have usable root sudo in this session.

Manual install:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/install-nas-s01-cutover.sh
```

Manual verification:

```bash
bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/verify-nas-s01-cutover.sh
```

Manual rollback:

```bash
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
```

If verification PASS is confirmed, record NAS-S01 as installed/PASS before
authorizing any `NAS-C01 Linode Volume Dependency Removal START`.

## NAS-M01 Completed - Cost Removal Follow-Up

NAS-M01 Archive Media Backfill To NAS completed on 2026-07-04. The current
local `/srv/majeur/virtuelles/archive/src/` directory was backfilled to the NAS
destination with 218 files / 124,526,215 bytes transferred. Source files were
retained and SHA256 verification matched all 218 files.

Next gates needed before Linode volume cost can be removed:

1. Authorize `NAS-S01 Archive Serving Cutover START`.
2. Choose serving model:
   - VPS nginx proxy/cache to NAS origin, preserving `/virtuelles/archive/src/...`;
   - direct NAS/tunnel/CDN serving only if explicitly accepted;
   - R2/cloud object storage if cost/reliability tradeoff is preferred.
3. Test direct image files, MP4/WebM files, Range requests, missing files,
   cache miss, cache hit, NAS offline behavior, timeout behavior, and rollback.
4. Fix or compensate for archived `player.php?v=/virtuelles/src/...` video
   links before removing any Linode media source needed by old archive pages.
5. Only after serving cutover passes, authorize a separate
   `NAS-C01 Linode Volume Dependency Removal START`.
6. Do not delete `/mnt/debian3/virtuelles/archive/src`, remove the Linode
   volume, change symlinks, or change nginx before the relevant later gate.

## Before Any Project Work

1. Read every file in `.ai/`.
2. Confirm the active target line: Bazukachan or Pixmicat.
3. Reconfirm whether production code changes are allowed for the current task.
4. Perform a read-only audit of the exact files involved.
5. Update `SESSION_LOG.md` with the audit summary.

## Recommended Bazukachan Next Steps

Git migration planning:

1. Treat `GIT_MIGRATION_PLAN.md` as the current planning document for creating the clean `zawarudo-bazukachan` source repository.
2. Do not initialize Git inside `/srv/majeur`.
3. Do not modify production while preparing the repository plan.
4. Run a read-only source-boundary inventory of `/srv/majeur` before creating any repository.
5. Classify paths as source, documentation, sanitized example config, generated/runtime state, or private state.
6. Produce a local inventory artifact such as `.ai/git-migration-inventory-YYYYMMDD.md`.
7. Review and adjust the proposed `.gitignore` against real Bazukachan board/runtime paths before `git init`.
8. Create the first repository draft in a local staging directory, not in production.
9. Add durable maintainer-facing docs under the future repository's `docs/` directory.
10. Split the first patch series into inventory, clean baseline import, documentation baseline, test/check harness, config separation, API baseline documentation, and only then behavior patches.

1. Document the existing 4chan-compatible API:
   - `/{board}/catalog.json`
   - `/{board}/threads.json`
   - `/{board}/res/{thread_id}.json`
   - `/{board}/{page}.json`
2. Inspect `inc/route.php`, `inc/controller.php`, `inc/functions.php`, and `inc/api.php` in detail.
3. Confirm generated JSON schema with sample files.
4. Decide whether new read-only endpoints are needed:
   - `GET /api/boards`
   - `GET /api/latest`
   - `GET /api/post/{board}/{id}`
   - `GET /api/thread/{board}/{id}`
5. Avoid `GET /api/post/{id}` unless cross-board ID uniqueness is solved.
6. Prefer no database schema changes for these read-only endpoints.

## Recommended Pixmicat Next Steps

Current priority:

1. Treat Country Flag PNG Migration Phase A as completed and accepted.
2. Before Phase B implementation, decide the supported-country whitelist. The current candidate set remains `TW`, `MO`, `JP`, `HK`, `AU`, `IT`, `US`, `LB`, `FR`, `GR`, `GB`, `KR`, and `BE`.
3. Design the exact Phase B `render_country_flag()` behavior:
   - Whitelisted country: keep `.country-flag country-{code}`.
   - Valid but unsupported two-letter country: output visible `.country-code` text such as `CA`.
   - Invalid or failed lookup: output `??`.
4. Plan Phase B cache handling before deployment:
   - Run `mode=remake` for `00`, `02`, and `64`.
   - Rebuild or clear thread cache if stale thread HTML can contain non-whitelisted empty `.country-flag` spans.
   - Keep a rollback path to restore full sprite CSS support if needed.
5. Preserve the scoped `flags.js` compatibility layer until legacy emoji content is either rebuilt or no longer required.
6. Do not implement Phase B until production modification is explicitly approved.

1. Treat `/var/www/2cha-core/core/module/` as an incomplete integration path that is on hold.
2. Do not update or rely on the 2cha-core module copy for the immediate Markdown work.
3. For future Markdown changes, continue treating `/var/www/konomi/00`, `/var/www/konomi/02`, and `/var/www/konomi/64` as the active synchronized board set.
4. Back up current production Markdown files before any future behavior change.
5. Do not include `/var/www/konomi/01` in the active Markdown rollout unless the board is explicitly reactivated, even though its config currently lists `mod_markdown_simplified`.
6. Keep the original four supported syntaxes as the compatibility baseline:
   - `~~text~~`
   - `==text==`
   - `**text**`
   - `_text_`
   Current deployed production also supports `[small]`, `[large]`, `[c1]` through `[c12]`, legacy `[red]`, `[blue]`, `[green]`, `[gray]` aliases, and `[white]`, `[brown]`, `[black]` aliases.
7. Before changing production Markdown behavior, test parsing against URLs, generated anchors, HTML entities, quote links, CJK text, nested markers, empty markers, and multiline input.
8. Prefer small, compatible fixes over adding broad Markdown syntax.
9. Browser-test the color-code help popup on a real mobile viewport/device to confirm the fixed centered popup does not cover critical form controls or overflow off-screen.

Thumbnail Hide Mode planning:

1. Browser-test `/00/`, `/02/`, and `/64/` fixed lower-right controls: top, thumbnail hide, and bottom.
2. Browser-test toggle persistence, layout stability, click-to-expand behavior, AJAX thread expansion, AutoPager/infinite-scroll additions if present, Markdown rendering, and ID color rendering.
3. If browser testing passes, record the result in `SESSION_LOG.md`.

API backlog:

1. Confirm whether `/var/www/konomi/00/module/mod_api.php` exists in any staging or backup location.
2. Audit Pixmicat module loading and routing behavior.
3. Audit read-only post and thread data access.
4. Design planned endpoints before implementation:
   - `/00/api/latest`
   - `/00/api/post/123`
   - `/00/api/thread/123`
5. Decide whether response schemas should align with Bazukachan, 4chan, or Pixmicat-native structures.
6. Build or test in a non-production copy unless explicitly instructed otherwise.

## Modernization Charter Deliverables (2026-06-23)

Outline versions exist in `.ai/`: `PROJECT_VISION.md`, `TECHNICAL_DEBT.md`, `ROADMAP.md`.

1. Requester selects which sections to expand from outline → full content.
2. Confirm open decisions before expansion:
   - API schema target: 4chan / Bazukachan / Pixmicat-native?
   - MariaDB migration: formally schedule, or keep "measure first"?
   - Archive media: NAS-only mirror / NAS-origin proxy / R2 / hybrid?
   - Account-based moderation scope: per-board or unified cross-board identity?
3. For each expanded debt item (D1–D15 in `TECHNICAL_DEBT.md`), add Benefits / Risks /
   Migration path / Rollback strategy per charter Constraints §6.
4. Keep `PROJECT_VISION.md` / `TECHNICAL_DEBT.md` / `ROADMAP.md` in sync with new findings.
5. Quick low-risk wins available now (see ROADMAP Phase 1): catalog `.file-thumb` (D7),
   permission normalization (D3/D5), error.log permission fix (D10).

## Engineering Plan v1 (2026-06-23)

`ENGINEERING_PLAN.md` now defines the tactical 6–12 month plan (P0–P3, dependency graph,
Next-90-Days, deferred work, success metrics, Now/Next/Later/Future order).

Immediate "Now" bucket (all production-touching items require explicit per-item approval):
1. P0-1 Git baseline inventory (read-only start; no `git init` in production).
2. P0-2 ⚠ permission normalization (three boards → `linne056:www-data 664`).
3. P0-3 ⚠ catalog `.file-thumb` (00/02; 64 if approved).
4. P0-4 ⚠ error.log permission fix.
Decision needed to unblock "Next": API schema target (4chan / Bazukachan / native).

## Catalog Thread-Card Redesign (2026-06-23, in progress at mockup stage)

Goal (revised from "module→core", which is PAUSED): modernize `mod_catalog` presentation into
4chan-style thread cards (OP thumbnail + title `sub` + short excerpt `com` + R/I stats). This is
the enhanced form of Catalog Phase 1 (D7 / objective D); module-layer, reversible.

Frontend constraint (DECISIONS 2026-06-23): CSS-first + minimal vanilla JS, **no heavy framework**;
all effects low-cost, **toggleable**, progressive-enhancement. Real build must add an explicit
user-facing effects off switch (mockup currently only honors `prefers-reduced-motion`).

Art mockups exist in `staging/` (see SESSION_LOG 2026-06-23 for the read-only audit + v1→v2→v3
diff, and v4 public-feedback version). Awaiting requester sign-off on art direction, then:
1. Resolve open decisions: show vs hide no-image threads; keep legacy 純圖模式 toggle; confirm
   the "I" image-count stat (needs an extra per-thread `COUNT(... ext<>'')` query).
2. Choose next deliverable: (a) design doc `CATALOG_THREAD_CARD_REDESIGN.md`, or (b) staging
   prototype of the rewritten `mod_catalog.php` `ModulePage()` (thread-centric loop + `.file-thumb`).
3. Before any production edit on 00/02/64: back up `module/mod_catalog.php`, `php -l`, deploy to
   staging/one board first, then remake only if a tpl/CSS link is added. 64 currently does NOT
   load mod_catalog — decide whether to enable it.

## Documentation Maintenance

- Add new findings to `CURRENT_STATUS.md`.
- Add irreversible or architectural choices to `DECISIONS.md`.
- Add uncertainty to `OPEN_QUESTIONS.md`.
- Mark resolved questions in `OPEN_QUESTIONS.md`.
- Add chronological notes to `SESSION_LOG.md`.
- Record every future work item in `NEXT_ACTIONS.md` before treating it as part of the project backlog.

## Recommended Catalog Mode Phase 1 Next Steps

1. Confirm whether Phase 1 should target `/00` and `/02` only, or also enable `mod_catalog` on `/64`.
2. Before implementation, back up each target board's `module/mod_catalog.php` and `inc_pixmicat.tpl`.
3. In staging, modernize `mod_catalog.php` output to use scoped `.catalog-mode` / `.catalog-grid` markup and `.file-thumb img` thumbnails.
4. Prefer a standalone `css/catalog-mode.css` loaded from `inc_pixmicat.tpl` with cache-bust, instead of continuing inline catalog CSS.
5. Keep `js/thumbnail-hide-mode.js` unchanged unless browser testing proves a catalog-specific gap.
6. Preserve current simple/detail URL behavior until a separate admin/detail-mode design is approved.
7. If `inc_pixmicat.tpl` changes, run `mode=remake` for affected boards so generated index/page HTML loads the new CSS.
8. Do not clear thread cache for Phase 1 unless normal thread HTML is changed.
9. Verify `/00` and `/02` catalog pages on desktop and mobile; if `/64` is approved, verify it separately because its catalog module is currently not enabled.

## Recommended Pixmicat Maintenance Next Steps

1. Review `/var/www/konomi/00/error.log` and `/var/www/konomi/64/error.log` ownership/mode because CLI `mode=remake` currently emits `Permission denied` warnings from `lib/lib_simplelogger.php`.
2. Keep the hidden `name="email" value="foo@foo.bar"` honeypot in future posting-form edits unless the anti-spam field-trap logic is redesigned at the same time.
3. Do not reintroduce user-facing SAGE UI; bump behavior is now owned by the backend Autosage policy.

## Recommended Storage Migration Next Steps

Current architecture-review priority:

1. Implement NAS rsync mirror-only first as a non-production-impacting backup.
2. Add Cloudflare R2 as archive-only offsite sync only after NAS mirror validation and policy decisions.
3. Measure real `/virtuelles/archive/src/` request count and byte volume before choosing any public serving cutover.
4. Do not modify production nginx, archive PHP, symlinks, or Linode volume allocation before mirror validation, player-link strategy, and rollback testing.

Archive video player path priority:

1. In a staging/non-production copy, add the minimal `player.php?v=/{board}/src/` to `player.php?v=/{board}/archive/src/` rewrite inside `Archive::archiveThread()`.
2. Test by archiving a thread containing MP4/WebM and confirming generated archive HTML points player links to `/virtuelles/archive/src/`.
3. Back up existing `/srv/majeur/virtuelles/archive/res/*.html` before any production repair.
4. Batch-repair existing archive HTML only after staging validation.
5. Do not change `player.php` as the first fix, because it is generic and lacks archive context.

1. Treat `/mnt/debian3/virtuelles/archive/src` as the first migration candidate because it is the largest cold-media-looking directory at about `40G`.
2. Before moving media, inventory generated HTML/JSON URL references for `/virtuelles/src` and `/virtuelles/archive/src`.
3. Decide whether migrated media should remain same-origin through nginx, move to a NAS-backed mount, or move to Cloudflare R2/CDN URLs.
4. Confirm whether `/var/www/konomi/69_stop` is inactive before treating `/mnt/debian3/konomi/69/src` as archive/offload data.
5. Review nginx log rotation and retention because `/var/log/nginx` is about `2.2G` on `/`.
6. Run a privileged read-only follow-up only if exact Docker/MariaDB sizes or `majeur-carousel` code paths are required.
7. Back up `/mnt/debian3`, `/srv/majeur`, `/var/www/konomi`, and relevant database/stateful data before changing symlinks, mounts, upload paths, or generated URL behavior.
8. If using Cloudflare R2, prototype archive-only migration first and measure R2 Class B read operations under real traffic/cache behavior before moving active media.
9. If using a local Debian 13 host, start with one-way `rsync` backup from VPS to home storage; do not make it production origin until uptime, bandwidth, DNS/proxy, and rollback behavior are tested.
10. For archive NAS migration, first mirror `/mnt/debian3/virtuelles/archive/src` to the home Debian 13 host with `rsync` and verify sample checksums before changing nginx or application behavior.
11. Prototype same-origin nginx proxy/cache for `/virtuelles/archive/src/` to the home NAS before considering direct external redirects.
12. Fix or account for archived video player links that still use `player.php?v=/virtuelles/src/` before removing the Linode archive media copy.
13. Before implementing the rsync mirror, choose the NAS target path, SSH transport method, delete/retention policy, bandwidth cap, and freshness target.
14. Implement future rsync mirror as NAS-pull over SSH with a systemd timer, starting with dry-run and then initial sync without `--delete`.
15. Validate the future mirror with file count, total bytes, metadata manifest, and sample checksums before using it for any serving path.
16. Before making the NAS a production archive origin, confirm home uplink throughput, data caps, ISP restrictions, static IP/DDNS/tunnel design, power reliability, and NAS free-space/health monitoring.
17. Measure real production request count and byte volume for `/virtuelles/archive/src/` and `/virtuelles/src/` before choosing NAS-origin or R2-origin serving.
18. If using nginx proxy/cache to the NAS, test image files, MP4/WebM files, Range requests, cache misses, cache hits, NAS-offline behavior, missing files, timeout behavior, and rollback.
19. If using Cloudflare R2, sync archive media first as an offsite target and measure Class B read operations under real cache behavior before moving public URLs.

## Phase 3C-1B: CLOSED (2026-07-03) - Next: C2 Storage Backend Externalization

Phase 3C-1B is CLOSED with status IMPLEMENTATION VERIFIED (see `DECISIONS.md`
2026-07-03 and `RI_IMPLEMENTATION_HISTORY.md`). RI-01 through RI-04 all PASS;
Final Verification Review PASS. Backups: `backups/archive.php.bak-phase3c1b-ri0{1,2,3,4}-20260703`.

Milestone snapshot (2026-07-03): `backups/milestone-phase3c1b-complete-20260703/`
(production code+config tar excluding media/generated pages, docs tar,
SHA256-MANIFEST). Git baseline: repo initialized at `projects/zawarudo-board/`,
commit 25562b5, annotated tag `phase3c1b-complete`. The production tar contains
instance-config secrets: mode 600, git-ignored, hash pinned in the manifest.
Do not push the repo to any remote before a secret audit (GIT_MIGRATION_PLAN).

1. Phase 3C-2 Storage Backend Externalization Reference Implementation is
   CLOSED with status IMPLEMENTATION VERIFIED. Specification review verdict
   APPROVED; status FROZEN. C2-RI-01 Backend Interface +
   LocalFilesystemBackend is PASS. C2-RI-02 Local Backend Selection Wiring is
   reviewer-confirmed PASS. C2-RI-03 Manifest Schema vNext For Legs is
   reviewer-confirmed PASS. C2-RI-04 SSH/SFTP Backend Harness, Disabled By
   Default is reviewer-confirmed PASS. C2-RI-05 Optional External Dual-Write,
   Disabled By Default is reviewer-confirmed PASS. C2-RI-06 Optional External
   Dual-Write Rehearsal is reviewer-confirmed PASS. Current Active Patch is
   None.
   Architecture Review:
   `PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_ARCHITECTURE_REVIEW_20260703.md`.
   Frozen Specification:
   `PHASE3C2_STORAGE_BACKEND_EXTERNALIZATION_SPECIFICATION_DRAFT_20260703.md`.
   C2-RI rollback artifacts:
   `backups/archive.php.bak-phase3c2-ri01-20260703` and
   `backups/archive.php.bak-phase3c2-ri02-20260703`,
   `backups/archive.php.bak-phase3c2-ri03-20260703`,
   `backups/archive.php.bak-phase3c2-ri04-20260703`, and
   `backups/archive.php.bak-phase3c2-ri05-20260703`. C2-RI-06 rehearsal
   evidence:
   `staging/phase3c2-ri06-rehearsal/evidence.json`.
   Phase 3D Production Rollout Planning has started. Draft artifact:
   `PHASE3D_PRODUCTION_ROLLOUT_PLAN_20260703.md`. 3D-G1 Readiness Audit is
   reviewer-confirmed PASS; audit artifact:
   `PHASE3D_G1_READINESS_AUDIT_20260703.md`. 3D-G2 Production Transport Patch
   Plan is reviewer-confirmed PASS / APPROVED; plan artifact:
   `PHASE3D_G2_PRODUCTION_TRANSPORT_PATCH_PLAN_20260703.md`. 3D-T01 Secret
   Path And Config Contract is implemented and awaiting reviewer gate;
   artifact:
   `PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md`; validator:
   `staging/phase3d-t01/validate_archive_external_config.php`. Current Active
   Patch is None. Production rollout is NOT GRANTED. 3D-T02 is NOT GRANTED.
   No production external backend activation, NAS write, SSH/SFTP production
   write, archive.php transport behavior change, nginx/Docker/DB change,
   public URL change, C3/object storage work, or rollout execution before a
   later explicit gate.
2. Future-work findings F1-F7 from the Final Verification Review (staged
   publish, DB row verification, index verification, auto-feature isolation,
   production E2E validation, .stage/.evidence retention + nginx dotfile
   policy, TSV export) are candidate inputs for C2 planning; none is a
   blocker or a specification failure.
3. Carry forward the Phase 3C-1B working discipline into C2: gate per patch
   (START approval separate from code approval), pre-edit backup, `php -l`,
   diff review, ledger + session log entries, declared-functional-change
   statement, One Patch At A Time.

## Recommended Konomi Homepage / Tomari Guruguru Next Steps

1. Confirm whether the target is the root homepage, the `/00` Pixmicat board homepage, or both.
2. Confirm asset rights before deploying bundled Tomari character/audio assets publicly.
3. Build Tomari Guruguru in a non-production workspace with Node.js compatible with upstream requirements.
4. Verify that `npm run build` produces static assets that work under `/tomari-guruguru/`.
5. Test a same-origin standalone deployment path before editing any production homepage file.
6. If embedded display is required, prototype an iframe in a non-production copy of `mainmenu.htm` or `index3.html`.
7. Test microphone behavior over HTTPS with iframe `allow` attributes if `talk.html` is required.
8. Avoid direct embedding into Pixmicat generated pages unless a separate prototype proves CSS/JS isolation.

## Recommended Site Mascot Asset Next Steps

1. Create `assets/character/site-mascot/` in the local project workspace when source assets are ready.
2. Write a design brief for the original site mascot before generating frames.
3. Decide whether the first milestone is `A` only, `A+D`, reduced `3 x 3`, full `5 x 5` guruguru, or full `A-F` talk mode.
4. If using SDXL, produce a stable front reference and style guide before generating sheets.
5. Consider LoRA only after the mascot design is stable and enough high-quality references exist.
6. Prefer layered source art for eyes and mouth states to reduce drift across `A-F`.
7. For the first interactive prototype, generate `A` and `D` as `4500 x 4500` transparent PNG sheets and slice them into `50` frames.
8. Keep source sheets, generated slices, prompts, and rights notes in the local project workspace until production deployment is explicitly approved.
