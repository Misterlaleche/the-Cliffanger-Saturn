#!/usr/bin/env python3
"""Prepare the R07 text checkpoint and stream its source/evidence ZIP.

Default / --preflight: read-only inventory, source pins, and live receipt gates.
--stage: write a complete UTF-8 prepared_tree and its local delta; no Git calls.
--verify-stage: verify that prepared tree without changing it.
--archive: require complete gates, matching staging, and a verified Git receipt;
           stream R06 ZIP members plus R07 evidence, then verify the final ZIP.

No mode modifies production ROOT, R06 inputs, compiler gates, or native receipts.
No mode launches an emulator or performs Git/network operations. Only the
minimal comparison/patch subset is extracted for portable verification.
"""
from __future__ import annotations

import argparse
from contextlib import contextmanager
from dataclasses import dataclass
from datetime import datetime, timezone
import difflib
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

sys.dont_write_bytecode = True
REPOSITORY = 'Misterlaleche/the-Cliffanger-Saturn'
R06_COMMIT = '9d0293255f759e2ef538429827c405714d16f093'
R06_TREE = 'd7327d408545fe871089d359ed9894dd9be5d17f'
R06_ZIP_SHA = '7352c149a718b09fe965fe0eb873cbe00f497f1a300de789d208f7b8e65a3bb2'
R06_OVERLAY_SHA = 'c941847c99624e6b12bcf348cdf26deb12ae6e424e2bd90d22b29cee02e204f2'
SPLIT_OVERLAY_SHA = 'cce738de1e7e4ba12ba0a99b4c80aa58a5e3d95c19e348ed2372ef4bd114d979'
R07_OVERLAY_SHA = 'f36f3efce777ed76b09232146983038b49b1ab71c474d92c401fd023423b27e6'
TEXT_SUFFIXES = {'.json', '.jsonl', '.log', '.txt', '.csv', '.tsv', '.stderr',
                 '.cfg', '.ini', '.md', '.map', '.py', '.c', '.h', '.inc',
                 '.diff', '.patch', '.lst'}
EXCLUDE_DIRS = {'__pycache__', '.git', 'tmp', 'app_objects', 'sdk_objects',
                'phase34_objects', 'tracks', 'cd', 'collision_support'}
R04_EXISTING = ('phase567/cpu/er567_collision.inc', 'phase567/cpu/er567_scroll.inc',
                'phase567/cpu/er567_board.c', 'phase567/cpu/er567_overlay.c')
R06_EXISTING = ('phase567/cpu/er567_overlay.c', 'phase567/cpu/er567_actor_full.inc')
R07_NEW = ('phase567/cpu/er567_actor_words.inc', 'tools/phase567_perf/gen_actor_words.py',
           'tools/phase567_perf/actor_words_probe.c', 'tests/test_stage567_actor_words.py')


def require(condition, message):
    if not condition:
        raise ValueError(message)


def encoded(value):
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=False)+'\n').encode('utf-8')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def file_sha(path):
    with Path(path).open('rb') as source:
        return hashlib.file_digest(source, 'sha256').hexdigest()


def git_blob(data):
    return hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()


def text_bytes(data, name):
    require(b'\0' not in data, 'NUL in text checkpoint member: '+name)
    data.decode('utf-8')
    return data


def safe_name(name):
    path = PurePosixPath(name)
    require(bool(name) and not path.is_absolute() and '..' not in path.parts
            and '\\' not in name and not name.endswith('/'), 'Unsafe member: '+name)
    lower = path.name.lower()
    require(path.suffix.lower() not in {'.cue', '.iso', '.so', '.dll', '.exe'},
            'Excluded disc/runtime file: '+name)
    require(lower not in {'program.bin', 'mpr-17933.bin', '04-mpr-17933.bin',
                          'game.bin', 'game.ip.bin', 'generator_input.bin', 'mednafen'},
            'Excluded ROM/BIOS/runtime file: '+name)
    require(path.suffix.lower() != '.bin' or lower == 's2cpu.bin'
            or (lower == 'bench.bin' and path.parent.name == 'diagnostic'),
            'Only verified overlay/diagnostic fixture BIN files are admitted: '+name)
    return name


def content_id(files):
    return sha(encoded({path:sha(data) for path,data in sorted(files.items())}))


def git_tree_id(files):
    root = {}
    for path,data in files.items():
        parts = path.split('/'); node = root
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        node[parts[-1]] = git_blob(data)
    def descend(node):
        entries = []
        for name,value in node.items():
            folder = isinstance(value, dict)
            digest = descend(value) if folder else value
            order = name.encode()+(b'/' if folder else b'')
            record = (b'40000' if folder else b'100644')+b' '+name.encode()+b'\0'+bytes.fromhex(digest)
            entries.append((order, record))
        data = b''.join(record for _,record in sorted(entries))
        return hashlib.sha1(b'tree '+str(len(data)).encode()+b'\0'+data).hexdigest()
    return descend(root)


@dataclass(frozen=True)
class Member:
    size: int
    digest: str
    mode: int = 0o644
    zip_name: str | None = None
    path: Path | None = None
    data: bytes | None = None


