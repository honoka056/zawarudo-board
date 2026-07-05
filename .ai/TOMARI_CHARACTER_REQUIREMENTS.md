# Tomari-Style Character Requirements

Date: 2026-06-15

Scope: analysis of the `tomari-guruguru` project structure for future replacement of the original Tomari character assets with an original 2D site mascot character.

No production files were modified.

## Source Findings

Upstream project:

- Repository: `https://github.com/rotejin/tomari-guruguru`
- Runtime entries: `index.html`, `guruguru.html`, `talk.html`
- Character config: `src/character-config.js`
- Slicing tool: `tools/slice_character_sheets.py`
- Character replacement guide: `docs/新キャラ差し替え手順.md`

Relevant upstream behavior:

- `guruguru.html` uses mouse-following direction changes and blink states.
- `talk.html` uses mouse-following direction changes, blink states, and mouth movement from microphone or audio file volume.
- Character image paths are centralized in `src/character-config.js`.
- The current default path is `slices2/{sheet}/r{row}c{col}.webp`.
- `rows` and `cols` are configured as `5` and `5`.
- Sheet names are `A` through `F`.

Important rights policy for this project:

- Do not use or deploy the original Tomari character images, slices, thumbnails, screenshots, or audio in future Zawarudo/Konomi work.
- Future work should use our own original 2D site mascot assets or explicitly licensed replacement assets.

## Full Character Asset Specification

### Source Sheet Count

The complete upstream-compatible asset set starts from six source sheets:

- `A_目開け_口とじ.png`
- `B_目開け_口中間.png`
- `C_目開け_口開け.png`
- `D_目閉じ_口とじ.png`
- `E_目閉じ_口中間.png`
- `F_目閉じ_口開け.png`

These represent:

- Eyes open, mouth closed
- Eyes open, mouth half-open
- Eyes open, mouth open
- Eyes closed, mouth closed
- Eyes closed, mouth half-open
- Eyes closed, mouth open

### Direction Grid

Each source sheet is a `5 x 5` grid.

Rows:

- `r0`: strong upward gaze
- `r1`: slight upward gaze
- `r2`: horizontal / center gaze
- `r3`: slight downward gaze
- `r4`: strong downward gaze

Columns:

- `c0`: left gaze
- `c1`: slight-left gaze
- `c2`: center / front gaze
- `c3`: slight-right gaze
- `c4`: right gaze

### Source Resolution

Upstream-compatible source sheet size:

- `4500 x 4500 px`
- transparent PNG
- 25 cells per sheet
- each nominal cell is `900 x 900 px`

Important: the slicing tool is designed to handle character artwork that extends outside a nominal `900 x 900` cell. Do not manually crop exactly by cell unless intentionally bypassing the component-mode slicer.

### Output Slice Count

Full version:

- `6` sheets x `25` directions = `150` output frame images.

Output structure:

```text
public/slices2/
  A/r0c0.webp ... r4c4.webp
  B/r0c0.webp ... r4c4.webp
  C/r0c0.webp ... r4c4.webp
  D/r0c0.webp ... r4c4.webp
  E/r0c0.webp ... r4c4.webp
  F/r0c0.webp ... r4c4.webp
```

### Output Slice Resolution

Upstream slicing tool defaults:

- output canvas: `1200 x 1200 px`
- anchor X: `600`
- anchor Y: `900`
- format: `webp` by default, `png` also supported

Practical recommendation:

- Keep `1200 x 1200` transparent slices for compatibility.
- Use WebP for production runtime if browser support is acceptable.
- Keep original PNG sheets and metadata in the project workspace for future regeneration.

### Naming Rules

Source sheet naming:

- The slicer searches for `A_*.png`, `B_*.png`, `C_*.png`, `D_*.png`, `E_*.png`, and `F_*.png`.
- Descriptive Japanese suffixes are acceptable, but the leading sheet letter is the key.

Output slice naming:

- `{basePath}/{sheet}/r{row}c{col}.{ext}`
- Example: `slices2/A/r2c2.webp`

App config:

```js
basePath: 'slices2'
ext: 'webp'
rows: 5
cols: 5
sheets: {
  eyesOpen: { close: 'A', half: 'B', open: 'C' },
  eyesClosed: { close: 'D', half: 'E', open: 'F' },
}
```

