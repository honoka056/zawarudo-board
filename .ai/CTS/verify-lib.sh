#!/usr/bin/env bash

CTS_VERSION="1.0.0-minimal"
CTS_STATUS_PASS="PASS"
CTS_STATUS_FAIL="FAIL"
CTS_STATUS_MANUAL_REQUIRED="MANUAL_REQUIRED"
CTS_STATUS_BLOCKED="BLOCKED"
CTS_STATUS_SKIPPED="SKIPPED"

cts_log() {
  printf '[CTS] %s\n' "$*"
}

cts_json_get() {
  local file="$1"
  local asset_id="$2"
  local field="$3"
  php -r '
    $file = $argv[1];
    $assetId = $argv[2];
    $field = $argv[3];
    $data = json_decode(file_get_contents($file), true);
    if (!is_array($data)) { fwrite(STDERR, "invalid json\n"); exit(2); }
    if ($assetId === "__root__") {
      if (!array_key_exists($field, $data)) exit(3);
      $value = $data[$field];
    } else {
      $value = null;
      foreach (($data["assets"] ?? []) as $asset) {
        if (($asset["id"] ?? "") === $assetId) {
          if (!array_key_exists($field, $asset)) exit(3);
          $value = $asset[$field];
          break;
        }
      }
      if ($value === null) exit(4);
    }
    if (is_array($value)) echo implode(",", $value), "\n";
    elseif (is_bool($value)) echo $value ? "true\n" : "false\n";
    else echo $value, "\n";
  ' "$file" "$asset_id" "$field"
}

cts_asset_has_role() {
  local assets_file="$1"
  local asset_id="$2"
  local role="$3"
  local roles
  roles="$(cts_json_get "$assets_file" "$asset_id" roles)"
  case ",${roles}," in
    *",${role},"*) return 0 ;;
    *) return 1 ;;
  esac
}

cts_make_report_dir() {
  local reports_root="$1"
  local mode="$2"
  local asset_id="$3"
  local ts
  ts="$(date -u +%Y%m%d-%H%M%S)"
  local dir="${reports_root}/${ts}-${mode}-${asset_id}"
  mkdir -p "$dir"
  printf '%s\n' "$dir"
}

cts_header_value() {
  local headers_file="$1"
  local header_name="$2"
  awk -v h="$(printf '%s' "$header_name" | tr '[:upper:]' '[:lower:]')" '
    BEGIN { FS=":" }
    {
      key=tolower($1)
      if (key == h) {
        sub(/^[^:]*:[[:space:]]*/, "", $0)
        sub(/\r$/, "", $0)
        print $0
      }
    }
  ' "$headers_file" | tail -n 1
}

cts_http_status() {
  local headers_file="$1"
  awk 'tolower($0) ~ /^http\// { code=$2 } END { print code }' "$headers_file"
}

cts_add_check_json() {
  local checks_file="$1"
  local name="$2"
  local expected="$3"
  local actual="$4"
  local status="$5"
  php -r '
    echo json_encode([
      "name" => $argv[1],
      "expected" => $argv[2],
      "actual" => $argv[3],
      "status" => $argv[4],
    ], JSON_UNESCAPED_SLASHES), "\n";
  ' "$name" "$expected" "$actual" "$status" >> "$checks_file"
}

cts_overall_status() {
  local checks_file="$1"
  php -r '
    $lines = file($argv[1], FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    $statuses = [];
    foreach ($lines as $line) {
      $row = json_decode($line, true);
      if (isset($row["status"])) $statuses[] = $row["status"];
    }
    if (in_array("FAIL", $statuses, true)) { echo "FAIL\n"; exit; }
    if (in_array("BLOCKED", $statuses, true)) { echo "BLOCKED\n"; exit; }
    if (in_array("MANUAL_REQUIRED", $statuses, true)) { echo "MANUAL_REQUIRED\n"; exit; }
    if ($statuses && count(array_unique($statuses)) === 1 && $statuses[0] === "SKIPPED") { echo "SKIPPED\n"; exit; }
    echo "PASS\n";
  ' "$checks_file"
}

cts_write_reports() {
  local report_dir="$1"
  local checks_file="$2"
  local mode="$3"
  local asset_id="$4"
  local filename="$5"
  local result="$6"
  local notes="$7"
  local ts
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  php -r '
    $checks = [];
    foreach (file($argv[1], FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
      $checks[] = json_decode($line, true);
    }
    $report = [
      "version" => 1,
      "timestamp" => $argv[2],
      "mode" => $argv[3],
      "asset_id" => $argv[4],
      "filename" => $argv[5],
      "result" => $argv[6],
      "checks" => $checks,
      "notes" => $argv[7],
    ];
    echo json_encode($report, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES), "\n";
  ' "$checks_file" "$ts" "$mode" "$asset_id" "$filename" "$result" "$notes" > "${report_dir}/report.json"

  {
    printf 'CTS Verification Report\n'
    printf 'timestamp: %s\n' "$ts"
    printf 'mode: %s\n' "$mode"
    printf 'asset: %s\n' "$asset_id"
    printf 'filename: %s\n' "$filename"
    printf 'result: %s\n\n' "$result"
    printf 'checks:\n'
    php -r '
      foreach (file($argv[1], FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
        $row = json_decode($line, true);
        printf("- %s: %s expected=%s actual=%s\n", $row["name"], $row["status"], $row["expected"], $row["actual"]);
      }
    ' "$checks_file"
    printf '\nnotes: %s\n' "$notes"
  } > "${report_dir}/report.txt"
}
