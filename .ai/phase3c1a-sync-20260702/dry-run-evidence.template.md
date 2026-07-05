# Phase 3C-1A Dry-Run Evidence Template

**Rule ID:** P3C1A-SYNC-v1  
**Status:** TEMPLATE — DRY-RUN NOT PERFORMED  

## Gate Metadata

```text
Dry-run ID:
Operator:
Reviewer:
Dry-run timestamp UTC:
Source path:
Destination path:
Command approved by:
Result:
```

## Command

```bash
# Paste exact dry-run command here.
```

## Expected Safety Properties

```text
--dry-run used: YES/NO
--ignore-existing used: YES/NO
--delete absent: YES/NO
no overwrite behavior: YES/NO
no src/src nesting: YES/NO
scope limited to archive/src files: YES/NO
```

## Output Summary

```text
expected_missing_count:
dry_run_transfer_count:
unexpected_existing_conflict_count:
unexpected_delete_count:
unexpected_path_count:
rsync_exit_code:
```

## Itemized Output

```text
Paste dry-run itemized output here.
```

## Reviewer Decision

```text
Decision: GO / HOLD / NO-GO
Reason:
Real sync authorized by this document: NO
```

Real sync requires a separate explicit approval even if this dry-run review is GO.
