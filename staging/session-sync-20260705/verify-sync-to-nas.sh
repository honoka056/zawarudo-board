#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../.." && pwd)"

REMOTE="${REMOTE:-linne056@100.64.141.13}"
REMOTE_BASE="${REMOTE_BASE:-/home/linne056/codex-test/projects/zawarudo-board}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/konomi_sftp}"
SSH_OPTS="${SSH_OPTS:--F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=10}"

IMPORTANT_FILES=(
  ".ai/NAS_M01_ARCHIVE_MEDIA_BACKFILL_20260704.md"
  ".ai/NAS_S01_ARCHIVE_SERVING_CUTOVER_20260704.md"
  ".ai/HANDOFF_STORAGE_VOLUME_KONOMI_20260704.md"
  ".ai/NAS_S01_ARCHIVE_ORIGIN_502_INCIDENT_20260705.md"
  ".ai/PHASE3D_T01_SECRET_PATH_CONFIG_CONTRACT_20260703.md"
  "staging/nas-s01-20260704/verify-nas-s01-cutover.sh"
  "staging/session-sync-20260705/sync-handoff-to-nas.sh"
  "staging/session-sync-20260705/verify-sync-to-nas.sh"
  "staging/session-sync-20260705/RUNBOOK.md"
)

failures=0

log() {
  printf '%s\n' "$*"
}

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  failures=$((failures + 1))
}

run_remote() {
  ssh ${SSH_OPTS} -i "${SSH_KEY}" "${REMOTE}" "$@"
}

local_sha() {
  sha256sum "${REPO_ROOT}/projects/zawarudo-board/$1" | awk '{print $1}'
}

remote_sha() {
  run_remote "sha256sum '${REMOTE_BASE}/$1'" | awk '{print $1}'
}

log "GOV-S01 sync verification start"
log "destination=${REMOTE}:${REMOTE_BASE}"

if run_remote "test -d '${REMOTE_BASE}'"; then
  log "PASS: destination exists"
else
  fail "destination missing: ${REMOTE}:${REMOTE_BASE}"
fi

if run_remote "test -d '${REMOTE_BASE}/.ai'"; then
  log "PASS: .ai destination exists"
else
  fail ".ai destination missing"
fi

if run_remote "test -d '${REMOTE_BASE}/staging'"; then
  log "PASS: staging destination exists"
else
  fail "staging destination missing"
fi

for rel in "${IMPORTANT_FILES[@]}"; do
  if [ ! -f "${REPO_ROOT}/projects/zawarudo-board/${rel}" ]; then
    fail "local important file missing: ${rel}"
    continue
  fi

  if ! run_remote "test -f '${REMOTE_BASE}/${rel}'"; then
    fail "remote important file missing: ${rel}"
    continue
  fi

  local_sum="$(local_sha "${rel}")"
  remote_sum="$(remote_sha "${rel}")"
  if [ "${local_sum}" = "${remote_sum}" ]; then
    log "PASS: sha256 ${rel}"
  else
    fail "sha256 mismatch: ${rel} local=${local_sum} remote=${remote_sum}"
  fi
done

if [ "${failures}" -eq 0 ]; then
  log "GOV-S01 sync verification PASS"
  exit 0
fi

log "GOV-S01 sync verification FAIL (${failures} failure(s))"
exit 1
