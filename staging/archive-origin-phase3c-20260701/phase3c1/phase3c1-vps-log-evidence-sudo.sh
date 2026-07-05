#!/usr/bin/env bash
# Phase 3C-1 VPS log evidence collector.
#
# Execution host: VPS production host
# Execute as: root via sudo
# Production write behavior: read-only
# Authorized scope: Phase 3C-1 Volume Dependency Test VPS log evidence only
#
# This script only reads:
#   /var/log/nginx/zawarudo.log
#   /var/log/nginx/zawarudo_webm.log
#   /var/log/nginx/zawarudo_error.log
#
# It does not perform rollback, cleanup, reload, rename, move, delete, rsync,
# Phase 3C-2, Batch03, nginx/PHP/Docker/Cloudflare/NAS changes, or production
# modifications of any kind.

set -euo pipefail

ACCESS_LOG="/var/log/nginx/zawarudo.log"
WEBM_ACCESS_LOG="/var/log/nginx/zawarudo_webm.log"
ERROR_LOG="/var/log/nginx/zawarudo_error.log"

# Phase 3C-1 execution start reported by Operator.
# Override only if the approved execution record is corrected.
ERROR_LOG_SINCE="${PHASE3C1_ERROR_LOG_SINCE:-2026/07/01 19:37:51}"

declare -a SAMPLES=(
  "Batch01 jpg|/virtuelles/archive/src/1580575318418.jpg|status|200"
  "Batch01 png|/virtuelles/archive/src/1580575379790.png|status|200"
  "Batch01 jpeg|/virtuelles/archive/src/1584776389950.jpeg|status|200"
  "Batch01 gif|/virtuelles/archive/src/1585079204597.gif|status|200"
  "Batch01 webp|/virtuelles/archive/src/1657991403239.webp|status|200"
  "Batch02 jpg|/virtuelles/archive/src/1584424262249.jpg|status|200"
  "Batch02 png|/virtuelles/archive/src/1586272416650.png|status|200"
  "Batch02 jpeg|/virtuelles/archive/src/1586159850975.jpeg|status|200"
  "Batch02 gif|/virtuelles/archive/src/1589391876464.gif|status|200"
  "Batch02 webp|/virtuelles/archive/src/1658458923909.webp|status|200"
  "non-Batch old image|/virtuelles/archive/src/1586255599210.jpg|status|200"
  "recent image|/virtuelles/archive/src/1722775346557.png|status|200"
  "mp4 direct|/virtuelles/archive/src/1581751908869.mp4|status|200"
  "webm direct|/virtuelles/archive/src/1581539410298.webm|status|200"
  "mp4 range path presence|/virtuelles/archive/src/1581751908869.mp4|present|client-facing-206-verified-separately"
  "webm range path presence|/virtuelles/archive/src/1581539410298.webm|present|client-facing-206-verified-separately"
)

ERROR_CONTEXT_PATTERN='(@archive_nas|archive-origin|/virtuelles/archive/src/|100\.64\.141\.13:8080)'
ERROR_FAILURE_PATTERN='(upstream|timeout|timed out| 50[0-9] |" 50[0-9] |HTTP/[^"]*" 50[0-9] )'

failures=0

log() {
  printf '[phase3c1-vps-log-evidence] %s\n' "$*"
}

fail() {
  failures=$((failures + 1))
  log "FAIL: $*"
}

require_root() {
  if [ "${EUID}" -ne 0 ]; then
    fail "must run as root via sudo"
    return
  fi
  log "root privilege: PASS"
}

require_readable_log() {
  local path="$1"
  if [ -r "${path}" ] && [ -f "${path}" ]; then
    log "readable log: PASS path=${path}"
  else
    fail "required log is not a readable regular file: ${path}"
  fi
}

count_status_for_path() {
  local path="$1"
  local status="$2"
  awk -v path="${path}" -v status="${status}" '
    index($0, path) && $0 ~ ("\" " status " ") {
      count++
    }
    END {
      print count + 0
    }
  ' "${ACCESS_LOG}" "${WEBM_ACCESS_LOG}"
}

