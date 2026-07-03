# Phase 2C-4 Production VPS Reload Runbook

## Scope

This runbook reloads production nginx after the reviewed Phase 2C config has been written and `sudo nginx -t` has been manually confirmed.

## Execution Host

- Host: VPS (Production)
- User: run manually with sudo
- Command: `sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4-production-vps-reload.sh`
- Needs sudo: yes
- Recommended before running: `sudo -v`
- Modifies production: yes, reloads production nginx
- Runs `nginx -t`: yes, immediately before reload
- Reloads nginx: yes, via `/usr/sbin/nginx -s reload`
- Uses `systemctl` / `service`: no
- Runs curl verification: no
- Modifies PHP: no
- Modifies Cloudflare: no
- Modifies NAS archive-origin: no

## What The Script Does

1. Checks it is running as root.
2. Verifies the production nginx target and Phase 2C-2 backup exist.
3. Verifies the archive-origin location blocks are present.
4. Runs:

   ```bash
   /usr/sbin/nginx -t
   ```

5. If syntax test passes, runs:

   ```bash
   /usr/sbin/nginx -s reload
   ```

6. Stops immediately if any command fails.

## Rollback

If rollback is needed after reload:

```bash
sudo cp -p /etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629 \
  /etc/nginx/sites-available/majeur.zawarudo.org
sudo /usr/sbin/nginx -t
sudo /usr/sbin/nginx -s reload
```

Rollback modifies and reloads production nginx.

## Manual Execution

```bash
sudo -v
sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/phase2c-4-production-vps-reload.sh
```

After manual execution, report back with script output. Functional Verification will be performed separately and should include local-first, NAS fallback, Range 206, Missing 404, X-Archive-Origin, and VPS/NAS access logs.
