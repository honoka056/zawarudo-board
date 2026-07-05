#!/usr/bin/env bash
set -euo pipefail

BASE_PUBLIC="https://majeur.zawarudo.org"
BASE_NAS="http://100.64.141.13:8080"
IMAGE="/virtuelles/archive/src/1580575318418.jpg"
VIDEO="/virtuelles/archive/src/1581751908869.mp4"
LOCAL_BACKFILLED="/virtuelles/archive/src/1720845542955.jpg"
MISSING="/virtuelles/archive/src/__nas_s01_missing_probe_20260704.bin"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

need_header() {
  local label="$1"
  local expected="$2"
  local url="$3"
  shift 3
  local output
  output="$(curl -sS -I --max-time 20 "$@" "${url}")"
  printf '%s\n%s\n' "----- ${label} -----" "${output}"
  if ! printf '%s\n' "${output}" | grep -Eiq "${expected}"; then
    echo "ERROR: ${label} did not contain expected pattern: ${expected}" >&2
    exit 1
  fi
}

echo "NAS-S01 verify ${STAMP}"

need_header "nas image origin direct" "HTTP/1.1 200" "${BASE_NAS}${IMAGE}"
need_header "nas video range direct" "HTTP/1.1 206" "${BASE_NAS}${VIDEO}" -H "Range: bytes=0-1023"
need_header "nas missing direct" "HTTP/1.1 404" "${BASE_NAS}${MISSING}"

need_header "public old image via NAS cutover" "X-Archive-Origin: nas" "${BASE_PUBLIC}${IMAGE}?nas_s01=${STAMP}"
need_header "public backfilled image via NAS cutover" "X-Archive-Origin: nas" "${BASE_PUBLIC}${LOCAL_BACKFILLED}?nas_s01=${STAMP}"
need_header "public video range via NAS cutover" "HTTP/(2|1.1) 206" "${BASE_PUBLIC}${VIDEO}?nas_s01=${STAMP}" -H "Range: bytes=0-1023"
need_header "public missing via NAS cutover" "HTTP/(2|1.1) 404" "${BASE_PUBLIC}${MISSING}?nas_s01=${STAMP}"

echo "NAS-S01 verification PASS"
