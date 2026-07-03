/*
 * 2cha.org Frontend Framework
 * Copyright (c) 2025 2cha.org / Lulum Maid Studio
 * 專為 2cha.org 網站設計與維護，未經授權禁止轉載、修改或商業使用。尤其禁止1883。
 * Unauthorized reproduction or redistribution is strictly prohibited.
 * Source protected under Taiwan Copyright Law §80 & §87.
 */

(function (window, document, $) {
  'use strict';

  /* -------------------------------------------------------------------------- */
  /*  公用函式區（Utility）                                                    */
  /* -------------------------------------------------------------------------- */

  /**
   * 裝置偵測：簡易行動版判斷
   * 備註：保留原行為以維持相容性。
   */
  $.extend({
    isMobile: function () {
      return navigator.userAgent.match(/(iPhone|iPod|iPad|Android|BlackBerry)/);
    }
  });

  /**
   * 在文字輸入游標位置插入字串
   */
  $.fn.extend({
    insertAtCaret: function (myValue) {
      return this.each(function () {
        var me = this;
        if (document.selection) { // IE 舊版
          me.focus();
          var sel = document.selection.createRange();
          sel.text = myValue;
          me.focus();
        } else if (me.selectionStart || me.selectionStart === 0) { // 現代瀏覽器
          var startPos = me.selectionStart,
              endPos = me.selectionEnd,
              scrollTop = me.scrollTop;
          me.value = me.value.substring(0, startPos) + myValue + me.value.substring(endPos, me.value.length);
          me.focus();
          me.selectionStart = startPos + myValue.length;
          me.selectionEnd = startPos + myValue.length;
          me.scrollTop = scrollTop;
        } else {
          me.value += myValue;
          me.focus();
        }
      });
    }
  });

  /* -------------------------------------------------------------------------- */
  /*  UI.PopupView：滑鼠懸浮彈窗（保留原 API，增加容錯與註解）                 */
  /* -------------------------------------------------------------------------- */

  var UI = window.UI || (window.UI = {});

  UI.PopupView = (function () {
    function PopupView(default_parent) {
      this.default_parent = default_parent;
      this._popupStack = [];
      this._popupArea = this.default_parent.querySelector('.popup_area');
      // 若頁面尚未建立 .popup_area，則自動建立
      if (!this._popupArea) {
        this._popupArea = document.createElement('div');
        this._popupArea.className = 'popup_area';
        this.default_parent.appendChild(this._popupArea);
      }
      this._currentX = 0;
      this._currentY = 0;
      this._waitMs = $.isMobile() ? 0 : 50;
      this._first = true;
    }

    PopupView.prototype._on_click = function (e) {
      var id = -1;
      for (var i = 0; i < this._popupStack.length; i++) {
        var top = $(this._popupStack[i].popup).position().top;
        var bottom = top + $(this._popupStack[i].popup).height();
        if (top <= e.clientY && e.clientY <= bottom) id = i;
      }
      if (id === -1) this._remove(true);
    };

    PopupView.prototype._on_mousemove = function (e) {
      this._currentX = e.clientX;
      this._currentY = e.clientY;
    };

    /**
     * 顯示彈出內容
     * @param {Element} popup  要顯示的節點
     * @param {Number}  mouseX 滑鼠 X
     * @param {Number}  mouseY 滑鼠 Y
     * @param {Element} source 來源節點
     */
    PopupView.prototype.show = function (popup, mouseX, mouseY, source) {
      var popupInfo;
      var isMobile = $.isMobile();
      this.popup = popup;
      this.mouseX = mouseX;
      this.mouseY = mouseY;
      this.source = source;

      if (this._popupStack.length > 0) {
        popupInfo = this._popupStack[this._popupStack.length - 1];
        if (Object.is(this.source, popupInfo.source)) return;
      }

      if (this.source.closest('.popup')) {
        this._remove(false);
      } else {
        this._remove(true);
      }

      // 計算位置
      var windowHeight = $(window).innerHeight();
      var space = {
        left: this.mouseX,
        right: $(window).innerWidth() - this.mouseX,
        top: this.mouseY,
        bottom: windowHeight - this.mouseY
      };

      if (isMobile) {
        this.popup.style.left = '0';
        this.popup.style.top = '0';
        this.popup.style.right = '0';
        this.popup.style.width = '100%';
        var outerHeight = this._getOuterHeight(this.popup);
        var spaceUp = this.mouseY - 10;
        if (outerHeight <= spaceUp) this.popup.style.top = (this.mouseY - 10 - outerHeight) + 'px';
        this.popup.style.maxHeight = '85%';
      } else {
        var margin = 10;
        if (space.right >= space.left || space.right > 400) {
          this.popup.style.left = (space.left + margin) + 'px';
          this.popup.style.maxWidth = (space.right - margin * 2) + 'px';
        } else {
          this.popup.style.right = (space.right + margin) + 'px';
          this.popup.style.maxWidth = (space.left - margin * 2) + 'px';
        }
        var outerHeight2 = this._getOuterHeight(this.popup);
        var top = Math.max(this.mouseY - margin, 0);
        if (space.bottom < 2 * margin + outerHeight2) top = Math.max(0, windowHeight - 2 * margin - outerHeight2);
        this.popup.style.top = top + 'px';
        this.popup.style.maxHeight = (windowHeight - top - margin) + 'px';
      }

      if (this._first) {
        this._first = false;
        this._currentX = this.mouseX;
        this._currentY = this.mouseY;
        this.default_parent.addEventListener('mousemove', this._on_mousemove.bind(this));
        if (isMobile) {
          this.default_parent.addEventListener('click', this._on_click.bind(this));
        }
      }

      this.source.classList.add('popup_source');
      this.source.setAttribute('stack-index', this._popupStack.length);
      this.popup.classList.add('popup');
      this.popup.setAttribute('stack-index', this._popupStack.length);
      this.popup.style.zIndex = String(this._popupStack.length + 5);

      var eventListenerInfo = {
        mouseenter: (function (_this) { return function (e) { return _this._on_mouseenter(e.currentTarget); }; })(this),
        mouseleave: (function (_this) { return function (e) { return _this._on_mouseleave(e.currentTarget); }; })(this)
      };

      if (!isMobile) {
        this.popup.addEventListener('mouseenter', eventListenerInfo.mouseenter);
        this.popup.addEventListener('mouseleave', eventListenerInfo.mouseleave);
        this.source.addEventListener('mouseenter', eventListenerInfo.mouseenter);
        this.source.addEventListener('mouseleave', eventListenerInfo.mouseleave);
      }

      popupInfo = { source: this.source, popup: this.popup, eventListener: eventListenerInfo };

      var elm = document.elementFromPoint(this._currentX, this._currentY);
      if (Object.is(elm, this.source)) {
        this._popupStack.push(popupInfo);
        this._popupArea.appendChild(popupInfo.popup);
        this._activateNode();
      } else {
        this.source.removeEventListener('mouseenter', eventListenerInfo.mouseenter);
        this.source.removeEventListener('mouseleave', eventListenerInfo.mouseleave);
      }
    };

    PopupView.prototype._remove = function (forceRemove) {
      var popupInfo;
      while (this._popupStack.length > 0) {
        popupInfo = this._popupStack[this._popupStack.length - 1];
        if (forceRemove === false && (popupInfo.source.classList.contains('active') || popupInfo.popup.classList.contains('active'))) break;
        popupInfo.source.classList.remove('popup_source');
        popupInfo.source.removeAttribute('stack-index');
        popupInfo.source.removeEventListener('mouseenter', popupInfo.eventListener.mouseenter);
        popupInfo.source.removeEventListener('mouseleave', popupInfo.eventListener.mouseleave);
        this._popupArea.removeChild(popupInfo.popup);
        this._popupStack.pop();
      }
    };

    PopupView.prototype._on_mouseenter = function (target) {
      target.classList.add('active');
      var stackIndex = target.getAttribute('stack-index');
      if (target.classList.contains('popup')) {
        this._popupStack[stackIndex].source.classList.remove('active');
      } else if (target.classList.contains('popup_source')) {
        this._popupStack[stackIndex].popup.classList.remove('active');
      }
      if (this._popupStack.length - 1 > stackIndex) {
        this._popupStack[this._popupStack.length - 1].source.classList.remove('active');
        this._popupStack[this._popupStack.length - 1].popup.classList.remove('active');
        setTimeout((function (_this) { return function () { return _this._remove(false); }; })(this), this._waitMs);
      }
    };

    PopupView.prototype._on_mouseleave = function (target) {
      target.classList.remove('active');
      setTimeout((function (_this) { return function () { return _this._remove(false); }; })(this), this._waitMs);
    };

    PopupView.prototype._activateNode = function () {
      var elm = document.elementFromPoint(this._currentX, this._currentY);
      if (Object.is(elm, this.source)) {
        this.source.classList.add('active');
      } else if (Object.is(elm, this.popup) || (elm.closest && Object.is(elm.closest('.popup'), this.popup))) {
        this.popup.classList.add('active');
      } else if (elm.classList && (elm.classList.contains('popup_source') || elm.classList.contains('popup'))) {
        elm.classList.add('active');
      } else if (elm.closest && elm.closest('.popup')) {
        elm.closest('.popup').classList.add('active');
      } else {
        this._popupStack[this._popupStack.length - 1].source.classList.remove('active');
        this._popupStack[this._popupStack.length - 1].popup.classList.remove('active');
        setTimeout((function (_this) { return function () { return _this._remove(false); }; })(this), this._waitMs);
      }
    };

    PopupView.prototype._getOuterHeight = function (elm) {
      var tmp = elm.style.top;
      var re = 0;
      var cls = elm.className;
      // 試算高度（臨時插入 DOM）
      elm.style.top = '0';
      $(elm).addClass('popup');
      this._popupArea.appendChild(elm);
      re = elm.clientHeight;
      this._popupArea.removeChild(elm);
      // 還原
      elm.style.top = tmp;
      elm.className = cls;
      return re;
    };

    return PopupView;
  })();

  /* -------------------------------------------------------------------------- */
  /*  表單/UUID 輔助                                                          */
  /* -------------------------------------------------------------------------- */

  window.hideform = function () {
    $('#postform')[0].className = 'hide_btn';
    $('#postform_tbl')[0].className = 'hide';
    $('#hide')[0].className = 'hide';
    $('#show')[0].className = 'show';
  };

  (function () {
    var uuid = '';
    var idu = 'xxxxxxxx-xxxx-4xxx-xxxx-xxxxxxxxxxxx';

    function checkUUID(x) {
      if (x.length !== idu.length + 3) return false;
      var sum = 0;
      var n = idu.length;
      var valid = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'];
      for (var i = 0; i < n + 3; i++) {
        if (i < n && idu[i] !== 'x' && x[i] !== idu[i]) return false;
        if (i < n && idu[i] === 'x' && valid.indexOf(x[i]) === -1) return false;
        if (i >= n && valid.indexOf(x[i]) === -1) return false;
        if (i < n) sum = (sum * 121 + x.charCodeAt(i)) % 4096;
      }
      sum = sum.toString(16);
      return sum[0] === x[n] && sum[1] === x[n + 1] && sum[2] === x[n + 2];
    }

    function generateUUID() {
      var d = new Date().getTime();
      var uuid = idu.replace(/[xy]/g, function (c) {
        var r = (d + Math.random() * 16) % 16 | 0;
        d = Math.floor(d / 16);
        return r.toString(16);
      });
      var x = 0;
      for (var i = 0; i < uuid.length; i++) {
        x = x * 121 + uuid.charCodeAt(i);
        x %= 4096;
      }
      uuid += x.toString(16);
      return uuid;
    }

    uuid = localStorage.getItem('pugid');
    if (!uuid || !checkUUID(uuid)) {
      uuid = generateUUID();
      localStorage.setItem('pugid', uuid);
    }

    $(document).ready(function () {
      $('#postform_main').append('<input type="hidden" name="pugid" class="pugid">');
      $('#postform_main').find('.pugid').attr('value', localStorage.getItem('pugid'));
    });

    function showform() {
      $('#postform')[0].className = '';
      $('#postform_tbl')[0].className = '';
      $('#hide')[0].className = 'show';
      $('#show')[0].className = 'hide';
    }

    $(document).ready(function () {
      $('#show').mouseover(function () { showform(); });
      $('#hide').mouseover(function () { window.hideform(); });

      $('#postform_main').submit(function (e) {
        // Pixmicat 原邏輯（保留）
        var a, j, ext_allowed, ext_length;
        if (!$(this).find('#fupfile').length) return true;
        a = $(this).find('#fupfile')[0].value;
        if (!a && !$(this).find('#fcom')[0].value) {
          alert(window.msgs && window.msgs[0] ? window.msgs[0] : '內容不可為空');
          return false;
        }
        if (a) {
          ext_allowed = 0;
          ext_length = (window.ext || []).length;
          var pos = a.lastIndexOf('.');
          pos = pos === -1 ? 0 : pos + 1;
          for (j = 0; j < ext_length; j++) {
            if (a.substr(pos, a.length - pos).toUpperCase() === window.ext[j]) { ext_allowed = 1; break; }
          }
          if (!ext_allowed) {
            alert(window.msgs && window.msgs[1] ? window.msgs[1] : '檔案類型不允許');
            return false;
          }
        }
        this.sendbtn.disabled = true;
      });
    });
  })();

  /* -------------------------------------------------------------------------- */
  /*  帖文初始化流程（onPostLoaded 相關）                                       */
  /* -------------------------------------------------------------------------- */

  (function () {
    // 這些索引物件保留為閉包內變數，用於後續功能（ID/引用等）
    var idIndex = {};    // idIndex[op][ID][no]
    var idCount = {};    // idCount[op][ID] = count
    var quoteIndex = {}; // quoteIndex[no][quote_by_no]
    var threadNode = {}; // threadNode[op]
    var postNode = {};   // postNode[no]

    var onPostLoadedFn = [];
    var onThreadLoadedFn = [];
    var onThreadUpdatedFn = [];
    var onPostRemovedFn = [];

    var popupView;
    var ajaxTimeout = 10000;
    var useRecaptcha = false;
    var recaptchaObject = null;

    /* ------------------------------- 隱藏太長文章 ------------------------------ */
    function hideTooLong(post) {
      if ($('.thread').length === 1) return;
      $(post).find('.quote').each(function () {
        var SHOW_LINE = 10;
        var ele = this.childNodes[0];
        var cnt = 0;
        var flg = 0;
        while (ele) {
          if (cnt < SHOW_LINE) {
            if (ele.tagName === 'BR' || ele.tagName === 'DIV' || ele.tagName === 'PRE') cnt++;
            ele = ele.nextSibling;
          } else {
            flg = 1;
            var nxt = ele.nextSibling;
            $(ele).wrap('<span class="hide"></span>');
            ele = nxt;
          }
        }
        if (flg) $(this).append('<a href="#" class="-expand-line">展開文章...</a>');
      });

      $(post).find('.-expand-line').off('click.expand').on('click.expand', function (e) {
        e.preventDefault();
        $(this).parent().find('.hide').each(function () { $(this).replaceWith($(this).contents()); });
        $(this).remove();
      });
    }

    function makeCountryFlagNode(code) {
      var flag = document.createElement('span');
      flag.className = 'country-flag country-' + code.toLowerCase();
      flag.title = code;
      flag.setAttribute('aria-label', code);
      return flag;
    }

    function splitNowParts(nowElement) {
      var parts = [];
      var legacyFlags = {
        '🇹🇼': 'TW',
        '🇯🇵': 'JP',
        '🇲🇴': 'MO'
      };

      Array.prototype.slice.call(nowElement.childNodes).forEach(function (node) {
        if (node.nodeType === Node.TEXT_NODE) {
          node.nodeValue.trim().split(/\s+/).forEach(function (token) {
            if (!token) return;
            if (legacyFlags[token]) {
              parts.push({ type: 'node', node: makeCountryFlagNode(legacyFlags[token]) });
            } else {
              parts.push({ type: 'text', value: token });
            }
          });
        } else if (node.nodeType === Node.ELEMENT_NODE) {
          parts.push({ type: 'node', node: node.cloneNode(true) });
        }
      });

      return parts;
    }

    function insertNowPartAfter(nowElement, part) {
      var $target = $(nowElement);

      if (part.type === 'node') {
        $target.after(part.node);
        return;
      }

      if (part.value[0] === 'I' && part.value[1] === 'D' && part.value[2] === ':') {
        var reg = /ID:(\S+)/gi;
        var match = reg.exec(part.value);
        var id = match && match.length >= 2 ? match[1] : '';
        $('<span>').addClass('id').attr('data-id', id).text(part.value).insertAfter($target);
      } else if (part.value[0] === '(') {
        $('<span>').addClass('ip').text(part.value).insertAfter($target);
      } else {
        $('<span>').text(part.value).insertAfter($target);
      }
    }

    /* ----------------------------- 貼文標頭解析與控制 ---------------------------- */
    function initPost(post) {
      $(post).find('.now').each(function () {
        var parts = splitNowParts(this);
        for (var i = parts.length - 1; i >= 1; i--) {
          insertNowPartAfter(this, parts[i]);
        }
        this.textContent = parts.length && parts[0].type === 'text' ? parts[0].value : '';
      });

      $(post).find('.post-head span').not('.qlink, .rlink').off('click.postmenu').on('click.postmenu', function () {
        var html = '<menu id="post-menu"></menu>';
        $('#post-menu').remove();
        $('body').append(html);
        var delFunc = function () {
          $('#post-menu').remove();
          document.querySelector('body').removeEventListener('click', delFunc, true);
        };
        document.querySelector('body').removeEventListener('click', delFunc, true);
        document.querySelector('body').addEventListener('click', delFunc, true);
      });
    }

    /* ------------------------- 圖片/影片展開（重構版本） ------------------------ */
    function expandImage(post) {
      // 使用事件委派 + 命名空間，避免重複綁定
      $(post).off('click.expandImage', '.file-thumb')
        .on('click.expandImage', '.file-thumb', function (e) {
          if (!$(this).has('img').length) return;
          if (e.button === 1) return; // 中鍵開新頁
          e.preventDefault();

          var url = $(this).attr('href');
          var type = (url.split('.').pop() || '').toLowerCase();
          var html = '';

          if (type === 'mp4' || type === 'webm') {
            html += '<div class="-expanded" style="margin:0.2em; display:block;">';
            html += '<div>[<span class="expanded-close text-button">收回</span>]</div>';
html += '<video controls loop autoplay muted style="max-width:90vw; max-height:80vh; object-fit:contain; display:block; margin-left:auto; margin-right:auto;" src="' + url + '"></video>';
            html += '</div>';
          } else {
            html += '<div class="-expanded" style="margin:0.2em; display:block;">';
html += '<img class="expanded-element expanded-close" style="max-width:90vw; max-height:80vh; object-fit:contain; display:block; margin-left:auto; margin-right:auto; cursor:pointer;" src="' + url + '">';
            html += '</div>';
          }

          // 隱藏縮圖並插入展開內容
          $(this).hide().after(html);
          var expandedElement = $(this).next('div.-expanded');

          // 關閉動作
          expandedElement.find('.expanded-close').off('click.closeExpanded').on('click.closeExpanded', function () {
            closeExpandedElement(expandedElement, post);
          });

          // 桌機：滑動到展開內容，使其出現在視窗 1/4 高的位置
if (!$.isMobile()) {
  $('html, body').stop(true).animate({
    scrollTop: Math.max(0, expandedElement.offset().top - ($(window).height() / 8))
  }, 300);
}


          // 影片：滾出可視範圍時自動關閉（加上命名空間避免干擾）
          if (type === 'mp4' || type === 'webm') {
            $(window).off('scroll.expandImageAutoClose')
              .on('scroll.expandImageAutoClose', function () {
                var winTop = $(window).scrollTop();
                var winBottom = winTop + $(window).innerHeight();
                var elTop = expandedElement.offset().top;
                var elBottom = elTop + expandedElement.height();
                if (elBottom < winTop || elTop > winBottom) closeExpandedElement(expandedElement, post);
              });
          }
        });

      function closeExpandedElement(expandedElement, post) {
        expandedElement.remove();
        $(post).find('.file-thumb').show();
        $(window).off('scroll.expandImageAutoClose');
      }
    }

    /* ------------------------------ 其他既有功能 ------------------------------ */
    function _addPopupPost($div, no, highlight) {
      if (highlight === void 0) highlight = -1;
      no = parseInt(no, 10);
      if (postNode[no] === undefined) return 0;
      var $new = $(postNode[no]).clone(true).removeClass('reply').removeClass('threadpost');
      $new.attr('data-thread', $(postNode[no]).closest('.thread').attr('data-no'));
      $new.find('.file-thumb').show();
      $new.find('div.-expanded').remove();
      $new.find('.file-thumb img').css('height', '').css('width', '');
      if (highlight !== -1) $new.find('.quote .qlink[data-no="' + highlight + '"]').css('font-weight', 'bold');
      $div.append($new);
      return 1;
    }

    function makeQuoteIndex(post) {
      var no = parseInt($(post).attr('data-no'), 10);
      var isMobile = $.isMobile();
      $(post).find('.quote .qlink').each(function () {
        var reg = /r(\d+)/g;
        var resto = reg.exec($(this).attr('href'));
        resto = parseInt(resto[1], 10);
        if (resto >= no) return; // 回覆下面或回覆自己，略過
        if (quoteIndex[resto] === undefined) quoteIndex[resto] = {};
        quoteIndex[resto][no] = 1;
        $(this).attr('data-no', resto);
        if (isMobile) {
          var $node = $('<a>', { 'href': $(this).attr('href') }).html(' #');
          $(this).after($node);
          $(this).removeAttr('href');
        }
      });

      $(post).find('.quote .qlink').off('mouseenter.qpreview').on('mouseenter.qpreview', function (e) {
        var resto = parseInt($(this).attr('data-no'), 10);
        var that = this;
        var $popup = $('<div>');
        if (_addPopupPost($popup, resto)) setTimeout(function () { popupView.show($popup[0], e.clientX, e.clientY, that); }, 10);
      });
    }

    function deleteQuoteIndex(post) {
      var no = parseInt($(post).attr('data-no'), 10);
      quoteIndex[no] = undefined;
      $(post).find('.quote .qlink').each(function () {
        var resto = parseInt($(this).attr('data-no'), 10);
        if (resto >= no) return;
        if (typeof quoteIndex[resto] === 'object') delete quoteIndex[resto][no];
      });
    }

    function makeBackQuote(thread) {
      var isMobile = $.isMobile();
      $(thread).find('.post').each(function () {
        var no = parseInt($(this).attr('data-no'), 10);
        var cnt = 0, html = '';
        for (var key in quoteIndex[no]) {
          html += '<a class="qlink" href="#r' + key + '" data-no="' + key + '">&gt;&gt;' + key + '</a>';
          cnt++;
        }
        $(this).find('.backquote').remove();
        if (cnt <= 0) return;
        $(this).append('<div class="backquote"><span class="backquote-count text-button">' + 'Replies(' + cnt + '):' + '</span></div>');
        $(this).find('.backquote').append(html);
      });
      if (!isMobile) {
        $(thread).find('.backquote .qlink').off('mouseenter.bq').on('mouseenter.bq', function (e) {
          var no = parseInt($(this).attr('data-no'), 10);
          var hi = parseInt($(this).closest('.post').attr('data-no'), 10);
          var $popup = $('<div>');
          var that = this;
          _addPopupPost($popup, no, hi);
          setTimeout(function () { popupView.show($popup[0], e.clientX, e.clientY, that); }, 10);
        });
      }
      $(thread).find('.backquote .backquote-count').off('mouseenter.bqcnt').on('mouseenter.bqcnt', function (e) {
        var hi = parseInt($(this).closest('.post').attr('data-no'), 10);
        var $popup = $('<div>');
        var that = this;
        for (var no in quoteIndex[hi]) _addPopupPost($popup, no, hi);
        setTimeout(function () { popupView.show($popup[0], e.clientX, e.clientY, that); }, 10);
      });
    }

    function idToRGB(id) {
      id = String(id || '');
      var hex = id.replace(/[^0-9a-f]/gi, '');
      if (hex.length >= 6) {
        return [
          parseInt(hex.substr(0, 2), 16),
          parseInt(hex.substr(2, 2), 16),
          parseInt(hex.substr(4, 2), 16)
        ];
      }

      var hash = 0;
      for (var i = 0; i < id.length; i++) {
        hash = ((hash << 5) - hash) + id.charCodeAt(i);
        hash |= 0;
      }
      return [
        (hash >>> 16) & 255,
        (hash >>> 8) & 255,
        hash & 255
      ];
    }

    function applyIDColor(el, id) {
      if (!id) return;
      var rgb = idToRGB(id);
      var luminance = rgb[0] * 0.299 + rgb[1] * 0.587 + rgb[2] * 0.114;
      var textColor = luminance > 125 ? '#000' : '#fff';

      $(el).css({
        'background-color': 'rgb(' + rgb[0] + ', ' + rgb[1] + ', ' + rgb[2] + ')',
        'color': textColor,
        'padding': '0 5px',
        'border-radius': '8px',
        'opacity': '0.85'
      });
    }

    function makeIDIndex(post) {
      var op = parseInt($(post).parent().attr('data-no'), 10);
      var no = parseInt($(post).attr('data-no'), 10);
      var id = $(post).find('.id').first().attr('data-id');
      if (!idIndex[op]) { idIndex[op] = {}; idCount[op] = {}; }
      if (!idIndex[op][id]) { idIndex[op][id] = {}; idCount[op][id] = 0; }
      idIndex[op][id][no] = 1;
      idCount[op][id]++;

      $(post).find('.id').off('mouseenter.idpop').on('mouseenter.idpop', function (e) {
        if (idCount[op][id] <= 1) return;
        var $popup = $('<div>', { 'class': 'popup_id', 'data-id': id });
        var that = this;
        var $area = $('.popup_area');
        if ($area.find('.popup').length > 0) {
          var $ele = $area.find('.popup').last();
          if ($ele.hasClass('popup_id') && $ele.attr('data-id') === id) return;
        }
        for (var no2 in idIndex[op][id]) _addPopupPost($popup, no2);
        setTimeout(function () { popupView.show($popup[0], e.clientX, e.clientY, that); }, 10);
      });
    }

    function deleteIDIndex(post) {
      var op = parseInt($(post).parent().attr('data-no'), 10);
      var no = parseInt($(post).attr('data-no'), 10);
      var id = $(post).find('.id').first().attr('data-id');
      delete idIndex[op][id][no];
      idCount[op][id]--;
    }

    function makeIDCount(thread) {
      var op = parseInt($(thread).attr('data-no'), 10);
      var idcnt = {};
      $(thread).find('.id').each(function () {
        var id = $(this).attr('data-id');
        var cnt = idCount[op][id];
        if (!idcnt[id]) idcnt[id] = 0;
        idcnt[id]++;
        $(this).text(cnt !== 1 ? ('ID:' + id + '(' + idcnt[id] + '/' + cnt + ')') : ('ID:' + id));
        $(this).removeClass('id3 id5 id8 id9');
        applyIDColor(this, id);
      });
    }

    /* ----------------------------- Quick Reply 彈窗 ---------------------------- */
    function quickreplyFormInit() {
      var isMobile = $.isMobile();
      if ($('#quickreply').length === 0) {
        var $mainform = $('#postform_main');
        var $node = $('<div id="quickreply"></div>');
        $node.append($('<form>', { id: 'quickreply-form', action: $mainform.attr('action'), method: $mainform.attr('method'), enctype: $mainform.attr('enctype') }));
        $('body').append($node);

        var $form = $('#quickreply-form');
        $form.append('<div class="quickreply-head"><span class="quickreply-title">Quick Reply</span><span class="text-button quickreply-close">[X]</span></div>');

        $('#postform_tbl').find('tr').each(function () {
          if ($(this).find('td').length < 2) return;
          if ($(this).find('.g-recaptcha').length > 0) return;
          var des = $(this).find('td').eq(0).text().replace(/ /g, '');
          var html = $(this).find('td').eq(1).html();
          var $add = $('<div>' + html + '</div>');
          if ($add.find('#fsub').length > 0) return; // 不需要標題欄位
          $add.find('input[type="text"]').attr('placeholder', des);
          $add.find('textarea').attr('placeholder', des).removeAttr('cols').css('width', '98%');
          $add.find('#fname,#fsub,#fcom,#fupfile').attr('id', '');
          $add.find('#femail').attr('id', 'quickreply-femail');
          $add.find('label[for="femail"]').attr('for', 'quickreply-femail');
          $add.find('#noimg').attr('id', 'quickreply-noimg');
          $add.find('label[for="noimg"]').attr('for', 'quickreply-noimg');
          $form.append($add);
        });

        $mainform.find('input:not(#postform_tbl input)').each(function () { $form.append($(this).clone(true)); });
        $form.find('input[name="pugid"]').remove();
        $form.append('<input type="hidden" name="pugid" class="pugid">');
        $form.find('.pugid').attr('value', localStorage.getItem('pugid'));
        $form.find('[name="com"]').remove();
        $form.append('<input type="hidden" name="com" value="EID OG SMAPS">');
        if ($('#quickreply').find('input[name="resto"]').length === 0) $form.append('<input type="hidden" name="resto">');

        var $recaptchaV3 = $('#g-recaptcha-response');
        if ($recaptchaV3.length > 0) {
          $form.find('input[name="g-recaptcha-response"]').remove();
          $form.append('<input type="hidden" name="g-recaptcha-response" data-sitekey="' + $recaptchaV3.attr('data-sitekey') + '" data-action="' + ($recaptchaV3.attr('data-action') || 'submit') + '">');
        }

        if ($('#postform_tbl').find('.g-recaptcha').length > 0) {
          useRecaptcha = true;
          var sitekey = $('#postform_tbl').find('.g-recaptcha').first().attr('data-sitekey');
          $form.append('<div id="quickreply-captcha" data-sitekey="' + sitekey + '"></div>');
          var checkObject = setInterval(function () {
            if (window.grecaptcha) {
              clearInterval(checkObject);
              recaptchaObject = grecaptcha.render('quickreply-captcha', { 'sitekey': sitekey });
            }
          }, 500);
        }

        if (!isMobile) $('#quickreply').draggable({ containment: 'body', handle: '.quickreply-head' });
        $('#quickreply .quickreply-close').off('click.closeqr').on('click.closeqr', function () { $('#quickreply').hide(); });

        $('#quickreply-form').off('submit.qr').on('submit.qr', function (e) {
          e.preventDefault();
          var form = this;
          var $token = $(form).find('input[name="g-recaptcha-response"]');

          function submitQuickReply() {
            var fd = new FormData(form);
            var url = $(form).attr('action');
            var mime = $(form).attr('enctype');
            var resto = parseInt($(form).find('input[name="resto"]').first().val(), 10);

            $.ajax({
              url: url,
              data: fd,
              type: 'POST',
              mimeType: mime,
              contentType: false,
              cache: false,
              processData: false,
              timeout: ajaxTimeout,
              success: function (data) {
                var bodyHtml = /<body.*?>([\s\S]*)<\/body>/.exec(data);
                bodyHtml = bodyHtml ? bodyHtml[1] : '';
                var $err = $('<div>' + bodyHtml + '</div>').find('#error');
                if ($err.length === 0) {
                  $('#quickreply').hide();
                  $('#quickreply textarea').val('');
                  var last = parseInt($(threadNode[resto]).find('.post').last().attr('data-no'), 10);
                  _expandThread(resto, last);
                } else {
                  var msg = $err.find('span').text();
                  alert('Error: ' + msg);
                }
                if (useRecaptcha) grecaptcha.reset(recaptchaObject);
              },
              error: function (xhr, text) {
                alert(text === 'timeout' ? 'Error: timeout' : '連線失敗');
                if (useRecaptcha) grecaptcha.reset(recaptchaObject);
              }
            });
          }

          if ($token.length > 0 && $token.attr('data-sitekey') && window.grecaptcha && grecaptcha.execute) {
            grecaptcha.ready(function () {
              grecaptcha.execute($token.attr('data-sitekey'), { action: $token.attr('data-action') || 'submit' }).then(function (token) {
                $token.val(token);
                submitQuickReply();
              }).catch(function () {
                alert('reCAPTCHA 驗證初始化失敗，請重新整理後再試。');
              });
            });
          } else {
            submitQuickReply();
          }
        });
      }
    }

    /* ------------------------------- YouTube 展開 ------------------------------ */
    function expandYoutubeLink(post) {
      var reg = /(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:shorts\/|watch\?v=|embed\/)|youtu\.be\/)([\w\-_]+)/i;
      $(post).find('.quote a').each(function () {
        var $a = $(this);
        if ($a.data('yt-processed')) return;

        var href = $a.attr('href') || '';
        var ar = reg.exec(href);
        if (Array.isArray(ar) && ar.length >= 2) {
          $a.data('yt-processed', true);

          var videoId = ar[1];
          var isShorts = href.indexOf('/shorts/') !== -1;
          var thumbFile = isShorts ? 'oardefault.jpg' : 'mqdefault.jpg';
          var thumbWidth = isShorts ? 150 : 320;
          var aspectRatio = isShorts ? '177.78%' : '56.25%';
          var $html = $('<span> [<span class="-expand-youtube text-button" data-v="' + videoId + '" data-type="' + (isShorts ? 'shorts' : 'standard') + '">展開</span>]</span>');
          $html.insertAfter($a);
          var $button = $html.find('.-expand-youtube');

          var $thumb = $('<div class="-youtube-thumb" style="clear:both; cursor:pointer;"><img src="https://i.ytimg.com/vi/' + videoId + '/' + thumbFile + '" alt="YouTube Thumbnail" style="width: ' + thumbWidth + 'px; height: auto;" loading="lazy"></div>');
          $thumb.insertAfter($html);

          function collapse() {
            $button.removeClass('-expanded').html('展開');
            $button.parent().next('.-youtube-container').remove();
            if ($button.parent().next('.-youtube-thumb').length === 0) {
              $thumb.insertAfter($button.parent());
            }
          }

          function expand() {
            $button.addClass('-expanded').html('收起');
            $button.parent().next('.-youtube-thumb').remove();
            if ($button.parent().next('.-youtube-container').length === 0) {
              var tmp = '<div class="-youtube-container" style="position: relative; padding-bottom: ' + aspectRatio + '; height: 0; overflow: hidden;"><iframe type="text/html" src="//youtube.com/embed/' + videoId + '" frameborder="0" allowfullscreen="allowfullscreen" style="position: absolute; top: 0; left: 0; width: 100%; height: 100%;"></iframe></div>';
              $(tmp).insertAfter($button.parent());
            }
          }

          $button.off('click.yt').on('click.yt', function () {
            if ($button.hasClass('-expanded')) {
              collapse();
            } else {
              expand();
            }
          });
          $thumb.off('click.yt').on('click.yt', expand);
        }
      });
    }

    /* ------------------------------- 快速回覆入口 ------------------------------ */
    function quickreplyInit(post) {
      var no = $(post).attr('data-no');
      var isMobile = $.isMobile();
      $(post).find('.post-head .qlink').off('click.qrentry').on('click.qrentry', function (e) {
        var clicke = e;
        var $quickreply = $('#quickreply');
        var op = $(this).closest('.thread').attr('data-no');
        if (op === undefined) op = $(this).closest('.post').attr('data-thread');
        if (isMobile) {
          $quickreply.css({ top: 0, left: 0, 'max-width': '95%', 'max-height': '80%' });
        } else {
          var elm = $quickreply.clone()[0];
          var body = $('body')[0];
          elm.style.top = '0'; elm.style.left = '0';
          body.appendChild(elm); $(elm).show();
          var realHeight = elm.clientHeight, realWidth = elm.clientWidth;
          body.removeChild(elm);
          var x = Math.max(0, Math.min(clicke.clientX + 10, $(window).innerWidth() - realWidth - 10));
          var y = Math.max(0, Math.min(clicke.clientY + 10, $(window).innerHeight() - realHeight - 10));
          $quickreply.css({ top: y, left: x });
        }
        if ($quickreply.is(':hidden')) {
          $quickreply.find('input[name="resto"]').val(op);
          $quickreply.find('.quickreply-title').html('Quick Reply &gt;&gt;' + op);
          $quickreply.show();
        }
        $('#quickreply textarea').insertAtCaret('>>' + no + '\n');
      });
    }

    /* ------------------------------- Thread 展開/收合 --------------------------- */
    function _expandThread(op, after) {
      if (after === void 0) after = -1;
      var pos = 0; var INF = 2000000000; var nos = [];
      var originalHtml = $(threadNode[op]).find('.-expand-thread').parent().clone();
      var ignore = $(threadNode[op]).find('.-expand-thread').parent();
      var expandingHtml = '<span class="-expand-thread text-button">[展開中]</span>';
      ignore.html(expandingHtml);
      expandingHtml = $.isMobile() ? '<span class="-expand-thread text-button -fixScroll">[展開中]</span>' : '<span class="-expand-thread text-button -fixScroll" style="margin-left: 1em;">[展開中]</span>';

      $(threadNode[op]).find('.post').each(function () { nos.push(parseInt($(this).attr('data-no'), 10)); });
      nos.push(INF);

      $.getJSON('pixmicat.php?mode=module&load=mod_ajax&action=thread&html=true&op=' + op, function (json) {
        json = json['posts'];
        var len = json.length;
        for (var i = 0; i < len; i++) if (json[i]['no'] > after) {
          while (nos[pos] < json[i]['no']) pos++;
          if (nos[pos] > json[i]['no']) {
            if (nos[pos] !== INF) $(postNode[nos[pos]]).before(json[i]['html']);
            else $(threadNode[op]).find('.post').last().after(json[i]['html']);
            postNode[json[i]['no']] = $('.post[data-no="' + json[i]['no'] + '"]')[0];
            onPostLoaded(json[i]['no']);
          }
        }
        onThreadUpdated(op);
        if (after === -1) {
          var ignore2 = $(threadNode[op]).find('.-expand-thread').parent();
          var collapseHtml = $.isMobile() ? '<span class="-collapse-thread text-button">[收合]</span>' : '<span class="-collapse-thread text-button -fixScroll" style="margin-left: 1em;">[收合]</span>';
          ignore2.html(collapseHtml);
          $(threadNode[op]).find('.post').last().after(collapseHtml);
          $(threadNode[op]).find('.-collapse-thread').off('click.collapse').on('click.collapse', function () { _collapseThread(op, $(this).hasClass('-fixScroll')); });
        }
      }).fail(function () {
        var ignore3 = $(threadNode[op]).find('.-expand-thread').parent();
        ignore3.html(originalHtml);
        ignore3.find('.-expand-thread').off('click.expand').on('click.expand', function () { _expandThread(op); });
      });
    }

    function _collapseThread(op, fixScroll) {
      if (fixScroll === void 0) fixScroll = false;
      var collapses = $(threadNode[op]).find('.-collapse-thread');
      var rect = collapses[1].getBoundingClientRect();
      var replies = $(threadNode[op]).find('.reply');
      var ignoreCount = replies.length - 5;
      for (var i = 0; i < ignoreCount; i++) {
        var no = $(replies[i]).attr('data-no');
        onPostRemoved(no);
        delete threadNode[no];
        replies[i].remove();
      }
      if (fixScroll) window.scrollTo(0, collapses[1].offsetTop - rect.top);
      collapses[1].remove();
      var ignore = $(collapses[0]).parent();
      ignore.html('有回應 ' + ignoreCount + ' 篇被省略。<span class="-expand-thread text-button">[展開]</span>');
      ignore.find('.-expand-thread').off('click.expand2').on('click.expand2', function () { _expandThread(op); });
      onThreadUpdated(op);
    }

    function expandButtonInit(post) {
      var no = $(post).attr('data-no');
      $(post).find('.warn_txt2').each(function () {
        var newhtml = $(this).html().replace(/要閱讀所有回應請按下回應連結。/, '<span class="-expand-thread text-button">[展開]</span>');
        $(this).html(newhtml);
      });
      $(post).find('.-expand-thread').off('click.expandbtn').on('click.expandbtn', function () { _expandThread(no); });
    }

    /* ------------------------------- 主事件掛載 ------------------------------- */
    function onPostLoaded(no) { for (var i = 0; i < onPostLoadedFn.length; i++) onPostLoadedFn[i](postNode[no]); }
    function onPostRemoved(no) { for (var i = 0; i < onPostRemovedFn.length; i++) onPostRemovedFn[i](postNode[no]); }
    function onThreadLoaded(op) { /* 保留：可放置封鎖文章等邏輯 */ }
    function onThreadUpdated(op) { for (var i = 0; i < onThreadUpdatedFn.length; i++) onThreadUpdatedFn[i](threadNode[op]); }

    // 註冊流程函式
    onPostLoadedFn.push(initPost);
    onPostLoadedFn.push(hideTooLong);
    onPostLoadedFn.push(expandImage); // ✨ 重構版本
    onPostLoadedFn.push(makeQuoteIndex);
    onPostLoadedFn.push(makeIDIndex);
    onPostLoadedFn.push(expandYoutubeLink);
    onPostLoadedFn.push(quickreplyInit);
    onPostLoadedFn.push(expandButtonInit);

    onPostRemovedFn.push(deleteQuoteIndex);
    onPostRemovedFn.push(deleteIDIndex);

    onThreadUpdatedFn.push(makeBackQuote);
    onThreadUpdatedFn.push(makeIDCount);

    // MAIN
    $(document).ready(function () {
      var st = new Date(); // 保留測速起點（如需可移除）

      styleChoose();
      quickreplyFormInit();
      pageChangeDialog();

      $('body').append('<div class="popup_area"></div>');
      popupView = new UI.PopupView($('body')[0]);

      $('.thread').each(function () {
        var op = parseInt($(this).attr('data-no'), 10);
        threadNode[op] = this;
        $(this).find('.post').each(function () {
          var no = parseInt($(this).attr('data-no'), 10);
          postNode[no] = this;
          onPostLoaded(no);
        });
        onThreadUpdated(op);
        onThreadLoaded(op);
      });
    });

    /* ------------------------------ 版面/樣式切換等 ---------------------------- */
    function pageChangeDialog() {
      function modifyURLParam(key, val, phpSelf) {
        var params = document.location.search;
        var suffix = key + '=' + val;
        var regex = new RegExp('([\?&])' + key + '[^&]*');
        if (!params) suffix = '?' + suffix;
        else if (params && params.match(regex) !== null) suffix = params.replace(regex, '$1' + suffix);
        else suffix = params + '&' + suffix;
        window.location.href = phpSelf + suffix;
      }
      $('.button-pagechange').off('click.pagechg').on('click.pagechg', function () {
        var maxPage = $(this).attr('data-maxpage');
        var jump = parseInt(prompt('Jump to page: (0-' + maxPage + ')', 0), 10);
        var staticUntil = parseInt($(this).attr('data-staticuntil'), 10);
        var phpSelf = $(this).attr('data-phpself');
        if (jump <= staticUntil) {
          var nextUrl = jump === 0 ? 'index.htm' : jump + '.htm';
          window.location.href = nextUrl;
        } else {
          modifyURLParam('page_num', jump, phpSelf);
        }
      });
    }

    function _setStyle(s) {
      $('.second-style').each(function () { $(this).attr('href', '/custom_css'); });
    }

    function styleChoose() {
      var set = '';
      try { set = $.cookie('theme'); } catch (e) { set = ''; }
      if (set && set !== '') $('#theme-selector').val(set);
      $('#theme-selector').off('change.themec').on('change.themec', function () {
        var theme = $(this).val();
        try { $.cookie('theme', theme, { path: '/', expires: 365 }); } catch (e) {}
        _setStyle(theme);
      });
    }

    // 對外暴露（供其他區塊呼叫）
    window._expandThread = _expandThread;
  })();

  /* -------------------------------------------------------------------------- */
  /*  討論串隱藏/顯示模組（TmodShowhide）                                        */
  /* -------------------------------------------------------------------------- */

  window.TmodShowhide = {
    hideList: [], // 隱藏討論串的列表
    isChange: false, // 是否有更動需要保存
    storedThreads: {}, // 被替換的討論串內容快取

    // 初始化：讀取 localStorage 並替換討論串為分隔線
    init: function () {
      try {
        var hideListStorage = localStorage.getItem('hideList');
        if (hideListStorage && hideListStorage !== '') this.hideList = JSON.parse(hideListStorage);
      } catch (e) {}

      if (location.href.indexOf('.php?res=') === -1) {
        jQuery('div.thread').each(function () {
          var threadElement = jQuery(this);
          var threadID = threadElement.attr('data-no');
          if (threadID) window.TmodShowhide.wrapThread(threadID, threadElement);
        });
        this.applyHideList();
        this.addToggleButtons();
      }
    },

    // 包裹討論串並設定 ID
    wrapThread: function (threadID, threadElement) {
      var wrapperDiv = jQuery('<div class="threadStructure" id="t' + threadID + '" />');
      threadElement.before(wrapperDiv);
      wrapperDiv.append(threadElement);
      wrapperDiv.append(threadElement.nextUntil('hr'));
    },

    // 依 hideList 替換內容
    applyHideList: function () {
      jQuery('div.threadStructure').each(function () {
        var threadID = this.id;
        var toggleButton = jQuery(this).prev('a.toggle-thread');
        if (window.TmodShowhide.hideList.indexOf(threadID) !== -1) {
          window.TmodShowhide.replaceWithSeparator(jQuery(this));
          if (toggleButton.length) toggleButton.text('[+]');
        } else {
          if (toggleButton.length) toggleButton.text('[-]');
        }
      });
    },

    // 將討論串替換為 <hr>
    replaceWithSeparator: function (threadElement) {
      var threadID = threadElement.attr('id');
      this.storedThreads[threadID] = threadElement.html();
      threadElement.html('<hr>');
    },

    // 恢復分隔線為討論串
    restoreThread: function (threadElement) {
      var threadID = threadElement.attr('id');
      if (this.storedThreads[threadID]) threadElement.html(this.storedThreads[threadID]);
    },

    // 為每個討論串添加隱藏/顯示按鈕
    addToggleButtons: function () {
      jQuery('div.threadStructure').each(function () {
        var threadID = this.id;
        var buttonText = window.TmodShowhide.hideList.indexOf(threadID) !== -1 ? '[+]' : '[-]';
        var toggleButton = jQuery('<a href="javascript:void(0);" class="toggle-thread" title="Hide/Show this thread">' + buttonText + '</a>');
        toggleButton.css({ display: 'inline-block', padding: '10px 20px', 'font-size': '18px', 'text-align': 'center' });
        toggleButton.on('click', function () { window.TmodShowhide.switchThread(threadID, toggleButton); });
        jQuery(this).before(toggleButton).before('<br />');
      });
    },

    // 切換顯示狀態
    switchThread: function (threadID, toggleButton) {
      var index = this.hideList.indexOf(threadID);
      this.isChange = true;
      var threadElement = jQuery('div.threadStructure#' + threadID);
      if (index !== -1) {
        this.hideList.splice(index, 1);
        this.restoreThread(threadElement);
        toggleButton.text('[-]');
      } else {
        this.hideList.push(threadID);
        this.replaceWithSeparator(threadElement);
        toggleButton.text('[+]');
      }
      try { localStorage.setItem('hideList', JSON.stringify(this.hideList)); } catch (e) {}
    },

    // 頁面卸載前保存
    unload: function () {
      if (this.isChange) {
        try { localStorage.setItem('hideList', JSON.stringify(this.hideList)); } catch (e) {}
      }
    }
  };

  $(document).ready(function () { window.TmodShowhide.init(); });
  $(window).on('beforeunload', function () { window.TmodShowhide.unload(); });

})(window, document, jQuery);
