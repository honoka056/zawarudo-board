<?php
define("ROOTPATH", dirname(__FILE__).DIRECTORY_SEPARATOR); // 主程式根目錄
define("STORAGE_PATH", ROOTPATH);

define("CONNECTION_STRING", 'sqlite3:///var/yonkoma/data/00/data.db3/imglog/'); // PIO 連線字串 (PDO SQLite)
define("ADMIN_HASH", '$6$rtgfe5tea$myxOnKsIJAolCjYLtQL15NBlQp8uRh4r9Tyo7dlABEYlIZ3EomBY6xIbRxo1ijoQtqNezbzjQGKy6/TY7hsYi1');

define("TITLE", '綜合'); // 網頁標題
define("HOME", 'https://2cha.org'); // 回首頁的連結
define("TOP_LINKS", ''); // 頁面右上方的額外連結，請直接以[<a href="網址" rel="_blank">名稱</a>]格式鍵入，如果不需要開新視窗可刪除rel一段
define("MAX_RES", 500); // 回應筆數超過多少則不自動推文 (關閉：0)
define("MAX_AGE_TIME", 0); // 討論串可接受推文的時間範圍 (單位：小時，討論串存在超過此時間則回應皆不再自動推文 關閉：0)

$LIMIT_SENSOR = array('ByPostCountCondition'=>18000); // 文章自動刪除機制設定
/*---- Part 1：程式基本設定 ----*/
// 伺服器常態設定
define("DEBUG", false); // 是否產生詳細 DEBUG 訊息
define("TIME_ZONE", '+8'); // 時區設定 (GMT時區，參照 http://wwp.greenwichmeantime.com/ )
define("PIXMICAT_LANGUAGE", 'zh_TW'); // 語系語定
define("HTTP_UPLOAD_DIFF", 50); // HTTP上傳所有位元組與實際位元組之允許誤差值
ini_set("memory_limit", '512M'); // PHP運行的最大記憶體使用量 (php內定128M/無限:-1)

// FileIO設定
//define("FILEIO_BACKEND", 'normal'); // FileIO後端指定
//define("FILEIO_PARAMETER", ''); // FileIO參數 (本機端儲存)
define("FILEIO_BACKEND", 'ftp'); // FileIO後端指定
define("FILEIO_INDEXLOG", 'fileioindex.dat'); // FileIO索引記錄檔 (儲存在本機端)
define(
    "FILEIO_PARAMETER",
    serialize([
        '100.64.141.13',                    // [0] FTP Server（Tailscale IP）
        21,                                 // [1] FTP Port
        'ftpimg',                           // [2] FTP 帳號
        'lokj9p5h',                         // [3] FTP 密碼
        'PASV',                             // [4] 被動模式
        '/00/src',      // [5] FTP 工作目錄（只放大圖）
        'https://image.2cha.org/00/src/',   // [6] 大圖 URL
        false                               // [7] 縮圖不上傳遠端
    ])
);



//define("FILEIO_PARAMETER", serialize(array('ftp.example.com', 21, 'demo', 'demo', 'PASV', '/pwd/', 'http://www.example.com/~demo/pwd/', true))); // FileIO參數 (FTP)
//define("FILEIO_PARAMETER", serialize(array('00000000000000000000000000000000'))); // FileIO參數 (ImageShack)
//define("FILEIO_PARAMETER", serialize(array('http://www.example.com/~demo/satellite.cgi', true, '12345678', 'http://www.example.com/~demo/src/', true))); // FileIO參數 (Satellite)

/*---- Part 2：板面各項細部功能設定 ----*/
define("IMG_DIR", 'src/'); // 圖片存放目錄
define("THUMB_DIR", 'thumb/'); // 預覽圖存放目錄
define("PHP_SELF2", 'index.htm'); // 入口檔名
define("PHP_EXT", '.htm'); // 第一頁以後生成檔案之副檔名
//define("ADMIN_PASS", 'ozwelle4'); // 管理員密碼
define("IDSEED", '121FZaHjdSrx4IaiFQqTYkDjzS2bJokzAODeGLC.Uj.dc79yldbU29k1amHPd'); // 生成ID之隨機種子