## Minimum Viable Mascot Versions

### Minimum Without Code Changes: Homepage Guruguru With Blink

If using the existing `guruguru.html` behavior without changing code:

- Required sheets: `A` and `D`.
- Required frames: `25 + 25 = 50`.
- `A`: eyes open, mouth closed.
- `D`: eyes closed, mouth closed.

Reason:

- `guruguru.html` uses `eyesOpen.close` for normal direction frames and `eyesClosed.close` for blinking.
- It does not require mouth half-open or mouth open sheets unless talk/mouth movement is enabled.

### Minimum With Small Code/Config Change: No Blink

If blink is disabled or `D` is temporarily mapped to the same images as `A`:

- Required sheet: `A`.
- Required frames: `25`.
- User-visible behavior: mouse-following site mascot with no real blink.

This is acceptable for a first prototype but visibly less alive.

### Reduced Direction Version: 9 Directions

A `3 x 3` version is feasible with code/config changes:

- rows: `3`
- cols: `3`
- directions: up / center / down x left / center / right
- with blink: `18` frames (`A` + `D`)
- no blink: `9` frames (`A` only)

Tradeoff:

- Much cheaper to produce.
- Movement is visibly less smooth.
- Requires changing `rows`, `cols`, generated filenames, and possibly direction mapping assumptions.

### Static Mascot Version

A single static mascot is possible only with more direct code changes:

- required frames: `1` normal image
- optional frames: `1` blink image

This stops being a Tomari-style mouse-following implementation and becomes a static/idle mascot widget.

## Complete Version Requirements

For a complete `talk.html`-compatible mascot:

### Eye States

Required:

- eyes open
- eyes closed

Optional:

- half-closed / sleepy eyes
- smile eyes
- surprised eyes

The upstream app currently only has open and closed eyes. Extra eye states require app logic changes.

### Mouth States

Required for talk mode:

- closed
- half-open
- open

Optional:

- smile closed
- wide shout
- small vowel shapes
- teeth/grin

The upstream app currently maps audio level to three mouth states.

### View Directions

Full upstream-compatible version:

- `25` directions: 5 rows x 5 columns.

Recommended production-quality version:

- Full `25` directions for smooth pointer following.

Prototype version:

- `9` directions is acceptable for lower-cost testing.

### Other Animation Assets

Required:

- transparent character frames.

Recommended:

- blink frames aligned pixel-perfectly with open-eye frames.
- mouth states aligned pixel-perfectly across `A/B/C` and `D/E/F`.
- a neutral front-facing reference image.
- a style guide describing colors, hair, eyes, clothing, accessories, expression, and proportions.

Optional:

- separate idle breathing animation.
- extra expressions.
- shadow layer.
- alternate costumes.
- background or chroma-key variants.
- audio samples for testing talk mode.

## Asset Priority List

### Necessary

For first usable homepage mascot:

- Original site mascot character design.
- `A` source sheet or equivalent sliced frames.
- If blink remains enabled: `D` source sheet or equivalent sliced frames.
- Transparent background.
- Consistent pose, size, and anchor point.
- Generated runtime slices in `webp` or `png`.

For full talk mode:

- `A` through `F` source sheets.
- 150 generated slices.
- Audio/microphone test plan.

### Recommended

- Master reference sheet for the site mascot.
- Full-body or bust design reference.
- Front, slight-left, slight-right, left, right, up, and down reference sketches.
- Palette file or color notes.
- Layered source files such as PSD, CLIP, Krita, or layered PNG exports.
- Generation notes and prompt history if using AI generation.
- A validation contact sheet for all directions and mouth/eye states.

### Optional

- Multiple outfits.
- Seasonal variants.
- alternate expressions.
- idle animation beyond blink.
- separate frontpage-static version with fewer directions.
- compressed WebP and lossless PNG variants.

## Stable Diffusion / SDXL Production Guidance

### Maintaining Character Consistency

Use a staged workflow:

1. Define the site mascot design first.
2. Generate or draw a clean front-facing reference.
3. Lock the design: hair shape, eye color, outfit, accessories, proportions, color palette.
4. Use the locked reference for all direction sheets.
5. Use the same prompt, seed strategy, resolution, model, LoRA, ControlNet/IP-Adapter inputs, and negative prompt family across all sheets.
6. Validate each sheet as a set, not as isolated images.

