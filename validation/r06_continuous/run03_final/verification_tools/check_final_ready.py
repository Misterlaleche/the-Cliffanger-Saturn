"""Read-only readiness gate; never creates a result, payload, or audit.

The independent audit must bind its explicit acceptance to this attempt and
the exact two terminal result files. A valid synthetic test is not run evidence.
"""
import argparse
import hashlib
import json
from pathlib import Path


BASELINE = '9d0293255f759e2ef538429827c405714d16f093'
IDENTITIES = {
    'game.bin': 'b096f515d76fe3f140b7515e0e104e91cce6ae9ad4fe2563fc9ab6641332b07d',
    'game.elf': 'c1b3628492ea217d7492116c9bd8d3c1f7c12e1bead0709e6a9b5ab54334b914',
}


class NotReady(ValueError):
    pass


def check_final_ready(run_root, audit_path):
    run_root, audit_path = Path(run_root).resolve(), Path(audit_path).resolve()
    paths = {name: run_root / name for name in (
        'continuity_result.json', 'controller_result.json', 'plan.json',
        'native/command.json', 'source_binding_before.json')}
    paths['independent_final_audit'] = audit_path
    missing = [str(p) for p in paths.values() if not p.is_file()]
    if missing:
        raise NotReady('Missing required completed records: ' + ', '.join(missing))
    docs, hashes = {}, {}
    for name, path in paths.items():
        before = path.stat()
        if before.st_size > (8 if name == 'controller_result.json' else 2) * 1024 * 1024:
            raise NotReady('Record exceeds the small-file limit: ' + str(path))
        data = path.read_bytes()
        after = path.stat()
        if (before.st_size, before.st_mtime_ns, before.st_ino) != (after.st_size, after.st_mtime_ns, after.st_ino):
            raise NotReady('Record changed while reading: ' + str(path))
        try:
            value = json.loads(data)
        except (ValueError, UnicodeError) as exc:
            raise NotReady('Incomplete or invalid JSON: ' + str(path)) from exc
        if not isinstance(value, dict):
            raise NotReady('Expected a JSON object: ' + str(path))
        docs[name], hashes[name] = value, hashlib.sha256(data).hexdigest()

    combined = docs['continuity_result.json']
    controller = docs['controller_result.json']
    plan = docs['plan.json']
    native = docs['native/command.json']
    before = docs['source_binding_before.json']
    audit = docs['independent_final_audit']
    problems = []

    def require(ok, label):
        if not ok:
            problems.append(label)

    for label, result in [('continuity_result', combined), ('controller_result', controller)]:
        require(result.get('passed') is True, label + '.passed must be true')
        require('failure' in result and result['failure'] is None, label + '.failure must be null')
    monitor = combined.get('continuity', {})
    require(isinstance(monitor, dict), 'continuity summary must be an object')
    if not isinstance(monitor, dict):
        monitor = {}
    for field in ('completed', 'title_verified', 'credits_seen', 'finished_seen', 'restart_reset'):
        require(monitor.get(field) is True, 'continuity.' + field + ' must be true')
    require(monitor.get('failed') is False, 'continuity.failed must be false')
    require(monitor.get('observed_stages') == [1, 2, 3, 4, 5, 6, 7], 'All seven phases must be observed in order')
    require(controller.get('backend_exit_code') == 0, 'Native backend must exit with code zero')
    require(controller.get('quit_acknowledged') is True, 'Original quit must be acknowledged')
    require(controller.get('inputs_unchanged') is True, 'Input identity validation must pass')
    require(controller.get('cpu_cache_mode_active') == 'Full', 'Full cache mode must be observed')
    require(controller.get('input_sha256') == plan.get('input_sha256'), 'Controller and plan input hashes differ')
    require(combined.get('native_route_result_sha256') == hashes['controller_result.json'], 'Combined result does not bind exact controller bytes')
    require(combined.get('uninterrupted_single_process') is True, 'Single-process continuity declaration is missing')
    for label, result in [('plan', plan), ('native_command', native), ('controller_result', controller), ('continuity_result', combined)]:
        for field in ('state_loads', 'emulated_memory_writes', 'state_bytes_modified'):
            require(result.get(field) is False, label + '.' + field + ' must be false')
    for label, result in [('plan', plan), ('native_command', native), ('controller_result', controller)]:
        require('continuation' in result and result['continuation'] is None, label + '.continuation must be null')
        require(result.get('diagnostic_initialization') is False, label + '.diagnostic_initialization must be false')
    require(plan.get('verify_restart') is True, 'Plan must request the original restart verification')
    require(controller.get('bounded') is False, 'Bounded capture is not a full campaign result')

    require(before.get('baseline_commit') == BASELINE, 'Source binding is not the frozen R06 baseline')
    require(combined.get('source_provenance') == before, 'Final source provenance differs from the preflight')
    require(plan.get('source_provenance') == before, 'Plan source provenance differs from the preflight')
    source_after = combined.get('source_check_after', {})
    source_before = before.get('source_check_before', {})
    require(isinstance(source_after, dict) and source_after.get('all_match') is True, 'Post-run source identity check is missing or failed')
    require(source_after == source_before and source_before.get('files') == 17594, 'Pre/post source inventories do not agree')
    inputs = plan.get('input_sha256', {})
    if not isinstance(inputs, dict):
        inputs = {}
    for basename, sha in IDENTITIES.items():
        values = [value for path, value in inputs.items() if Path(path).name == basename]
        require(values == [sha], 'Expected the same run02 R06 ' + basename + ' identity')
    argv = native.get('command', [])
    if not isinstance(argv, list):
        argv = []
    for flag, value in [('-filesys.state_comp_level', '0'), ('-command.load_state', '')]:
        count = argv.count(flag)
        require(count == 1 and argv.index(flag) + 1 < len(argv) and argv[argv.index(flag) + 1] == value,
                'Unexpected native command setting: ' + flag)

    require(audit.get('passed') is True, 'Independent final audit has not explicitly passed')
    audit_root = audit.get('run_root')
    require(isinstance(audit_root, str) and Path(audit_root).resolve() == run_root, 'Independent audit belongs to another or unspecified attempt')
    expected = {name: hashes[name] for name in ('continuity_result.json', 'controller_result.json')}
    require(audit.get('result_sha256') == expected, 'Independent audit is not bound to these exact terminal results')
    if problems:
        raise NotReady('; '.join(problems))
    return dict(status='READY_FOR_FINAL_COLLECTION', run_root=str(run_root),
                baseline_commit=before['baseline_commit'], host_seconds=controller['host_seconds'],
                observed_stages=list(monitor['observed_stages']), native_compression_level=0,
                native_container='gzip with DEFLATE level zero; wrapper retained',
                result_sha256=expected, audit_sha256=hashes['independent_final_audit'],
                source_check_after=source_after, actual_game_identities=dict(IDENTITIES))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--run-root', type=Path, required=True)
    parser.add_argument('--audit', type=Path, required=True)
    args = parser.parse_args()
    try:
        result = check_final_ready(args.run_root, args.audit)
    except (NotReady, OSError) as exc:
        print(json.dumps(dict(status='PENDING', ready=False, reason=str(exc)), indent=2))
        return 2
    print(json.dumps(result, indent=2))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
