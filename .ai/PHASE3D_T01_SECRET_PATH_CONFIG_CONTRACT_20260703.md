# Phase 3D-T01 Secret Path And Config Contract

Status: IMPLEMENTED - AWAITING REVIEWER GATE
Date: 2026-07-03
Patch: 3D-T01
Scope: secret path, config contract, operator ownership, feature flag contract,
configuration validation, rollback contract

## 1. Authorization

Reviewer authorized:

```text
3D-T01 Secret Path And Config Contract
```

This patch does not authorize production rollout or external activation.

## 2. Boundary

Implemented:

```text
secret storage location contract
configuration key contract
operator ownership and permissions contract
feature flag default and rollback contract
offline configuration validation harness
verification evidence
rollback verification
governance updates
```

Not performed:

```text
archive.php transport behavior change
production config write
secret creation
SSH/SFTP enablement
NAS write
external backend activation
dual-write activation
production rollout
nginx/Docker/DB/public URL change
architecture review reopening
```

## 3. Secret Storage Location

Approved secret file path:

```text
/etc/majeur/archive-external-backend.php
```

Approved parent directory:

```text
/etc/majeur
```

Rationale:

```text
The secret file is outside the project repository, outside `.ai`, outside
staging artifacts, and outside public board paths. It is a host-level operator
secret, not an application source artifact.
```

The secret file must return an array and must not emit output:

```php
<?php
return array(
    'identity_file' => '/etc/majeur/archive-external-backend.key',
    'known_hosts_file' => '/etc/majeur/archive-known-hosts',
    'passphrase_file' => null
);
```

The example above is shape-only. It is not a credential and must not be copied
with real values into git, `.ai`, manifests, evidence, or reviewer comments.

## 4. Operator Ownership

Required ownership:

```text
/etc/majeur: root:nogroup
/etc/majeur/archive-external-backend.php: root:nogroup
```

Required permissions:

```text
/etc/majeur: 0750
/etc/majeur/archive-external-backend.php: 0640
```

Operational meaning:

```text
root owns and edits the secret.
The application runtime group may read the secret.
The application runtime must not be able to modify the secret.
World access is forbidden.
```

Before any later external write gate, the operator must verify the actual PHP
runtime user/group and confirm it can read the secret file without granting
write access.

## 5. Configuration Contract

The application config remains fail-closed by default. If all Phase 3D keys are
absent, behavior is local-only.

Default/rollback values:

```php
$config['archive']['storage_backend'] = 'local';
$config['archive']['external_dual_write_enabled'] = false;
unset($config['archive']['external_backend']);
```

Allowed disabled contract shape:

```php
$config['archive']['storage_backend'] = 'local';
$config['archive']['external_dual_write_enabled'] = false;
$config['archive']['external_backend'] = array(
    'backend_type' => 'ssh-sftp-push',
    'enabled' => false,
    'host' => 'redacted-host',
    'port' => 22,
    'user' => 'redacted-user',
    'remote_root' => '/redacted/archive/root',
    'secret_path' => '/etc/majeur/archive-external-backend.php',
    'connect_timeout_seconds' => 5,
    'transfer_timeout_seconds' => 30,
    'remote_sha256_timeout_seconds' => 15,
    'overall_artifact_timeout_seconds' => 45,
    'remote_sha256_command' => 'sha256sum'
);
```

Allowed enabled shape for a later gate:

```php
$config['archive']['external_dual_write_enabled'] = true;
$config['archive']['external_backend']['enabled'] = true;
```

The enabled shape is contract-only in 3D-T01. It must not be deployed or used
for production external activation until a later reviewer gate authorizes it.

Forbidden inline secret keys in application config:

```text
password
passphrase
private_key
private_key_material
identity_file_contents
```

Only paths and non-secret descriptors belong in application config. Credential
material belongs only in the approved secret file.

## 6. Feature Flag Contract

Feature flag:

```text
archive.external_dual_write_enabled
```

Required default:

```text
absent or false means local-only
```

Activation rule:

```text
true is valid only when a later gate has implemented and verified the
production SSH/SFTP backend, approved a target, and approved the exact
redacted config diff.
```

Fail-closed rule:

```text
invalid config, missing secret path, wrong secret ownership, wrong secret
mode, or unavailable transport must not enable a production external write.
```

## 7. Configuration Validation

Validation harness:

```text
staging/phase3d-t01/validate_archive_external_config.php
```

The harness validates contract shape without loading production secrets and
without touching production config. It can run self-tests or validate a JSON
config snapshot.

Required validation outcomes:

```text
missing Phase 3D config: PASS, local-only
disabled contract config: PASS, local-only
enabled config missing secret path: FAIL
enabled config with inline secret: FAIL
rollback config: PASS, local-only
```

Secret path validation requirements:

```text
secret_path must equal /etc/majeur/archive-external-backend.php
secret file owner must be root
secret file group must be nogroup
secret file mode must be 0640
parent directory owner must be root
parent directory group must be nogroup
parent directory mode must be 0750
```

The ownership/mode checks are required before any later external write. In
3D-T01 they are validated against synthetic metadata only.

## 8. Rollback Contract

Rollback is configuration-only:

```text
set archive.external_dual_write_enabled=false
remove or ignore archive.external_backend
leave archive.storage_backend as local or absent
```

Rollback must not require:

```text
archive.php edit
nginx edit
Docker edit
DB change
public URL change
NAS cleanup
remote delete
```

Secret rollback:

```text
If the secret file was created in a later gate, remove or quarantine it only
under an operator-approved host-secret cleanup step. Disabling the feature flag
is sufficient to stop the external leg.
```

## 9. Verification Evidence

Commands run:

```text
php -l staging/phase3d-t01/validate_archive_external_config.php
php staging/phase3d-t01/validate_archive_external_config.php
sha256sum /srv/majeur/inc/archive.php
php -l /srv/majeur/inc/archive.php
```

Expected results:

```text
validator syntax: PASS
validator self-test: PASS
production archive.php sha256 unchanged:
  5e57c59ad2c658f44a1e540ac9b7aa303b68ba76438d4cc84da4c962a3abe314
production archive.php syntax: PASS
```

Configuration rollback verification:

```text
rollback sample config validates PASS
effective external_dual_write_enabled is false
effective mode is local-only
```

## 10. Current Verdict

```text
3D-T01 implementation: COMPLETE
Implementation Evidence requiring Architecture Review: None
Production rollout: NOT GRANTED
External activation: NOT GRANTED
Current Active Patch: None
Next required action: reviewer gate before 3D-T02
```
