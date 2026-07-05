<?php

$repo_root = dirname(__DIR__);
$output_dir = $repo_root . '/staging/phase3c2-ri06-rehearsal';
$local_root = '/tmp/phase3c2-ri06-rehearsal/local/';
$remote_root = '/tmp/phase3c2-ri06-rehearsal/external/';

function ri06_mkdir($path) {
    if (!is_dir($path) && !mkdir($path, 0775, true))
        throw new RuntimeException('mkdir failed: ' . $path);
}

function ri06_write($path, $content) {
    ri06_mkdir(dirname($path));
    if (file_put_contents($path, $content, LOCK_EX) !== strlen($content))
        throw new RuntimeException('write failed: ' . $path);
}

function ri06_assert($condition, $message) {
    if (!$condition)
        throw new RuntimeException($message);
}

function ri06_rrmdir($path) {
    if (!file_exists($path))
        return;
    if (is_file($path) || is_link($path)) {
        unlink($path);
        return;
    }
    $items = scandir($path);
    foreach ($items as $item) {
        if ($item === '.' || $item === '..')
            continue;
        ri06_rrmdir($path . '/' . $item);
    }
    rmdir($path);
}

$config = array(
    'archive' => array(
        'external_dual_write_enabled' => true
    )
);

require '/srv/majeur/inc/archive.php';

class Ri06ExternalRehearsalBackend implements ArchiveStorageBackend {

    private $remoteRoot;

    public function __construct($remoteRoot) {
        $this->remoteRoot = rtrim($remoteRoot, '/') . '/';
    }

    private function remotePath($targetPath) {
        return $this->remoteRoot . ltrim(str_replace(':', '_', $targetPath), '/');
    }

    private function ensureParent($path) {
        $parent = dirname($path);
        if (!is_dir($parent) && !mkdir($parent, 0775, true))
            return false;
        return true;
    }

    public function copy($sourceLocalPath, $targetPath) {
        $remote = $this->remotePath($targetPath);
        if (!$this->ensureParent($remote))
            return false;
        return copy($sourceLocalPath, $remote);
    }

    public function write($targetPath, $content) {
        $remote = $this->remotePath($targetPath);
        if (!$this->ensureParent($remote))
            return false;
        return file_put_contents($remote, $content, LOCK_EX) === strlen($content);
    }

    public function exists($targetPath) {
        return is_file($this->remotePath($targetPath));
    }

    public function describe($targetPath) {
        $remote = $this->remotePath($targetPath);
        if (!is_file($remote))
            return false;
        return array(
            'size_bytes' => filesize($remote),
            'sha256' => hash_file('sha256', $remote)
        );
    }

    public function publicUrl($targetPath) {
        return null;
    }
}

