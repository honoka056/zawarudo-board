(function() {
    'use strict';

    // 瀏覽器偵測，只對 PC 版的 Chrome 和 Edge 瀏覽器運行腳本
    const isPCChrome = /Chrome/.test(navigator.userAgent) && !/Mobile/.test(navigator.userAgent);
    const isPCEdge = /Edg/.test(navigator.userAgent) && !/Mobile/.test(navigator.userAgent);

    // 僅在 PC 的 Chrome 或 Edge 瀏覽器上運行
    if (!isPCChrome && !isPCEdge) {
        return; // 如果不是 PC 的 Chrome 或 Edge，則退出
    }

    // 引入指定的 Web 字體（Noto Color Emoji）
    const emojiFontStyle = document.createElement('style');
    emojiFontStyle.innerHTML = `
        @import url('https://fonts.googleapis.com/css2?family=Noto+Color+Emoji&display=swap');
        .emoji-replace {
            font-family: 'Noto Color Emoji', sans-serif;
        }
    `;
    document.head.appendChild(emojiFontStyle);

    // 國旗 Emoji 正則（兩個 Regional Indicator 字符組成一個國旗）
    const flagEmojiRegex = /[\uD83C][\uDDE6-\uDDFF][\uD83C][\uDDE6-\uDDFF]/g;

    // 遍歷頁面中的所有元素，查找 Emoji 國旗並動態替換為 Web 字體
    function replaceEmojiWithFont() {
        const elements = document.querySelectorAll('*'); // 遍歷所有元素

        elements.forEach(element => {
            // 跳過已處理過的 emoji-replace span，避免重複包覆
            if (element.classList && element.classList.contains('emoji-replace')) return;

            const childNodes = Array.from(element.childNodes); // 取得所有子節點
            childNodes.forEach(node => {
                if (node.nodeType === Node.TEXT_NODE) { // 只對文本節點進行處理
                    const text = node.textContent;

                    // 先測試是否含有國旗 Emoji，無則略過（避免不必要的 DOM 操作）
                    flagEmojiRegex.lastIndex = 0;
                    if (!flagEmojiRegex.test(text)) return;

                    // 建立 DocumentFragment：只把國旗 Emoji 包進 span，其餘保持純文字節點
                    const fragment = document.createDocumentFragment();
                    let lastIndex = 0;
                    const regex = /[\uD83C][\uDDE6-\uDDFF][\uD83C][\uDDE6-\uDDFF]/g;
                    let match;
                    while ((match = regex.exec(text)) !== null) {
                        // Emoji 前的純文字
                        if (match.index > lastIndex) {
                            fragment.appendChild(
                                document.createTextNode(text.slice(lastIndex, match.index))
                            );
                        }
                        // 只有 Emoji 本身進入 span.emoji-replace
                        const span = document.createElement('span');
                        span.classList.add('emoji-replace');
                        span.textContent = match[0];
                        fragment.appendChild(span);
                        lastIndex = regex.lastIndex;
                    }
                    // Emoji 後的純文字
                    if (lastIndex < text.length) {
                        fragment.appendChild(
                            document.createTextNode(text.slice(lastIndex))
                        );
                    }
                    // 用 DocumentFragment 取代原本的文字節點
                    element.replaceChild(fragment, node);
                }
            });
        });
    }

    // 當頁面加載完成後執行替換
    window.addEventListener('load', replaceEmojiWithFont);
})();
