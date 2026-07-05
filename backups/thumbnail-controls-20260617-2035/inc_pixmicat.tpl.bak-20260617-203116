<!--&THEMENAME-->futaba Theme<!--/&THEMENAME-->
<!--&THEMEVER-->v20140603<!--/&THEMEVER-->
<!--&THEMEAUTHOR-->Pixmicat! Development Team<!--/&THEMEAUTHOR-->
<!--&HEADER--><!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>{$TITLE}</title>
<link id="first-style" rel="stylesheet" type="text/css" href="/common/css/mainstyle.css?t=151" />
<link class="second-style" rel="stylesheet" href="/custom_css" />
<link rel="stylesheet" href="css/thumbnail-hide-mode.css?t=thumbnail-hide-20260617" />
<style type="text/css">
@media only screen and (max-device-width: 480px) {
	#web-ad { display: none;}
}
@media only screen and (min-device-width: 480px) {
	#mobile-ad { display: none;}
}
</style>
<!--/&HEADER-->
<!--&JSHEADER-->
<script type="text/javascript">
// <![CDATA[
var msgs=['{$JS_REGIST_WITHOUTCOMMENT}','{$JS_REGIST_UPLOAD_NOTSUPPORT}','{$JS_CONVERT_SAKURA}'];
var ext="{$ALLOW_UPLOAD_EXT}".toUpperCase().split("|");
// ]]>
</script>
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.1.1/jquery.min.js"></script>
<script src="https://ajax.googleapis.com/ajax/libs/jqueryui/1.12.1/jquery-ui.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-cookie/1.4.1/jquery.cookie.min.js"></script>
<script type="text/javascript" src="js/script_optimized_with_zh_comments.js?t=id-colors-20260617124839"></script>
<script type="text/javascript" src="js/thumbnail-hide-mode.js?t=thumbnail-hide-20260617"></script>

<script type="text/javascript">
jQuery(function($){
        $('div.thread, div.post').find('span[id^=neta] > a').bind('click', function(){
                $(this).parent().parent().find('*[id^=neta]')
                        .filter('span').hide().end()
                        .filter('div').slideDown(0);
                return false;
        });
});
// 新增的 JavaScript 部分
document.addEventListener('DOMContentLoaded', function() {
    document.getElementById('scrollToBottom').addEventListener('click', function() {
        window.scrollTo({
            top: document.body.scrollHeight,
            behavior: 'smooth'
        });
    });
});
</script>

</script>

<!--/&JSHEADER-->

<!--&TOPLINKS-->
<div id="toplink">
    {$HOME} {$SEARCH} {$HOOKLINKS} {$TOP_LINKS} {$ADMIN} {$REFRESH}

    <button id="scrollToBottom" style="
        margin-left: 10px;
        padding: 5px 10px; /* 內邊距 */
        border: 1px solid #333; /* 邊框顏色接近文字顏色 */
        border-radius: 3px; /* 圓角邊框 */
        background-color: #f8f9fa; /* 背景顏色淺灰色，以確保文字清晰可見 */
        color: #333; /* 文字顏色黑色 */
        text-decoration: none; /* 去掉下劃線 */
        font-size: 14px; /* 字體大小 */
        cursor: pointer; /* 鼠標懸停時的樣式 */
        display: inline-block; /* 使按鈕與其他連結顯示在一行 */
        transition: background-color 0.3s, color 0.3s; /* 平滑過渡效果 */
        outline: none; /* 去掉按鈕焦點邊框 */
    ">
        移至頁底
    </button>

    <select id="theme-selector">
        <option value="">預設</option>
        <option value="dark.css">夜間</option>
        <option value="2cat.css">淺藍</option>
    </select>

<!-- 新增的選單 -->
<select id="board-selector" onchange="window.location.href=this.value;" style="
    padding: 2px 5px; /* 減小內邊距 */
    border: 1px solid #999; /* 較淺的邊框顏色 */
    border-radius: 2px; /* 較小的圓角邊框 */
    background-color: #f0f0f0; /* 背景顏色與4chan一致 */
    color: #000; /* 文字顏色黑色 */
    font-size: 12px; /* 減小字體大小 */
    cursor: pointer; /* 鼠標懸停時的樣式 */
    display: inline-block; /* 使按鈕與其他連結顯示在一行 */
    outline: none; /* 去掉按鈕焦點邊框 */
    vertical-align: middle; /* 垂直對齊 */
    margin-right: 10px; /* 與其他元素保持間距 */
    float: left; /* 將選單浮動到左邊 */
