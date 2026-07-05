#!/usr/bin/env bash
# Phase 3B read-only VPS access log monitor.
# Does not use sudo and does not modify files.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${1:-${BUNDLE_ROOT}/batch01/batch01-manifest.tsv}"
LOG_FILE="${2:-/var/log/nginx/zawarudo.log}"

echo "[phase3b-monitor-vps-access] starting"

if [ ! -r "${MANIFEST}" ]; then
  echo "[phase3b-monitor-vps-access] FAIL: manifest is not readable: ${MANIFEST}" >&2
  exit 1
fi

if [ ! -r "${LOG_FILE}" ]; then
  echo "[phase3b-monitor-vps-access] MANUAL_REQUIRED: log is not readable without elevated privileges: ${LOG_FILE}"
  exit 0
fi

total_assets=0
requested_assets=0
requested_pass=0
requested_fail=0
not_requested=0
error=0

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
  ' "${LOG_FILE}"
}

echo "[phase3b-monitor-vps-access] log=${LOG_FILE}"
echo "[phase3b-monitor-vps-access] classifying manifest URLs"

while IFS=$'\t' read -r batch_id ordinal filename extension size sha256 url_path vps_path nas_path selected_reason; do
  if [ "${batch_id}" = "batch_id" ]; then
    continue
  fi

  total_assets=$((total_assets + 1))
  summary="$(status_summary_for_url "${url_path}")"

  if [ "${summary}" = "NOT_REQUESTED" ]; then
    not_requested=$((not_requested + 1))
    echo "[phase3b-monitor-vps-access] NOT_REQUESTED url=${url_path}"
  elif printf '%s\n' "${summary}" | grep -q 'PARSE_ERROR'; then
    requested_assets=$((requested_assets + 1))
    error=$((error + 1))
    echo "[phase3b-monitor-vps-access] ERROR url=${url_path} statuses=${summary}"
  elif printf '%s\n' "${summary}" | grep -Eq '(^| )(200|206):'; then
    requested_assets=$((requested_assets + 1))
    requested_pass=$((requested_pass + 1))
    echo "[phase3b-monitor-vps-access] REQUESTED_PASS url=${url_path} statuses=${summary}"
  else
    requested_assets=$((requested_assets + 1))
    requested_fail=$((requested_fail + 1))
    echo "[phase3b-monitor-vps-access] REQUESTED_FAIL url=${url_path} statuses=${summary}"
  fi
done < "${MANIFEST}"

echo "[phase3b-monitor-vps-access] total_assets=${total_assets} requested_assets=${requested_assets} requested_pass=${requested_pass} requested_fail=${requested_fail} not_requested=${not_requested} error=${error}"

if [ "${requested_fail}" -eq 0 ] && [ "${error}" -eq 0 ]; then
  echo "[phase3b-monitor-vps-access] PASS"
else
  echo "[phase3b-monitor-vps-access] FAIL"
  exit 1
fi
