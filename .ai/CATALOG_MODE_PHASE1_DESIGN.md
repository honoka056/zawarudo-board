# Catalog Mode Phase 1 Design

Date: 2026-06-18

Scope: read-only investigation and design for Pixmicat / Konomi Catalog Mode. No production files were modified.

## Current Pixmicat Catalog Code

Existing catalog implementation:

- `/var/www/konomi/00/module/mod_catalog.php`
- `/var/www/konomi/02/module/mod_catalog.php`
- `/var/www/konomi/64/module/mod_catalog.php`

All three files are byte-identical by SHA-256:

- `278945b3860d010d887492686ca6a9ac93c52adf857383348981f80c6105058b`

The module is an old Pixmicat album view:

- `mod_catalog` describes itself as an album-style image listing.
- `CATALOG_NUMBER` is fixed at `100`.
- `USE_SEARCH_CODE` is `true`, so it currently builds the catalog by searching posts with attached file extensions.
- It registers a top link labelled `相簿模式`.
- It emits inline CSS through `hookHeadCSS()`.
- It renders an independent `ModulePage()`, not static generated `catalog.htm`.

Key source locations:

- `mod_catalog.php:7-15`: class setup and module page URL.
- `mod_catalog.php:27-30`: top-link injection.
- `mod_catalog.php:32-43`: inline catalog CSS.
- `mod_catalog.php:45-135`: independent module page renderer.
- `mod_catalog.php:83-88`: per-post image tile output.
- `mod_catalog.php:137-145`: thumbnail display-size optimizer.

Module activation differs by board:

- `/var/www/konomi/00/config.php:83-93`: `mod_catalog` is enabled.
- `/var/www/konomi/02/config.php:70-76`: `mod_catalog` is enabled.
- `/var/www/konomi/64/config.php:70-75`: `mod_catalog.php` exists, but `mod_catalog` is not loaded.

## Related Thumbnail / Grid Features

Normal thread thumbnail output uses a stable structure:

```html
<a class="file-thumb" href="..." target="_blank" rel="nofollow">
  <img src="..." style="width: ...px; height: ...px;" class="img" alt="..." title="..." />
</a>
```

Observed locations:

- `/var/www/konomi/00/pixmicat.php:463-468`
- `/var/www/konomi/00/module/mod_ajax.php:185-195`
- `/var/www/konomi/00/inc_pixmicat.tpl:182-200`

Normal image expansion also targets `.file-thumb`:

- `/var/www/konomi/00/js/script_optimized_with_zh_comments.js:507-560`
- `/var/www/konomi/00/js/script.js:515-563`

Thumbnail Hide Mode currently targets only:

```js
var THUMB_SELECTOR = '.file-thumb img';
```

Observed locations:

- `/var/www/konomi/00/js/thumbnail-hide-mode.js:4-19`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js:79-90`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js:132-153`
- `/var/www/konomi/00/js/thumbnail-hide-mode.js:376-389`

The current catalog module does not use `.file-thumb`; it emits:

```html
<div class="list">
  <a href="..." target="_blank">
    <img src="..." style="..." title="..." alt="..." />
  </a>
</div>
```

Because of that, current Catalog Mode thumbnails are not controlled by Thumbnail Hide Mode.

## Existing Half-Finished Functionality

The existing catalog is functional but dated:

- It has working module routing through Pixmicat `ModulePage`.
- It has a top-link entry on boards where `mod_catalog` is enabled.
- It supports simple and detail styles through `style=detail`.
- Detail mode has inline hover JavaScript and delete checkboxes.
- CSS is inline and uses floats, fixed dimensions, and old class names.
- There is a typo in the CSS class name: `.mod_cataglog_table`.
- It directly assumes thumbnails are named `${tim}s.jpg`; it does not call `resolveThumbName()` like normal post rendering.
- It does not share the normal post thumbnail contract `.file-thumb img`.
- It does not currently provide a modern responsive grid layout.

This should be treated as a partial legacy implementation rather than a clean basis for a new user-facing Catalog Mode.

## Mobile Layout Considerations

Current catalog layout risks:

- `div.list` uses fixed `MAX_RW` / `MAX_RH` dimensions and `float:left`.
- There is no CSS grid or flex wrapping control.
- The page-switch table is floated and fixed-style.
- Detail-mode controls are `position:absolute` inside each tile and are likely hard to tap on mobile.
- Long title/metadata currently lives in the `title` attribute only, so there is little visible context on touch devices.

Recommended mobile baseline:

- Use a dedicated wrapper such as `.catalog-grid`.
- Use CSS Grid with responsive columns:
  - desktop: `grid-template-columns: repeat(auto-fill, minmax(140px, 1fr))`
  - mobile: `grid-template-columns: repeat(auto-fill, minmax(96px, 1fr))`
- Keep each tile stable with `aspect-ratio`.
- Keep thumbnail images inside `.file-thumb img`.
- Avoid hover-only controls in Phase 1.
- Put detail/admin mode behind a later explicit pass.
- Keep the existing floating Thumbnail Hide Mode toolbar clear of the bottom safe area.

## Thumbnail Hide Mode Compatibility

Best compatibility path:

1. Do not special-case old catalog markup in `thumbnail-hide-mode.js`.
2. Change any future Catalog Mode tile markup to use the existing `.file-thumb img` contract.
3. Let Thumbnail Hide Mode's existing MutationObserver and mode handling apply naturally.

This avoids widening Thumbnail Hide Mode selectors to all catalog images and prevents accidental hiding of UI icons, flags, emoji compatibility images, or non-post images.