class Builder:
    def __init__(self, args):
        self.args = args
        self.root, self.work, self.r06 = args.root.resolve(), args.work.resolve(), args.r06.resolve()
        self.output = args.output.resolve()
        self.zip_path = args.base_zip.resolve()
        require(file_sha(self.zip_path) == R06_ZIP_SHA, 'Accepted R06 ZIP identity differs')
        self.archive = zipfile.ZipFile(self.zip_path)
        infos = self.archive.infolist()
        require(len({i.filename for i in infos}) == len(infos), 'Duplicate R06 ZIP members')
        base_manifest = json.loads(self.archive.read('FILES_SHA256.json'))['files']
        require(set(base_manifest) == {i.filename for i in infos}-{'FILES_SHA256.json'},
                'R06 ZIP inventory differs from its manifest')
        self.base = {}
        for info in infos:
            name = safe_name(info.filename)
            mode = (info.external_attr >> 16) & 0o777
            if name == 'FILES_SHA256.json':
                digest = sha(self.archive.read(name))
            else:
                pin = base_manifest[name]
                require(pin['bytes'] == info.file_size and int(pin['mode'], 8) == mode,
                        'R06 member metadata differs: '+name)
                digest = pin['sha256']
            self.base[name] = Member(info.file_size, digest, mode, zip_name=name)
        self.members = dict(self.base)
        self.stage_names = set()
        self.parent_files = {}
        self.sources = {}
        self.pending = []
        self.gates = {}
        self.retention = {}
        self.native_pairs = []
        self.native_results = []
        self.patch_specs = []
        self.integration = None
        self._load_parent()
        # These originals remain explicit historical manifests after replacement.
        self.preserve('FILES_SHA256.json')
        self.preserve('CHECKPOINT_SHA256.json')
        self.preserve('CHANGES_SHA256.json')
        self.preserve('R06_FILES_SHA256.json')

    @contextmanager
    def open_member(self, member):
        if member.data is not None:
            with io.BytesIO(member.data) as source:
                yield source
        elif member.path is not None:
            with member.path.open('rb') as source:
                yield source
        else:
            with self.archive.open(member.zip_name) as source:
                yield source

    def data(self, name):
        member = self.members[name]
        with self.open_member(member) as source:
            data = source.read()
        require(len(data) == member.size and sha(data) == member.digest,
                'Member changed during capture: '+name)
        return data

    def _load_parent(self):
        receipt = json.loads((self.r06/'github_final_receipt.json').read_bytes())
        require(receipt['commit_sha'] == R06_COMMIT and receipt['tree_sha'] == R06_TREE,
                'R06 Git receipt identity differs')
        prepared = self.r06/'github_final/prepared_tree'
        for entry in receipt['files']:
            name = entry['path']
            require(name in self.base, 'R06 text file absent from ZIP: '+name)
            data = text_bytes((prepared/name).read_bytes(), name)
            require(sha(data) == entry['local_sha256'] == entry['remote_sha256'] == self.base[name].digest,
                    'R06 prepared/remote/archive identity differs: '+name)
            require(git_blob(data) == entry['git_blob_sha'] and len(data) == entry['bytes'],
                    'R06 Git blob differs: '+name)
            self.parent_files[name] = data
        require(git_tree_id(self.parent_files) == R06_TREE, 'R06 prepared Git tree differs')
        self.stage_names.update(self.parent_files)

    def preserve(self, name):
        if name not in self.base:
            return
        destination = 'evidence/r07/preserved_r06/'+name
        member = self.base[name]
        if destination in self.members:
            require(self.members[destination].digest == member.digest,
                    'Conflicting retained R06 original: '+name)
        self.members[destination] = member
        if PurePosixPath(destination).suffix.lower() in TEXT_SUFFIXES:
            text_bytes(self.data(destination), destination)
            self.stage_names.add(destination)
        self.retention[name] = destination

    def put(self, name, member, is_text=True):
        safe_name(name)
        if name in self.base and self.base[name].digest != member.digest:
            self.preserve(name)
        if name.startswith('r06_working/') and name in self.base:
            require(self.base[name].digest == member.digest, 'Historical working content changed')
        self.members[name] = member
        if is_text:
            text_bytes(self.data(name), name)
            self.stage_names.add(name)

    def put_bytes(self, name, data, is_text=True, mode=0o644):
        self.put(name, Member(len(data), sha(data), mode, data=data), is_text)

    def pin_path(self, path):
        path = Path(path).resolve()
        before = path.stat()
        digest = file_sha(path)
        after = path.stat()
        require((before.st_size, before.st_mtime_ns) == (after.st_size, after.st_mtime_ns),
                'Input changed while hashing: '+str(path))
        pin = {'bytes':before.st_size, 'sha256':digest}
        if str(path) in self.sources:
            require(self.sources[str(path)] == pin, 'Input changed across capture: '+str(path))
        self.sources[str(path)] = pin
        return Member(before.st_size, digest, before.st_mode & 0o777, path=path)

    def add(self, source, destination, required=True, is_text=None):
        source = Path(source)
        if not source.is_file():
            if required:
                self.pending.append(str(source))
            return False
        if is_text is None:
            is_text = source.suffix.lower() in TEXT_SUFFIXES
        self.put(destination, self.pin_path(source), is_text)
        return True

    def work_file(self, relative, required=True, is_text=None):
        return self.add(self.work/relative, 'evidence/r07/'+relative, required, is_text)

    def json_file(self, relative, predicate=None, required=True, gate=None):
        if not self.work_file(relative, required, True):
            return None
        value = json.loads(self.data('evidence/r07/'+relative))
        if predicate:
            require(predicate(value), 'Gate failed: '+relative)
        if gate:
            self.gates[gate] = {'passed':True, 'receipt':'evidence/r07/'+relative}
        return value

    def text_tree(self, relative, required=True, recursive=True):
        source = self.work/relative
        if not source.is_dir():
            if required:
                self.pending.append(str(source))
            return
        paths = source.rglob('*') if recursive else source.iterdir()
        for path in sorted(paths):
            local = path.relative_to(source)
            if any(part in EXCLUDE_DIRS for part in local.parts):
                continue
            if path.is_file() and path.suffix.lower() in TEXT_SUFFIXES:
                self.add(path, 'evidence/r07/'+relative+'/'+local.as_posix(), is_text=True)

    def source_for(self, relative, digest):
        filename = Path(relative).name
        choices = [self.root/relative, self.work/'profile/source_snapshot'/relative,
                   self.work/'baseline_audit/r06_cpu_originals'/filename,
                   self.work/'memory/split_direct/phase567/cpu'/filename,
                   self.work/'memory/combined/phase567/cpu'/filename,
                   self.work/'memory/baseline/phase567/cpu'/filename]
        for path in choices:
            if path.is_file() and file_sha(path) == digest:
                return self.pin_path(path)
        archived = 'changes/'+relative
        if archived in self.base and self.base[archived].digest == digest:
            return self.base[archived]
        raise ValueError('No pinned source for '+relative+' / '+digest)

    def collect_sources(self):
        receipt = self.json_file('integration.json', required=True)
        if receipt is None:
            return
        rows = receipt['files']
        require(len(rows) == 6 and {r['path'] for r in rows} == set(R06_EXISTING+R07_NEW),
                'R07 must contain exactly the six integrated files')
        require(receipt['expected_overlay_sha256'] == R07_OVERLAY_SHA
                and receipt['expected_overlay_bytes'] == 24216 and receipt['margin_bytes'] == 360,
                'R07 integration package pin differs')
        self.integration = receipt
        for row in rows:
            relative = row['path']; old_name = 'changes/'+relative
            if relative in R06_EXISTING:
                require(old_name in self.base and self.base[old_name].digest == row['r06_sha256'],
                        'R06 replacement input differs: '+relative)
            else:
                require(old_name not in self.base and row['r06_sha256'] is None,
                        'Expected added R07 source is not new: '+relative)
            member = self.pin_path(self.root/relative)
            require(member.digest == row['sha256'] and member.size == row['bytes'],
                    'Integrated R07 source differs: '+relative)
            self.put(old_name, member, True)
        self.work_file('split_integration.json')
        expected = set(json.loads(self.archive.read('CHANGES_SHA256.json'))['files']) | set(R07_NEW)
        actual = {n.removeprefix('changes/') for n in self.members if n.startswith('changes/')}
        require(actual == expected and len(actual) == 37, 'Current source union must have 37 files')
        for relative in sorted(actual):
            member = self.pin_path(self.root/relative)
            require(member.digest == self.members['changes/'+relative].digest,
                    'Cumulative source union differs from ROOT: '+relative)
        self.gates['six_integrated_files'] = {'passed':True, 'replaced':2, 'added':4,
                                              'cumulative_source_files':37}

    def collect_documents(self):
        documents = self.args.documents.resolve()
        for filename in ('README.md', 'README_R07.md'):
            self.add(documents/filename, filename, is_text=True)
        for filename in ('adoption_decision.json', 'final_summary.json'):
            destination = 'evidence/r07/final_documents/'+filename
            if not self.add(documents/filename, destination, is_text=True):
                continue
            value = json.loads(self.data(destination))
            require(isinstance(value, dict), 'Final document must be a JSON object: '+filename)
            if filename == 'adoption_decision.json':
                require(value.get('decision') == 'adopted_as_incremental_source_checkpoint',
                        'Final source adoption is not recorded')
            else:
                require(value.get('passed') is True and value.get('complete') is True,
                        'Final summary is not complete/passing')
            self.gates[filename.removesuffix('.json')] = {'passed':True, 'receipt':destination}
        if self.args.report:
            self.add(self.args.report, self.args.report.name, is_text=True)

    def collect_gates(self):
        self.json_file('final_tests/summary.json', lambda d:
            d.get('passed') is True and d.get('complete') is True
            and d.get('tests') == 197 and d.get('modules') == 43
            and all(d.get(k, 0) == 0 for k in ('failures','errors','skipped','unexpected_successes')),
            gate='original_full_suite')
        test_pins = self.json_file('final_tests/source_receipt.json')
        if test_pins:
            before, after = test_pins['source_sha256_before'], test_pins['source_sha256_after']
            require(before == after, 'Final test protected inputs changed')
            for group in after.values():
                for relative,digest in group.items():
                    require(self.pin_path(self.root/relative).digest == digest,
                            'Protected test input changed: '+relative)
        self.json_file('routes/summary.json', lambda d:
            d.get('passed') is True and d.get('source_unchanged_during_validation') is True,
            gate='six_host_routes')
        audit = self.json_file('final_source_audit/report.json', lambda d:
            d.get('passed') is True and all(d.get('checks', {}).values()), gate='final_source_audit')
        if audit:
            require(set(audit['diff']['modified']) == set(R06_EXISTING)
                    and set(audit['diff']['added']) == set(R07_NEW), 'Final source audit delta differs')
            expected = audit['observed_manifest']['sha256']
            require(self.pin_path(self.work/'final_source_audit/source_sha256.json').digest == expected,
                    'Final source audit manifest changed')
        self.json_file('review/independent_checks.json', lambda d:
            d.get('result') == 'PASS' and d.get('exact_B_kernel_delta') is True
            and d.get('routing_pcs_checked', 0) >= 1048576, gate='independent_source_review')
        self.json_file('review/combined_verification.json', lambda d:
            d.get('exact_A_plus_B') is True and d.get('frozen_original_matches_A') is True,
            gate='independent_combination_review')
        self.json_file('review/final_review.json', lambda d:
            d.get('passed') is True or d.get('result') == 'PASS', gate='independent_final_review')
        self.json_file('profile/profile_result.json', lambda d: d.get('passed') is True,
                       gate='diagnostic_profile_state')
        self.json_file('profile/native_linkage_check.json', lambda d: d.get('passed') is True,
                       gate='diagnostic_profile_linkage')
        self.json_file('profile/environment_qualification.json', lambda d:
            d.get('numeric_ffspeed_equality') is True
            and d.get('original_strict_comparator_pass_claimed') is False
            and d.get('original_strict_literal_command_requirement_satisfied') is False
            and d.get('production_gain_claim') is False, gate='profile_literal_command_qualification')
        for filename in ('red.log', 'green.log', 'oracle.log'):
            self.work_file('actor_words/'+filename)
        names = {'evidence/r07/actor_words/'+n for n in ('red.log','green.log','oracle.log')}
        if names.issubset(self.members):
            red = self.data('evidence/r07/actor_words/red.log').decode()
            green = self.data('evidence/r07/actor_words/green.log').decode()
            oracle = self.data('evidence/r07/actor_words/oracle.log').decode()
            require('FAILED (failures=1)' in red and 'Immutable MOVE.W' in red,
                    'Expected original actor-word RED evidence missing')
            require(re.search(r'Ran 4 tests\b', green) and '\nOK\n' in green,
                    'Four actor-word tests did not pass')
            require('UNCHANGED ORIGINAL ORACLE PASS' in oracle,
                    'Original full actor oracle did not pass')
            self.gates['actor_words_red_green_oracle'] = {'passed':True, 'new_tests':4}

    def collect_build(self, relative, overlay_sha, required=True):
        directory = self.work/relative
        receipt = self.json_file(relative+'/rebuild_receipt.json', required=required)
        if receipt is None:
            return
        self.json_file(relative+'/memory_admission.json', lambda d: d.get('passed') is True)
        package = self.json_file(relative+'/resources/S2CPU.manifest.json', lambda d:
            d.get('package_sha256') == overlay_sha and d.get('context_abi_version') == 3
            and d.get('context_bytes') == 48 and d.get('required_block_bytes', 99999) <= 24576)
        if package:
            source = directory/'resources/S2CPU.BIN'
            if self.add(source, 'evidence/r07/'+relative+'/resources/S2CPU.BIN', is_text=False):
                require(file_sha(source) == overlay_sha and source.stat().st_size == package['file_bytes'],
                        'Actual overlay differs: '+relative)
                if overlay_sha == R07_OVERLAY_SHA:
                    require(package['file_bytes'] == package['required_block_bytes'] == 24216,
                            'R07 overlay size differs: '+relative)
        self.text_tree(relative, recursive=False)
        for filename in ('game.elf', 'game.map', 'game.raw'):
            if filename not in receipt.get('artifacts', {}):
                self.pending.append(relative+' artifact receipt '+filename)
                continue
            path = directory/filename
            if self.add(path, 'evidence/r07/'+relative+'/'+filename):
                pin = receipt['artifacts'][filename]
                require(path.stat().st_size == pin['bytes'] and file_sha(path) == pin['sha256'],
                        'Linked build artifact differs: '+str(path))
        self.add(directory/'game.res', 'evidence/r07/'+relative+'/game.res', required=False, is_text=False)
        for sub in ('resources', 'diagnostic'):
            self.text_tree(relative+'/'+sub, required=False, recursive=True)
        diagnostic = receipt.get('diagnostic_initialization')
        if isinstance(diagnostic, dict) and diagnostic.get('bench_bin_sha256'):
            fixture = directory/'diagnostic/BENCH.BIN'
            if self.add(fixture, 'evidence/r07/'+relative+'/diagnostic/BENCH.BIN', is_text=False):
                require(file_sha(fixture) == diagnostic['bench_bin_sha256'],
                        'Diagnostic checkpoint fixture differs: '+relative)
        for filename in ('phase567_overlay.elf', 'er567_overlay.o', 'frozen_overlay.o', 'phase34_overlay.o'):
            self.add(directory/'resources'/filename, 'evidence/r07/'+relative+'/resources/'+filename,
                     required=False, is_text=False)
        for source,digest in receipt.get('compiled_source_identity', {}).items():
            if source.startswith('phase567/cpu/'):
                self.put('evidence/r07/'+relative+'/sources/'+source,
                         self.source_for(source, digest), True)
        self.gates[relative] = {'passed':package is not None, 'overlay_sha256':overlay_sha,
                               'linked_source_receipt':'evidence/r07/'+relative+'/rebuild_receipt.json'}

    def collect_retry_link(self):
        original_name = 'evidence/r07/bench/split_f7/rebuild_receipt.json'
        retry_name = 'evidence/r07/bench/split_f7_retry/rebuild_receipt.json'
        if original_name not in self.members or retry_name not in self.members:
            return
        original = json.loads(self.data(original_name)); retry = json.loads(self.data(retry_name))
        link = retry['disc_only_rebuild']
        require(link['original_receipt_sha256'] == sha(self.data(original_name))
                and link['resident_and_overlay_recompiled'] is False
                and link['original_compilation_identity_preserved'] is True,
                'Split retry is not linked to the original compiled receipt')
        require(retry['compiled_source_identity'] == original['compiled_source_identity'],
                'Split retry compilation identities differ')
        for name in ('game.elf', 'game.raw', 'game.map'):
            require(retry['artifacts'][name] == original['artifacts'][name],
                    'Split retry changed linked artifact: '+name)
        self.gates['split_retry_original_build_linkage'] = {'passed':True,
            'original_receipt':original_name, 'retry_receipt':retry_name,
            'original_receipt_sha256':link['original_receipt_sha256']}

    def collect_native(self, relative, role='qualified', required=True):
        directory = self.work/relative
        summary = self.json_file(relative+'/benchmark_summary.json', required=required)
        if summary is None:
            return
        require(summary.get('passed') is True and summary.get('completed_jobs') == 600,
                'Native run is incomplete: '+relative)
        command = self.json_file(relative+'/native/command.json')
        if command is None:
            return
        argv = command['command']
        require(argv.count('-ffspeed') == 1, 'Missing or ambiguous native ff speed: '+relative)
        token = argv[argv.index('-ffspeed')+1]
        if role == 'qualified':
            require(token == '10', 'Strict native timing requires literal default token 10: '+relative)
        elif role == 'historical_unqualified':
            require(token == '10.0', 'The rejected first split run must retain its original token')
        self.text_tree(relative, recursive=False)
        self.text_tree(relative+'/sources', recursive=True)
        for name,digest in command.get('source_sha256', {}).items():
            path = directory/'sources'/name
            require(path.is_file() and self.pin_path(path).digest == digest,
                    'Native observer source differs: '+str(path))
        for filename in ('run.log', 'host_keys.c'):
            self.add(directory/'native'/filename, 'evidence/r07/'+relative+'/native/'+filename,
                     required=False, is_text=True)
        erb = summary['final_erb']
        self.add(directory/erb['file'], 'evidence/r07/'+relative+'/'+erb['file'], is_text=False)
        require(file_sha(directory/erb['file']) == erb['sha256']
                and (directory/erb['file']).stat().st_size == erb['bytes'], 'Final ERB changed: '+relative)
        capture = Path(summary['final_capture'])
        if self.add(capture, 'evidence/r07/'+relative+'/native/checkpoints/'+capture.name, is_text=False):
            require(file_sha(capture) == summary['final_capture_sha256'], 'Final native capture changed')
        snaps = directory/'native/snaps'
        if snaps.is_dir():
            for path in sorted(snaps.glob('*.png')):
                self.add(path, 'evidence/r07/'+relative+'/native/snaps/'+path.name, is_text=False)
        qualification = {'role':role, 'literal_ffspeed_token':token,
                         'original_strict_comparator_claim':role == 'qualified'}
        if role == 'historical_unqualified':
            qualification.update(qualified_timing_evidence=False,
                reason='First split attempt used literal 10.0. Retained as historical, unqualified evidence; use split_f7_native_retry for strict comparisons.')
        elif role == 'profile':
            qualification.update(qualified_timing_evidence=False,
                reason='Diagnostic state/profile observations only. See profile/environment_qualification.json; no original strict-comparator or production-speedup claim.')
        else:
            qualification['qualified_timing_evidence'] = True
        self.put_bytes('evidence/r07/'+relative+'/qualification.json', encoded(qualification))

    def compare_native_inputs(self):
        original = self.r06.parent/'cliffhanger-r05/compare_native.py'
        require(original.is_file(), 'Original compare_native.py is missing')
        require(file_sha(original) == self.base['verification_tools/compare_native.py'].digest,
                'Original strict native comparator changed')
        spec = importlib.util.spec_from_file_location('r07_unchanged_native_compare', original)
        tool = importlib.util.module_from_spec(spec); spec.loader.exec_module(tool)
        pairs = []
        for phase in (5,6,7):
            candidate = self.work/f'bench/combined_f{phase}_native'
            for kind in ('r04','r06'):
                if kind == 'r04':
                    source = self.r06.parent/f'cliffhanger-r05/bench/r04_f{phase}_native'
                    archived = f'evidence/native/r04_f{phase}'
                else:
                    source = self.r06/f'bench/actor_f{phase}_native'
                    archived = f'evidence/r06/native/actor_f{phase}'
                pairs.append((source, candidate, archived, f'evidence/r07/bench/combined_f{phase}_native'))
        pairs.append((self.work/'bench/split_f7_native_retry', self.work/'bench/combined_f7_native',
                      'evidence/r07/bench/split_f7_native_retry', 'evidence/r07/bench/combined_f7_native'))
        for control,candidate,control_name,candidate_name in pairs:
            required = ('benchmark_summary.json', 'benchmark_manifest.json', 'native/command.json', 'final.erb')
            missing = [str(p/n) for p in (control,candidate) for n in required if not (p/n).is_file()]
            if missing:
                self.pending.extend(missing)
                continue
            result = tool.compare(control, candidate)
            require(result.get('passed') is True and result.get('completed_jobs') == 600,
                    'Original strict comparison failed')
            # Paths in the generated receipt identify archive members, not a temporary extraction.
            result.update(control=control_name, candidate=candidate_name)
            self.native_results.append(result)
            self.native_pairs.append((control_name,candidate_name))
        if len(self.native_results) == 7:
            self.gates['seven_original_strict_native_comparisons'] = {'passed':True, 'comparisons':7}
        self.put_bytes('evidence/r07/validation/native_comparisons.json', encoded({
            'format':'r07-original-strict-native-comparisons-1',
            'passed':len(self.native_results) == 7, 'comparator_sha256':file_sha(original),
            'required_comparisons':7, 'completed_comparisons':len(self.native_results),
            'profile_excluded_from_strict_comparator_claim':True,
            'first_split_10_0_run_excluded_from_strict_comparator_claim':True,
            'results':self.native_results}))

    def collect_evidence(self):
        for relative in ('design.md','plan.md','run_final_tests.py','restage_split_diagnostic.py',
                         'routes_execution.json','routes_preflight.json','write_final_documents.py'):
            self.work_file(relative, required=False)
        self.work_file('github_base_verified.json')
        for relative in ('baseline_audit','final_tests','routes','review','final_source_audit',
                         'actor_words','memory'):
            self.text_tree(relative)
        self.text_tree('profile', recursive=False)
        for relative in ('profile/source_snapshot','profile/accepted_r06',
                         'profile/prior_tools','profile/report_history'):
            self.text_tree(relative)
        self.add(self.work/'profile/accepted_r06/final.erb',
                 'evidence/r07/profile/accepted_r06/final.erb', is_text=False)
        self.add(self.work/'routes/candidate', 'evidence/r07/routes/candidate', is_text=False)
        self.add(self.work/'baseline_audit/r06_host_control',
                 'evidence/r07/baseline_audit/r06_host_control', is_text=False)
        self.collect_build('profile/build01', R06_OVERLAY_SHA)
        # Keep the independent static link/receipt without its compiler scratch tree.
        self.text_tree('profile/static01', recursive=False)
        for filename in ('game.elf','game.res','board_profile.o'):
            self.add(self.work/'profile/static01'/filename,
                     'evidence/r07/profile/static01/'+filename, required=False, is_text=False)
        self.collect_native('profile/native01', role='profile')
        self.collect_build('bench/split_f7', SPLIT_OVERLAY_SHA)
        self.collect_build('bench/split_f7_retry', SPLIT_OVERLAY_SHA)
        self.collect_retry_link()
        self.collect_native('bench/split_f7_native', role='historical_unqualified')
        self.collect_native('bench/split_f7_native_retry')
        for phase in (5,6,7):
            self.collect_build(f'bench/combined_f{phase}', R07_OVERLAY_SHA)
            self.collect_native(f'bench/combined_f{phase}_native')
        self.collect_build('bench/combined_production', R07_OVERLAY_SHA)
        self.text_tree('bench', recursive=False)
        for variant in ('baseline','split_direct','actor_words_only','combined'):
            for filename in ('phase567_overlay.elf','er567_overlay.o','frozen_overlay.o',
                             'phase34_overlay.o','S2CPU.BIN'):
                self.add(self.work/'memory'/variant/'build'/filename,
                         f'evidence/r07/memory/{variant}/build/{filename}',
                         required=False, is_text=False)
        self.add(Path(__file__).resolve(), 'verification_tools/prepare_r07_checkpoint.py', is_text=True)

    def prepare_patches(self):
        specs = [('r04', R04_EXISTING, 'patches/r04_to_r07_existing_files.patch'),
                 ('r06', R06_EXISTING, 'patches/r06_to_r07_existing_cpu_files.patch')]
        for baseline,paths,name in specs:
            chunks = []
            original_names = {}
            for relative in paths:
                old_name = ('evidence/originals/'+relative if baseline == 'r04' else 'changes/'+relative)
                require(old_name in self.base, 'Original patch input is missing: '+old_name)
                member = self.base[old_name]
                destination = 'evidence/r07/originals/'+baseline+'/'+relative
                self.put(destination, member, True)
                original_names[relative] = destination
                with self.open_member(member) as source:
                    before = source.read()
                after = self.data('changes/'+relative)
                chunks.extend(difflib.unified_diff(before.decode().splitlines(True), after.decode().splitlines(True),
                                                   fromfile='a/'+relative, tofile='b/'+relative))
            self.put_bytes(name, ''.join(chunks).encode())
            self.patch_specs.append({'baseline':baseline,'patch':name,'originals':original_names})

    def stable_sources(self):
        for source,pin in self.sources.items():
            path = Path(source)
            require(path.is_file() and path.stat().st_size == pin['bytes'] and file_sha(path) == pin['sha256'],
                    'Captured source changed: '+source)

    def portable_checks(self, from_archive=None):
        """Extract only the small original-comparator and patch input subset."""
        require(len(self.native_pairs) == 7, 'All seven comparisons are required before portability checks')
        self.output.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(prefix='portable-', dir=self.output) as temporary:
            root = Path(temporary)
            def read(name):
                return from_archive.read(name) if from_archive is not None else self.data(name)
            def extract(name):
                safe_name(name)
                destination = root/name
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(read(name))
            comparator = 'verification_tools/compare_native.py'
            extract(comparator)
            directories = {name for pair in self.native_pairs for name in pair}
            for directory in sorted(directories):
                for filename in ('benchmark_summary.json','benchmark_manifest.json','native/command.json','final.erb'):
                    extract(directory+'/'+filename)
            comparisons = []
            for control,candidate in self.native_pairs:
                command = [sys.executable, '-B', str(root/comparator), str(root/control), str(root/candidate)]
                process = subprocess.run(command, capture_output=True, text=True)
                require(process.returncode == 0, 'Packaged original comparison failed: '+process.stderr)
                result = json.loads(process.stdout)
                require(result.get('passed') is True, 'Packaged comparison did not pass')
                result.update(control=control,candidate=candidate)
                comparisons.append(result)
            require(comparisons == self.native_results, 'Portable and live strict comparison results differ')
            patch_results = []
            for spec in self.patch_specs:
                apply_root = root/('apply_'+spec['baseline'])
                for relative,original in spec['originals'].items():
                    destination = apply_root/relative
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    destination.write_bytes(read(original))
                extract(spec['patch'])
                command = ['patch','--batch','--fuzz=0','-p1','-i',str(root/spec['patch'])]
                process = subprocess.run(command,cwd=apply_root,capture_output=True,text=True)
                require(process.returncode == 0, 'Portable patch failed: '+process.stdout+process.stderr)
                for relative in spec['originals']:
                    require((apply_root/relative).read_bytes() == read('changes/'+relative),
                            'Patched output differs: '+relative)
                patch_results.append({'baseline':spec['baseline'],'files':len(spec['originals']),
                                      'passed':True,'patch':spec['patch']})
            return {'format':'r07-portable-native-and-patch-verification-1','passed':True,
                    'original_comparator_sha256':sha(read(comparator)),
                    'native_comparisons':comparisons,'patches':patch_results,
                    'full_binary_archive_extraction':False,'emulator_run':False}

    def finish_text_metadata(self, portable):
        require(self.integration is not None, 'Integration receipt is required')
        self.put_bytes('evidence/r07/validation/portable_verification.json', encoded(portable))
        integrated = {row['path']:{'bytes':row['bytes'],'sha256':row['sha256'],
                                  'git_blob_sha':git_blob(self.data('changes/'+row['path']))}
                      for row in self.integration['files']}
        self.put_bytes('R07_FILES_SHA256.json', encoded({
            'format':'edrandy-r07-integrated-files-1','files':integrated}))
        retained = {}
        for path,data in self.parent_files.items():
            if self.members[path].digest == sha(data):
                retained[path] = path
            else:
                destination = 'evidence/r07/preserved_r06/'+path
                require(destination in self.members and self.members[destination].digest == sha(data),
                        'R06 original was not preserved: '+path)
                retained[path] = destination
        self.put_bytes('BASE_R06.json', encoded({
            'repository':REPOSITORY,'commit':R06_COMMIT,'tree':R06_TREE,
            'archive_sha256':R06_ZIP_SHA,'original_text_files':len(self.parent_files),
            'retained_original_paths':retained,
            'scope':'R06 manifests and evidence are historical. changes/ is the cumulative 37-file R04-to-R07 union.'}))
        self.put_bytes('R07_MANIFEST.json', encoded({
            'format':'edrandy-r07-source-checkpoint-1','source_checkpoint':'R07',
            'base_r06_commit':R06_COMMIT,'base_r06_tree':R06_TREE,'base_r06_archive_sha256':R06_ZIP_SHA,
            'integration_receipt':'evidence/r07/integration.json','integrated_files':6,
            'replaced_r06_files':list(R06_EXISTING),'added_files':list(R07_NEW),
            'current_change_files':37,'overlay_package_sha256':R07_OVERLAY_SHA,
            'overlay_package_bytes':24216,'overlay_reservation_bytes':24576,'overlay_margin_bytes':360,
            'context_abi_version':3,'context_bytes':48,
            'strict_native_comparisons':7,
            'qualified_split_control':'evidence/r07/bench/split_f7_native_retry',
            'historical_unqualified_split':'evidence/r07/bench/split_f7_native',
            'profile_qualification':'evidence/r07/profile/environment_qualification.json',
            'profile_original_strict_comparator_claim':False,
            'physical_saturn_tested':False,'playable_release':False,
            'git_publication_performed_by_builder':False,
            'patches':[spec['patch'] for spec in self.patch_specs]}))
        self.put_bytes('STAGING_STATUS_R07.json', encoded({
            'format':'edrandy-r07-staging-status-1','status':'PREPARED_LOCALLY_NOT_PUBLISHED',
            'final_inputs_complete':not self.pending,'pending_inputs':sorted(set(self.pending)),
            'repository':REPOSITORY,'branch':self.args.branch,
            'expected_parent_sha':self.args.expected_parent,'base_r06_commit':R06_COMMIT,
            'gate_evidence':self.gates,'publication_performed':False,
            'scope':'UTF-8 text staging only; final ZIP additionally requires a verified Git receipt matching this exact tree.'}))
        self.put_bytes('evidence/r07/staging/source_capture.json', encoded({
            'format':'edrandy-r07-source-capture-1','sources':self.sources,
            'base_archive_sha256':R06_ZIP_SHA,'all_r06_originals_retained':True}))
        changes = {name.removeprefix('changes/'):{'bytes':self.members[name].size,
                                                 'sha256':self.members[name].digest}
                   for name in sorted(self.members) if name.startswith('changes/')}
        require(len(changes) == 37, 'Unexpected cumulative change count')
        self.put_bytes('CHANGES_SHA256.json', encoded({
            'format':'edrandy-r07-incremental-union-1','base':'R04 complete source/reference union',
            'accepted_r06_commit':R06_COMMIT,'files':changes,
            'scope':'R06 33-file source union plus four new R07 files; two R06 files replaced. The six R07 integration entries are separately pinned.'}))
        manifest = {'format':'edrandy-r07-text-checkpoint-1',
                    'scope':'Complete current UTF-8 staging and retained historical text; excludes this manifest itself.',
                    'files':{name:{'bytes':self.members[name].size,'sha256':self.members[name].digest,
                                   'git_blob_sha':git_blob(self.data(name))}
                             for name in sorted(self.stage_names) if name != 'CHECKPOINT_SHA256.json'}}
        self.put_bytes('CHECKPOINT_SHA256.json', encoded(manifest))
        files = {name:self.data(name) for name in sorted(self.stage_names)}
        verify_text_files(files, self.parent_files)
        return files

    def collect(self):
        self.collect_sources()
        self.collect_documents()
        self.collect_gates()
        self.collect_evidence()
        self.compare_native_inputs()
        if self.integration is not None:
            self.prepare_patches()
        self.pending = sorted(set(self.pending))
        self.stable_sources()
        require(file_sha(self.zip_path) == R06_ZIP_SHA, 'R06 archive changed during collection')

    def write_stage(self, files):
        self.output.mkdir(parents=True, exist_ok=True)
        prepared = self.output/'prepared_tree'
        candidate = Path(tempfile.mkdtemp(prefix='prepared-', dir=self.output))
        try:
            for name,data in files.items():
                destination = candidate/name
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(data); destination.chmod(0o644)
            require(directory_files(candidate) == files, 'Written staging differs')
            verify_text_files(directory_files(candidate), self.parent_files)
            if prepared.exists():
                old = directory_files(prepared)
                history = self.output/'history'; history.mkdir(exist_ok=True)
                previous = history/content_id(old); count = 0
                while previous.exists():
                    count += 1; previous = history/(content_id(old)+'.'+str(count))
                os.replace(prepared, previous)
            os.replace(candidate, prepared)
        finally:
            if candidate.exists():
                shutil.rmtree(candidate)
        added = sorted(set(files)-set(self.parent_files))
        deleted = sorted(set(self.parent_files)-set(files))
        modified = sorted(path for path in files.keys() & self.parent_files.keys()
                          if files[path] != self.parent_files[path])
        allowed = {'README.md','CHANGES_SHA256.json','CHECKPOINT_SHA256.json'} | {'changes/'+p for p in R06_EXISTING}
        require(not deleted and set(modified).issubset(allowed), 'Unexpected R06 text delta')
        delta = {'format':'edrandy-r07-prepared-delta-1','repository':REPOSITORY,
                 'branch':self.args.branch,'expected_parent':self.args.expected_parent,
                 'accepted_r06_commit':R06_COMMIT,'initial_base_tree':R06_TREE,
                 'tree_content_sha256':content_id(files),'git_tree_sha':git_tree_id(files),
                 'file_count':len(files),'total_bytes':sum(map(len,files.values())),
                 'added':added,'modified':modified,'deleted':deleted,
                 'unchanged_parent_files':len(self.parent_files)-len(modified),
                 'all_r06_original_contents_retained':True,
                 'files':{name:{'bytes':len(data),'sha256':sha(data),'git_blob_sha':git_blob(data),
                                 'mode':'100644','type':'blob','source':str(prepared/name)}
                          for name,data in sorted(files.items())}}
        (self.output/'prepared_delta.json').write_bytes(encoded(delta))
        plan = upload_plan(files, self.parent_files, added+modified, prepared,
                           self.args.branch, self.args.expected_parent, delta['git_tree_sha'])
        (self.output/'upload_plan.json').write_bytes(encoded(plan))
        receipt = {'format':'edrandy-r07-staging-receipt-1',
                   'prepared_at_utc':datetime.now(timezone.utc).isoformat(),
                   'prepared_tree':str(prepared),'tree_content_sha256':delta['tree_content_sha256'],
                   'git_tree_sha':delta['git_tree_sha'],'file_count':len(files),
                   'total_bytes':delta['total_bytes'],'added':len(added),'modified':len(modified),'deleted':0,
                   'final_inputs_complete':True,'all_source_pins_stable':True,
                   'all_r06_original_contents_retained':True,'publication_performed':False,
                   'large_blob_count':len(plan['large_blobs']),'upload_batches':len(plan['batches']),
                   'portable_comparisons':7,'r04_patch_files':4,'r06_patch_files':2}
        self.stable_sources()
        (self.output/'staging_receipt.json').write_bytes(encoded(receipt))
        return receipt

    def require_git_receipt(self, files):
        path = self.args.git_receipt.resolve()
        require(path.is_file(), 'Verified final Git receipt required before ZIP: '+str(path))
        receipt = json.loads(path.read_bytes())
        require(receipt.get('repository') == REPOSITORY and receipt.get('branch') == self.args.branch,
                'Git receipt repository or branch differs')
        require(receipt.get('parent_sha') == self.args.expected_parent,
                'Git receipt expected parent differs')
        require(isinstance(receipt.get('commit_sha'), str)
                and re.fullmatch('[0-9a-f]{40}', receipt['commit_sha']), 'Git receipt commit SHA missing')
        require(receipt.get('tree_sha') == git_tree_id(files), 'Git receipt does not bind exact staged tree')
        require(receipt.get('all_tree_entries_match') is True and receipt.get('force_used') is False,
                'Git receipt must record complete tree verification and force=false')
        require(receipt.get('all_new_blobs_bytes_and_sha256_match') is True,
                'Git receipt must record exact uploaded-byte verification')
        if 'prepared_content_sha256' in receipt:
            require(receipt['prepared_content_sha256'] == content_id(files), 'Git prepared content pin differs')
        if 'files' in receipt:
            rows = receipt['files']
            require({row['path'] for row in rows} == set(files), 'Git receipt file inventory differs')
            for row in rows:
                data = files[row['path']]
                require(row['bytes'] == len(data)
                        and row['local_sha256'] == row['remote_sha256'] == sha(data)
                        and row['git_blob_sha'] == git_blob(data), 'Git receipt file identity differs')
        else:
            require(receipt.get('all_'+str(len(files))+'_sha256_match') is True,
                    'Git receipt needs per-file identities or the complete SHA-256 verification flag')
        self.add(path, 'evidence/checkpoints/r07_github_final_receipt.json', is_text=False)
        return receipt

    def write_archive(self, files):
        prepared = self.output/'prepared_tree'
        require(prepared.is_dir(), 'Complete staging must exist before final ZIP')
        require(directory_files(prepared) == files, 'Prepared tree differs; re-stage and re-verify Git first')
        verify_text_files(files, self.parent_files)
        git_receipt = self.require_git_receipt(files)
        manifest = {'format':'edrandy-r07-complete-archive-files-1',
                    'scope':'All ZIP members except this manifest itself; text checkpoint is separately pinned by CHECKPOINT_SHA256.json.',
                    'files':{name:{'bytes':member.size,'sha256':member.digest,'mode':oct(member.mode)}
                             for name,member in sorted(self.members.items()) if name != 'FILES_SHA256.json'}}
        self.put_bytes('FILES_SHA256.json', encoded(manifest), is_text=False)
        archive_path = self.args.archive_path.resolve()
        require(not archive_path.exists(), 'Refusing to overwrite an existing final ZIP: '+str(archive_path))
        archive_path.parent.mkdir(parents=True, exist_ok=True)
        temporary = archive_path.with_name(archive_path.name+'.tmp-'+str(os.getpid()))
        require(not temporary.exists(), 'Temporary ZIP already exists')
        self.stable_sources()
        try:
            with zipfile.ZipFile(temporary, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as output:
                for name,member in sorted(self.members.items()):
                    safe_name(name)
                    info = zipfile.ZipInfo(name, date_time=(2026,11,29,0,0,0))
                    info.create_system = 3; info.compress_type = zipfile.ZIP_DEFLATED
                    info._compresslevel = 9
                    info.external_attr = (0o100000 | member.mode) << 16
                    digest = hashlib.sha256(); count = 0
                    with self.open_member(member) as source, output.open(info, 'w') as destination:
                        while chunk := source.read(1024*1024):
                            destination.write(chunk); digest.update(chunk); count += len(chunk)
                    require(count == member.size and digest.hexdigest() == member.digest,
                            'Source changed while streaming ZIP: '+name)
            with zipfile.ZipFile(temporary) as archive:
                require(set(archive.namelist()) == set(self.members), 'Final ZIP inventory differs')
                require(len(archive.infolist()) == len(self.members), 'Final ZIP has duplicate entries')
                for name,member in self.members.items():
                    info = archive.getinfo(name)
                    require(info.file_size == member.size and (info.external_attr >> 16) & 0o777 == member.mode,
                            'Final ZIP size/mode differs: '+name)
                    with archive.open(name) as source:
                        # Reading every entry to EOF also checks its ZIP CRC.
                        require(hashlib.file_digest(source, 'sha256').hexdigest() == member.digest,
                                'Final ZIP member hash differs: '+name)
                portable = self.portable_checks(from_archive=archive)
            self.stable_sources()
            require(file_sha(self.zip_path) == R06_ZIP_SHA, 'R06 archive changed')
            os.replace(temporary, archive_path)
        finally:
            if temporary.exists():
                temporary.unlink()
        portable.update(archive_sha256=file_sha(archive_path), archive=str(archive_path))
        (self.output/'archive_portability_validation.json').write_bytes(encoded(portable))
        receipt = {'format':'edrandy-r07-package-receipt-1','path':str(archive_path),
                   'bytes':archive_path.stat().st_size,'sha256':file_sha(archive_path),
                   'members':len(self.members),'all_member_hashes_verified':True,
                   'zip_crc_verified':True,'member_modes_verified':True,
                   'packaged_comparisons':7,'four_r04_file_patch_validated':True,
                   'two_r06_file_patch_validated':True,'source_changes_match_tested_root':True,
                   'git_commit':git_receipt['commit_sha'],'git_tree':git_receipt['tree_sha'],
                   'base_r06_archive_sha256':R06_ZIP_SHA,'full_binary_base_extraction':False,
                   'scope':'R04-to-R07 incremental source union with retained R06 history and native/host evidence. No playable disc, ROM, BIOS, or emulator runtime.'}
        (self.output/'package_receipt.json').write_bytes(encoded(receipt))
        return receipt


def directory_files(directory):
    files = {}
    for path in sorted(Path(directory).rglob('*')):
        if path.is_file():
            require(not path.is_symlink(), 'Symlink in prepared text tree: '+str(path))
            name = path.relative_to(directory).as_posix()
            files[name] = text_bytes(path.read_bytes(), name)
    return files


def verify_text_files(files, parent_files):
    require('CHECKPOINT_SHA256.json' in files, 'Current checkpoint manifest missing')
    manifest = json.loads(files['CHECKPOINT_SHA256.json'])['files']
    require(set(manifest) == set(files)-{'CHECKPOINT_SHA256.json'}, 'Text checkpoint inventory differs')
    for name,pin in manifest.items():
        data = text_bytes(files[name], name)
        require(len(data) == pin['bytes'] and sha(data) == pin['sha256']
                and git_blob(data) == pin['git_blob_sha'], 'Text checkpoint pin differs: '+name)
    changes = json.loads(files['CHANGES_SHA256.json'])['files']
    require(len(changes) == 37 and {'changes/'+p for p in changes}
            == {p for p in files if p.startswith('changes/')}, 'Current source inventory differs')
    for name,pin in changes.items():
        data = files['changes/'+name]
        require(len(data) == pin['bytes'] and sha(data) == pin['sha256'], 'Current source pin differs: '+name)
    integrated = json.loads(files['R07_FILES_SHA256.json'])['files']
    require(set(integrated) == set(R06_EXISTING+R07_NEW), 'R07 integration inventory differs')
    for name,pin in integrated.items():
        data = files['changes/'+name]
        require(len(data) == pin['bytes'] and sha(data) == pin['sha256']
                and git_blob(data) == pin['git_blob_sha'], 'R07 integration pin differs: '+name)
    for name,data in parent_files.items():
        require(files.get(name) == data or files.get('evidence/r07/preserved_r06/'+name) == data,
                'Original R06 text not retained: '+name)


def upload_plan(files, parent, changed, prepared, branch, expected_parent, final_tree):
    budget = 1024*1024-4096
    known = {git_blob(data) for data in parent.values()}
    large = {}
    for name in sorted(changed):
        data = files[name]; digest = git_blob(data)
        wire = {'path':name,'mode':'100644','type':'blob','content':data.decode('utf-8')}
        if len(json.dumps(wire,ensure_ascii=True,separators=(',',':')).encode())+2 > budget:
            if digest not in known:
                if digest not in large:
                    large[digest] = {'sha':digest,'sha256':sha(data),'bytes':len(data),
                                     'source':str(prepared/name),'encoding':'utf-8','paths':[]}
                large[digest]['paths'].append(name)
    # These SHAs may be referenced only after the coordinator uploads and verifies
    # every listed large blob. This is a plan, not evidence those blobs exist.
    known.update(large)
    batches = []; batch = []; size = 0; introduced = set()
    def flush():
        nonlocal batch,size,introduced
        if batch:
            batches.append({'number':len(batches)+1,'encoded_tree_elements_bytes':size,'elements':batch})
            known.update(introduced); batch = []; size = 0; introduced = set()
    for name in sorted(changed):
        data = files[name]; digest = git_blob(data)
        def element():
            if digest in known:
                wire = {'path':name,'mode':'100644','type':'blob','sha':digest}
                record = dict(wire,upload='sha')
                if digest in large:
                    record['requires_large_blob_upload'] = True
            else:
                wire = {'path':name,'mode':'100644','type':'blob','content':data.decode('utf-8')}
                record = {'path':name,'mode':'100644','type':'blob','upload':'content','sha':digest,
                          'sha256':sha(data),'bytes':len(data),'source':str(prepared/name)}
            return wire,record
        wire,record = element()
        addition = len(json.dumps(wire,ensure_ascii=True,separators=(',',':')).encode())+2
        if batch and size+addition > budget:
            flush(); wire,record = element()
            addition = len(json.dumps(wire,ensure_ascii=True,separators=(',',':')).encode())+2
        require(addition <= budget, 'Planner failed to route an oversized UTF-8 blob')
        batch.append(record); size += addition
        if record['upload'] == 'content':
            introduced.add(digest)
    flush()
    return {'format':'edrandy-r07-sequential-upload-plan-1','repository':REPOSITORY,'branch':branch,
            'expected_parent':expected_parent,'initial_base_tree':R06_TREE,'expected_final_tree':final_tree,
            'force':False,'publication_performed':False,'large_blobs':list(large.values()),
            'tree_element_budget_bytes':budget,'batches':batches,
            'rule':'Create and verify large UTF-8 blobs first. Apply create_tree batches sequentially using the prior returned tree; verify the final tree and exact bytes before a commit/ref update. Re-read the remote branch and use expected parent with force=false.'}


def arguments():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--preflight', action='store_true', help='Read-only; report missing final inputs without writing outputs.')
    modes.add_argument('--stage', action='store_true', help='Require complete inputs and create local UTF-8 staging; no Git writes.')
    modes.add_argument('--verify-stage', action='store_true', help='Read-only verification of an existing prepared tree.')
    modes.add_argument('--archive', action='store_true', help='Require exact staging and verified Git receipt, then write and verify ZIP.')
    parser.add_argument('--require-complete', action='store_true', help='Make preflight reject pending final inputs.')
    parser.add_argument('--root', type=Path, default=Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes'))
    parser.add_argument('--work', type=Path, default=Path('/tmp/cliffhanger-r07'))
    parser.add_argument('--r06', type=Path, default=Path('/tmp/cliffhanger-r06'))
    parser.add_argument('--base-zip', type=Path)
    parser.add_argument('--output', type=Path, help='Local staging/receipt directory; default WORK/delivery.')
    parser.add_argument('--documents', type=Path, help='Final document directory; default WORK/final_documents.')
    parser.add_argument('--report', type=Path, help='Optional additional coordinator-written UTF-8 report.')
    parser.add_argument('--git-receipt', type=Path, help='Verified publication receipt; default WORK/github_final_receipt.json.')
    parser.add_argument('--archive-path', type=Path)
    parser.add_argument('--branch', default='checkpoint/r07-rendimiento-20261129')
    parser.add_argument('--expected-parent', default=R06_COMMIT)
    args = parser.parse_args()
    args.base_zip = args.base_zip or args.r06/'Edward_Randy_R06_Rendimiento_Incremental.zip'
    args.output = args.output or args.work/'delivery'
    args.documents = args.documents or args.work/'final_documents'
    args.git_receipt = args.git_receipt or args.work/'github_final_receipt.json'
    args.archive_path = args.archive_path or args.work/'Edward_Randy_R07_Rendimiento_Incremental.zip'
    require(args.expected_parent == R06_COMMIT,
            'This plan is based on the verified R06 parent; a different parent requires a fresh reviewed base')
    return args


def main():
    args = arguments()
    builder = Builder(args)
    try:
        if args.verify_stage:
            files = directory_files(builder.output/'prepared_tree')
            verify_text_files(files, builder.parent_files)
            status = json.loads(files['STAGING_STATUS_R07.json'])
            require(status['final_inputs_complete'], 'Staging has pending final inputs')
            print(json.dumps({'verified':True,'files':len(files),'git_tree_sha':git_tree_id(files),
                              'tree_content_sha256':content_id(files),'written':False},indent=2))
            return
        builder.collect()
        require(not builder.pending or not (args.stage or args.archive or args.require_complete),
                'Pending final inputs: '+', '.join(builder.pending))
        if not args.stage and not args.archive:
            result = {'preflight_passed':True,'final_inputs_complete':not builder.pending,
                      'pending_inputs':builder.pending,'gate_evidence':builder.gates,
                      'planned_archive_members_before_generated_manifests':len(builder.members),
                      'planned_uncompressed_bytes':sum(m.size for m in builder.members.values()),
                      'current_source_union_files':37 if builder.integration else None,
                      'strict_comparisons_passed':len(builder.native_results),
                      'source_files_pinned':len(builder.sources),'written':False,
                      'portable_patch_application_pending_stage':True,
                      'git_receipt_required_for_final_zip':True,
                      'git_receipt_present':args.git_receipt.is_file()}
            print(json.dumps(result,indent=2)); return
        portable = builder.portable_checks()
        files = builder.finish_text_metadata(portable)
        builder.stable_sources()
        result = builder.write_stage(files) if args.stage else builder.write_archive(files)
        print(json.dumps(result,indent=2))
    finally:
        builder.archive.close()


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, KeyError, zipfile.BadZipFile) as error:
        print(json.dumps({'passed':False,'error':str(error),'archive_published':False},indent=2),file=sys.stderr)
        raise SystemExit(1)


