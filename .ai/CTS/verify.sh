#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS_FILE="${SCRIPT_DIR}/canonical-assets.json"
REPORTS_ROOT="${SCRIPT_DIR}/reports"

# shellcheck source=verify-lib.sh
. "${SCRIPT_DIR}/verify-lib.sh"

usage() {
  cat <<'USAGE'
Usage:
  verify.sh --version
  verify.sh --mode local --asset <id>
  verify.sh --mode fallback --asset <id>
  verify.sh --mode range --asset <id>
USAGE
}

MODE=""
ASSET_ID=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --version)
      printf 'CTS %s\n' "$CTS_VERSION"
      exit 0
      ;;
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --asset)
      ASSET_ID="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done

if [ -z "$MODE" ] || [ -z "$ASSET_ID" ]; then
  usage >&2
  exit 2
fi

case "$MODE" in
  local|fallback|range) ;;
  *)
    echo "FAIL: invalid mode: $MODE" >&2
    exit 2
    ;;
esac

BASE_URL="$(cts_json_get "$ASSETS_FILE" __root__ base_url)"
ARCHIVE_PREFIX="$(cts_json_get "$ASSETS_FILE" __root__ archive_prefix)"
VPS_ROOT="$(cts_json_get "$ASSETS_FILE" __root__ vps_root)"
FILENAME="$(cts_json_get "$ASSETS_FILE" "$ASSET_ID" filename)"
CONTENT_TYPE="$(cts_json_get "$ASSETS_FILE" "$ASSET_ID" content_type)"
SIZE="$(cts_json_get "$ASSETS_FILE" "$ASSET_ID" size)"
SHA256_EXPECTED="$(cts_json_get "$ASSETS_FILE" "$ASSET_ID" sha256)"
RANGE_REQUIRED="$(cts_json_get "$ASSETS_FILE" "$ASSET_ID" range_required)"

REPORT_DIR="$(cts_make_report_dir "$REPORTS_ROOT" "$MODE" "$ASSET_ID")"
CHECKS_FILE="${REPORT_DIR}/checks.jsonl"
HEADERS_FILE="${REPORT_DIR}/headers.txt"
BODY_FILE="${REPORT_DIR}/body.bin"
URL="${BASE_URL}${ARCHIVE_PREFIX}/${FILENAME}?cts=${MODE}"
NOTES=""

cts_log "report_dir=${REPORT_DIR}"

if ! cts_asset_has_role "$ASSETS_FILE" "$ASSET_ID" "$MODE"; then
  if [ "$MODE" = "range" ] && [ "$RANGE_REQUIRED" = "false" ]; then
    cts_add_check_json "$CHECKS_FILE" mode "$MODE" "asset does not require range" "$CTS_STATUS_SKIPPED"
    RESULT="$CTS_STATUS_SKIPPED"
    NOTES="range mode skipped because asset range_required=false"
    cts_write_reports "$REPORT_DIR" "$CHECKS_FILE" "$MODE" "$ASSET_ID" "$FILENAME" "$RESULT" "$NOTES"
    echo "$RESULT"
    exit 0
  fi
  cts_add_check_json "$CHECKS_FILE" mode "$MODE" "asset role missing" "$CTS_STATUS_BLOCKED"
  RESULT="$CTS_STATUS_BLOCKED"
  NOTES="asset does not declare requested role"
  cts_write_reports "$REPORT_DIR" "$CHECKS_FILE" "$MODE" "$ASSET_ID" "$FILENAME" "$RESULT" "$NOTES"
  echo "$RESULT"
  exit 4
fi

