#!/usr/bin/env python3
"""Read SH-2 PCs from the original observer's native snapshots.

This is a separate profiling run, never a performance acceptance run. F5 saves
are made by the original key transport; no emulated memory or state is loaded.
They occur at emulator frame boundaries, so samples are biased and are NOT
exclusive cycle measurements or percentages of Saturn CPU time.
"""
import argparse
from collections import Counter
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def symbol_ranges(elf):
    listing = subprocess.check_output(['nm', '-S', '-n', str(elf)], text=True)
    rows = []
    for line in listing.splitlines():
        match = re.fullmatch(r'([0-9a-fA-F]+) ([0-9a-fA-F]+) ([tTwW]) (\S+)', line)
        if match:
            address, size, _kind, name = match.groups()
            rows.append((int(address, 16), int(size, 16), name))
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('source', 'cue', 'elf', 'runtime', 'bios', 'output'):
        parser.add_argument('--' + name, type=Path, required=True)
    parser.add_argument('--interval', type=float, default=0.06)
    args = parser.parse_args()
    if not 0.02 <= args.interval <= 0.5:
        parser.error('--interval must be 0.02..0.5 host seconds')
    args.source = args.source.resolve()
    script = args.source / 'tools/phase567_perf/run_benchmark.py'
    spec = importlib.util.spec_from_file_location('original_benchmark', script)
    benchmark = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(benchmark)
    ranges = symbol_ranges(args.elf)
    samples = []
    base_reader_class = benchmark.reader_class
    base_transport = benchmark.load_transport

    def resolve(address):
        physical = address & 0x1fffffff
        for start, size, name in ranges:
            if start <= physical < start + size:
                return name
        return '<outside-text-symbols>'

    def reader_class(base):
        original = base_reader_class(base)

        class Reader(original):
            def _decode(self, path, signature):
                row = super()._decode(path, signature)
                if (row.get('code_loaded') and row.get('screen') == 4 and
                        row.get('benchmark', {}).get('status') == 1):
                    sections = self.reader.state_fields(path)
                    sample = dict(tick=row['board_ticks'], displayed_tick=row['displayed_tick'],
                                  working_logic=row['working_logic'],
                                  video_clock=row['video_clock'], state_sha256=row['sha256'])
                    for section in ('SH2-M', 'SH2-S'):
                        raw = sections.get(section, {}).get('PC')
                        if raw is None or len(raw) != 4:
                            raise ValueError('Native snapshot lacks an exact SH-2 PC')
                        pc = int.from_bytes(raw, 'little')
                        sample[section] = dict(pc=hex(pc), symbol=resolve(pc))
                    samples.append(sample)
                    row['native_pc_sample'] = sample
                return row
        return Reader

    def load_transport():
        route = base_transport()
        original_run = route.run

        def run(current):
            route.interval = lambda *_: args.interval
            return original_run(current)
        route.run = run
        return route

    benchmark.reader_class = reader_class
    benchmark.load_transport = load_transport
    args.manifest = None
    args.fast_forward = 10
    args.maximum_host_seconds = 600
    args.record_audio = args.prepare_only = False
    result = benchmark.run(args)
    if result:
        return result
    totals = {section: Counter(s[section]['symbol'] for s in samples)
              for section in ('SH2-M', 'SH2-S')}
    active = [s for s in samples if s['working_logic']]
    active_totals = {section: Counter(s[section]['symbol'] for s in active)
                     for section in ('SH2-M', 'SH2-S')}
    report = dict(format='edrandy-readonly-native-pc-samples-v1',
                  scope='Biased emulator frame-boundary PC samples, not exclusive cycles or CPU-time shares.',
                  instrumented_product=False, emulated_memory_writes=False, state_loads=False,
                  samples=len(samples), active_logic_samples=len(active),
                  interval_host_seconds=args.interval,
                  source_hashes={str(script): sha(script), str(Path(__file__).resolve()): sha(__file__)},
                  exact_elf_sha256=sha(args.elf),
                  totals={k: v.most_common() for k, v in totals.items()},
                  active_totals={k: v.most_common() for k, v in active_totals.items()},
                  observations=samples)
    (args.output / 'native_pc_profile.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({k: report[k] for k in ('samples', 'active_logic_samples', 'active_totals')}, indent=2))
    return 0


if __name__ == '__main__':
    sys.exit(main())
