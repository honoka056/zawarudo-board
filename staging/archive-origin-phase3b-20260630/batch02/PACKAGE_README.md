# Phase 3B Batch02 Cutover Package

This directory is the self-contained operational package for Phase 3B Batch02.

Execution is not authorized by this package. The cutover and rollback scripts are prepared for manual operator review and later explicit execution approval only.

## Files

```text
batch02-manifest.tsv
phase3b-batch02-cutover-vps.sh
phase3b-batch02-rollback-vps.sh
OBSERVATION_CHECKLIST.md
CTS_VERIFICATION_RUNBOOK.md
PACKAGE_README.md
```

## Manifest

Manifest:

```text
batch02-manifest.tsv
```

Expected SHA256:

```text
a7b563788bf64faac67345b18ef831f23854829e559416eee7f4cfb0bcc65860
```

Summary:

- Files: 100
- Total size: 35,528,881 bytes
- Types: images only (`jpg`, `jpeg`, `png`, `webp`, `gif`)
- Videos: none
- VPS/NAS size and SHA256 comparison: PASS during planning

## Manual VPS Commands

Do not run these commands until a separate gate explicitly approves execution.

Cutover:

```bash
sudo bash phase3b-batch02-cutover-vps.sh
```

Rollback:

```bash
sudo bash phase3b-batch02-rollback-vps.sh
```

## Safety Boundary

The prepared scripts:

- move Batch02 local VPS files to quarantine during cutover
- create a rollback manifest during cutover
- restore files from quarantine during rollback
- refuse rollback overwrite when original paths already exist
- do not delete files
- do not run rsync
- do not reload nginx
- do not modify PHP
- do not modify Docker
- do not modify Cloudflare
- do not modify NAS services

## Current Status

Package prepared for review.

Not performed:

- cutover
- rollback
- production state change
- nginx reload
- PHP/Docker/Cloudflare/NAS modification
