#!/usr/bin/env python3
"""Prepare or build the R07 diagnostic of the accepted R06 dispatcher.

Only the build's board-adapter compilation is redirected. All original build,
resource, memory, renderer and disc gates execute through the real ROOT.
"""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import os
import shutil
import sys
import traceback

sys.dont_write_bytecode = True
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
HERE = Path(__file__).resolve().parent
ACCEPTED_BUILD = Path('/tmp/cliffhanger-r06/bench/actor_f7')
ACCEPTED_NATIVE = Path('/tmp/cliffhanger-r06/bench/actor_f7_native')
EXPECTED_OVERLAY_SHA256 = 'c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2'
EXPECTED_OVERLAY_BYTES = 24496
MAGIC, VERSION, START, END, JOBS, WARMUP = 0x45525037, 3, 76241, 76841, 600, 40
SYMBOL, SYMBOL_BYTES = 'er567_native_profile', 576


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def load(path):
    return json.loads(Path(path).read_text())


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, sort_keys=True)+'\n')


def production_identity():
    """Over-approximate inputs: every ROOT file, excluding Python bytecode only."""
    files = {}
    for path in sorted(ROOT.rglob('*')):
        if '__pycache__' in path.parts or path.suffix in ('.pyc', '.pyo'):
            continue
        if path.is_symlink():
            raise ValueError('Unexpected symlink in production tree: '+str(path))
        if path.is_file():
            files[str(path.relative_to(ROOT))] = {'bytes': path.stat().st_size,
                                                'sha256': sha(path)}
    return files


def verify_production_identity(expected):
    actual = production_identity()
    if actual != expected:
        keys = set(expected) | set(actual)
        changed = [key for key in sorted(keys) if expected.get(key) != actual.get(key)]
        raise ValueError('Production-tree identity changed: '+repr(changed[:30]))
    return True


def import_driver():
    sys.path.insert(0, str(ROOT))
    import build_late_perf as driver
    if driver.ROOT != ROOT or driver.base.ROOT != ROOT:
        raise ValueError('Original builder is not using the literal production ROOT')
    return driver


def prepare_identity(driver):
    receipt_path = HERE/'source_identity.json'
    if receipt_path.exists():
        receipt = load(receipt_path)
        verify_production_identity(receipt['production_files'])
        if driver.source_identity() != receipt['compiled_source_identity']:
            raise ValueError('Prepared compiled source identity differs')
        for name, record in receipt['cpu_snapshot_files'].items():
            if sha(HERE/'source_snapshot'/name) != record['sha256']:
                raise ValueError('Independent CPU source snapshot changed: '+name)
        return receipt

    compiled = driver.source_identity()
    accepted = load(ACCEPTED_BUILD/'rebuild_receipt.json')
    if compiled != accepted['compiled_source_identity']:
        raise ValueError('Current compiled sources are not the accepted R06 sources')
    overlay = ACCEPTED_BUILD/'resources/S2CPU.BIN'
    if sha(overlay) != EXPECTED_OVERLAY_SHA256 or overlay.stat().st_size != EXPECTED_OVERLAY_BYTES:
        raise ValueError('Accepted R06 overlay identity differs')
    before = production_identity()
    cpu_snapshot = {}
    for source in sorted((ROOT/'phase567/cpu').rglob('*')):
        if not source.is_file():
            continue
        name = str(source.relative_to(ROOT))
        target = HERE/'source_snapshot'/name
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists():
            raise ValueError('Unreceipted CPU snapshot already exists: '+str(target))
        shutil.copyfile(source, target)
        if sha(source) != sha(target) or os.path.samefile(source, target):
            raise ValueError('CPU snapshot must be a byte-identical independent copy')
        cpu_snapshot[name] = {'bytes': target.stat().st_size, 'sha256': sha(target)}
    receipts = HERE/'accepted_r06'
    receipts.mkdir(exist_ok=True)
    accepted_receipts = {}
    for source, name in ((ACCEPTED_BUILD/'rebuild_receipt.json', 'rebuild_receipt.json'),
                         (ACCEPTED_BUILD/'memory_admission.json', 'memory_admission.json'),
                         (ACCEPTED_NATIVE/'benchmark_summary.json', 'benchmark_summary.json'),
                         (ACCEPTED_NATIVE/'final.json', 'final.json'),
                         (ACCEPTED_NATIVE/'final.erb', 'final.erb')):
        target = receipts/name
        shutil.copyfile(source, target)
        accepted_receipts[name] = {'original': str(source), 'sha256': sha(target)}
    verify_production_identity(before)
    receipt = {
        'format': 'r07-current-r06-source-identity-1',
        'captured_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'source_root': str(ROOT), 'cpu_snapshot_root': str(HERE/'source_snapshot'),
        'scope': 'All ROOT files pinned except Python bytecode. CPU files are independent copies; build inputs always use the original literal ROOT, not this partial snapshot.',
        'production_files': before, 'production_file_count': len(before),
        'production_bytes': sum(x['bytes'] for x in before.values()),
        'compiled_source_identity': compiled, 'cpu_snapshot_files': cpu_snapshot,
        'accepted_r06_receipts': accepted_receipts,
        'accepted_overlay': {'sha256': EXPECTED_OVERLAY_SHA256, 'bytes': EXPECTED_OVERLAY_BYTES},
        'production_files_unchanged_during_capture': True,
    }
    save(receipt_path, receipt)
    return receipt


