"""Independent read-only R04-to-R06 complete manifest audit."""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import json
import time

ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
OUTPUT = Path('/tmp/cliffhanger-r06/r06_identity_audit.json')
MANIFEST = ROOT / 'FILES_R04_SHA256.json'
EXPECTED_MODIFIED = {
    'phase567/cpu/er567_board.c': '712728fd82f29de2f8ea1abdbd2f9347b787ee13f4dbcbb28b649a3048bca753',
    'phase567/cpu/er567_collision.inc': '9286e401e9762c84a66b64a17b553fe6654b135171f81c6bc7524e45d605cae3',
    'phase567/cpu/er567_overlay.c': 'f3dd16c2df9a1ed526dad3a21effc44480736a6f9bc28e233f2f2487e7d42185',
    'phase567/cpu/er567_scroll.inc': '939bf4ab4e467da21aac5f8d0b06478c30ff2eab0eb8a60ef82cb62d7822760d',
}


def stamp():
    return datetime.now(timezone.utc).isoformat()


def sig(path):
    s = path.stat()
    return s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns, s.st_ctime_ns


def digest(path):
    h = hashlib.sha256()
    size = 0
    with path.open('rb') as source:
        for block in iter(lambda: source.read(1024 * 1024), b''):
            h.update(block)
            size += len(block)
    return h.hexdigest(), size


def main():
    started = stamp()
    began = time.monotonic()
    manifest_raw = MANIFEST.read_bytes()
    manifest_hash = hashlib.sha256(manifest_raw).hexdigest()
    manifest = json.loads(manifest_raw)
    prior = json.loads(Path('/tmp/cliffhanger-r05/r05_actor_identity_audit.json').read_text())
    result = {
        'format': 'edrandy-r06-identity-audit-1',
        'root': str(ROOT),
        'manifest': MANIFEST.name,
        'manifest_sha256': manifest_hash,
        'manifest_format': manifest['format'],
        'manifest_matches_accepted_r05_audit': manifest_hash == prior['manifest_sha256'],
        'started_at_utc': started,
        'expected_files': 17564,
        'manifest_files': len(manifest['files']),
        'verified_files': 0,
        'matching_files': 0,
        'verified_bytes': 0,
        'modified_files': [],
        'expected_modified_files': sorted(EXPECTED_MODIFIED),
        'expected_r06_hashes': EXPECTED_MODIFIED,
        'unexpected_modified_files': [],
        'expected_modified_files_not_observed': [],
        'expected_modified_hash_mismatches': [],
        'missing_files': [],
        'errors': [],
        'changed_during_audit': [],
    }
    signatures = {}
    for name, record in manifest['files'].items():
        path = ROOT / name
        try:
            before = sig(path)
            observed, size = digest(path)
            after = sig(path)
            signatures[name] = after
            if before != after:
                result['changed_during_audit'].append(name)
            result['verified_files'] += 1
            result['verified_bytes'] += size
            if observed == record['sha256'] and size == record['bytes']:
                result['matching_files'] += 1
            else:
                change = {
                    'path': name,
                    'before_sha256': record['sha256'],
                    'after_sha256': observed,
                    'before_bytes': record['bytes'],
                    'after_bytes': size,
                    'expected_change': name in EXPECTED_MODIFIED,
                    'expected_r06_hash_matches': observed == EXPECTED_MODIFIED.get(name),
                }
                result['modified_files'].append(change)
                if name not in EXPECTED_MODIFIED:
                    result['unexpected_modified_files'].append(name)
                elif observed != EXPECTED_MODIFIED[name]:
                    result['expected_modified_hash_mismatches'].append(name)
        except FileNotFoundError:
            result['missing_files'].append(name)
        except OSError as exc:
            result['errors'].append({'path': name, 'error': str(exc)})
    for name, before in signatures.items():
        try:
            if before != sig(ROOT / name):
                result['changed_during_audit'].append(name)
        except OSError:
            result['changed_during_audit'].append(name)
    result['changed_during_audit'] = sorted(set(result['changed_during_audit']))
    observed_names = {x['path'] for x in result['modified_files']}
    result['expected_modified_files_not_observed'] = sorted(set(EXPECTED_MODIFIED) - observed_names)
    result['modified_files_count'] = len(result['modified_files'])
    result['manifest_unchanged_during_audit'] = MANIFEST.read_bytes() == manifest_raw
    result['complete'] = (
        result['manifest_files'] == result['expected_files'] == result['verified_files']
        and not result['missing_files'] and not result['errors']
    )
    result['passed'] = (
        result['complete'] and result['manifest_unchanged_during_audit']
        and result['manifest_matches_accepted_r05_audit']
        and result['matching_files'] == 17560
        and result['modified_files_count'] == 4
        and not result['unexpected_modified_files']
        and not result['expected_modified_files_not_observed']
        and not result['expected_modified_hash_mismatches']
        and not result['changed_during_audit']
    )
    result['scope'] = (
        'Every file pinned by the R04 complete source/resource/evidence manifest. '
        'New files outside the original manifest are permitted and separately pinned by the R06 handoffs. '
        'No project/evidence files were written and no builds, tests, or native runs were launched by this audit.'
    )
    result['finished_at_utc'] = stamp()
    result['seconds'] = round(time.monotonic() - began, 3)
    OUTPUT.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: result[k] for k in ['passed', 'complete', 'manifest_files', 'verified_files', 'matching_files', 'modified_files_count', 'verified_bytes', 'seconds', 'missing_files', 'errors', 'unexpected_modified_files', 'expected_modified_hash_mismatches', 'changed_during_audit']}, indent=2))


if __name__ == '__main__':
    main()
