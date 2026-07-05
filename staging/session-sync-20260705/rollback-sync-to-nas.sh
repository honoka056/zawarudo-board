#!/usr/bin/env bash
set -euo pipefail

REMOTE="${REMOTE:-linne056@100.64.141.13}"
REMOTE_BASE="${REMOTE_BASE:-/home/linne056/codex-test/projects/zawarudo-board}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/konomi_sftp}"
SSH_OPTS="${SSH_OPTS:--F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=10}"
BACKUP_BASE="${1:-${BACKUP_BASE:-}}"

if [ -z "${BACKUP_BASE}" ]; then
  printf 'ERROR: pass the remote backup path printed by sync-handoff-to-nas.sh\n' >&2
  printf 'Example: %s /home/linne056/codex-test/.session-sync-backups/GOV-S01-YYYYMMDDTHHMMSSZ\n' "$0" >&2
  exit 1
fi

ssh ${SSH_OPTS} -i "${SSH_KEY}" "${REMOTE}" "set -e
  test -d '${BACKUP_BASE}'
  test -d '${REMOTE_BASE}'
  if [ -d '${BACKUP_BASE}/.ai' ]; then
    rm -rf '${REMOTE_BASE}/.ai.rollback-tmp'
    cp -a '${BACKUP_BASE}/.ai' '${REMOTE_BASE}/.ai.rollback-tmp'
    mv '${REMOTE_BASE}/.ai' '${REMOTE_BASE}/.ai.rollback-old'
    mv '${REMOTE_BASE}/.ai.rollback-tmp' '${REMOTE_BASE}/.ai'
  fi
  if [ -d '${BACKUP_BASE}/staging' ]; then
    rm -rf '${REMOTE_BASE}/staging.rollback-tmp'
    cp -a '${BACKUP_BASE}/staging' '${REMOTE_BASE}/staging.rollback-tmp'
    mv '${REMOTE_BASE}/staging' '${REMOTE_BASE}/staging.rollback-old'
    mv '${REMOTE_BASE}/staging.rollback-tmp' '${REMOTE_BASE}/staging'
  fi
  printf 'rollback restored from %s\n' '${BACKUP_BASE}'
  printf 'previous post-sync trees preserved as *.rollback-old\n'
"
