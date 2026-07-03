(function () {
  'use strict';

  var STORAGE_KEY = 'thumbnailHideMode';
  var PORTRAIT_PLACEHOLDER_SRC = 'assets/thumbnail-hide-portrait.webp';
  var LANDSCAPE_PLACEHOLDER_SRC = 'assets/thumbnail-hide-landscape.webp';
  var SQUARE_PLACEHOLDER_SRC = 'assets/thumbnail-hide-square.webp';
  var THUMB_SELECTOR = '.file-thumb img';
  var CONTROLS_ID = 'thumbnail-hide-mode-controls';
  var HIDE_LINK_ID = 'thumbnail-hide-mode-link';
  var MENU_ID = 'thumbnail-hide-mode-menu';
  var MODE_OFF = 'off';
  var MODE_PLACEHOLDER = 'placeholder';
  var MODE_BLUR = 'blur';
  var PLACEHOLDER_CLASS = 'thumbnail-hide-mode-placeholder';
  var BLUR_CLASS = 'thumbnail-hide-mode-blur';
  var ENABLED_CLASS = 'thumbnail-hide-mode-enabled';
  var pendingScan = false;

  function readMode() {
    try {
      var value = window.localStorage.getItem(STORAGE_KEY);
      if (value === 'true') return MODE_PLACEHOLDER;
      if (value === MODE_PLACEHOLDER || value === MODE_BLUR) return value;
      return MODE_OFF;
    } catch (e) {
      return MODE_OFF;
    }
  }

  function writeMode(mode) {
    try {
      window.localStorage.setItem(STORAGE_KEY, mode);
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
    img.classList.remove(BLUR_CLASS);
  }

  function blurImage(img) {
    var currentSrc = img.getAttribute('src') || img.src;
    if (!currentSrc) return;

    if (isPlaceholderSrc(currentSrc)) {
      restoreImage(img);
    }

    img.classList.add(BLUR_CLASS);
  }

  function applyAll(root) {
    var mode = readMode();
    if (mode === MODE_OFF) return;

    eachThumb(root || document, function (img) {
      if (mode === MODE_PLACEHOLDER) {
        img.classList.remove(BLUR_CLASS);
        hideImage(img);
      } else if (mode === MODE_BLUR) {
        img.classList.remove(PLACEHOLDER_CLASS);
        blurImage(img);
      }
    });
  }

  function restoreAll(root) {
    eachThumb(root || document, restoreImage);
  }

  function getModeLabel(mode) {
    if (mode === MODE_PLACEHOLDER) return '看板娘';
    if (mode === MODE_BLUR) return '模糊';
    return '隱圖';
  }

  function getModeTitle(mode) {
    if (mode === MODE_PLACEHOLDER) return '看板娘模式';
    if (mode === MODE_BLUR) return '模糊模式';
    return '縮圖顯示選項';
  }

  function updateButton() {
    var link = document.getElementById(HIDE_LINK_ID);
    var mode = readMode();
    var enabled = mode !== MODE_OFF;

    if (document.body) {
      document.body.classList.toggle(ENABLED_CLASS, enabled);
    }

    if (!link) return;

    link.title = getModeTitle(mode);
    link.setAttribute('aria-label', getModeTitle(mode));
    link.setAttribute('aria-pressed', enabled ? 'true' : 'false');
    link.setAttribute('aria-expanded', 'false');
    link.classList.toggle('is-active', enabled);
    link.textContent = getModeLabel(mode);

    updateMenu();
  }

  function setMode(mode) {
    writeMode(mode);
    restoreAll(document);

    if (mode !== MODE_OFF) {
      applyAll(document);
    }

    updateButton();
    closeMenu();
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

  function updateMenu() {
    var menu = document.getElementById(MENU_ID);
    if (!menu) return;

    var mode = readMode();
    var buttons = menu.querySelectorAll('button[data-mode]');
    for (var i = 0; i < buttons.length; i++) {
      var active = buttons[i].getAttribute('data-mode') === mode;
      buttons[i].classList.toggle('is-active', active);
      buttons[i].setAttribute('aria-pressed', active ? 'true' : 'false');
    }
  }

  function closeMenu() {
    var menu = document.getElementById(MENU_ID);
    var link = document.getElementById(HIDE_LINK_ID);
    if (menu) menu.hidden = true;
    if (link) link.setAttribute('aria-expanded', 'false');
  }

  function toggleMenu() {
    var menu = document.getElementById(MENU_ID);
    var link = document.getElementById(HIDE_LINK_ID);
    if (!menu || !link) return;

    var willOpen = menu.hidden;
    menu.hidden = !willOpen;
    link.setAttribute('aria-expanded', willOpen ? 'true' : 'false');

    if (willOpen) {
      updateMenu();
      var rect = link.getBoundingClientRect();
      menu.style.left = Math.max(8, rect.left + window.pageXOffset) + 'px';
      menu.style.top = rect.bottom + window.pageYOffset + 4 + 'px';
    }
  }

  function createModeButton(mode, text) {
    var button = document.createElement('button');
    button.type = 'button';
    button.setAttribute('data-mode', mode);
    button.setAttribute('aria-pressed', 'false');
    button.textContent = text;
    button.addEventListener('click', function () {
      setMode(mode);
    });
    return button;
  }

  function createMenu() {
    if (document.getElementById(MENU_ID)) return;

    var menu = document.createElement('div');
    menu.id = MENU_ID;
    menu.hidden = true;
    menu.setAttribute('role', 'menu');
    menu.appendChild(createModeButton(MODE_OFF, '關閉'));
    menu.appendChild(createModeButton(MODE_PLACEHOLDER, '看板娘'));
    menu.appendChild(createModeButton(MODE_BLUR, '模糊'));
    document.body.appendChild(menu);

    document.addEventListener('click', function (event) {
      var link = document.getElementById(HIDE_LINK_ID);
      if (menu.hidden) return;
      if ((link && link.contains(event.target)) || menu.contains(event.target)) return;
      closeMenu();
    });

    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape') closeMenu();
    });
  }

  function bindHideLink() {
    var link = document.getElementById(HIDE_LINK_ID);
    if (!link || link.getAttribute('data-thumbnail-hide-bound') === 'true') return;

    link.setAttribute('data-thumbnail-hide-bound', 'true');
    link.setAttribute('role', 'button');
    link.setAttribute('aria-pressed', 'false');
    link.setAttribute('aria-haspopup', 'true');
    link.setAttribute('aria-controls', MENU_ID);
    link.addEventListener('click', function (event) {
      event.preventDefault();
      toggleMenu();
    });
  }

  function createControls() {
    if (document.getElementById(CONTROLS_ID)) return;

    var controls = document.createElement('div');
    controls.id = CONTROLS_ID;

    var topButton = createControlButton('thumbnail-hide-mode-top', '↑', '回到頂端', scrollToTop);
    var refreshButton = createControlButton('thumbnail-hide-mode-refresh', '↻', '重新整理', refreshPage);
    var bottomButton = createControlButton('thumbnail-hide-mode-bottom', '↓', '移至頁底', scrollToBottom);

    controls.appendChild(topButton);
    controls.appendChild(refreshButton);
    controls.appendChild(bottomButton);
    document.body.appendChild(controls);
    updateButton();
  }

  function scheduleScan() {
    if (pendingScan || readMode() === MODE_OFF) return;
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
    createMenu();
    createControls();
    observeMutations();

    if (readMode() !== MODE_OFF) {
      applyAll(document);
    }

    updateButton();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
