#!/usr/bin/env python3
"""Compare the three late windows with the unchanged, pinned R06 host oracle."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

R06_REPLAY_SHA256 = 'f876cb04aef977b277231f659571b38f08b5976a632bc2d25b142ca3d15853e5'
WINDOWS = ((5, '54382_active'), (6, '68400_sample'), (7, '76201_active'))
EXPECTED_ERB = {
    5: '46d88a1b4fdf2f7e4a44e0649d0d69bb2321edab4d067dd11de632134e0c55c5',
    6: 'becf2ee59b1eee25013e45dbab4625224e3073dd6ae839617ccbdbaa690eb2ff',
    7: 'be6248477192e33e35d86ad3f0f943360a26ea9cc4dfe862718dac715731173e',
}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def exact(stream, size):
    data = bytearray()
    while len(data) < size:
        block = stream.read(size - len(data))
        if not block:
            raise ValueError(f'Truncated state stream: {len(data)}/{size}')
        data.extend(block)
    return bytes(data)


def compare(args, phase, checkpoint):
    out = args.output / f'f{phase}'
    out.mkdir()
    start = checkpoint['tick']
    end = start + 640
    fixture = args.original / checkpoint['erb']
    processes, logs, headers, commands = {}, {}, {}, {}
    hashes = {key: hashlib.sha256() for key in ('baseline', 'candidate')}
    measured = {key: hashlib.sha256() for key in hashes}
    last, differences = {}, []
    try:
        for role in hashes:
            binary = getattr(args, role)
            command = [str(binary), str(fixture), str(start), str(end), str(out / role)]
            commands[role] = command
            logs[role] = (out / f'{role}.stderr').open('wb')
            processes[role] = subprocess.Popen(command, cwd=args.original,
                stdout=subprocess.PIPE, stderr=logs[role])
            headers[role] = json.loads(processes[role].stdout.readline())
        if headers['baseline'] != headers['candidate'] or headers['baseline']['cpu_extra'] != 68:
            raise ValueError('Full-state schema changed')
        size = sum(v for k, v in headers['baseline'].items() if k != 'board_ram_offset')
        for tick in range(start + 1, end + 1):
            pair = {role: exact(process.stdout, size) for role, process in processes.items()}
            for role, state in pair.items():
                hashes[role].update(state)
                if tick > start + 40:
                    measured[role].update(state)
                last[role] = state
            if pair['baseline'] != pair['candidate']:
                offsets = [i for i, values in enumerate(zip(pair['baseline'], pair['candidate']))
                           if values[0] != values[1]]
                differences.append(dict(tick=tick, different_bytes=len(offsets), first_offsets=offsets[:24]))
                if len(differences) <= 3:
                    for role, state in pair.items():
                        (out / f'mismatch_{tick}_{role}.state').write_bytes(state)
        exits = {role: process.wait(timeout=60) for role, process in processes.items()}
        if any(process.stdout.read() for process in processes.values()):
            raise ValueError('Unexpected bytes after exact 640-state window')
        for role, state in last.items():
            (out / f'{role}.final.state').write_bytes(state)
        info = json.loads((out / 'candidate.info.json').read_text())
        erb = sha(out / 'candidate.final.erb')
        native_groups = info.get('native_object_groups', {})
        group_admission = not args.expect_native_groups or sum(native_groups.values()) > 0
        if args.expect_disabled:
            group_admission = not any(native_groups.values())
        report = dict(format='edrandy-native-regions-full-host-window-v1',
            phase=phase, checkpoint=checkpoint['name'], checkpoint_sha256=sha(fixture),
            original_commit='9d0293255f759e2ef538429827c405714d16f093',
            performance_control_commit='808d2ea8141cf960d965a2dd16e493b5a01f7258',
            start=start, end=end, warmup_jobs=40, measured_jobs=600, joined_states=640,
            schema=headers['baseline'], frame_bytes=size, different_states=len(differences),
            first_differences=differences[:3], exit_codes=exits,
            stream_sha256={k: v.hexdigest() for k, v in hashes.items()},
            measured_stream_sha256={k: v.hexdigest() for k, v in measured.items()},
            binary_sha256={k: sha(getattr(args, k)) for k in hashes}, commands=commands,
            final_erb_sha256=erb, expected_erb_sha256=EXPECTED_ERB[phase], run_info=info,
            native_group_admission_passed=group_admission,
            scope='Full CPU/raw latches/Board/devices/dirty/palette/raster host states; not native timing or campaign continuity.')
        report['passed'] = (not differences and not any(exits.values()) and group_admission and
            info['overlay_active_at_end'] and info['terminal_tick'] == end and erb == EXPECTED_ERB[phase])
        (out / 'validation.json').write_text(json.dumps(report, indent=2) + '\n')
        return report
    finally:
        for process in processes.values():
            if process.poll() is None:
                process.terminate()
            process.wait()
        for log in logs.values():
            log.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('original', 'baseline', 'candidate', 'output'):
        parser.add_argument('--' + name, required=True, type=Path)
    flags = parser.add_mutually_exclusive_group()
    flags.add_argument('--expect-native-groups', action='store_true')
    flags.add_argument('--expect-disabled', action='store_true')
    args = parser.parse_args()
    for name in ('original', 'baseline', 'candidate', 'output'):
        setattr(args, name, getattr(args, name).resolve())
    if sha(args.baseline) != R06_REPLAY_SHA256:
        raise ValueError('Original R06 oracle binary hash changed')
    args.output.mkdir(parents=True, exist_ok=False)
    index = json.loads((args.original / 'evidence/r03/route/checkpoint_index.json').read_text())
    rows = []
    for phase, name in WINDOWS:
        checkpoint = next(row for row in index['checkpoints'] if row['name'] == name)
        report = compare(args, phase, checkpoint)
        rows.append(report)
        print(json.dumps({k: report[k] for k in ('phase', 'passed', 'different_states',
              'native_group_admission_passed', 'final_erb_sha256')}), flush=True)
    summary = dict(passed=all(row['passed'] for row in rows), states_compared=1920,
                   different_states=sum(row['different_states'] for row in rows),
                   phases=[{k: row[k] for k in ('phase', 'passed', 'run_info')} for row in rows])
    (args.output / 'summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    if not summary['passed']:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