Consistency checks:

- same face shape
- same hair silhouette
- same eye color and style
- same outfit details
- same accessory placement
- same apparent age and body proportions
- same line weight and shading style
- no extra fingers, hair pieces, ribbons, or accessories appearing in only one direction

### LoRA Suitability

LoRA is recommended if the character will be reused across many expressions, directions, and future site assets.

Use LoRA when:

- the mascot has a stable final design
- more than one batch of assets will be produced
- future expressions/outfits are expected
- strict identity consistency matters

Avoid training LoRA too early if:

- the design is still changing
- only a one-off prototype is needed
- there are too few good reference images

For an early prototype, IP-Adapter / reference image conditioning plus ControlNet-style pose/layout guidance may be enough.

### Generate Full Sheets or Individual Frames?

Preferred for consistency:

- First create a master standing/bust illustration and a character reference sheet.
- Then create full `5 x 5` sheets for each required state.
- Slice them with the tool after checking alignment.

Alternative:

- Generate individual frames and assemble them into sheets manually.

Tradeoff:

- Full sheets improve relative alignment and batch consistency.
- Individual frames allow more manual correction but increase drift risk.

### Layered Drawing Recommendation

Layered drawing is strongly recommended for production-quality assets.

Best source structure:

- body/base
- hair back
- hair front
- eyes open
- eyes closed
- mouth closed
- mouth half-open
- mouth open
- accessories
- outfit
- optional shadow

Why:

- Mouth and eye states can be changed without altering the rest of the character.
- A/F alignment can remain pixel-perfect.
- Manual fixes are easier than regenerating entire sheets.

If using SDXL, generate the base art first, then use manual or assisted overpaint for eye and mouth state sheets. Do not rely on six independent full generations unless the visual drift is acceptable.

## Recommended Project Asset Structure

Use the local project workspace, not production directories.

Recommended root:

```text
~/codex-test/projects/zawarudo-board/assets/character/site-mascot/
```

Suggested structure:

```text
assets/
  character/
    site-mascot/
      README.md
      references/
        design-brief.md
        palette.md
        front-reference.png
        expression-reference.png
      prompts/
        sdxl-base-prompt.md
        negative-prompt.md
        generation-log.md
      source/
        layered/
        sheets/
          A_eyes-open_mouth-closed.png
          B_eyes-open_mouth-half.png
          C_eyes-open_mouth-open.png
          D_eyes-closed_mouth-closed.png
          E_eyes-closed_mouth-half.png
          F_eyes-closed_mouth-open.png
      processed/
        slices2/
          A/
          B/
          C/
          D/
          E/
          F/
      validation/
        contact-sheets/
        screenshots/
        notes.md
      export/
        tomari-guruguru-public/
```

Codex integration expectation:

- Put source sheets under `assets/character/site-mascot/source/sheets/`.
- Put generated slices under `assets/character/site-mascot/processed/slices2/`.
- Keep prompt logs and generation settings under `assets/character/site-mascot/prompts/`.
- Keep rights/ownership notes in `assets/character/site-mascot/README.md`.

When Codex is asked to integrate:

- Provide the target asset set name.
- Confirm whether the target is minimum guruguru, 9-direction prototype, full guruguru, or full talk mode.
- Confirm the public deployment path, such as `/tomari-guruguru/`.
- Confirm whether generated slices should replace `public/slices2` or be referenced via a new `basePath`.

## Recommended First Milestone

Build a non-production minimum mascot prototype:

1. Create an original site mascot design reference.
2. Produce `A` and `D` as `4500 x 4500` transparent PNG sheets.
3. Generate `50` slices with the upstream slicing tool.
4. Configure the app to use a local replacement base path.
5. Test `guruguru.html`.
6. Only after that, expand to `B/C/E/F` for talk mode.

This avoids spending time on full mouth animation before the character design, direction grid, and slicing workflow are proven.

## Open Questions

- Should the first site mascot be bust-up, half-body, or full-body?
- Should the first prototype target 25 directions or a reduced 9-direction set?
- Is blink required on the homepage?
- Is talk/microphone mode required for the first release?
- Should production use WebP only, or keep PNG fallback slices?
- What official name should the site mascot use?
- What visual style should be canonical for Zawarudo Board / 2cha?
