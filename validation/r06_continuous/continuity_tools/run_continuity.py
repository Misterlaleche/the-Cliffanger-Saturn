#!/usr/bin/env python3
"""Run one normal R06 boot through all seven stages, credits and a new game.

The native observer loop, F5 parser and key ACK transport are inherited from
the supplied seven-stage harness. This entry point offers no state-loading,
diagnostic, bounded-stage, reset or continuation mode. Sound remains enabled;
no full-length WAV is written. Only the parent operator launches this driver.
"""
import argparse
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import sys
import time

from continuity import ContinuityMonitor
from infrastructure import derive, sha

HERE = Path(__file__).resolve().parent
COMMIT = '9d0293255f759e2ef538429827c405714d16f093'
OVERLAY_SHA = 'c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2'


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def write_json(path, value):
    path = Path(path)
    temporary = path.with_name(path.name + '.pending')
    temporary.write_text(json.dumps(value, sort_keys=True, indent=2) + '\n')
    temporary.replace(path)


def append_json(path, value):
    with Path(path).open('a') as stream:
        stream.write(json.dumps(value, sort_keys=True) + '\n')


def verify_sources(root, inventory):
    checked = total = 0
    for name, record in inventory['files'].items():
        path = root / name
        if not path.is_file() or path.stat().st_size != record['bytes'] or digest(path) != record['sha256']:
            raise ValueError('R06 source identity mismatch: ' + name)
        checked += 1
        total += record['bytes']
    return dict(files=checked, bytes=total, all_match=True)


def preflight(args):
    root = args.source_root.resolve()
    output = args.output.resolve()
    if output == root or root in output.parents or output.exists():
        raise ValueError('Choose a new output directory outside the immutable source tree')
    provenance = json.loads(args.source_receipt.read_text())
    if (provenance.get('status') != 'PASS' or provenance.get('baseline_commit_reference') != COMMIT or
            provenance.get('architecture_generated') is not False or
            Path(provenance['root']).resolve() != root):
        raise ValueError('Normal exact-R06 reconstruction receipt required')
    archive = Path(provenance['inventory'])
    packed = archive.read_bytes()
    unpacked = gzip.decompress(packed)
    if sha(packed) != provenance['inventory_compressed_sha256'] or sha(unpacked) != provenance['inventory_json_sha256']:
        raise ValueError('Original R06 inventory identity mismatch')
    inventory = json.loads(unpacked)
    source_check = verify_sources(root, inventory)
    build_path = args.build_receipt or args.cue.parent / 'rebuild_receipt.json'
    build = json.loads(build_path.read_text())
    if (build.get('status') != 'BUILT_REQUIRES_NATIVE_VALIDATION' or
            build.get('diagnostic_initialization') is not None or
            build.get('phase567_acceleration') is not True or
            build.get('frozen_r03_baseline') is not False):
        raise ValueError('A successful ordinary R06 production build is required')
    disc_files = [args.cue.parent / match.group(1) for match in
                  re.finditer(r'^\s*FILE\s+"([^"]+)"\s+', args.cue.read_text(), re.M)]
    if not disc_files:
        raise ValueError('Production CUE contains no quoted FILE records')
    for path in (args.elf, args.cue, *disc_files):
        if digest(path) != build['artifacts'][path.name]['sha256']:
            raise ValueError('Production artifact does not match build receipt: ' + str(path))
    if build['supplementary_resources']['S2CPU.BIN']['sha256'] != OVERLAY_SHA:
        raise ValueError('Production overlay is not the accepted original R06 overlay')
    for name, value in build['compiled_source_identity'].items():
        if inventory['files'].get(name, {}).get('sha256') != value:
            raise ValueError('Build includes a source outside exact R06: ' + name)
    products, derivation = derive(root)
    for name, raw in products.items():
        if (HERE / 'runtime' / name).read_bytes() != raw:
            raise ValueError('Frozen local observer derivation differs: ' + name)
    evidence = dict(source_receipt=str(args.source_receipt.resolve()),
                    source_receipt_sha256=digest(args.source_receipt),
                    inventory=str(archive), inventory_sha256=digest(archive),
                    build_receipt=str(build_path.resolve()), build_receipt_sha256=digest(build_path),
                    baseline_commit=COMMIT, source_check_before=source_check,
                    derivation=derivation)
    return inventory, evidence


def load_runtime():
    directory = HERE / 'runtime'
    for name in ('controller', 'native_reader', 'transport', 'run_route'):
        spec = importlib.util.spec_from_file_location(name, directory / (name + '.py'))
        module = importlib.util.module_from_spec(spec)
        sys.modules[name] = module
        spec.loader.exec_module(module)
    return sys.modules['run_route']


