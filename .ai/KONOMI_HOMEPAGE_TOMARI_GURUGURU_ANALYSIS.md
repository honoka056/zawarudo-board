# Konomi Homepage Tomari Guruguru Integration Analysis

Date: 2026-06-15

Scope: read-only analysis of `/var/www/konomi` homepage structure and feasibility of embedding `https://github.com/rotejin/tomari-guruguru`.

No production files were modified.

## Source Summary

Local source observed:

- `/var/www/konomi`
- `/var/www/konomi/index.html`
- `/var/www/konomi/index2.html`
- `/var/www/konomi/index3.html`
- `/var/www/konomi/menu.html`
- `/var/www/konomi/mainmenu.htm`
- `/var/www/konomi/common/css/mainstyle.css`
- `/var/www/konomi/common/js/menu.js`
- `/var/www/konomi/00/inc_pixmicat.tpl`
- `/var/www/konomi/00/index.htm`
- `/var/www/konomi/00/lib/lib_common.php`
- `/var/www/konomi/00/lib/lib_pms.php`
- `/var/www/konomi/00/config.php`

External project observed:

- GitHub repo: `https://github.com/rotejin/tomari-guruguru`
- Public demo path noted by upstream: `https://rotejin.github.io/tomari-guruguru/`
- Upstream stack: React 18, Vite 8, `@vitejs/plugin-react`.
- Upstream build requirements: Node.js `^20.19.0 || >=22.12.0`.
- Upstream build script: `npm run build`.
- Upstream Vite build base: `/tomari-guruguru/`.
- Upstream entry pages: `index.html`, `guruguru.html`, `talk.html`.
- Upstream runtime assets: `public/slices2/**`, referenced as `slices2/{sheet}/r{row}c{col}.webp`.

Important licensing note:

- Upstream program code is MIT.
- Upstream character images, sliced frames, screenshots, thumbnails, and audio are not MIT and have additional restrictions. Reusing bundled Tomari assets on 2cha/Konomi requires rights review or replacement with owned/permitted assets.

## Homepage Structure

### HTML Entry Files

The root entry file is:

- `/var/www/konomi/index.html`

Observed behavior:

- Uses `<frameset cols="120,*">`.
- Loads `menu.html` into frame `menu`.
- Loads `mainmenu.htm` into frame `cont`.
- Contains mobile/tablet detection JavaScript that asks users whether to redirect to `https://2cha.org/index2.html`.

Other homepage variants:

- `/var/www/konomi/index2.html`: mobile/simple page with menu links, inline CSS, `/common/css/mainstyle.css`, `/custom_css`, and inline `document.write(screen.width + 'x' + screen.height)`.
- `/var/www/konomi/index3.html`: non-frames page that combines a side menu and content area; loads `/common/css/mainstyle.css`, `/custom_css`, jQuery 3.4.1, and `/common/js/menu.js`. This appears like an alternative or newer homepage, but the observed root entry remains `index.html`.
- `/var/www/konomi/menu.html`: frameset left menu.
- `/var/www/konomi/mainmenu.htm`: frameset content pane.

### Pixmicat Board Entry

The Pixmicat `/00` board entry file is:

- `/var/www/konomi/00/index.htm`

It is generated from the Pixmicat template:

- `/var/www/konomi/00/inc_pixmicat.tpl`

The board runtime entry script is:

- `/var/www/konomi/00/pixmicat.php`

The configured Pixmicat generated entry name is:

- `PHP_SELF2 = index.htm`

The configured Pixmicat template is:

- `TEMPLATE_FILE = inc_pixmicat.tpl`

## Template Locations

Root homepage:

- No PHP template was observed for the root homepage.
- Root homepage is static HTML: `/var/www/konomi/index.html`, with frame content in `menu.html` and `mainmenu.htm`.

Pixmicat board template:

- `/var/www/konomi/00/inc_pixmicat.tpl`

Pixmicat template blocks observed:

- `HEADER`
- `JSHEADER`
- `TOPLINKS`
- `BODYHEAD`
- `POSTFORM`
- `FOOTER`
- post/reply/search blocks

## JavaScript Loading

Root homepage:

- `/var/www/konomi/index.html`: inline mobile/tablet redirect prompt JavaScript.
- `/var/www/konomi/menu.html`: jQuery 3.4.1 from Google CDN and `/common/js/menu.js`.
- `/var/www/konomi/mainmenu.htm`: no external JavaScript observed.
- `/var/www/konomi/index2.html`: inline `document.write` for screen resolution.
- `/var/www/konomi/index3.html`: jQuery 3.4.1 from Google CDN, `/common/js/menu.js`, and inline mobile/tablet redirect prompt JavaScript.

