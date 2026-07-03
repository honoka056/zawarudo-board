#!/bin/sh
set -eu

BASE="/home/linne056/codex-test/projects/zawarudo-board/staging/initpost-country-flag-20260618"

node --check "$BASE/00/script_optimized_with_zh_comments.js" >/dev/null
node --check "$BASE/02/script.js" >/dev/null
node --check "$BASE/64/script_optimized_with_zh_comments.js" >/dev/null

sudo cp -p "$BASE/00/script_optimized_with_zh_comments.js" /var/www/konomi/00/js/script_optimized_with_zh_comments.js
sudo cp -p "$BASE/02/script.js" /var/www/konomi/02/js/script.js
sudo cp -p "$BASE/64/script_optimized_with_zh_comments.js" /var/www/konomi/64/js/script_optimized_with_zh_comments.js

for board in 00 02 64; do
    sudo cp -p "$BASE/$board/inc_pixmicat.tpl" "/var/www/konomi/$board/inc_pixmicat.tpl"
    sudo cp -p "$BASE/$board/index.htm" "/var/www/konomi/$board/index.htm"
    for page in 1 2 3 4 5 6 7 8 9 10; do
        sudo cp -p "$BASE/$board/$page.htm" "/var/www/konomi/$board/$page.htm"
    done
done

echo "initPost country flag fix deployed."