def prepare_source():
    adapter = ROOT/'phase567/cpu/er567_board.c'
    source = HERE/'board_profile.c'
    text = adapter.read_text()
    old_include = '#include "../../project/logic/board.c"'
    old_entry = 'int er_fast(unsigned pc)'
    if text.count(old_include) != 1 or text.count(old_entry) != 1:
        raise ValueError('Unexpected accepted adapter shape')
    text = text.replace(old_include, '#include "'+str(ROOT/'project/logic/board.c')+'"')
    text = text.replace(old_entry, 'int er567_profile_inner(unsigned pc)')
    text += (HERE/'observer_v3.inc').read_text()
    if source.exists() and source.read_text() != text:
        raise ValueError('Prepared diagnostic source differs; preserve it and use a new profile directory')
    source.write_text(text)
    return source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE/'build01')
    parser.add_argument('--prepare-only', action='store_true', help='Snapshot and verify inputs; do not compile, link or build a disc')
    parser.add_argument('--disc', action='store_true', help='Pass --disc to the original builder after all original gates')
    args = parser.parse_args()
    if args.prepare_only and args.disc:
        parser.error('--prepare-only and --disc are mutually exclusive')
    output = args.output.resolve()
    if output == ROOT or ROOT in output.parents:
        raise ValueError('Diagnostic output must remain outside production ROOT')
    if output.exists() and not args.prepare_only:
        raise ValueError('A fresh output directory is required')
    driver = import_driver()
    identity = prepare_identity(driver)
    source = prepare_source()
    categories = load(HERE/'categories.json')
    if len(categories) != 28:
        raise ValueError('Schema 3 requires exactly 28 categories')
    pins = {str(path): sha(path) for path in (
        source, Path(__file__), HERE/'observer_v3.inc', HERE/'categories.json',
        HERE/'decode_profile.py', HERE/'source_identity.json')}
    profile = {
        'format': 'r07-r06-diagnostic-native-dispatch-frt-3',
        'scope': 'Diagnostic observations of accepted R06; no production timing or speedup claim.',
        'source_root': str(ROOT), 'output': str(output), 'source_sha256': pins,
        'compiled_project_source_identity': identity['compiled_source_identity'],
        'symbol': SYMBOL, 'symbol_bytes': SYMBOL_BYTES,
        'header': {'magic': MAGIC, 'version': VERSION, 'inclusive_start': START, 'exclusive_end': END},
        'uncached_write_alias_or': '0x20000000',
        'profile_board_ticks': {'inclusive_start': START, 'exclusive_end': END},
        'checkpoint': '76201_active', 'measured_jobs': JOBS, 'warmup_jobs': WARMUP,
        'categories': categories,
        'fields_per_category': ['calls', 'declines', 'frt_ticks', 'max_frt_ticks', 'legacy_candidate_calls'],
        'counter_representation': '28 buckets of five unsigned 32-bit big-endian words after four header words; 576 bytes total',
        'frt': {
            'divider': 32, 'high_address': '0xfffffe12', 'low_address': '0xfffffe13',
            'microseconds_per_tick': '39018/32768', 'frequency_hz': 1_000_000*32768/39018,
            'counter_bits': 16, 'delta': '(end-start)&0xffff', 'period_ms': 78.036,
            'limitation': 'Every individual inner dispatch must finish within one 65536-tick period (78.036 ms); the maximum observed residue cannot prove the absence of full wraps. Whole-logic wrap extension remains the original implementation.'},
        'attribution': 'Inclusive inner er_fast batch time classified by entry PC. A decline excludes the subsequent original m68k_step. Classification, legacy bitmap lookup and counter updates are outside each timed interval but change cache and contention.',
        'original_gates_preserved': True, 'adapter_compile_replacements': 0,
        'snapshot_receipt': str(HERE/'source_identity.json'),
        'snapshot_receipt_sha256': sha(HERE/'source_identity.json'),
        'accepted_overlay_sha256': EXPECTED_OVERLAY_SHA256, 'accepted_overlay_bytes': EXPECTED_OVERLAY_BYTES,
        'comparison_baseline': str(ACCEPTED_NATIVE),
        'baseline_summary_sha256': sha(ACCEPTED_NATIVE/'benchmark_summary.json'),
        'legacy_candidate_count_scope': 'Conservative bitmap membership only; it does not prove successful legacy or overlay handling.',
        'prior_profile_policy': 'Prior tools retained for provenance only. Old R05 profile timings and bucket counts are not reused, subtracted, or required to match.',
        'required_runtime_cache_mode': 'Full',
    }
    if args.prepare_only:
        profile['status'] = 'PREPARED_NOT_BUILT'
        profile['project_sources_unchanged'] = verify_production_identity(identity['production_files'])
        save(HERE/'profile_inputs.json', profile)
        print(json.dumps({'status': profile['status'], 'source': str(source),
                          'production_files': len(identity['production_files']), 'symbol_bytes': SYMBOL_BYTES}, indent=2))
        return

    original_compile = driver.compile_unit

    def compile_unit(original_source, target, cc, output_dir, env, receipt):
        if str(original_source) == 'phase567/cpu/er567_board.c':
            if sha(source) != pins[str(source)]:
                raise ValueError('Diagnostic source changed before compilation')
            profile['adapter_compile_replacements'] += 1
            receipt['diagnostic_native_profile'] = {
                'source': str(source), 'source_sha256': sha(source),
                'original_adapter': str(ROOT/'phase567/cpu/er567_board.c'),
                'original_adapter_sha256': sha(ROOT/'phase567/cpu/er567_board.c'),
                'profile_inputs': str(HERE/'profile_inputs.json'),
                'source_identity_and_memory_gates_unmodified': True,
            }
            return original_compile(source, target, cc, output_dir, env, receipt)
        return original_compile(original_source, target, cc, output_dir, env, receipt)

    driver.compile_unit = compile_unit
    argv = [str(ROOT/'build_late_perf.py'), '--output', str(output),
            '--diagnostic-checkpoint', '76201_active', '--benchmark-jobs', str(JOBS),
            '--benchmark-warmup-jobs', str(WARMUP)]
    if args.disc:
        argv.append('--disc')
    profile['driver_argv'] = argv
    save(HERE/'profile_inputs.json', profile)
    sys.argv = argv
    os.environ['PYTHONDONTWRITEBYTECODE'] = '1'
    try:
        driver.main()
        if profile['adapter_compile_replacements'] != 1:
            raise ValueError('Expected exactly one diagnostic adapter replacement')
        if driver.source_identity() != identity['compiled_source_identity']:
            raise ValueError('Compiled project source identity changed')
        if not all(sha(path) == value for path, value in pins.items()):
            raise ValueError('A diagnostic input changed')
        overlay = output/'resources/S2CPU.BIN'
        if sha(overlay) != EXPECTED_OVERLAY_SHA256 or overlay.stat().st_size != EXPECTED_OVERLAY_BYTES:
            raise ValueError('Diagnostic overlay differs from accepted R06')
        profile.update(status='BUILT_REQUIRES_NATIVE_VALIDATION',
                       temporary_sources_unchanged=True, elf_sha256=sha(output/'game.elf'),
                       overlay_sha256=sha(overlay), build_receipt=str(output/'rebuild_receipt.json'),
                       memory_admission=load(output/'memory_admission.json'))
    except BaseException as error:
        profile.update(status='FAILED_OUTPUTS_PRESERVED', error=str(error), traceback=traceback.format_exc())
        raise
    finally:
        try:
            profile['project_sources_unchanged'] = verify_production_identity(identity['production_files'])
        except Exception as error:
            profile.update(status='FAILED_SOURCE_IDENTITY', project_sources_unchanged=False,
                           source_identity_error=str(error))
            raise
        finally:
            save(HERE/'profile_inputs.json', profile)


if __name__ == '__main__':
    main()