Pixmicat `/00`:

- `/var/www/konomi/00/inc_pixmicat.tpl` `JSHEADER` loads jQuery 3.1.1, jQuery UI 1.12.1, jquery-cookie 1.4.1, and `js/script_optimized_with_zh_comments.js`.
- The same template footer loads `js/flags.js`.
- Generated pages such as `/var/www/konomi/00/index.htm` inherit these scripts.

## CSS Loading

Root homepage:

- `/var/www/konomi/index.html`: no external CSS; frames load their own CSS.
- `/var/www/konomi/menu.html`: `/common/css/mainstyle.css?t=t2` and `/custom_css`.
- `/var/www/konomi/mainmenu.htm`: `/common/css/mainstyle.css` and `/custom_css`.
- `/var/www/konomi/index2.html`: `/common/css/mainstyle.css`, `/custom_css`, and substantial inline CSS.
- `/var/www/konomi/index3.html`: `/common/css/mainstyle.css?t=t2`, `/custom_css`, and inline layout CSS.

Pixmicat `/00`:

- `/var/www/konomi/00/inc_pixmicat.tpl` loads `/common/css/mainstyle.css?t=151` and `/custom_css`.
- Generated `/00/index.htm` also includes module CSS such as `module/ascii_art/ascii_art.css` and `module/css/markdown-simplified.css`.

## Existing Custom JS/CSS Injection Areas

Root homepage:

- No formal custom JavaScript injection area was observed.
- Root homepage edits are direct static HTML edits.
- `/custom_css` is loaded by menu/content pages and mobile/non-frame variants.

Pixmicat `/00`:

- CSS/HTML hook points exist through the module system:
  - `Head`
  - `Toplink`
  - `LinksAboveBar`
  - `PostInfo`
  - `PostForm`
  - `Foot`
  - `ModulePage`
- `Head` can inject CSS/HTML into the page head before `JSHEADER`.
- `Foot` can append footer output.
- `ModulePage` can expose an independent Pixmicat module page.
- These hooks are useful for Pixmicat pages, but they do not apply to the static root homepage.

## Tomari Guruguru Project Fit

The upstream app is a browser avatar application:

- `guruguru.html`: pointer-follow avatar.
- `talk.html`: microphone or audio-file-driven mouth movement.
- `index.html`: redirects to `talk.html`.
- Uses React and Vite during development/build.
- After `npm run build`, it should be deployable as static HTML/CSS/JS/assets.
- The upstream Vite base path is `/tomari-guruguru/`, matching a natural subdirectory deployment.

Important browser/runtime constraints:

- The microphone feature requires localhost or HTTPS.
- If loaded inside an iframe, microphone access may require an iframe `allow` attribute such as `allow="microphone"` and compatible browser permissions policy.
- The app registers global window pointer handlers and uses full-page assumptions such as `html, body { height: 100%; margin: 0; padding: 0; }` in its entry HTML.
- Direct embedding into an existing page risks CSS and JavaScript conflicts unless the React root, CSS, and global event behavior are carefully isolated.

## Option A: iframe Integration

Description:

Build or host Tomari Guruguru as its own static page, then embed it into the homepage with an iframe.

Possible iframe targets:

- Same-origin hosted subdirectory such as `/tomari-guruguru/talk.html`.
- External upstream GitHub Pages demo, only for proof of concept and subject to upstream availability/licensing/privacy constraints.

Pros:

- Best isolation from existing Konomi/Pixmicat CSS and JavaScript.
- Lowest risk to current homepage and boards.
- Does not require loading React into the parent page.
- Can keep app build artifacts separate from legacy frameset and Pixmicat generated pages.
- Easier rollback: remove or hide the iframe/link.

Cons:

- Less seamless styling.
- Frame sizing and responsive behavior need care, especially inside the current frameset layout.
- Microphone access in `talk.html` may need iframe permission attributes and HTTPS/permissions-policy verification.
- If loading from GitHub Pages, availability, privacy, CSP, and licensing concerns remain.

Modification risk:

- Low if added as a link or embedded only in `mainmenu.htm`/`index3.html`.
- Medium if embedded into the current frameset root because the layout is old frameset-based and responsive behavior is brittle.

Maintenance cost:

- Low to medium.
- App can be rebuilt independently and deployed as static files.

Assessment:

- Suitable as the safest homepage integration path.
- Recommended if the goal is to show the app inside the existing homepage without rewriting the homepage.

## Option B: Direct Embed

Description:

Integrate the React app bundle directly into an existing Konomi homepage or Pixmicat page DOM.

Pros:

- Most seamless visual integration if done well.
- Can share page chrome and avoid iframe boundaries.
- Could use Pixmicat `Head`/`Foot` hooks if targeting board pages rather than the static root homepage.

