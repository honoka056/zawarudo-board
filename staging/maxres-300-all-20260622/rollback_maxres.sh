#!/usr/bin/env bash
set -euo pipefail
D="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/before"
for b in 00 02 64; do cp -p "$D/config.php.$b" "/var/www/konomi/$b/config.php"; echo "restored $b/config.php"; done