count_any_for_path() {
  local path="$1"
  awk -v path="${path}" '
    index($0, path) {
      count++
    }
    END {
      print count + 0
    }
  ' "${ACCESS_LOG}" "${WEBM_ACCESS_LOG}"
}

status_distribution_for_path() {
  local path="$1"
  awk -v path="${path}" '
    index($0, path) {
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^[0-9][0-9][0-9]$/) {
          status[$i]++
          found_status = 1
        }
      }
    }
    END {
      if (!found_status) {
        print "none"
        exit
      }
      for (code in status) {
        printf "%s:%d ", code, status[code]
      }
      printf "\n"
    }
  ' "${ACCESS_LOG}" "${WEBM_ACCESS_LOG}"
}

check_access_logs() {
  log "access log sample verification: START"
  local label path mode expected count any distribution

  for sample in "${SAMPLES[@]}"; do
    IFS='|' read -r label path mode expected <<< "${sample}"
    count="$(count_status_for_path "${path}" "${expected}")"
    any="$(count_any_for_path "${path}")"
    distribution="$(status_distribution_for_path "${path}")"

    if [ "${mode}" = "present" ]; then
      if [ "${any}" -gt 0 ]; then
        log "ACCESS_SAMPLE: PASS label=\"${label}\" requirement=path_present total_path_entries=${any} status_distribution=\"${distribution}\" note=${expected} path=${path}"
      else
        fail "ACCESS_SAMPLE label=\"${label}\" requirement=path_present total_path_entries=0 path=${path}"
      fi
    elif [ "${count}" -gt 0 ]; then
      log "ACCESS_SAMPLE: PASS label=\"${label}\" expected_status=${expected} matching_entries=${count} total_path_entries=${any} status_distribution=\"${distribution}\" path=${path}"
    else
      fail "ACCESS_SAMPLE label=\"${label}\" expected_status=${expected} matching_entries=0 total_path_entries=${any} status_distribution=\"${distribution}\" path=${path}"
    fi
  done
}

check_error_log() {
  log "error log verification: START since=\"${ERROR_LOG_SINCE}\""

  local matches
  matches="$(
    awk -v since="${ERROR_LOG_SINCE}" '
      /^[0-9][0-9][0-9][0-9]\/[0-9][0-9]\/[0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9]/ {
        ts = $1 " " $2
        if (ts >= since) {
          print
        }
      }
    ' "${ERROR_LOG}" | grep -E -i "${ERROR_CONTEXT_PATTERN}" | grep -E -i "${ERROR_FAILURE_PATTERN}" || true
  )"

  if [ -n "${matches}" ]; then
    fail "ERROR_LOG relevant archive/NAS upstream/timeout/5xx entries found since ${ERROR_LOG_SINCE}"
    log "ERROR_LOG_MATCHES_BEGIN"
    printf '%s\n' "${matches}"
    log "ERROR_LOG_MATCHES_END"
  else
    log "ERROR_LOG: PASS no archive-context @archive_nas/upstream/timeout/5xx/archive-origin matches since ${ERROR_LOG_SINCE}"
  fi
}

main() {
  log "START"
  log "mode=read-only"
  log "access_log=${ACCESS_LOG}"
  log "webm_access_log=${WEBM_ACCESS_LOG}"
  log "error_log=${ERROR_LOG}"

  require_root
  require_readable_log "${ACCESS_LOG}"
  require_readable_log "${WEBM_ACCESS_LOG}"
  require_readable_log "${ERROR_LOG}"

  if [ "${failures}" -eq 0 ]; then
    check_access_logs
    check_error_log
  fi

  if [ "${failures}" -eq 0 ]; then
    log "RESULT: PASS"
  else
    log "RESULT: FAIL failures=${failures}"
    exit 1
  fi
}

main "$@"