try {
    ri06_rrmdir($local_root);
    ri06_rrmdir($remote_root);
    ri06_mkdir($output_dir);
    ri06_mkdir($local_root . 'archive/src/');
    ri06_mkdir($local_root . 'src/');
    ri06_mkdir($remote_root);

    $source = $local_root . 'src/rehearsal.bin';
    $final = $local_root . 'archive/src/rehearsal.bin';
    ri06_write($source, 'phase3c2-ri06-rehearsal-' . gmdate('Ymd\THis\Z'));

    ArchivePublisher::setExternalBackendForTest(new Ri06ExternalRehearsalBackend($remote_root));

    $attempt = ArchiveAttempt::begin('ri06', 606, $local_root . 'archive/');
    ri06_assert($attempt !== false, 'success attempt begin failed');
    ri06_assert(ArchivePublisher::copy($source, $final) === true, 'dual-write copy failed');
    ri06_assert($attempt->addArtifact('file', 'file:src/rehearsal.bin', true, $source, $final, false, true) === true, 'addArtifact failed');
    $attempt->setStatus('verified');
    ri06_assert($attempt->write() === true, 'verified manifest write failed');
    $attempt->setCommitted($local_root . 'archive/index.html');
    $attempt->setStatus('completed');
    ri06_assert($attempt->write() === true, 'completed manifest write failed');

    $manifest_path = $local_root . 'archive/.stage/' . $attempt->attempt_id . '/manifest.json';
    $manifest = json_decode(file_get_contents($manifest_path), true);
    ri06_assert(is_array($manifest), 'manifest parse failed');
    $legs = $manifest['artifacts'][0]['legs'];
    ri06_assert($manifest['external_dual_write']['enabled'] === true, 'external policy not enabled');
    ri06_assert(count($legs) === 2, 'expected local and external legs');
    ri06_assert($legs[0]['leg_name'] === 'local' && $legs[0]['success'] === true, 'local leg did not pass');
    ri06_assert($legs[1]['leg_name'] === 'external:ssh-sftp' && $legs[1]['success'] === true, 'external leg did not pass');
    ri06_assert($legs[1]['required'] === false, 'external leg must remain optional');
    ri06_assert($legs[1]['sha256'] === hash_file('sha256', $source), 'external hash mismatch');

    $failure_attempt = ArchiveAttempt::begin('ri06', 607, $local_root . 'archive/');
    ri06_assert($failure_attempt !== false, 'failure attempt begin failed');
    $failure_result = $failure_attempt->fail('publish', 'ri06_rehearsal_forced_failure', array(
        'artifact_type' => 'file',
        'source_path' => $source,
        'final_path' => $local_root . 'archive/src/forced-failure.bin'
    ), true);
    ri06_assert($failure_result === false, 'failure attempt did not return false');
    $evidence_path = $local_root . 'archive/.evidence/' . $failure_attempt->attempt_id . '.json';
    ri06_assert(is_file($evidence_path), 'failure evidence missing');
    $failure_staging_root = $local_root . 'archive/.stage/' . $failure_attempt->attempt_id;
    ri06_assert(!is_dir($failure_staging_root), 'failure staging root not cleaned');
    $failure_evidence = json_decode(file_get_contents($evidence_path), true);
    ri06_assert($failure_evidence['cleanup_attempted'] === true, 'cleanup not recorded');
    ri06_assert($failure_evidence['caller_action_expectation'] === 'live_thread_preserved', 'caller expectation mismatch');

    $config['archive']['external_dual_write_enabled'] = false;
    $rollback_source = $local_root . 'src/rollback.bin';
    $rollback_final = $local_root . 'archive/src/rollback.bin';
    ri06_write($rollback_source, 'phase3c2-ri06-rollback');
    $rollback_attempt = ArchiveAttempt::begin('ri06', 608, $local_root . 'archive/');
    ri06_assert($rollback_attempt !== false, 'rollback attempt begin failed');
    ri06_assert(ArchivePublisher::copy($rollback_source, $rollback_final) === true, 'rollback local copy failed');
    ri06_assert($rollback_attempt->addArtifact('file', 'file:src/rollback.bin', true, $rollback_source, $rollback_final, false, true) === true, 'rollback addArtifact failed');
    $rollback_attempt->setStatus('completed');
    ri06_assert($rollback_attempt->write() === true, 'rollback manifest write failed');
    $rollback_manifest_path = $local_root . 'archive/.stage/' . $rollback_attempt->attempt_id . '/manifest.json';
    $rollback_manifest = json_decode(file_get_contents($rollback_manifest_path), true);
    ri06_assert($rollback_manifest['external_dual_write']['enabled'] === false, 'rollback policy did not disable external leg');
    ri06_assert(count($rollback_manifest['artifacts'][0]['legs']) === 1, 'rollback should record local leg only');
    ri06_assert($rollback_manifest['artifacts'][0]['legs'][0]['leg_name'] === 'local', 'rollback leg is not local');

    $summary = array(
        'patch' => 'C2-RI-06 Optional External Dual-Write Rehearsal',
        'timestamp_utc' => gmdate('Y-m-d\TH:i:s\Z'),
        'production_archive_php_sha256' => hash_file('sha256', '/srv/majeur/inc/archive.php'),
        'non_production_local_root' => $local_root,
        'non_production_external_root' => $remote_root,
        'success_manifest_path' => $manifest_path,
        'failure_evidence_path' => $evidence_path,
        'rollback_manifest_path' => $rollback_manifest_path,
        'checks' => array(
            'local_pass' => true,
            'external_pass' => true,
            'manifest_records_both_legs' => true,
            'evidence_written_for_forced_failure' => true,
            'failure_staging_cleanup_verified' => true,
            'rollback_disables_external_leg' => true,
            'production_code_changed' => false,
            'nas_write' => false,
            'public_url_change' => false
        )
    );

    $summary_path = $output_dir . '/evidence.json';
    ri06_write($summary_path, json_encode($summary, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . "\n");
    echo json_encode(array('status' => 'PASS', 'summary_path' => $summary_path), JSON_UNESCAPED_SLASHES) . "\n";
} catch (Throwable $e) {
    fwrite(STDERR, 'C2-RI-06 rehearsal failed: ' . $e->getMessage() . "\n");
    exit(1);
}

