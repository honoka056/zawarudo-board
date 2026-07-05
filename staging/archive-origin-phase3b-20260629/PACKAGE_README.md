# Phase 3B Staging Package

This directory is the self-contained operational package for Phase 3B Batch01.

It can be copied to VPS or NAS without requiring files from:

```text
projects/zawarudo-board/.ai/
```

## Batch01 Manifest

Bundle-local manifest:

```text
batch01/batch01-manifest.tsv
```

Expected SHA256:

```text
af64e8a8ace07178dae9fa513af48b4bab1e4c1d3cf2c1a0a581d63e75178e83
```

The `.ai` copy remains the engineering source record, but operational scripts should use this staging copy by default.

## VPS Commands

Cutover script:

```bash
sudo bash batch01/phase3b-batch01-cutover-vps.sh
```

Rollback script:

```bash
sudo bash batch01/phase3b-batch01-rollback-vps.sh
```

Read-only evidence collection:

```bash
sudo bash monitoring/phase3b-collect-vps-evidence-sudo.sh
```

## NAS Commands

Read-only evidence collection:

```bash
sudo bash monitoring/phase3b-collect-nas-evidence-sudo.sh
```

## Safety

Monitoring/evidence scripts are read-only.

Cutover and rollback scripts are state-changing and must only be executed after explicit approval.
