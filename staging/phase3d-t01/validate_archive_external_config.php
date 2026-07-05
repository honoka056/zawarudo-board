<?php

const PHASE3D_T01_SECRET_PATH = '/etc/majeur/archive-external-backend.php';
const PHASE3D_T01_SECRET_DIR = '/etc/majeur';

function fail_result($message) {
    return array('ok' => false, 'errors' => array($message), 'warnings' => array(), 'effective' => array());
}

function mode_string($mode) {
    if (is_string($mode))
        return $mode;
    return sprintf('%04o', ((int) $mode) & 0777);
}

function append_error(&$errors, $message) {
    $errors[] = $message;
}

function archive_external_config_validate($config, $stat_map = array()) {
    if (!is_array($config))
        return fail_result('config must be an array');

    $errors = array();
    $warnings = array();
    $archive = isset($config['archive']) && is_array($config['archive'])
        ? $config['archive']
        : array();

    $storage_backend = isset($archive['storage_backend'])
        ? $archive['storage_backend']
        : 'local';
    if (!in_array($storage_backend, array('local', 'local-filesystem'), true))
        append_error($errors, 'archive.storage_backend must be absent, local, or local-filesystem for 3D-T01');

    $external_dual_write_enabled = isset($archive['external_dual_write_enabled'])
        ? $archive['external_dual_write_enabled']
        : false;
    if (!is_bool($external_dual_write_enabled))
        append_error($errors, 'archive.external_dual_write_enabled must be boolean when present');

    $external_backend = isset($archive['external_backend']) && is_array($archive['external_backend'])
        ? $archive['external_backend']
        : array();

    $inline_secret_keys = array(
        'password',
        'passphrase',
        'private_key',
        'private_key_material',
        'identity_file_contents'
    );
    foreach ($inline_secret_keys as $key) {
        if (array_key_exists($key, $external_backend))
            append_error($errors, 'inline secret key is forbidden: archive.external_backend.' . $key);
    }

    $has_external_backend = count($external_backend) > 0;
    if ($has_external_backend) {
        $backend_type = isset($external_backend['backend_type'])
            ? $external_backend['backend_type']
            : (isset($external_backend['type']) ? $external_backend['type'] : null);
        if ($backend_type !== 'ssh-sftp-push')
            append_error($errors, 'archive.external_backend.backend_type must be ssh-sftp-push');

        if (isset($external_backend['enabled']) && !is_bool($external_backend['enabled']))
            append_error($errors, 'archive.external_backend.enabled must be boolean when present');

        $required_strings = array('host', 'user', 'remote_root', 'secret_path');
        foreach ($required_strings as $key) {
            if (!isset($external_backend[$key]) || !is_string($external_backend[$key]) || $external_backend[$key] === '')
                append_error($errors, 'archive.external_backend.' . $key . ' must be a non-empty string');
        }

        if (isset($external_backend['secret_path']) && $external_backend['secret_path'] !== PHASE3D_T01_SECRET_PATH)
            append_error($errors, 'archive.external_backend.secret_path must be ' . PHASE3D_T01_SECRET_PATH);

        if (isset($external_backend['port']) && (!is_int($external_backend['port']) || $external_backend['port'] < 1 || $external_backend['port'] > 65535))
            append_error($errors, 'archive.external_backend.port must be an integer from 1 to 65535');

        $timeouts = array(
            'connect_timeout_seconds' => 5,
            'transfer_timeout_seconds' => 30,
            'remote_sha256_timeout_seconds' => 15,
            'overall_artifact_timeout_seconds' => 45
        );
        foreach ($timeouts as $key => $expected) {
            if (isset($external_backend[$key]) && (int) $external_backend[$key] !== $expected)
                append_error($errors, 'archive.external_backend.' . $key . ' must be ' . $expected . ' for the first rollout contract');
        }
    }

    if ($external_dual_write_enabled === true && !$has_external_backend)
        append_error($errors, 'external dual-write cannot be enabled without archive.external_backend');

    if ($external_dual_write_enabled === true && $has_external_backend) {
        if (!isset($external_backend['enabled']) || $external_backend['enabled'] !== true)
            append_error($errors, 'external dual-write requires archive.external_backend.enabled=true');
        validate_secret_metadata($stat_map, $errors, $warnings);
    }

    return array(
        'ok' => count($errors) === 0,
        'errors' => $errors,
        'warnings' => $warnings,
        'effective' => array(
            'storage_backend' => $storage_backend,
            'external_dual_write_enabled' => $external_dual_write_enabled === true,
            'external_backend_configured' => $has_external_backend,
            'secret_path' => isset($external_backend['secret_path']) ? $external_backend['secret_path'] : null,
            'mode' => $external_dual_write_enabled === true ? 'external-configured' : 'local-only'
        )
    );
}

function validate_secret_metadata($stat_map, &$errors, &$warnings) {
    if (!isset($stat_map[PHASE3D_T01_SECRET_DIR]) || !isset($stat_map[PHASE3D_T01_SECRET_PATH])) {
        append_error($errors, 'secret metadata is required before enabling external dual-write');
        return;
    }

    $dir = $stat_map[PHASE3D_T01_SECRET_DIR];
    $file = $stat_map[PHASE3D_T01_SECRET_PATH];

    validate_owner_group_mode($dir, 'secret directory', 'root', 'nogroup', '0750', $errors);
    validate_owner_group_mode($file, 'secret file', 'root', 'nogroup', '0640', $errors);
}

