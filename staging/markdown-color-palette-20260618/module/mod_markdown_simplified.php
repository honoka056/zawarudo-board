<?php
/**
 * mod_markdown_simplified
 *
 * 讓留言支援簡易 Markdown 語法與固定色碼：
 *   ~~刪除線~~, ==反白==, **粗體**, _斜體_
 *   [small]小字[/small], [large]大字[/large]
 *   [c1]顏色[/c1] ... [c12]顏色[/c12]
 *
 * 支援硬轉換（發文時轉為 HTML 存入資料庫）或軟轉換（顯示時即時解析）。
 */
class mod_markdown_simplified extends ModuleHelper {
    const VERSION = '1.6.0-palette';
    private $HARD_TRANSLATE = false;
    private $COLOR_ALIASES = array(
        'red' => 'c1',
        'blue' => 'c2',
        'green' => 'c3',
        'gray' => 'c8',
        'white' => 'c9',
        'brown' => 'c10',
        'black' => 'c11',
    );

    public function __construct($PMS) {
        parent::__construct($PMS);
    }

    public function getModuleName() {
        return 'mod_markdown_simplified : basic Markdown enhancer';
    }

    public function getModuleVersionInfo() {
        return self::VERSION;
    }

    public function autoHookHead(&$dat) {
        $dat .= '<link rel="stylesheet" href="module/css/markdown-simplified.css?v='.self::VERSION.'">' . "\n";
    }

    public function autoHookPostInfo(&$postinfo) {
        $postinfo .= '<li>簡易 Markdown：<code>~~刪除~~</code> <code>==反白==</code> <code>**粗體**</code> <code>_斜體_</code> <code>[small]</code>/<code>[large]</code> <span class="markdown-help-tip" tabindex="0">色碼<span class="markdown-help-popup"><span class="markdown-help-title">柔和色碼，適合現代介面文字</span><code>[c1]寶藍[/c1]</code><span>#1E3A8A</span><code>[c2]湖翠[/c2]</code><span>#0D9488</span><code>[c3]暖橘[/c3]</code><span>#F97316</span><code>[c4]藤紫[/c4]</code><span>#8B5CF6</span><code>[c5]玫紅[/c5]</code><span>#E11D48</span><code>[c6]靛青[/c6]</code><span>#4F46E5</span><code>[c7]琥珀[/c7]</code><span>#D97706</span><code>[c8]柔灰[/c8]</code><span>#64748B</span><code>[c9]雪白[/c9]</code><span>#F8FAFC</span><code>[c10]茶褐[/c10]</code><span>#92400E</span><code>[c11]墨黑[/c11]</code><span>#111827</span><code>[c12]松綠[/c12]</code><span>#166534</span></span></span></li>' . "\n";
    }

    public function autoHookRegistBeforeCommit(&$name, &$email, &$sub, &$com, &$category, &$age, $dest, $isReply, $imgWH, &$status) {
        if (!$this->HARD_TRANSLATE) return;

        // 先轉 Markdown
        $com = $this->parseMarkdown($com);

        // 再 HTML escape
        $com = htmlspecialchars($com, ENT_QUOTES | ENT_HTML5, 'UTF-8');

        // 最後只保留安全標籤
        $allowed_tags = '<del><mark><strong><em><span>';
        $com = strip_tags($com, $allowed_tags);
    }

    public function autoHookThreadPost(&$arrLabels, $post, $isReply) {
        if ($this->HARD_TRANSLATE) return;

        $arrLabels['{$COM}'] = $this->parseMarkdown($arrLabels['{$COM}']);
    }

    public function autoHookThreadReply(&$arrLabels, $post, $isReply) {
        $this->autoHookThreadPost($arrLabels, $post, $isReply);
    }

    private function parseMarkdown($text) {
        // $text is already rendered HTML here. Parse only plain-text fragments so
        // underscores in URLs, attributes, and generated links are left intact.
        $parts = preg_split('/(<a\\b[^>]*>.*?<\\/a>|<[^>]+>)/isu', $text, -1, PREG_SPLIT_DELIM_CAPTURE);
        if ($parts === false) {
            return $text;
        }

        foreach ($parts as &$part) {
            if ($part === '' || preg_match('/^<a\\b[^>]*>.*?<\\/a>$/isu', $part) || preg_match('/^<[^>]+>$/su', $part)) {
                continue;
            }
            $part = $this->parseMarkdownText($part);
        }
        unset($part);

        return implode('', $parts);
    }

    private function parseMarkdownText($text) {
        $text = preg_replace('/\\*\\*([^\\s*](?:[^\\r\\n*]*?[^\\s*])?)\\*\\*/u', '<strong class="markdown-simplified">$1</strong>', $text);
        $text = preg_replace('/~~([^\\s~](?:[^\\r\\n~]*?[^\\s~])?)~~/u', '<del class="markdown-simplified">$1</del>', $text);
        $text = preg_replace('/==([^\\s=](?:[^\\r\\n=]*?[^\\s=])?)==/u', '<mark class="markdown-simplified" tabindex="0">$1</mark>', $text);
        $text = preg_replace('/(^|[^\\pL\\pN])_([^\\s_](?:[^\\r\\n_]*?[^\\s_])?)_($|[^\\pL\\pN])/u', '$1<em class="markdown-simplified">$2</em>$3', $text);
        $text = $this->parseBracketEffects($text);
        return $text;
    }

    private function parseBracketEffects($text) {
        $text = preg_replace_callback('/\\[(small|large)\\]([^\\s\\[\\]\\r\\n](?:[^\\[\\]\\r\\n]*?[^\\s\\[\\]\\r\\n])?)\\[\\/\\1\\]/u', array($this, 'replaceSizeTag'), $text);
        $text = preg_replace_callback('/\\[((?:c(?:1[0-2]|[1-9]))|red|blue|green|gray|white|brown|black)\\]([^\\s\\[\\]\\r\\n](?:[^\\[\\]\\r\\n]*?[^\\s\\[\\]\\r\\n])?)\\[\\/\\1\\]/u', array($this, 'replaceColorTag'), $text);
        return $text;
    }

    private function replaceSizeTag($matches) {
        return '<span class="markdown-simplified markdown-size-'.$matches[1].'">'.$matches[2].'</span>';
    }

    private function replaceColorTag($matches) {
        $color = strtolower($matches[1]);
        if (isset($this->COLOR_ALIASES[$color])) {
            $color = $this->COLOR_ALIASES[$color];
        }
        return '<span class="markdown-simplified markdown-color-'.$color.'">'.$matches[2].'</span>';
    }
}
?>
