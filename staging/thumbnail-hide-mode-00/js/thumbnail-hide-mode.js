(function () {
  'use strict';

  var STORAGE_KEY = 'thumbnailHideMode';
  var PLACEHOLDER_SRC = 'assets/thumbnail-hidden-placeholder.webp';
  var THUMB_SELECTOR = '.file-thumb img';
  var BUTTON_ID = 'thumbnail-hide-mode-toggle';
  var PLACEHOLDER_CLASS = 'thumbnail-hide-mode-placeholder';
  var ENABLED_CLASS = 'thumbnail-hide-mode-enabled';
  var pendingScan = false;

  function readEnabled() {
    try {
      return window.localStorage.getItem(STORAGE_KEY) === 'true';
    } catch (e) {
      return false;
    }
  }

  function writeEnabled(enabled) {
    try {
      window.localStorage.setItem(STORAGE_KEY, enabled ? 'true' : 'false');
    } catch (e) {
      // Storage can be unavailable in private mode; keep page behavior usable.
    }
  }

  function getPlaceholderUrl() {
    var link = document.createElement('a');
    link.href = PLACEHOLDER_SRC;
    return link.href;
  }

  function isPlaceholderSrc(src) {
    var link = document.createElement('a');
    link.href = src || '';
    return link.href === getPlaceholderUrl();
  }

  function eachThumb(root, callback) {
    if (!root) return;

    if (root.nodeType === 1 && root.matches && root.matches(THUMB_SELECTOR)) {
      callback(root);
    }

    if (root.querySelectorAll) {
      var thumbs = root.querySelectorAll(THUMB_SELECTOR);
      for (var i = 0; i < thumbs.length; i++) callback(thumbs[i]);
    }
  }

  function hideImage(img) {
    var currentSrc = img.getAttribute('src') || img.src;

    if (!currentSrc) return;

    if (!img.getAttribute('data-original-src') && !isPlaceholderSrc(currentSrc)) {
      img.setAttribute('data-original-src', currentSrc);
    }

    if (!isPlaceholderSrc(currentSrc)) {
      img.setAttribute('src', PLACEHOLDER_SRC);
    }

    img.classList.add(PLACEHOLDER_CLASS);
  }

  function restoreImage(img) {
    var originalSrc = img.getAttribute('data-original-src');

    if (originalSrc) {
      img.setAttribute('src', originalSrc);
    }

    img.classList.remove(PLACEHOLDER_CLASS);
  }

  function applyAll(root) {
    if (!readEnabled()) return;
    eachThumb(root || document, hideImage);
  }

  function restoreAll(root) {
    eachThumb(root || document, restoreImage);
  }

  function updateButton() {
    var button = document.getElementById(BUTTON_ID);
    var enabled = readEnabled();

    if (document.body) {
      document.body.classList.toggle(ENABLED_CLASS, enabled);
    }

    if (!button) return;

    button.setAttribute('aria-pressed', enabled ? 'true' : 'false');
    button.classList.toggle('is-active', enabled);
    button.textContent = enabled ? '圖*' : '圖';
  }

  function setEnabled(enabled) {
    writeEnabled(enabled);

    if (enabled) {
      applyAll(document);
    } else {
      restoreAll(document);
    }

    updateButton();
  }

  function createButton() {
    if (document.getElementById(BUTTON_ID)) return;

    var button = document.createElement('button');
    button.id = BUTTON_ID;
    button.type = 'button';
    button.textContent = '圖';
    button.title = '縮圖隱藏模式';
    button.setAttribute('aria-label', '縮圖隱藏模式');
    button.setAttribute('aria-pressed', 'false');
    button.addEventListener('click', function () {
      setEnabled(!readEnabled());
    });

    document.body.appendChild(button);
    updateButton();
  }

  function scheduleScan() {
    if (pendingScan || !readEnabled()) return;
    pendingScan = true;

    window.requestAnimationFrame(function () {
      pendingScan = false;
      applyAll(document);
    });
  }

  function observeMutations() {
    if (!window.MutationObserver || !document.body) return;

    var root = document.getElementById('threads') || document.body;
    var observer = new MutationObserver(function (mutations) {
      for (var i = 0; i < mutations.length; i++) {
        if (mutations[i].addedNodes && mutations[i].addedNodes.length) {
          scheduleScan();
          return;
        }
      }
    });

    observer.observe(root, { childList: true, subtree: true });
  }

  function init() {
    if (!document.body) return;

    createButton();
    observeMutations();

    if (readEnabled()) {
      applyAll(document);
      updateButton();
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