Catalog tiles should therefore use:

```html
<a class="file-thumb catalog-thumb" href="..." target="_blank" rel="nofollow">
  <img class="img" src="..." alt="..." title="..." />
</a>
```

## Phase 1 Design Proposal

Goal: create a safer, modernized Catalog Mode while keeping the first implementation narrow and reversible.

Phase 1 should:

- Keep the existing Pixmicat `mod_catalog` module-page route.
- Modernize `mod_catalog.php` output structure for enabled boards.
- Preserve the existing top-link label `相簿模式`.
- Use normal `.file-thumb img` thumbnail markup so Thumbnail Hide Mode works without new JS selectors.
- Use `resolveThumbName()` rather than assuming `${tim}s.jpg`.
- Add catalog-specific class names:
  - `.catalog-mode`
  - `.catalog-toolbar`
  - `.catalog-grid`
  - `.catalog-card`
  - `.catalog-thumb`
  - `.catalog-meta`
  - `.catalog-pager`
- Move inline catalog CSS out of `hookHeadCSS()` into a standalone `css/catalog-mode.css` file if production implementation is approved.
- Load `css/catalog-mode.css` from `inc_pixmicat.tpl` with a cache-bust query.
- Keep JavaScript optional in Phase 1; avoid adding a separate catalog JS unless needed for a view toggle.
- Keep detail/admin delete mode unchanged or omit it from the first modernized view until separately designed.

Recommended Phase 1 board policy:

- Start with `/00` and `/02`, because `mod_catalog` is currently enabled there.
- Decide explicitly whether `/64` should enable `mod_catalog`; the module file exists but the board config does not load it.
- If `/64` is included, update only after confirming the desired UX for that board.

Recommended Phase 1 data policy:

- Use posts with existing attached images, matching current behavior.
- Keep page size at `100` initially to avoid behavior drift.
- Continue linking thumbnail click to original media in a new tab.
- Link each tile to the containing thread/post:
  - OP: `pixmicat.php?res={no}` or current board `PHP_SELF?res={no}`
  - reply: `pixmicat.php?res={resto}#r{no}`

Recommended Phase 1 non-goals:

- Do not introduce JSON catalog endpoints.
- Do not change posting, thread cache, or archive behavior.
- Do not redesign `mod_threadlist`.
- Do not add admin batch operations to the new grid until catalog viewing is stable.
- Do not widen Thumbnail Hide Mode to arbitrary `img` selectors.

## Expected File Impact For Future Implementation

Likely production files if Phase 1 is approved:

- `/var/www/konomi/00/module/mod_catalog.php`
- `/var/www/konomi/02/module/mod_catalog.php`
- optionally `/var/www/konomi/64/module/mod_catalog.php`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/02/inc_pixmicat.tpl`
- optionally `/var/www/konomi/64/inc_pixmicat.tpl`
- new or updated `/var/www/konomi/{board}/css/catalog-mode.css`

Probably unchanged:

- `pixmicat.php`
- `module/mod_ajax.php`
- `js/thumbnail-hide-mode.js`
- `css/thumbnail-hide-mode.css`
- `flags.js`
- country flag CSS/assets

If the CSS is loaded through `inc_pixmicat.tpl`, `mode=remake` is needed for generated index and board pages to receive the new CSS link. The catalog module page itself is dynamic and will use `head()` at request time.

Thread cache rebuild is not expected for Phase 1 because catalog output is not stored in per-thread cache and normal thread HTML is unchanged.

## Risk Assessment

Main risks:

- Enabling `/64` catalog changes visible navigation and may expose a mode users did not previously have.
- Rewriting `mod_catalog.php` could break admin detail/delete mode if it is modified without a separate design.
- Adding broad CSS could disturb legacy Pixmicat styles if selectors are not scoped.
- Using `.file-thumb` means normal click-to-expand code might attach if the page loads the main script; verify behavior on the module page before deployment.
- Mobile grid may need tuning for very narrow devices and large page counts.

Mitigations:

- Scope new CSS under `.catalog-mode`.
- Keep `/64` enablement as an explicit decision.
- Preserve current simple/detail query parameters until a replacement is accepted.
- Test Thumbnail Hide Mode states: off, placeholder, blur, black.
- Test catalog page on `/00` and `/02` before any `/64` change.
- Run `mode=remake` only if templates are changed.

## Verification Plan For Future Implementation

Minimum checks:

1. `/00` Catalog Mode opens from the top link.
2. `/02` Catalog Mode opens from the top link.
3. `/64` behavior matches the approved board policy.
4. Thumbnails render with real thumbnails where available and fallback image where not.
5. Tile links open original media.
6. Thread/post links resolve to the correct thread and reply anchor.
7. Thumbnail Hide Mode placeholder applies to catalog thumbnails.
8. Thumbnail Hide Mode blur applies to catalog thumbnails.
9. Thumbnail Hide Mode black mode applies to catalog thumbnails.
10. Normal thread pages still render and expand images correctly.
11. AJAX loaded normal posts remain unaffected.
12. Mobile viewport has no horizontal overflow and keeps controls tappable.

## Conclusion

Konomi already has a legacy Pixmicat `mod_catalog` implementation. It is usable as a starting point for routing and data access, but its markup and CSS should be modernized before treating it as the new Catalog Mode.

Phase 1 should keep the server-side module route, avoid broad JavaScript changes, and make catalog thumbnails conform to the existing `.file-thumb img` contract so Thumbnail Hide Mode compatibility comes from shared markup rather than extra special cases.