// 管理員キャップ(Cap)設定 (啟用條件：開啟使用；名稱輸入識別名稱，E-mail輸入#啟動密碼)
define("CAP_ENABLE", 0); // 是否使用管理員キャップ (使用：1 不使用：0)
define("CAP_NAME", 'futaba'); // 管理員キャップ識別名稱
define("CAP_PASS", 'futaba'); // 管理員キャップ啟動密碼 (在E-mail一欄輸入#啟動密碼)
define("CAP_SUFFIX", ' ★'); // 管理員キャップ後綴字元 (請務必有★以便程式防止偽造，或可自行修改程式的防偽造部份)
define("CAP_ISHTML", 1); // 管理員キャップ啟動後內文是否接受HTML標籤 (是：1 否：0)

// 功能切換
define("USE_FLOATFORM", 0); // 新增文章表單使用自動隱藏 (是：1 否：0)
define("USE_SEARCH", 1); // 開放搜尋功能 (是：1 否：0)
define("USE_UPSERIES", 0); // 是否啟用連貼機能 [開主題後自動指向到主題下以方便連貼] (是：1 否：0)
define("RESIMG", 1); // 回應附加圖檔機能 (開啟：1 關閉：0)
define("AUTO_LINK", 1); // 討論串文字內的URL是否自動作成超連結 (是：1 否：0)
define("KILL_INCOMPLETE_UPLOAD", 1); // 自動刪除上傳不完整附加圖檔 (是：1 否：0)
define("ALLOW_NONAME", 1); // 是否接受匿名發送 (強制砍名：2 是：1 否：0)
define("DISP_ID", 1); // 顯示ID (強制顯示：2 選擇性顯示：1 永遠不顯示：0)
define("CLEAR_SAGE", 0); // 使用不推文模式時清除E-mail中的「sage」關鍵字 (是：1 否：0)
define("USE_QUOTESYSTEM", 1); // 是否打開引用瀏覽系統 [自動轉換>>No.xxx文字成連結並導引] (是：1 否：0)
define("SHOW_IMGWH", 1); // 是否顯示附加圖檔之原檔長寬尺寸 (是：1 否：0)
define("USE_CATEGORY", 0); // 是否開啟使用類別標籤分類功能 (是：1 否：0)
define("USE_RE_CACHE", 1); // 是否使用回應頁面顯示快取功能 (是：1 否：0)
define("USE_XHTML", 1); // 是否回傳 XHTML 檔頭讓瀏覽器以更嚴格的方式解析 [僅限瀏覽器支援者] (是：1 否：0)
define("TRUST_HTTP_X_FORWARDED_FOR", 0); // 是否利用HTTP_X_FORWARDED_FOR抓取Proxy後的真實IP。注意檔頭可能被偽造，若無特別需要請勿開啟 (是：1 否：0)
$PROXYHEADERlist=array(
    'HTTP_X_FORWARDED_FOR'
);

// 模組載入
$ModuleList = array();
$ModuleList[] = 'mod_adminenhance';
$ModuleList[] = 'mod_ajax';
$ModuleList[] = 'mod_threadlist';
$ModuleList[] = 'mod_ascii_art';
$ModuleList[] = 'mod_siokara';
$ModuleList[] = 'mod_markdown_simplified';
//$ModuleList[] = 'mod_recaptcha_v3';
//$ModuleList[] = 'mod_threadstop';
$ModuleList[] = 'mod_catalog';

// 封鎖設定
define("BAN_CHECK", 0); // 綜合性封鎖檢查功能 (關閉：0, 開啟：1)
$BANPATTERN = array(); // IP/Hostname封鎖黑名單
$DNSBLservers = array(
    3,  // 更新為新列表的數量
    'sbl-xbl.spamhaus.org',    // Spamhaus
    'bl.spamcop.net',          // Spamcop
    'dnsbl.dronebl.org',       // DroneBL，用於檢測代理和惡意IP
    'b.barracudacentral.org'   // Barracuda，專注垃圾郵件來源
);$DNSBLWHlist = array(); // DNSBL白名單 (請輸入IP位置)
$BAD_STRING = array("dummy_string","dummy_string2"); // 限制出現之文字
$BAD_FILEMD5 = array("dummy","dummy2"); // 限制上傳附加圖檔之MD5檢查碼

