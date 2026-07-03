# API Plan: Pixmicat!-PIO

## System Identity

- Source path: `/var/www/konomi/00`
- Software: Pixmicat!-PIO
- API module path: `/var/www/konomi/00/module/mod_api.php`

## Current API Status

Pixmicat's `mod_api.php` still needs separate review and design.

Do not treat the Bazukachan 4chan-compatible API as automatically applicable to Pixmicat. It may be useful as a reference target, but Pixmicat internals and module conventions need to be reviewed first.

## Planning Goals

1. Review `/var/www/konomi/00/module/mod_api.php`.
2. Identify current endpoint behavior, if any.
3. Identify Pixmicat data structures used by the module.
4. Decide whether the goal is 4chan compatibility, Pixmicat-native API design, or a hybrid.
5. Produce a schema and endpoint plan before implementation.
6. Define tests or manual verification steps for each endpoint.

## Review Checklist

- Module registration and routing
- Permission and admin checks
- Board configuration dependencies
- Post and thread read paths
- File and thumbnail URL generation
- Encoding behavior
- Error response format
- JSON serialization behavior
- Cache behavior
- Security concerns around exposing post metadata

## Design Considerations

- Pixmicat module conventions should drive implementation shape.
- Existing board behavior must be preserved.
- API output should avoid leaking internal-only fields unless explicitly required.
- If 4chan compatibility is desired, document all intentional differences.

## Open Questions

- What endpoints does `mod_api.php` currently expose?
- Does the Pixmicat module already return JSON, or is it only a partial API scaffold?
- Should compatibility target 4chan, Bazukachan, or a Pixmicat-specific client contract?
- What fields are safe to expose publicly?
- What authentication or rate limiting behavior is needed?
