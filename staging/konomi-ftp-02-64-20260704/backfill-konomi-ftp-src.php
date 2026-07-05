<?php
declare(strict_types=1);

$execute = in_array('--execute', $argv, true);
$selectedBoard = null;
foreach ($argv as $arg) {
    if (str_starts_with($arg, '--board=')) {
        $selectedBoard = substr($arg, strlen('--board='));
    }
}
$boards = $selectedBoard ? [$selectedBoard] : ['02', '64'];
foreach ($boards as $board) {
    if (!in_array($board, ['02', '64'], true)) {
        fwrite(STDERR, "unsupported board: {$board}\n");
        exit(2);
    }
}
$root = '/var/www/konomi';

chdir($root . '/00');
require 'config.php';

$params = unserialize(FILEIO_PARAMETER);
if (!is_array($params) || count($params) < 7 || FILEIO_BACKEND !== 'ftp') {
    fwrite(STDERR, "source /00 FTP config is not usable\n");
    exit(2);
}

function connect_ftp(array $params) {
    $conn = ftp_connect($params[0], (int)$params[1], 10);
    if (!$conn) {
        throw new RuntimeException('ftp_connect failed');
    }
    if (!@ftp_login($conn, $params[2], $params[3])) {
        ftp_close($conn);
        throw new RuntimeException('ftp_login failed');
    }
    if ($params[4] === 'PASV') {
        ftp_pasv($conn, true);
    }
    ftp_set_option($conn, FTP_TIMEOUT_SEC, 120);
    return $conn;
}

$overallOk = true;

foreach ($boards as $board) {
    $localDir = "{$root}/{$board}/src";
    $remoteDir = "/{$board}/src";
    if (!is_dir($localDir)) {
        fwrite(STDERR, "missing local dir: {$localDir}\n");
        $overallOk = false;
        continue;
    }

    echo "== board {$board} ==\n";
    echo "mode=" . ($execute ? "execute" : "dry-run") . "\n";
    echo "local_dir={$localDir}\n";
    echo "remote_dir={$remoteDir}\n";

    $conn = connect_ftp($params);
    if (!@ftp_chdir($conn, $remoteDir)) {
        ftp_close($conn);
        fwrite(STDERR, "ftp_chdir failed: {$remoteDir}\n");
        $overallOk = false;
        continue;
    }

    $files = glob($localDir . '/*');
    $files = array_values(array_filter($files, 'is_file'));
    sort($files);

    $missing = 0;
    $same = 0;
    $uploaded = 0;
    $conflict = 0;
    $failed = 0;

    foreach ($files as $idx => $path) {
        if (($idx + 1) % 100 === 0) {
            echo "progress board={$board} checked=" . ($idx + 1) . "/" . count($files) . "\n";
        }

        $name = basename($path);
        $localSize = filesize($path);
        $remoteSize = ftp_size($conn, $name);

        if ($remoteSize === $localSize) {
            $same++;
            continue;
        }

        if ($remoteSize >= 0 && $remoteSize !== $localSize) {
            echo "CONFLICT board={$board} file={$name} local_size={$localSize} remote_size={$remoteSize}\n";
            $conflict++;
            $overallOk = false;
            continue;
        }

        $missing++;
        if (!$execute) {
            continue;
        }

        if (@ftp_put($conn, $name, $path, FTP_BINARY)) {
            $verifySize = ftp_size($conn, $name);
            if ($verifySize === $localSize) {
                $uploaded++;
            } else {
                echo "VERIFY_SIZE_FAIL board={$board} file={$name} local_size={$localSize} remote_size={$verifySize}\n";
                $failed++;
                $overallOk = false;
            }
        } else {
            echo "UPLOAD_FAIL board={$board} file={$name}\n";
            $failed++;
            $overallOk = false;
        }
    }

    ftp_close($conn);
    echo "files=" . count($files) . " same={$same} missing={$missing} uploaded={$uploaded} conflict={$conflict} failed={$failed}\n";
}

if (!$execute) {
    echo "dry-run only; rerun with --execute to upload missing files\n";
}

exit($overallOk ? 0 : 1);
