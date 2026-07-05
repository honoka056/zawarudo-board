#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../.." && pwd)"

REMOTE="${REMOTE:-linne056@100.64.141.13}"
REMOTE_BASE="${REMOTE_BASE:-/home/linne056/codex-test/projects/zawarudo-board}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/konomi_sftp}"
SSH_OPTS="${SSH_OPTS:--F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=10}"
BACKUP_STAMP="${BACKUP_STAMP:-$(date -u +%Y%m%dT%H%M%SZ)}"
BACKUP_BASE="${BACKUP_BASE:-/home/linne056/codex-test/.session-sync-backups/GOV-S01-${BACKUP_STAMP}}"

RSYNC_RSH="ssh ${SSH_OPTS} -i ${SSH_KEY}"

log() {
  printf '%s\n' "$*"
}

require_dir() {
  local path="$1"
  if [ ! -d "${path}" ]; then
    printf 'ERROR: required source directory missing: %s\n' "${path}" >&2
    exit 1
  fi
}

run_remote() {
  ssh ${SSH_OPTS} -i "${SSH_KEY}" "${REMOTE}" "$@"
}

sync_dir() {
  local src="$1"
  local dest="$2"
  log "sync ${src} -> ${REMOTE}:${dest}/"
  rsync -a --itemize-changes --stats \
    -e "${RSYNC_RSH}" \
    "${src}/" \
    "${REMOTE}:${dest}/"
}

require_dir "${REPO_ROOT}/projects/zawarudo-board/.ai"
require_dir "${REPO_ROOT}/projects/zawarudo-board/staging"

log "GOV-S01 handoff sync start"
log "source=${REPO_ROOT}/projects/zawarudo-board"
log "destination=${REMOTE}:${REMOTE_BASE}"
log "backup=${REMOTE}:${BACKUP_BASE}"
log "delete_policy=disabled"

run_remote "mkdir -p '${REMOTE_BASE}/.ai' '${REMOTE_BASE}/staging' '${BACKUP_BASE}'"

log "creating remote pre-sync backup for rollback"
run_remote "set -e; if [ -d '${REMOTE_BASE}/.ai' ]; then mkdir -p '${BACKUP_BASE}'; cp -a '${REMOTE_BASE}/.ai' '${BACKUP_BASE}/.ai'; fi; if [ -d '${REMOTE_BASE}/staging' ]; then mkdir -p '${BACKUP_BASE}'; cp -a '${REMOTE_BASE}/staging' '${BACKUP_BASE}/staging'; fi"

sync_dir "${REPO_ROOT}/projects/zawarudo-board/.ai" "${REMOTE_BASE}/.ai"
sync_dir "${REPO_ROOT}/projects/zawarudo-board/staging" "${REMOTE_BASE}/staging"

log "GOV-S01 handoff sync complete"
log "remote=${REMOTE}:${REMOTE_BASE}"
log "rollback_backup=${REMOTE}:${BACKUP_BASE}"
log "NOTE: no --delete was used; extra destination files were preserved."