">
    <option value="//2cha.org/00/">/00/ - 綜合</option>
    <option value="//2cha.org/02/">/02/ - 遊戲</option>
    <option value="//2cha.org/64/">/64/ - 掛圖</option>
</select>


<script type="text/javascript">
document.addEventListener('DOMContentLoaded', function() {
    var selector = document.getElementById('board-selector');
    
    // 去掉 currentPath 中的文件名部分，僅保留目錄路徑
    var currentPath = window.location.pathname.replace(/\/[^\/]*$/, "/");

    for (var i = 0; i < selector.options.length; i++) {
        var optionValue = new URL(selector.options[i].value, window.location.origin).pathname;

        if (optionValue === currentPath) {
            selector.selectedIndex = i;
            break;
        }
    }
});
</script>

</div>
<!--/&TOPLINKS-->

<!--&BODYHEAD-->
<body>

<div id="header" style="text-align: center;">
    <!--&TOPLINKS/-->
    <br />
    <h1>{$TITLE}</h1>



    <hr class="top" />
</div>
<!--/&BODYHEAD-->

<!--&POSTFORM-->
<form action="{$SELF}" method="post" enctype="multipart/form-data" id="postform_main">
<div id="postform">
<!--&IF($FORMTOP,'{$FORMTOP}','')-->

<input type="hidden" name="mode" value="{$MODE}" />
<input type="hidden" name="MAX_FILE_SIZE" value="{$MAX_FILE_SIZE}" />
<input type="hidden" name="upfile_path" value="" />
<!--&IF($RESTO,'{$RESTO}','')-->
<div style="text-align: center;">
<table id="postform_tbl" style="padding: 10px;border-spacing; 10px; margin: 0px auto; text-align: left;">
<tr><td class="Form_bg"><b>{$FORM_NAME_TEXT}</b></td><td>{$FORM_NAME_FIELD} {$FORM_SUBMIT}</td></tr>
<!--&IF($MAIN_PAGE,'<tr><td class="Form_bg"><b>{$FORM_TOPIC_TEXT}</b></td><td>{$FORM_TOPIC_FIELD}</td></tr>','')-->
<tr><td class="Form_bg"><b>{$FORM_COMMENT_TEXT}</b></td><td>{$FORM_COMMENT_FIELD}</td></tr>
<!--&IF($FORM_ATTECHMENT_FIELD,'<tr><td class="Form_bg"><b>{$FORM_ATTECHMENT_TEXT}</b></td><td>{$FORM_ATTECHMENT_FIELD}[{$FORM_NOATTECHMENT_FIELD}<label for="noimg">{$FORM_NOATTECHMENT_TEXT}</label>]','')-->
<!--&IF($FORM_CONTPOST_FIELD,'[{$FORM_CONTPOST_FIELD}<label for="up_series">{$FORM_CONTPOST_TEXT}</label>]','')-->
 [{$FORM_EMAIL_FIELD}<label for="femail">SAGE</label>]
<!--&IF($FORM_ATTECHMENT_FIELD,'</td></tr>','')-->
<!--&IF($FORM_CATEGORY_FIELD,'<tr><td class="Form_bg"><b>{$FORM_CATEGORY_TEXT}</b></td><td>{$FORM_CATEGORY_FIELD}<small>{$FORM_CATEGORY_NOTICE}</small></td></tr>','')-->
<!--&IF($NONE,'<tr><td class="Form_bg"><b>{$FORM_DELETE_PASSWORD_TEXT}</b></td><td>{$FORM_DELETE_PASSWORD_FIELD}<small>{$FORM_DELETE_PASSWORD_NOTICE}</small></td></tr>','')-->
{$FORM_EXTRA_COLUMN}
<tr><td colspan="2">
<div id="postinfo">
<ul>{$FORM_NOTICE}
<!--&IF($FORM_NOTICE_STORAGE_LIMIT,'{$FORM_NOTICE_STORAGE_LIMIT}','')-->
{$HOOKPOSTINFO}
{$ADDITION_INFO}
</ul>
</div>
</td></tr>
</table>
</div>
<center>

<hr />
</div>
</form>
<!--&IF($FORMBOTTOM,'{$FORMBOTTOM}','')-->
<!--/&POSTFORM-->


