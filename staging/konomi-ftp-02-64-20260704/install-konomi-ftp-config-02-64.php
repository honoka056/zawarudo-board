<?php
declare(strict_types=1);

$execute = in_array('--execute', $argv, true);
$root = '/var/www/konomi';
$boards = ['02', '64'];

chdir($root . '/00');
require 'config.php';
$baseParams = unserialize(FILEIO_PARAMETER);

if (!is_array($baseParams) || count($baseParams) < 8 || FILEIO_BACKEND !== 'ftp') {
    fwrite(STDERR, "source /00 FTP config is not usable\n");
    exit(2);
}

function replace_define_backend(string $config): string {
    $new = 'define("FILEIO_BACKEND", \'ftp\'); // FileIO後端指定';
    $count = 0;
    $config = preg_replace('/define\("FILEIO_BACKEND",\s*\'[^\']+\'\);\s*\/\/[^\n]*/', $new, $config, 1, $count);
    if ($count !== 1) {
        throw new RuntimeException('failed to replace FILEIO_BACKEND');
    }
    return $config;
}

function replace_define_parameter(string $config, array $params): string {
    $export = var_export($params, true);
    $new = "define(\"FILEIO_PARAMETER\", serialize({$export})); // FileIO參數 (FTP over Tailscale)";

    $count = 0;
    $config = preg_replace('/define\("FILEIO_PARAMETER",\s*\'\'\);\s*\/\/[^\n]*/', $new, $config, 1, $count);
    if ($count !== 1) {
        throw new RuntimeException('failed to replace FILEIO_PARAMETER');
    }
    return $config;
}

$ts = gmdate('Ymd\THis\Z');

foreach ($boards as $board) {
    $path = "{$root}/{$board}/config.php";
    $backup = "{$path}.bak-konomi-ftp-{$ts}";
    $config = file_get_contents($path);
    if ($config === false) {
        throw new RuntimeException("failed to read {$path}");
    }

    $params = $baseParams;
    $params[5] = "/{$board}/src";
    $params[6] = "https://image.2cha.org/{$board}/src/";
    $params[7] = false;

    $updated = replace_define_backend($config);
    $updated = replace_define_parameter($updated, $params);

    echo "board={$board}\n";
    echo "config={$path}\n";
    echo "backup={$backup}\n";
    echo "remote_dir={$params[5]}\n";
    echo "public_base={$params[6]}\n";
    echo "mode=" . ($execute ? "execute" : "dry-run") . "\n";

    if (!$execute) {
        continue;
    }

    if (!copy($path, $backup)) {
        throw new RuntimeException("failed to create backup {$backup}");
    }
    if (file_put_contents($path, $updated) === false) {
        throw new RuntimeException("failed to write {$path}");
    }

    $cmd = 'php -l ' . escapeshellarg($path);
    passthru($cmd, $code);
    if ($code !== 0) {
        copy($backup, $path);
        throw new RuntimeException("php -l failed for {$path}; restored backup");
    }
}

if (!$execute) {
    echo "dry-run only; rerun with --execute to update configs\n";
}