Cons:

- Highest conflict risk.
- Existing pages already use jQuery, old inline scripts, global IDs, global CSS, and generated Pixmicat markup.
- Upstream app assumes a `#root` container and full-page behavior.
- Upstream entry CSS sets global `html`, `body`, and `img` rules.
- React/Vite asset paths must be rebased or rebuilt for the chosen deployment path.
- Direct integration into generated Pixmicat pages would need module/template changes, not just static assets.

Modification risk:

- High for Pixmicat pages.
- Medium to high for root static pages.

Maintenance cost:

- High.
- Future upstream updates would need merge/rebuild/retest against Konomi CSS/JS.

Assessment:

- Not recommended as the first implementation path.
- Only consider after a prototype proves CSS isolation, event isolation, asset pathing, and licensing.

## Option C: Independent Page / Subdirectory

Description:

Deploy the built Tomari Guruguru app as a standalone static site under its own subdirectory, then link to it from the homepage menu or main content. Example target:

- `/tomari-guruguru/`

Pros:

- Cleanest operational boundary.
- Matches upstream Vite base path.
- Avoids Konomi/Pixmicat CSS and JavaScript conflicts.
- Can be tested independently.
- Can still be iframe-embedded later from same origin.
- Does not require Pixmicat template/module changes.

Cons:

- Not visually embedded unless a link or iframe is added to the homepage.
- Requires a build step before deployment.
- Requires deciding how and where to store source vs built artifacts.
- Requires asset licensing review before deploying bundled character/audio assets.

Modification risk:

- Low if deployed to a new subdirectory and linked from homepage.
- Lower than direct embed because existing pages remain structurally unchanged.

Maintenance cost:

- Medium.
- Build toolchain and artifact deployment need documented steps, but the runtime remains static.

Assessment:

- Best baseline architecture.
- Recommended as the primary approach: independent same-origin static subdirectory, optionally iframe-loaded into the homepage.

## React/Vite Build Requirement

For development or rebuilding:

- React/Vite build workflow is required.
- Upstream requires Node.js `^20.19.0 || >=22.12.0`.
- `npm install` and `npm run build` are the expected build steps.

For production runtime:

- A Node server is not required if the app is built.
- The built output should be static HTML, JS, CSS, and assets.
- The deployment path should match Vite `base`, currently `/tomari-guruguru/`.

## Static Asset Feasibility

The app appears suitable for pure static deployment after Vite build.

Expected static requirements:

- HTML entry files.
- Bundled JavaScript/CSS assets.
- Static image slices under the expected path.
- HTTPS if `talk.html` microphone mode is used.

## Conflict Analysis

Potential conflicts if direct embedding:

- Global CSS from upstream entry HTML: `html`, `body`, and `img`.
- Existing Konomi/Pixmicat CSS from `/common/css/mainstyle.css` and `/custom_css`.
- Existing jQuery global `$`.
- Existing Pixmicat scripts:
  - `js/script_optimized_with_zh_comments.js`
  - `js/flags.js`
  - root/menu `/common/js/menu.js`
- Existing global element IDs such as `#menu`, `#content`, `#header`, `#footer`, `#search`, and Pixmicat post IDs.
- Upstream expects `#root`; adding a duplicate or generic root ID in legacy pages could be fragile.

iframe or independent-page deployment avoids most of these conflicts.

## Recommendation

Recommended direction:

1. Deploy Tomari Guruguru as an independent same-origin static subdirectory, preferably `/tomari-guruguru/`.
2. Add a normal homepage link first.
3. If an embedded experience is required, iframe the same-origin `/tomari-guruguru/` page into `mainmenu.htm`, `index3.html`, or a new homepage variant after testing frame sizing and microphone permissions.
4. Avoid direct embedding into Pixmicat generated pages or root homepage until there is a dedicated prototype and asset licensing is resolved.

Do not deploy bundled Tomari character/audio assets without confirming rights. If the app is to be used publicly on Konomi/2cha, replace protected assets with owned or explicitly permitted assets.

## Open Questions

- Is the desired target the root homepage (`/var/www/konomi/index.html` / frameset) or the `/00` Pixmicat board homepage?
- Should the integration show `guruguru.html`, `talk.html`, or both?
- Is microphone support required?
- Will the app be hosted same-origin under `2cha.org`, or loaded from GitHub Pages?
- Are the Tomari bundled character/audio assets licensed for this site, or must they be replaced?
- What exact public path should be used: `/tomari-guruguru/`, `/common/tomari-guruguru/`, or another subdirectory?
- Does the production web server set CSP or Permissions-Policy headers that would affect iframe or microphone behavior?
