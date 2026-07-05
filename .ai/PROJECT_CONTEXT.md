# Project Context

This directory is the local AI collaboration workspace for Zawarudo Board / Pixmicat API work.

## Purpose

Allow Codex, Claude Code, and ChatGPT to hand off work with a shared, local source of context.

## Scope Boundary

Work in this collaboration project must stay inside:

`~/codex-test/projects/zawarudo-board/`

Do not modify:

- `/srv/majeur`
- `/var/www/konomi/00`

Those paths are source systems for reference only unless a human explicitly changes the working rules.

## Systems

### Bazukachan Line

- Path: `/srv/majeur`
- Family: Bazukachan series
- Provisional public name: Zawarudo Board
- API status: already has a 4chan-compatible JSON API
- This line should be treated as separate from Pixmicat!-PIO.

### Pixmicat Line

- Path: `/var/www/konomi/00`
- Software: Pixmicat!-PIO
- API module path: `/var/www/konomi/00/module/mod_api.php`
- Status: `mod_api.php` still needs separate review and API design work.
- This line should be treated as separate from Bazukachan / Zawarudo Board.

## Critical Rule

Do not mix Bazukachan API assumptions into Pixmicat module design, and do not assume Pixmicat behavior applies to Bazukachan.

The two systems may need compatibility planning, but they are different codebases with different implementation constraints.