function validate_owner_group_mode($metadata, $label, $owner, $group, $mode, &$errors) {
    if (!is_array($metadata)) {
        append_error($errors, $label . ' metadata must be an array');
        return;
    }
    if (!isset($metadata['owner']) || $metadata['owner'] !== $owner)
        append_error($errors, $label . ' owner must be ' . $owner);
    if (!isset($metadata['group']) || $metadata['group'] !== $group)
        append_error($errors, $label . ' group must be ' . $group);
    if (!isset($metadata['mode']) || mode_string($metadata['mode']) !== $mode)
        append_error($errors, $label . ' mode must be ' . $mode);
}

function valid_backend_contract($enabled) {
    return array(
        'backend_type' => 'ssh-sftp-push',
        'enabled' => $enabled,
        'host' => 'redacted-host',
        'port' => 22,
        'user' => 'redacted-user',
        'remote_root' => '/redacted/archive/root',
        'secret_path' => PHASE3D_T01_SECRET_PATH,
        'connect_timeout_seconds' => 5,
        'transfer_timeout_seconds' => 30,
        'remote_sha256_timeout_seconds' => 15,
        'overall_artifact_timeout_seconds' => 45,
        'remote_sha256_command' => 'sha256sum'
    );
}

function valid_secret_stat_map() {
    return array(
        PHASE3D_T01_SECRET_DIR => array('owner' => 'root', 'group' => 'nogroup', 'mode' => '0750'),
        PHASE3D_T01_SECRET_PATH => array('owner' => 'root', 'group' => 'nogroup', 'mode' => '0640')
    );
}

function self_tests() {
    $cases = array(
        'default_missing_config' => array(
            'config' => array(),
            'stat_map' => array(),
            'expect_ok' => true,
            'expect_mode' => 'local-only'
        ),
        'disabled_contract_config' => array(
            'config' => array('archive' => array(
                'storage_backend' => 'local',
                'external_dual_write_enabled' => false,
                'external_backend' => valid_backend_contract(false)
            )),
            'stat_map' => array(),
            'expect_ok' => true,
            'expect_mode' => 'local-only'
        ),
        'enabled_with_valid_metadata' => array(
            'config' => array('archive' => array(
                'storage_backend' => 'local',
                'external_dual_write_enabled' => true,
                'external_backend' => valid_backend_contract(true)
            )),
            'stat_map' => valid_secret_stat_map(),
            'expect_ok' => true,
            'expect_mode' => 'external-configured'
        ),
        'enabled_missing_secret_metadata' => array(
            'config' => array('archive' => array(
                'storage_backend' => 'local',
                'external_dual_write_enabled' => true,
                'external_backend' => valid_backend_contract(true)
            )),
            'stat_map' => array(),
            'expect_ok' => false,
            'expect_mode' => 'external-configured'
        ),
        'enabled_inline_secret_forbidden' => array(
            'config' => array('archive' => array(
                'storage_backend' => 'local',
                'external_dual_write_enabled' => true,
                'external_backend' => array_merge(valid_backend_contract(true), array(
                    'private_key' => 'forbidden'
                ))
            )),
            'stat_map' => valid_secret_stat_map(),
            'expect_ok' => false,
            'expect_mode' => 'external-configured'
        ),
        'rollback_config' => array(
            'config' => array('archive' => array(
                'storage_backend' => 'local',
                'external_dual_write_enabled' => false
            )),
            'stat_map' => array(),
            'expect_ok' => true,
            'expect_mode' => 'local-only'
        )
    );

    $failed = 0;
    foreach ($cases as $name => $case) {
        $result = archive_external_config_validate($case['config'], $case['stat_map']);
        $ok_matches = $result['ok'] === $case['expect_ok'];
        $mode_matches = isset($result['effective']['mode']) && $result['effective']['mode'] === $case['expect_mode'];
        $status = $ok_matches && $mode_matches ? 'PASS' : 'FAIL';
        if ($status !== 'PASS')
            $failed++;
        echo $name . ': ' . $status . PHP_EOL;
        if ($status !== 'PASS')
            echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . PHP_EOL;
    }

    return $failed === 0;
}

function validate_json_file($path) {
    $content = file_get_contents($path);
    if ($content === false) {
        fwrite(STDERR, "Could not read JSON file\n");
        return false;
    }
    $decoded = json_decode($content, true);
    if (!is_array($decoded)) {
        fwrite(STDERR, "JSON root must be an object\n");
        return false;
    }
    $config = isset($decoded['config']) ? $decoded['config'] : $decoded;
    $stat_map = isset($decoded['stat_map']) && is_array($decoded['stat_map']) ? $decoded['stat_map'] : array();
    $result = archive_external_config_validate($config, $stat_map);
    echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . PHP_EOL;
    return $result['ok'];
}

if (PHP_SAPI === 'cli' && realpath($_SERVER['SCRIPT_FILENAME']) === __FILE__) {
    $ok = isset($argv[1]) ? validate_json_file($argv[1]) : self_tests();
    exit($ok ? 0 : 1);
}
