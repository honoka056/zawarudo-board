(function () {
  'use strict';

  var STORAGE_KEY = 'thumbnailHideMode';
  var PORTRAIT_PLACEHOLDER_SRC = 'assets/thumbnail-hide-portrait.webp';
  var LANDSCAPE_PLACEHOLDER_SRC = 'assets/thumbnail-hide-landscape.webp';
  var SQUARE_PLACEHOLDER_SRC = 'assets/thumbnail-hide-square.webp';
  var THUMB_SELECTOR = '.file-thumb img';
  var CONTROLS_ID = 'thumbnail-hide-mode-controls';
  var HIDE_LINK_ID = 'thumbnail-hide-mode-link';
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

  function getAbsoluteUrl(src) {
    var link = document.createElement('a');
    link.href = src;
    return link.href;
  }

  function isPlaceholderSrc(src) {
    var url = getAbsoluteUrl(src || '');
    return url === getAbsoluteUrl(PORTRAIT_PLACEHOLDER_SRC) ||
      url === getAbsoluteUrl(LANDSCAPE_PLACEHOLDER_SRC) ||
      url === getAbsoluteUrl(SQUARE_PLACEHOLDER_SRC);
  }

  function getDisplayedSize(img) {
    var width = img.clientWidth;
    var height = img.clientHeight;

    if ((!width || !height) && img.getBoundingClientRect) {
      var rect = img.getBoundingClientRect();
      width = width || rect.width;
      height = height || rect.height;
    }

    return {
      width: width || 0,
      height: height || 0
    };
  }

  function getPlaceholderSrc(img) {
    var size = getDisplayedSize(img);
    var ratio = size.height > 0 ? size.width / size.height : 0;

    if (ratio > 1.5) return LANDSCAPE_PLACEHOLDER_SRC;
    if (ratio < 0.8) return PORTRAIT_PLACEHOLDER_SRC;
    return SQUARE_PLACEHOLDER_SRC;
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

    var placeholderSrc = getPlaceholderSrc(img);
    if (getAbsoluteUrl(currentSrc) !== getAbsoluteUrl(placeholderSrc)) {
      img.setAttribute('src', placeholderSrc);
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
    var link = document.getElementById(HIDE_LINK_ID);
    var enabled = readEnabled();

    if (document.body) {
      document.body.classList.toggle(ENABLED_CLASS, enabled);
    }

    if (!link) return;

    link.title = enabled ? 'Show thumbnails' : 'Hide thumbnails';
    link.setAttribute('aria-label', link.title);
    link.setAttribute('aria-pressed', enabled ? 'true' : 'false');
    link.classList.toggle('is-active', enabled);
    link.textContent = enabled ? '顯圖' : '隱圖';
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

  function createControlButton(id, text, title, onClick) {
    var button = document.createElement('button');
    button.id = id;
    button.type = 'button';
    button.textContent = text;
    button.title = title;
    button.setAttribute('aria-label', title);
    button.addEventListener('click', onClick);
    return button;
  }

  function scrollToTop() {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  function scrollToBottom() {
    window.scrollTo({ top: document.body.scrollHeight, behavior: 'smooth' });
  }

  function refreshPage() {
    window.location.href = 'index.htm?';
  }

  function bindHideLink() {
    var link = document.getElementById(HIDE_LINK_ID);
    if (!link || link.getAttribute('data-thumbnail-hide-bound') === 'true') return;

    link.setAttribute('data-thumbnail-hide-bound', 'true');
    link.setAttribute('role', 'button');
    link.setAttribute('aria-pressed', 'false');
    link.addEventListener('click', function (event) {
      event.preventDefault();
      setEnabled(!readEnabled());
    });
  }

  function createControls() {
    if (document.getElementById(CONTROLS_ID)) return;

    var controls = document.createElement('div');
    controls.id = CONTROLS_ID;

    var topButton = createControlButton('thumbnail-hide-mode-top', '至上', '回到頂端', scrollToTop);
    var refreshButton = createControlButton('thumbnail-hide-mode-refresh', '重新整理', '重新整理', refreshPage);
    var bottomButton = createControlButton('thumbnail-hide-mode-bottom', '至下', '移至頁底', scrollToBottom);

    controls.appendChild(topButton);
    controls.appendChild(refreshButton);
    controls.appendChild(bottomButton);
    document.body.appendChild(controls);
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

    bindHideLink();
    createControls();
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
