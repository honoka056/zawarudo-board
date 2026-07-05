# Phase 2C-2 Production VPS Apply Runbook

## Scope

This runbook applies the reviewed Phase 2C-1 nginx patch to the VPS production nginx site file.

## Execution Host

- Host: VPS (Production)
- User: run manually with sudo
- Command: `sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-2-production-vps.sh`
- Needs sudo: yes
- Recommended before running: `sudo -v`
- Modifies production: yes, writes `/etc/nginx/sites-available/majeur.zawarudo.org`
- Reloads nginx: no
- Runs `nginx -t`: no
- Modifies PHP: no
- Modifies Cloudflare: no
- Modifies NAS archive-origin: no

## What The Script Does

1. Checks it is running as root.
2. Verifies the production target and reviewed patched candidate exist.
3. Refuses to continue if the archive location is already present.
4. Refuses to overwrite an existing backup.
5. Creates:

   ```text
   /etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629
   ```

6. Copies the reviewed patched candidate into:

   ```text
   /etc/nginx/sites-available/majeur.zawarudo.org
   ```

7. Preserves original owner and mode from the backup.
8. Writes final diff to:

   ```text
   /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/production-final.diff
   ```

## Rollback

If rollback is needed before Phase 2C-3:

```bash
sudo cp -p /etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629 \
  /etc/nginx/sites-available/majeur.zawarudo.org
```

Rollback modifies production nginx config, but does not reload nginx by itself.

## Manual Execution

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-2-production-vps.sh
```

After manual execution, report back before Phase 2C-3. Do not run `nginx -t` or reload as part of Phase 2C-2.