case "$MODE" in
  local)
    if [ -f "${VPS_ROOT}/${FILENAME}" ]; then
      cts_add_check_json "$CHECKS_FILE" vps_file "exists" "exists" "$CTS_STATUS_PASS"
    else
      cts_add_check_json "$CHECKS_FILE" vps_file "exists" "absent" "$CTS_STATUS_BLOCKED"
    fi

    if ! curl -sS -D "$HEADERS_FILE" -o "$BODY_FILE" --max-time 30 "$URL"; then
      cts_add_check_json "$CHECKS_FILE" http_request "curl success" "curl failed" "$CTS_STATUS_FAIL"
      RESULT="$(cts_overall_status "$CHECKS_FILE")"
      NOTES="curl request failed; no state was changed"
      cts_write_reports "$REPORT_DIR" "$CHECKS_FILE" "$MODE" "$ASSET_ID" "$FILENAME" "$RESULT" "$NOTES"
      echo "$RESULT"
      exit 1
    fi
    STATUS="$(cts_http_status "$HEADERS_FILE")"
    cts_add_check_json "$CHECKS_FILE" http_status 200 "$STATUS" "$( [ "$STATUS" = 200 ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"

    ACTUAL_CT="$(cts_header_value "$HEADERS_FILE" content-type)"
    cts_add_check_json "$CHECKS_FILE" content_type "$CONTENT_TYPE" "$ACTUAL_CT" "$( [ "$ACTUAL_CT" = "$CONTENT_TYPE" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"

    ACTUAL_LEN="$(cts_header_value "$HEADERS_FILE" content-length)"
    cts_add_check_json "$CHECKS_FILE" content_length "$SIZE" "$ACTUAL_LEN" "$( [ "$ACTUAL_LEN" = "$SIZE" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"

    ACTUAL_ORIGIN="$(cts_header_value "$HEADERS_FILE" x-archive-origin)"
    cts_add_check_json "$CHECKS_FILE" x_archive_origin "absent" "${ACTUAL_ORIGIN:-absent}" "$( [ -z "$ACTUAL_ORIGIN" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"

    ACTUAL_SHA="$(sha256sum "$BODY_FILE" | awk '{print $1}')"
    cts_add_check_json "$CHECKS_FILE" body_sha256 "$SHA256_EXPECTED" "$ACTUAL_SHA" "$( [ "$ACTUAL_SHA" = "$SHA256_EXPECTED" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"

    cts_add_check_json "$CHECKS_FILE" vps_access_log "manual root log verification" "not attempted by CTS" "$CTS_STATUS_MANUAL_REQUIRED"
    NOTES="VPS access log requires root; CTS did not attempt sudo"
    ;;
  fallback)
    if [ -e "${VPS_ROOT}/${FILENAME}" ]; then
      cts_add_check_json "$CHECKS_FILE" vps_file "absent" "exists" "$CTS_STATUS_BLOCKED"
      NOTES="fallback mode requires local VPS file to be absent; CTS does not change state"
    else
      cts_add_check_json "$CHECKS_FILE" vps_file "absent" "absent" "$CTS_STATUS_PASS"
      if ! curl -sS -D "$HEADERS_FILE" -o "$BODY_FILE" --max-time 30 "$URL"; then
        cts_add_check_json "$CHECKS_FILE" http_request "curl success" "curl failed" "$CTS_STATUS_FAIL"
        RESULT="$(cts_overall_status "$CHECKS_FILE")"
        NOTES="curl request failed; no state was changed"
        cts_write_reports "$REPORT_DIR" "$CHECKS_FILE" "$MODE" "$ASSET_ID" "$FILENAME" "$RESULT" "$NOTES"
        echo "$RESULT"
        exit 1
      fi
      STATUS="$(cts_http_status "$HEADERS_FILE")"
      cts_add_check_json "$CHECKS_FILE" http_status 200 "$STATUS" "$( [ "$STATUS" = 200 ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"
      ACTUAL_ORIGIN="$(cts_header_value "$HEADERS_FILE" x-archive-origin)"
      cts_add_check_json "$CHECKS_FILE" x_archive_origin nas "${ACTUAL_ORIGIN:-absent}" "$( [ "$ACTUAL_ORIGIN" = nas ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"
      ACTUAL_CT="$(cts_header_value "$HEADERS_FILE" content-type)"
      cts_add_check_json "$CHECKS_FILE" content_type "$CONTENT_TYPE" "$ACTUAL_CT" "$( [ "$ACTUAL_CT" = "$CONTENT_TYPE" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"
      ACTUAL_LEN="$(cts_header_value "$HEADERS_FILE" content-length)"
      cts_add_check_json "$CHECKS_FILE" content_length "$SIZE" "$ACTUAL_LEN" "$( [ "$ACTUAL_LEN" = "$SIZE" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"
      ACTUAL_SHA="$(sha256sum "$BODY_FILE" | awk '{print $1}')"
      cts_add_check_json "$CHECKS_FILE" body_sha256 "$SHA256_EXPECTED" "$ACTUAL_SHA" "$( [ "$ACTUAL_SHA" = "$SHA256_EXPECTED" ] && echo "$CTS_STATUS_PASS" || echo "$CTS_STATUS_FAIL" )"
      cts_add_check_json "$CHECKS_FILE" vps_access_log "manual root log verification" "not attempted by CTS" "$CTS_STATUS_MANUAL_REQUIRED"
      cts_add_check_json "$CHECKS_FILE" nas_access_log "manual or ssh log verification" "not attempted by minimal CTS" "$CTS_STATUS_MANUAL_REQUIRED"
      NOTES="log checks require manual/root or NAS access; CTS did not attempt sudo"
    fi
    ;;
  range)
    cts_add_check_json "$CHECKS_FILE" mode "$MODE" "asset does not require range" "$CTS_STATUS_SKIPPED"
    NOTES="range mode skipped because minimal canonical asset range_required=false"
    ;;
esac

RESULT="$(cts_overall_status "$CHECKS_FILE")"
cts_write_reports "$REPORT_DIR" "$CHECKS_FILE" "$MODE" "$ASSET_ID" "$FILENAME" "$RESULT" "$NOTES"
echo "$RESULT"
