#!/bin/sh
set -eu

BASE="/home/linne056/codex-test/projects/zawarudo-board/staging/country-flag-migration-20260618"

php -l "$BASE/00/pixmicat.php" >/dev/null
php -l "$BASE/02/pixmicat.php" >/dev/null
php -l "$BASE/64/pixmicat.php" >/dev/null
node --check "$BASE/00/flags.js" >/dev/null
node --check "$BASE/02/flags.js" >/dev/null
node --check "$BASE/64/flags.js" >/dev/null

sudo cp -p "$BASE/flags/flags.css" /var/www/konomi/flags/flags.css

for board in 00 02 64; do
    sudo cp -p "$BASE/$board/pixmicat.php" "/var/www/konomi/$board/pixmicat.php"
    sudo cp -p "$BASE/$board/inc_pixmicat.tpl" "/var/www/konomi/$board/inc_pixmicat.tpl"
    sudo cp -p "$BASE/$board/flags.js" "/var/www/konomi/$board/js/flags.js"
    sudo cp -p "$BASE/$board/index.htm" "/var/www/konomi/$board/index.htm"
    for page in 1 2 3 4 5 6 7 8 9 10; do
        sudo cp -p "$BASE/$board/$page.htm" "/var/www/konomi/$board/$page.htm"
    done
done

echo "Country flag migration deployed."