// 附加圖檔限制
define("MAX_KB", 102400); // 附加圖檔上傳容量限制KB (php內定為最高2MB)
define("STORAGE_LIMIT", 0); // 附加圖檔總容量限制功能 (啟動：1 關閉：0)
define("STORAGE_MAX", 50000000); // 附加圖檔總容量限制上限大小 (單位：KB)
define("USE_VIDEO", 1);
define("ALLOW_VIDEO_AUDIO", 1);
define("ALLOW_UPLOAD_EXT", 'GIF|JPG|JPEG|PNG|WEBP|MP4|WEBM'); // 接受之附加圖檔副檔名 (送出前表單檢查用，用 | 分隔)

// 連續投稿時間限制
define("RENZOKU2", 5); // 連續貼圖間隔秒數

// 預覽圖片相關限制
define("USE_THUMB", 'imagemagick'); // 使用預覽圖機能 (使用：1 不使用：0) [gd, imagemagick, imagick, magickwand, repng2jpeg]
define("MAX_W", 250); // 討論串本文預覽圖片寬度 (超過則自動縮小)
define("MAX_H", 250); // 討論串本文預覽圖片高度
define("MAX_RW", 125); // 討論串回應預覽圖片寬度 (超過則自動縮小)
define("MAX_RH", 125); // 討論串回應預覽圖片高度
$THUMB_SETTING = array( // 預覽圖生成設定
    'Format' => 'jpg',
    'Quality' => 75
);

// 外觀設定
$ADDITION_INFO = "
<li>本版為限制級，允許一般的R18或二次元的R18G內容，禁止三次元血腥獵奇</li>
<li>禁止可能誤判為未成年身體特徵的現實裸體影像（例如完全無毛、骨架細小、比例幼化），包含擬真AI圖</li>
<li>為了對所有平台用戶友善請盡量上傳mp4影片</li>	
<li>第一頁最多一串政治文</li>	
<li><a href='https://discord.gg/5yDyfG8Eht' target='_blank'>有管理問題或建議歡迎來到管理群組</a></li>
<li>Beta中</li>"; // 可在表單下顯示額外文字
define("TEMPLATE_FILE", 'inc_pixmicat.tpl');
//define("TEMPLATE_FILE", '/home/ubuntu/common/inc_pixmicat.tpl'); // 樣板位置
define("PAGE_DEF", 15); // 一頁顯示幾篇討論串
define("ADMIN_PAGE_DEF", 500); // 管理模式下，一頁顯示幾筆資料
define("RE_DEF", 5); // 一篇討論串最多顯示之回應筆數 (超過則自動隱藏，全部隱藏：0)
define("RE_PAGE_DEF", 0); // 回應模式一頁顯示幾筆回應內容 (分頁用，全部顯示：0)
define("COMM_MAX", 10000); // 內文接受Bytes數 (注意：中文字為2Bytes)
define("INPUT_MAX", 100);
define("BR_CHECK", 0); // 文字換行行數上限 (不限：0)
define("STATIC_HTML_UNTIL", 10); // 更新文章時自動生成的靜態網頁至第幾頁止 (全部生成：-1 僅入口頁：0)
define("DEFAULT_NOTITLE", '無題'); // 預設文章標題
define("DEFAULT_NONAME", '無名'); // 預設文章名稱
define("DEFAULT_NOCOMMENT", '無本文'); // 預設文章內文

/*---- Part 3：Anti-SPAM 防止垃圾訊息機器人發文 ----*/
/* 欄位陷阱 (Field Trap)
介紹：
機器人會針對常見的欄位名稱送出垃圾資料，將這些常見的欄位製成陷阱，
另設名稱怪異的欄位為正確欄位，以避免直接的攻擊。
防止機器人學習的可能，請隔一段時間修改底下欄位值，建議英數大小寫隨機6～10個 (避免特殊符號、第一位不能為數字)。
*/
define("FT_NAME", 'bvUFbdrIC'); // 名稱欄位
define("FT_EMAIL", 'ObHGyhdTR'); // E-mail欄位
define("FT_SUBJECT", 'SJBgiFbhj'); // 標題欄位
define("FT_COMMENT", 'pOBvrtyJK'); // 內文欄位
