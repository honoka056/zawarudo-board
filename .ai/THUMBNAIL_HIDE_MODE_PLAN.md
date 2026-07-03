# Thumbnail Hide Mode Plan

Date: 2026-06-17

Scope: first-phase design plan for a Pixmicat/Konomi front-end Thumbnail Hide Mode. No production files were modified.

Governance status: Planning document only. Implementation requires explicit confirmation before any production edit.

Related request: `~/codex-test/thumbnail-hide-mode.txt`

## Target

Add a low-interruption front-end mode that replaces visible thumbnail images with a fixed placeholder while preserving the existing thumbnail box size and original full-image links.

The feature must not modify PHP logic, the database, thumbnail generation, original image URLs, Markdown behavior, or ID color behavior.

## Production Observations

Active Pixmicat boards currently relevant to front-end work:

- `/var/www/konomi/00`
- `/var/www/konomi/02`
- `/var/www/konomi/64`

Observed template and script structure:

- Board template: `inc_pixmicat.tpl`
- Main script load in `JSHEADER`: `js/script_optimized_with_zh_comments.js`
- Flags script load in `FOOTER`: `js/flags.js`
- Thread container: `<div id="threads" class="autopagerize_page_element">`
- Thread and reply blocks render `{$IMG_SRC}`.
- Generated thumbnails use:

```html
<a class="file-thumb" href="ORIGINAL" target="_blank" rel="nofollow">
  <img src="THUMB" style="width: 125px; height: 125px;" class="img" alt="..." title="..." />
</a>
```

Observed JavaScript behavior:

- `script_optimized_with_zh_comments.js` handles `.file-thumb` click expansion.
- AJAX thread expansion uses `pixmicat.php?mode=module&load=mod_ajax&action=thread&html=true&op=...`.
- Newly inserted AJAX posts call `onPostLoaded(json[i]['no'])` and `onThreadUpdated(op)`.
- Existing code resets popup-post cloned thumbnail image `height` and `width` CSS in `_addPopupPost()`, so this feature should avoid relying on only jQuery-added inline CSS for state.

Observed asset path status:

- `/var/www/konomi/00/js` exists.
- `/var/www/konomi/00/css` does not currently exist.
- `/var/www/konomi/00/assets` does not currently exist.
- `/var/www/konomi/00/module/css` exists.
- `~/codex-test/assets/00031-3572356942.png` is the source image for the placeholder.
- Runtime placeholder should use a derived WebP file: `assets/thumbnail-hidden-placeholder.webp`.

Observed board differences:

- `00`, `02`, and `64` `inc_pixmicat.tpl` files are not content-identical.
- `00` and `64` `script_optimized_with_zh_comments.js` currently match by checksum.
- `02` `script_optimized_with_zh_comments.js` differs from `00`/`64`.
- Therefore implementation should be applied and verified per board, not blindly copied as a single identical patch.

## Proposed Files

Per active board, add:

- `js/thumbnail-hide-mode.js`
- `css/thumbnail-hide-mode.css`
- `assets/00031-3572356942.png` as source reference
- `assets/thumbnail-hidden-placeholder.webp` as the runtime placeholder

The requested `css/` and `assets/` directories do not currently exist under the active board roots, so implementation must create them if the requested paths are accepted.

Alternative if avoiding new root-level directories is preferred:

- CSS could live under the existing `module/css/` path, but this would diverge from the requested `css/thumbnail-hide-mode.css` path.
- The placeholder image could live under a shared common path, but this would diverge from the requested `assets/00031-3572356942.png` path.

Recommended first implementation is to follow the requested paths exactly and create `css/` and `assets/` per active board.

## Template Load Points

Recommended `inc_pixmicat.tpl` additions:

1. Add CSS in `HEADER`, after `/custom_css`:

```html
<link rel="stylesheet" href="css/thumbnail-hide-mode.css?t=thumbnail-hide-20260617">
```

2. Add JS in `JSHEADER`, after `script_optimized_with_zh_comments.js`:

```html
<script type="text/javascript" src="js/thumbnail-hide-mode.js?t=thumbnail-hide-20260617"></script>
```

Reason:

- CSS loads before page rendering.
- JS loads after jQuery and the main Pixmicat script, while still before the body content is parsed.
- The module can attach `DOMContentLoaded` and `MutationObserver` without editing `script_optimized_with_zh_comments.js`.

Footer loading is also possible, but `JSHEADER` keeps feature scripts grouped and avoids waiting until after `flags.js`.

## JavaScript Architecture

Use a standalone IIFE module with no global dependency except standard DOM APIs:

```js
(function () {
  'use strict';

  var STORAGE_KEY = 'thumbnailHideMode';
  var PLACEHOLDER_SRC = 'assets/thumbnail-hidden-placeholder.webp';
  var SELECTOR = '.file-thumb img';

  function isEnabled() {}
  function setEnabled(enabled) {}
  function applyToImage(img) {}
  function restoreImage(img) {}
  function applyAll(root) {}
  function updateButton() {}
  function createButton() {}
  function observeMutations() {}
  function init() {}
})();
```

Core behavior:

- On enable, query `root.querySelectorAll('.file-thumb img')`.
- For each thumbnail:
  - If `data-original-src` is absent, store the current `src` into it.
  - Set `src` to `assets/thumbnail-hidden-placeholder.webp`.
  - Add a CSS marker class such as `thumbnail-hide-mode-placeholder`.
  - Preserve existing `width`, `height`, `style`, `class`, `alt`, `title`, and parent `<a href>`.
