# API Plan: Bazukachan / Zawarudo Board

## System Identity

- Source path: `/srv/majeur`
- Family: Bazukachan series
- Provisional public name: Zawarudo Board

## Current API Status

Bazukachan already has a 4chan-compatible JSON API.

The next useful work is not to invent a new API first. The next useful work is to document, verify, and test the existing compatibility surface.

## Planning Goals

1. Inventory existing JSON API endpoints.
2. Confirm which endpoints are 4chan-compatible.
3. Document response schemas and known differences.
4. Add or identify tests for compatibility behavior.
5. Decide whether public documentation should use the Zawarudo Board name while implementation references remain Bazukachan.

## Review Checklist

- Endpoint paths
- HTTP methods
- Query parameters
- Response status codes
- JSON field names and types
- Thread catalog behavior
- Thread response behavior
- Board metadata behavior
- Deleted or missing resource behavior
- Rate limit and cache behavior, if present
- CORS behavior, if relevant

## Compatibility Notes

Use 4chan compatibility as a contract only after validating the actual implementation.

Do not assume Pixmicat's `mod_api.php` behavior is relevant to this line.

## Open Questions

- Which existing endpoint list should be treated as the public baseline?
- Are there Bazukachan-specific fields that should be documented as extensions?
- Is the API intended to remain strictly 4chan-compatible, or only broadly compatible?
- Should Zawarudo Board expose the same API paths publicly, or route through renamed endpoints?