class EvidenceStore:
    """Keep primary milestones; prune only this run's parsed auxiliary F5 copies."""
    def __init__(self, output, checkpoint_budget_mib):
        self.output = output
        self.native = output / 'native'
        self.directory = self.native / 'milestones'
        self.directory.mkdir()
        self.budget = checkpoint_budget_mib * 1024 * 1024
        self.auxiliary = {}
        self.events = []
        self.awaiting_after = []
        self.after_image_index = 0
        self.deleted = 0
        self.reclaimed = 0

    def checkpoint(self, row, label):
        source = Path(row['file']) if row.get('file') else self.native / 'checkpoints/latest_verified.mc0'
        if source.parent.resolve() != (self.native / 'checkpoints').resolve() or source.is_symlink():
            raise ValueError('Checkpoint is not an owned native observer copy')
        if digest(source) != row['sha256']:
            raise ValueError('Milestone checkpoint changed before preservation')
        path = self.directory / (label + '.mc0')
        if path.exists():
            raise ValueError('Milestone filename already used')
        os.link(source, path)
        return dict(file=str(path), sha256=row['sha256'], bytes=path.stat().st_size)

    def note(self, row):
        if row.get('file'):
            path = Path(row['file'])
            if path.parent.resolve() != (self.native / 'checkpoints').resolve():
                raise ValueError('Unowned auxiliary checkpoint path')
            self.auxiliary[str(path)] = dict(sha256=row['sha256'], bytes=path.stat().st_size)
        if self.awaiting_after:
            after = self.checkpoint(row, 'after_image_%04d' % self.after_image_index)
            self.after_image_index += 1
            for event in self.awaiting_after:
                append_json(self.output / 'visual_brackets.jsonl', dict(event,
                            after_f5=after, after_observation=dict(row)))
            self.awaiting_after.clear()
        self.prune(row.get('file'))

    def milestone(self, event, row):
        index = len(self.events)
        name = event['milestone']
        if event.get('phase') is not None:
            name += '_phase_' + str(event['phase'])
        checkpoint = self.checkpoint(row, '%03d_%s' % (index, name))
        record = dict(event, checkpoint=checkpoint, observation=dict(row))
        self.events.append(record)
        append_json(self.output / 'continuity_milestones.jsonl', record)
        return record

    def screenshot(self, artifact, row, requests):
        path = Path(artifact['file'])
        if path.parent.resolve() != (self.native / 'snaps').resolve() or digest(path) != artifact['sha256']:
            raise ValueError('Screenshot is not the complete owned F9 output')
        record = dict(screenshot=artifact, requested_milestones=requests,
                      before_observation=dict(row), bracket_kind='F5 then ordinary F9 then next F5')
        self.awaiting_after.append(record)
        append_json(self.output / 'visual_captures.jsonl', record)

    def prune(self, current):
        total = sum(item['bytes'] for item in self.auxiliary.values())
        for name, item in list(self.auxiliary.items()):
            if total <= self.budget and shutil.disk_usage(self.output).free >= 32 * 1024 * 1024:
                break
            if name == current:
                continue
            path = Path(name)
            if path.is_symlink() or path.parent.resolve() != (self.native / 'checkpoints').resolve():
                raise ValueError('Refusing to prune an unowned checkpoint')
            if not path.is_file() or digest(path) != item['sha256']:
                raise ValueError('Auxiliary checkpoint changed before pruning')
            append_json(self.output / 'checkpoint_cleanup.jsonl', dict(file=name, **item,
                        reason='Parsed auxiliary F5; JSON observation and primary milestone links remain'))
            path.unlink()
            total -= item['bytes']
            self.deleted += 1
            self.reclaimed += item['bytes']
            del self.auxiliary[name]


