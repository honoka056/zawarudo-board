#!/usr/bin/env bash
#
# deploy_catalog_sample.sh
# 一鍵把「串卡 Catalog 美術樣板」部署到 web root。
#   - 目的：純美術預覽（假資料），不影響任何 board / 模組 / 設定。
#   - 每次部署都用「時間戳」檔名，不覆蓋既有檔，方便逐版比較。
#   - 自動 sudo cp + chown www-data:www-data + chmod 644，並印出可瀏覽網址。
#
# 用法：
#   ./deploy_catalog_sample.sh
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SCRIPT_DIR}/catalog_sample.htm"
WEBROOT="/var/www/konomi"
SITE_URL="https://2cha.org"

TS="$(date +%Y%m%d_%H%M%S)"
DEST_NAME="catalog_sample_${TS}.htm"
DEST="${WEBROOT}/${DEST_NAME}"

echo "==> 來源樣板 : ${SRC}"
echo "==> 目標檔名 : ${DEST}"

# --- 前置檢查 ---------------------------------------------------------------
if [[ ! -f "${SRC}" ]]; then
  echo "ERROR: 找不到來源樣板：${SRC}" >&2
  exit 1
fi
if [[ ! -d "${WEBROOT}" ]]; then
  echo "ERROR: 找不到 web root：${WEBROOT}" >&2
  exit 1
fi
if [[ -e "${DEST}" ]]; then
  echo "ERROR: 目標檔已存在，拒絕覆蓋：${DEST}" >&2
  exit 1
fi

# --- 部署（需要 sudo） ------------------------------------------------------
echo "==> 複製中（會要求 sudo 密碼）…"
sudo cp -n "${SRC}" "${DEST}"
sudo chown www-data:www-data "${DEST}"
sudo chmod 644 "${DEST}"

echo
echo "✓ 完成。"
echo "  已部署檔案 : ${DEST}"
echo "  瀏覽網址   : ${SITE_URL}/${DEST_NAME}"
echo "  （顏色需從同源網址載入主題樣式，請用上面網址開啟，勿用 file://）"
echo
echo "目前 web root 內的樣板檔："
ls -1t "${WEBROOT}"/catalog_sample_*.htm 2>/dev/null || true
echo
echo "之後要移除這一份："
echo "  sudo rm \"${DEST}\""
echo "要清掉全部樣板："
echo "  sudo rm ${WEBROOT}/catalog_sample_*.htm"
