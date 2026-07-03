(function() {
    'use strict';

    var flagMap = {
        '🇹🇼': 'TW',
        '🇯🇵': 'JP',
        '🇲🇴': 'MO'
    };
    var flagRegex = /🇹🇼|🇯🇵|🇲🇴/g;

    function ensureFlagStylesheet() {
        if (document.querySelector('link[href^="/flags/flags.css"]')) return;

        var link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = '/flags/flags.css?t=country-flag-20260618';
        document.head.appendChild(link);
    }

    function createCountryFlag(code) {
        var span = document.createElement('span');
        span.className = 'country-flag country-' + code.toLowerCase();
        span.title = code;
        span.setAttribute('aria-label', code);
        return span;
    }

    function replaceLegacyEmojiInTextNode(node) {
        var text = node.textContent;
        flagRegex.lastIndex = 0;
        if (!flagRegex.test(text)) return;

        var fragment = document.createDocumentFragment();
        var lastIndex = 0;
        var match;
        flagRegex.lastIndex = 0;

        while ((match = flagRegex.exec(text)) !== null) {
            if (match.index > lastIndex) {
                fragment.appendChild(document.createTextNode(text.slice(lastIndex, match.index)));
            }
            fragment.appendChild(createCountryFlag(flagMap[match[0]]));
            lastIndex = flagRegex.lastIndex;
        }

        if (lastIndex < text.length) {
            fragment.appendChild(document.createTextNode(text.slice(lastIndex)));
        }

        node.parentNode.replaceChild(fragment, node);
    }

    function convertLegacyFlags() {
        ensureFlagStylesheet();

        var nowBlocks = document.querySelectorAll('.now');
        nowBlocks.forEach(function(nowBlock) {
            Array.prototype.slice.call(nowBlock.childNodes).forEach(function(node) {
                if (node.nodeType === Node.TEXT_NODE) {
                    replaceLegacyEmojiInTextNode(node);
                }
            });
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', convertLegacyFlags);
    } else {
        convertLegacyFlags();
    }
})();