- On disable:
  - Restore `src` from `data-original-src`.
  - Remove the marker class.
  - Keep `data-original-src` so repeated toggles are cheap and stable, or remove it after restoration if a cleaner DOM is preferred.

Recommended restoration behavior:

- Keep `data-original-src`; this avoids losing the original if another script briefly changes `src`.
- If the current `src` is not the placeholder, do not overwrite it on enable; only record first-seen non-placeholder `src`.

Popup and image expansion compatibility:

- The main Pixmicat click handler expands from the parent `.file-thumb` `href`, not from the thumbnail `img.src`, so original image/video expansion should keep working.
- When a thumbnail is hidden, clicking it still opens the original file because the parent `href` is unchanged.
- If an expanded image is already open, toggling this mode only affects thumbnail images, not `.expanded-element`.

## CSS Architecture

Use scoped selectors only:

```css
#thumbnail-hide-mode-toggle {
  position: fixed;
  right: 10px;
  bottom: 10px;
  z-index: 9999;
}

.thumbnail-hide-mode-placeholder {
  object-fit: cover;
}
```

Button style should match Futaba/Pixmicat:

- Small fixed button in the lower-right corner.
- Neutral border and flat background.
- No Bootstrap classes.
- Use the text `圖` as the default label.
- Use `title="縮圖隱藏模式"` for discoverability.
- Add active state text or class, for example `圖*` or darker background when enabled.

Recommended label:

- Use `圖`.

Reason:

- The task file suggests `圖` or `👁`.
- `圖` fits the text-heavy Futaba/Pixmicat UI and avoids emoji rendering/font inconsistencies.

## AutoPager / AJAX Compatibility

Use `MutationObserver` on `#threads` if present, otherwise `document.body`.

Behavior:

- When nodes are added, call `applyAll(addedNode)` if localStorage state is enabled.
- Also scan descendants of added nodes.
- Debounce with `requestAnimationFrame` if many nodes are inserted at once.

Why this works:

- Pixmicat AJAX thread expansion inserts `json[i]['html']` into the DOM.
- AutoPager-like tools append new page elements into `.autopagerize_page_element`.
- MutationObserver catches both native AJAX inserts and third-party AutoPager/infinite-scroll DOM additions without editing existing AJAX code.

Fallback:

- If `MutationObserver` is unavailable, run `applyAll(document)` on `DOMContentLoaded` and on `window.load`, then expose no extra behavior for later inserts. This is acceptable for very old browsers but should be noted as reduced compatibility.

## localStorage Design

Key:

```text
thumbnailHideMode
```

Values:

- Enabled: `true`
- Disabled: `false`

Read behavior:

- Treat only string `true` as enabled.
- Missing key and all other values are disabled.

Write behavior:

- On toggle, write the new state with `localStorage.setItem(STORAGE_KEY, enabled ? 'true' : 'false')`.
- Wrap localStorage reads/writes in `try/catch` so private browsing or blocked storage does not break the page.

## Risk Assessment

Low-risk areas:

- No PHP, database, thumbnail generation, or original image links are changed.
- The existing `.file-thumb` click expansion should continue because it uses parent `href`.
- Markdown and ID color behavior should be unaffected because the module only targets `.file-thumb img`.

Medium-risk areas:

- New `css/` and `assets/` directories do not currently exist under active board roots.
- `inc_pixmicat.tpl` differs across `00`, `02`, and `64`, so each board needs its own backup and diff review.
- Generated pages may need Pixmicat regeneration or cache refresh before new template tags appear everywhere.
- Placeholder image sizing depends on preserving the existing inline thumbnail `style`; CSS should not reset width or height.
- Cloned popup posts can have thumbnail CSS width/height cleared by existing code, so hidden cloned thumbnails may display using intrinsic placeholder dimensions unless the original inline `style` is preserved in the clone. This needs browser verification.

Validation required before rollout:

- Load `/00/`, `/02/`, and `/64/` index pages.
- Toggle on/off and verify thumbnail dimensions do not shift.
- Verify original image/video expansion still uses parent `href`.
- Verify AJAX thread expansion inserts new posts and hidden mode applies to them.
- Verify AutoPager/infinite-scroll appended pages are handled if the site uses such tooling.
- Verify localStorage persists after reload.
- Verify Markdown rendering and ID color rendering are unchanged.

## First-Phase Deliverables

This document satisfies the first-phase planning requirement:

1. Involved file list.
2. Template modification locations.
3. JavaScript architecture.
4. CSS architecture.
5. AutoPager compatibility plan.
6. localStorage design.
7. Risk assessment.

No production implementation has been performed.

## Second-Stage `/00` Staging Update

The updated second-stage request changed the runtime placeholder requirement:

- Source image: `~/codex-test/assets/00031-3572356942.png`
- Runtime image: `assets/thumbnail-hidden-placeholder.webp`
- Required dimensions: `250 x 250`
- Target size: below `50KB`

Staging conversion result:

- Source dimensions: `1024 x 1536`
- Final dimensions: `250 x 250`
- Final file size: `8,288` bytes
- Conversion method:

```bash
magick assets/00031-3572356942.png \
  -auto-orient \
  -resize '250x250^' \
  -gravity North \
  -extent 250x250 \
  -strip \
  -quality 60 \
  -define webp:method=6 \
  projects/zawarudo-board/staging/thumbnail-hide-mode-00/assets/thumbnail-hidden-placeholder.webp
```

Staging files were prepared for `/var/www/konomi/00`, but production deployment is blocked until write permission or privileged deployment is available.
