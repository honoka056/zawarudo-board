# Project Overview

This is a local project-management handoff package for Zawarudo Board / Pixmicat API work.

Its purpose is to let another AI model or a human maintainer quickly understand the current state, avoid mixing unrelated systems, and continue safely.

## Working Directory

All handoff documents live under:

`~/codex-test/projects/zawarudo-board/`

## Source Systems

There are two separate project lines.

### A. Zawarudo Board / Bazukachan

- Local path: `/srv/majeur`
- Appears to be Bazukachan lineage.
- Public project name may be `Zawarudo Board`.
- Has an existing 4chan-compatible JSON API.
- The deployment path is not currently a Git repository.

### B. Pixmicat!-PIO / Konomi

- Local path: `/var/www/konomi/00`
- Uses the Pixmicat module mechanism.
- Planned API module path: `/var/www/konomi/00/module/mod_api.php`
- Must not be confused with Bazukachan.

## Safety Rules

- Always read the `.ai/` documents before starting work.
- Always update `.ai/SESSION_LOG.md` after work.
- Do not modify production code unless explicitly instructed.
- Prefer read-only audits before implementation.
- Record assumptions and uncertainties clearly.
- Do not mix Bazukachan findings with Pixmicat findings.

## Project Governance Policy

Policy Status: Mandatory

The following rules apply to all future contributors, including AI agents and human maintainers.

### Documentation First

All project-related work must be documented in the handoff package.

No important project knowledge may exist only in chat output.

All important findings, decisions, plans, assumptions, risks, architecture notes, and implementation details must be written into the handoff documents.

### Required Startup Procedure

Before starting any project work:

1. Read all files under `.ai/`.
2. Review `CURRENT_STATUS.md`.
3. Review `DECISIONS.md`.
4. Review `OPEN_QUESTIONS.md`.
5. Review `NEXT_ACTIONS.md`.

Work must not begin before this review is completed.

### Required Shutdown Procedure

After completing any task:

1. Update `SESSION_LOG.md`.
2. Update `CURRENT_STATUS.md` if project status changed.
3. Update `DECISIONS.md` if a decision was made.
4. Update `OPEN_QUESTIONS.md` if new unknowns were discovered or existing questions were resolved.
5. Update `NEXT_ACTIONS.md` with recommended follow-up work.

A task is not considered complete until documentation has been updated.

### Change Control Policy

No architectural decision is considered accepted until it is recorded in `DECISIONS.md`.

No implementation task is considered complete until `SESSION_LOG.md` has been updated.

No future work item may be added without being recorded in `NEXT_ACTIONS.md`.

### Source of Truth

If chat history, memory, comments, or assumptions conflict with the handoff package, the handoff package is the source of truth.

### Project Separation Rule

Bazukachan and Pixmicat are separate project lines.

Documentation, findings, decisions, and implementation plans must not be mixed unless explicitly documented.

### Contributor Requirement

Any AI agent or human contributor must follow this governance policy before making recommendations, implementation plans, code changes, or architecture decisions.