def parse_args(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('source-root', 'source-receipt', 'cue', 'elf', 'runtime', 'bios', 'output'):
        parser.add_argument('--' + name, required=True, type=Path)
    parser.add_argument('--build-receipt', type=Path)
    parser.add_argument('--maximum-host-seconds', type=float, default=14400)
    parser.add_argument('--fast-forward', type=float, default=10)
    parser.add_argument('--checkpoint-budget-mib', type=int, default=128)
    parser.add_argument('--prepare-only', action='store_true')
    args = parser.parse_args(argv)
    if not 30 <= args.maximum_host_seconds <= 14400 or not 1 <= args.fast_forward <= 32:
        parser.error('Timeout must be 30..14400 seconds and fast-forward 1..32')
    if not 16 <= args.checkpoint_budget_mib <= 512:
        parser.error('Checkpoint budget must be 16..512 MiB')
    args.record_audio = False
    args.verify_restart = True
    args.stop_after_phase = args.stop_after_tick = None
    args.diagnostic_initialization = False
    args.continue_interrupted_run = None
    return args


def run(args):
    sys.dont_write_bytecode = True
    inventory, provenance = preflight(args)
    base = load_runtime()
    monitor = ContinuityMonitor()
    original_prepare = base.prepare
    original_controller = base.Controller
    output = args.output.resolve()
    store = None

    def prepare(native_args):
        nonlocal store
        out, native, reader, command, plan = original_prepare(native_args)
        if command[command.index('-sound') + 1] != '1' or '-soundrecord' in command or '-command.load_state' in command:
            raise ValueError('Unexpected sound, recording or state-load command')
        # A fresh home has no prior state; additionally unbind the load key.
        command[-1:-1] = ['-command.load_state', '']
        for path in (args.source_receipt, Path(provenance['inventory']), Path(provenance['build_receipt'])):
            plan['input_sha256'][str(path.resolve())] = digest(path)
        for path in (HERE / 'runtime').rglob('*'):
            if path.is_file() and '__pycache__' not in path.parts:
                plan['input_sha256'][str(path)] = digest(path)
        wrapper = out / 'continuity_sources'
        wrapper.mkdir()
        for name in ('run_continuity.py', 'continuity.py', 'infrastructure.py', 'test_continuity.py', 'test_driver.py'):
            source = HERE / name
            if source.exists():
                shutil.copy2(source, wrapper / name)
                plan['input_sha256'][str(source)] = digest(source)
        plan.update(continuity_contract='normal-R06-seven-stages-credits-menu-new-game-1',
                    sound_enabled=True, full_audio_recording=False, source_provenance=provenance)
        write_json(out / 'plan.json', plan)
        write_json(native / 'command.json', dict(command=command, fast_forward=args.fast_forward, **plan))
        write_json(out / 'source_binding_before.json', provenance)
        store = EvidenceStore(out, args.checkpoint_budget_mib)
        return out, native, reader, command, plan

    class Controller(original_controller):
        def __init__(self, *values, **kwargs):
            super().__init__(*values, **kwargs)
            self.images = []

        @property
        def screenshot_pending(self):
            return bool(self.images)

        def screenshot_done(self, artifact, row):
            store.screenshot(artifact, row, list(self.images))
            self.images.clear()

        def observe(self, row):
            store.note(row)
            for milestone in monitor.observe(row):
                record = store.milestone(milestone, row)
                self.images.append(dict(milestone=record['milestone'], phase=record.get('phase'),
                                        checkpoint=record['checkpoint']))
            actions = super().observe(row)
            write_json(output / 'continuity_progress.json', dict(monitor=monitor.summary(),
                       controller_phase=self.phase, last_observation=row,
                       pending_milestone_images=len(self.images)))
            return actions

        def restart(self, row):
            monitor.begin_restart()
            return super().restart(row)

        def summary(self):
            result = super().summary()
            result['continuity'] = monitor.summary()
            return result

    base.prepare = prepare
    base.Controller = Controller
    code = base.run(args)
    if args.prepare_only:
        return code
    raw = json.loads((output / 'controller_result.json').read_text())
    after = None
    failure = raw.get('failure')
    try:
        after = verify_sources(args.source_root.resolve(), inventory)
    except Exception as error:
        failure = str(error)
    complete = monitor.summary()['completed']
    if not complete and not failure:
        failure = 'Native runner ended without complete continuity evidence'
    result = dict(format='edrandy-r06-continuous-native-1', passed=bool(raw['passed'] and complete and not failure),
                  failure=failure, native_route_result_sha256=digest(output / 'controller_result.json'),
                  source_provenance=provenance, source_check_after=after,
                  continuity=monitor.summary(), state_loads=False, emulated_memory_writes=False,
                  state_bytes_modified=False, uninterrupted_single_process=True,
                  sound_enabled=True, full_audio_recording=False, physical_saturn_tested=False,
                  checkpoint_cleanup=dict(deleted_auxiliary_files=store.deleted,
                                          accounted_auxiliary_bytes=store.reclaimed),
                  scope='Observed normal Saturn-emulator execution, all stages, original credits, menu and new F1; no full visual/audio equivalence claim')
    write_json(output / 'continuity_result.json', result)
    print(json.dumps({key: result[key] for key in ('passed', 'failure', 'continuity')}, indent=2), flush=True)
    return 0 if result['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(run(parse_args()))