<!--&FOOTER-->
<div id="footer">
    {$FOOTER}
    <center>
        <div id="web-ad" style="float; padding-top:5px; padding-bottom:5px;">
            All trademarks and copyrights on this page are owned by their respective owners.<br>
            Images uploaded are the responsibility of the Poster. Comments are owned by the Poster.
        </div>
        <button id="back-to-top" style="margin-top: 20px; padding: 10px 20px; font-size: 16px;">回到頂端</button>
    </center>
</div>
<script type="text/javascript">
document.getElementById("back-to-top").addEventListener("click", function() {
    window.scrollTo({ top: 0, behavior: 'smooth' });
});
</script>
<script type="text/javascript" src="js/flags.js?t=1126"></script>
</body>
</html>
<!--/&FOOTER-->

<!--&ERROR-->
<div id="error">
<div style="text-align: center; font-size: 1.5em; font-weight: bold;">
<span style="color: red;">{$MESG}</span><p />
<a href="{$SELF2}">{$RETURN_TEXT}</a>　<a href="javascript:history.back();">{$BACK_TEXT}</a>
</div>
<hr />
</div>
<!--/&ERROR-->


<!--&THREAD-->
<div class="post threadpost" data-no="{$NO}" id="r{$NO}">
<!--&IF($IMG_BAR,'<div class="file-text">{$IMG_BAR}</div>','')-->
{$IMG_SRC}
<div class="post-head"><input type="checkbox" name="{$NO}" value="delete" /><span class="title">{$SUB}</span><span class="name">{$NAME}</span><span class="now">{$NOW}</span><span class="qlink" data-no="{$NO}">{$QUOTEBTN}</span><span class="rlink">{$REPLYBTN}</span></div>
<div class="quote">{$COM}</div>
<!--&IF($CATEGORY,'<div class="category">{$CATEGORY_TEXT}{$CATEGORY}</div>','')-->
{$WARN_OLD}{$WARN_BEKILL}{$WARN_ENDREPLY}{$WARN_HIDEPOST}</div>
<!--/&THREAD-->

<!--&REPLY-->
<div class="post reply" data-no="{$NO}" id="r{$NO}">
<div class="post-head"><input type="checkbox" name="{$NO}" value="delete" /><span class="name">{$NAME}</span><span class="now">{$NOW}</span><span class="qlink" data-no="{$NO}">{$QUOTEBTN}</span></div>
<!--&IF($IMG_BAR,'<div class="file-text">{$IMG_BAR}</div>','')-->
{$IMG_SRC}
<div class="quote">{$COM}</div>
<!--&IF($CATEGORY,'<div class="category">{$CATEGORY_TEXT}{$CATEGORY}</div>','')-->
{$WARN_BEKILL}</div>
<!--/&REPLY-->

<!--&SEARCHRESULT-->
<div class="threadpost">
<span class="title">{$SUB}</span>
{$NAME_TEXT}<span class="name">{$NAME}</span> [{$NOW}] No.{$NO}
<div class="quote">{$COM}</div>
<!--&IF($CATEGORY,'<div class="category">{$CATEGORY_TEXT}{$CATEGORY}</div>','')-->
</div>
<!--&REALSEPARATE/-->
<!--/&SEARCHRESULT-->

<!--&THREADSEPARATE-->
<hr />
<!--/&THREADSEPARATE-->

<!--&REALSEPARATE-->
<hr />
<!--/&REALSEPARATE-->

<!--&DELFORM-->

</div>
<div id="del">
<table style="float: right;">
<tr><td style="text-align:center;white-space: nowrap;">
{$DEL_HEAD_TEXT}[{$DEL_IMG_ONLY_FIELD}<label for="onlyimgdel">{$DEL_IMG_ONLY_TEXT}</label>]<br />
{$DEL_PASS_TEXT}{$DEL_PASS_FIELD}{$DEL_SUBMIT_BTN}
</td></tr>
</table>
</div>
<!--/&DELFORM-->

<!--&MAIN-->
<div id="contents">
{$THREADFRONT}
<form action="{$SELF}" method="post">
<div id="threads" class="autopagerize_page_element">
{$THREADS}
</div>
{$THREADREAR}
<!--&DELFORM/-->
</form>
{$PAGENAV}
</div>
<!--/&MAIN-->
