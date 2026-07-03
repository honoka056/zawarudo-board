#!/usr/bin/env bash
# ====================================
# Execution Host
# NAS (Debian)
# ====================================
# Execute on: NAS host
# Execute as: root via sudo
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: no
# Requires rollback: no

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${1:-${BUNDLE_ROOT}/batch01/batch01-manifest.tsv}"
ACCESS_LOG="${2:-/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log}"
ERROR_LOG="${3:-/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log}"
ARCHIVE_ERROR_CONTEXT_PATTERN="${4:-/virtuelles/archive/src/|archive-origin|/srv/web/virtuelles/archive/src/|/srv/ssd-public/zawarudo/virtuelles/archive/src/}"
ARCHIVE_ERROR_FAILURE_PATTERN="${5:-error|crit|alert|emerg|upstream|permission denied|timed out|connect\\(\\) failed|no such file| 50[0-9] | 502 | 503 | 504 }"

echo "[phase3b-nas-evidence] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase3b-nas-evidence] FAIL: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase3b-nas-evidence] checking inputs"
test -r "${MANIFEST}"
test -r "${ACCESS_LOG}"
test -r "${ERROR_LOG}"

echo "[phase3b-nas-evidence] manifest=${MANIFEST}"
echo "[phase3b-nas-evidence] manifest_sha256=$(sha256sum "${MANIFEST}" | awk '{print $1}')"
echo "[phase3b-nas-evidence] access_log=${ACCESS_LOG}"
echo "[phase3b-nas-evidence] error_log=${ERROR_LOG}"
echo "[phase3b-nas-evidence] archive_error_context_pattern=${ARCHIVE_ERROR_CONTEXT_PATTERN}"

status_summary_for_url() {
  local url_path="$1"
  awk -v url_path="${url_path}" '
    index($0, url_path) {
      matched = 1
      found_status = 0
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^[0-9][0-9][0-9]$/) {
          status[$i]++
          found_status = 1
        }
      }
      if (!found_status) {
        parse_error++
      }
    }
    END {
      if (!matched) {
        print "NOT_REQUESTED"
        exit
      }
      for (code in status) {
        printf "%s:%d ", code, status[code]
      }
      if (parse_error > 0) {
        printf "PARSE_ERROR:%d", parse_error
      }
      printf "\n"
    }
  ' "${ACCESS_LOG}"
}

total_assets=0
requested_assets=0
requested_pass=0
requested_fail=0
not_requested=0
error=0

echo "[phase3b-nas-evidence] classifying access log"
while IFS=$'\t' read -r batch_id ordinal filename extension size sha256 url_path vps_path nas_path selected_reason; do
  if [ "${batch_id}" = "batch_id" ]; then
    continue
  fi

  total_assets=$((total_assets + 1))
  summary="$(status_summary_for_url "${url_path}")"

  if [ "${summary}" = "NOT_REQUESTED" ]; then
    not_requested=$((not_requested + 1))
    echo "[phase3b-nas-evidence] NOT_REQUESTED url=${url_path}"
  elif printf '%s\n' "${summary}" | grep -q 'PARSE_ERROR'; then
    requested_assets=$((requested_assets + 1))
    error=$((error + 1))
    echo "[phase3b-nas-evidence] ERROR url=${url_path} statuses=${summary}"
  elif printf '%s\n' "${summary}" | grep -Eq '(^| )(200|206):'; then
    requested_assets=$((requested_assets + 1))
    requested_pass=$((requested_pass + 1))
    echo "[phase3b-nas-evidence] REQUESTED_PASS url=${url_path} statuses=${summary}"
  else
    requested_assets=$((requested_assets + 1))
    requested_fail=$((requested_fail + 1))
    echo "[phase3b-nas-evidence] REQUESTED_FAIL url=${url_path} statuses=${summary}"
  fi
done < "${MANIFEST}"

echo "[phase3b-nas-evidence] access_summary total_assets=${total_assets} requested_assets=${requested_assets} requested_pass=${requested_pass} requested_fail=${requested_fail} not_requested=${not_requested} error=${error}"

echo "[phase3b-nas-evidence] checking error log"
error_matches="$(grep -E "${ARCHIVE_ERROR_CONTEXT_PATTERN}" "${ERROR_LOG}" | grep -E -i "${ARCHIVE_ERROR_FAILURE_PATTERN}" | tail -n 20 || true)"
if [ -n "${error_matches}" ]; then
  echo "[phase3b-nas-evidence] ERROR_LOG: FAIL"
  echo "[phase3b-nas-evidence] ARCHIVE_ERROR_LOG_MATCHES_BEGIN"
  printf '%s\n' "${error_matches}"
  echo "[phase3b-nas-evidence] ARCHIVE_ERROR_LOG_MATCHES_END"
  error=$((error + 1))
else
  echo "[phase3b-nas-evidence] ERROR_LOG: PASS"
  echo "[phase3b-nas-evidence] NO_RELEVANT_ERRORS"
fi

if [ "${requested_fail}" -eq 0 ] && [ "${error}" -eq 0 ]; then
  echo "[phase3b-nas-evidence] PASS"
else
  echo "[phase3b-nas-evidence] FAIL"
  exit 1
fi
