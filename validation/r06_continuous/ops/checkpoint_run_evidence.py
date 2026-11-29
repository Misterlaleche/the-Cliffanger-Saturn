#!/usr/bin/env python3
"""Copy bounded live-run evidence without changing or controlling the source run."""
import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import tempfile

MIB = 1024 * 1024
OWNER = '.checkpoint_evidence_owner.json'
FORMAT = 'edrandy-live-evidence-copy-1'


class CopyLimit(ValueError):
    pass


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def json_bytes(value):
    return (json.dumps(value, sort_keys=True, indent=2) + '\n').encode()


def tree_bytes(root):
    return sum(path.stat().st_size for path in root.rglob('*') if path.is_file() and not path.is_symlink())


def capture(path, *, jsonl=False, compressed=False, max_output_bytes=80 * MIB):
    """One opened inode, limited to its size at open; appended bytes wait for next invocation."""
    output = io.BytesIO()
    writer = gzip.GzipFile(filename='', mode='wb', fileobj=output, compresslevel=6, mtime=0) if compressed else output
    prefix_digest = hashlib.sha256()
    kept_digest = hashlib.sha256()
    pending = b''
    count = kept = 0
    try:
        with path.open('rb') as stream:
            start = os.fstat(stream.fileno())
            remaining = start.st_size
            while remaining:
                chunk = stream.read(min(65536, remaining))
                if not chunk:
                    raise ValueError('Source was truncated during its read')
                remaining -= len(chunk)
                count += len(chunk)
                prefix_digest.update(chunk)
                if jsonl:
                    pending += chunk
                    boundary = pending.rfind(b'\n') + 1
                    chunk, pending = pending[:boundary], pending[boundary:]
                writer.write(chunk)
                kept_digest.update(chunk)
                kept += len(chunk)
                if output.tell() > max_output_bytes:
                    raise CopyLimit('Captured output exceeds the destination byte limit')
        if compressed:
            writer.close()
        data = output.getvalue()
    finally:
        if compressed:
            writer.close()
    return data, dict(source_size_at_open=start.st_size, source_inode=start.st_ino,
                      source_mtime_ns=start.st_mtime_ns, source_bytes_read=count,
                      source_prefix_sha256=prefix_digest.hexdigest(), uncompressed_bytes=kept,
                      uncompressed_sha256=kept_digest.hexdigest(), trailing_bytes_omitted=len(pending),
                      gzip_mtime=0 if compressed else None)


class OwnedDestination:
    def __init__(self, root, source, max_bytes, min_free):
        self.root, self.max_bytes, self.min_free = root, max_bytes, min_free
        self.reserve = min(MIB, max_bytes // 4)
        owner = dict(format=FORMAT, source=str(source), destination=str(root))
        if root.exists():
            marker = root / OWNER
            if marker.is_symlink() or not marker.is_file() or json.loads(marker.read_text()) != owner:
                raise ValueError('Destination is not an existing copy directory owned by this helper')
        else:
            root.mkdir(parents=True)
            self.write(OWNER, json_bytes(owner), metadata=True)

    def write(self, relative, data, *, metadata=False):
        relative = Path(relative)
        path = self.root / relative
        if relative.is_absolute() or '..' in relative.parts or path.is_symlink() or not path.resolve().is_relative_to(self.root):
            raise ValueError('Unsafe destination path')
        if path.is_file() and path.stat().st_size == len(data):
            with path.open('rb') as stream:
                identical = hashlib.file_digest(stream, 'sha256').hexdigest() == sha(data)
            if identical:
                return 'unchanged'
        limit = self.max_bytes if metadata else self.max_bytes - self.reserve
        # Count the temporary atomic-replacement copy as well as the old file.
        if tree_bytes(self.root) + len(data) > limit:
            raise CopyLimit('Destination atomic-copy peak would exceed its byte limit')
        if shutil.disk_usage(self.root).free - len(data) < self.min_free:
            raise CopyLimit('Atomic copy would leave less than the required free space')
        path.parent.mkdir(parents=True, exist_ok=True)
        fd, temporary = tempfile.mkstemp(prefix='.evidence_pending_', dir=path.parent)
        try:
            with os.fdopen(fd, 'wb') as stream:
                stream.write(data)
                stream.flush()
                os.fsync(stream.fileno())
            os.replace(temporary, path)
            directory = os.open(path.parent, os.O_RDONLY)
            try:
                os.fsync(directory)
            finally:
                os.close(directory)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)  # Only this invocation's unfinished temporary copy.
        return 'copied'


def checkpoint_run(source, destination, max_bytes=80 * MIB, min_free_bytes=25 * MIB,
                   offload_receipt=None, offload_root=None):
    source, destination = Path(source).resolve(), Path(destination).resolve()
    if not source.is_dir() or source == destination or source in destination.parents or destination in source.parents:
        raise ValueError('Choose separate source and owned destination directories')
    if max_bytes <= 0 or min_free_bytes < 0:
        raise ValueError('Invalid byte limits')
    owned = OwnedDestination(destination, source, max_bytes, min_free_bytes)
    authorization = None
    if offload_receipt is not None:
        from offload_milestones import DEFAULT_ROOT, load_authorizations
        authorization = load_authorizations(offload_receipt, source, offload_root or DEFAULT_ROOT)
    report = dict(format=FORMAT, source=str(source), destination=str(destination),
                  captured_utc=datetime.now(timezone.utc).isoformat(), files={}, issues=[],
                  max_destination_bytes=max_bytes, minimum_free_bytes=min_free_bytes,
                  atomic_peak_budget=True, source_modified=False, process_interaction=False,
                  native_success_claim=False, native_result_present=False,
                  scope='Available files captured independently from one running route; not an atomic emulator checkpoint or a new acceptance result')
    milestone_rows = []
    if authorization is not None:
        report['offload_receipt'] = authorization['receipt']
        report['offload_receipt_sha256'] = authorization['receipt_sha256']

    def copy(relative, *, compressed=False, jsonl=False, validate_json=False, expected_sha=None, expected_bytes=None):
        path = source / relative
        if not path.exists() and not path.is_symlink():
            if expected_sha is not None:
                report['issues'].append(dict(source_relative=str(relative), kind='not_copied',
                    reason='Primary F5 named by a complete milestone record is missing',
                    previous_destination_preserved=True))
            return None
        try:
            offloaded = None
            if path.is_symlink():
                if authorization is None:
                    raise ValueError('Symlink lacks an explicitly owned offload receipt')
                from offload_milestones import authorized_link
                offloaded = authorized_link(path, authorization, verify_hash=False)
            elif not path.is_file() or not path.resolve().is_relative_to(source):
                raise ValueError('Source is not an ordinary file within this run')
            data, observation = capture(path, jsonl=jsonl, compressed=compressed, max_output_bytes=max_bytes)
            if offloaded is not None:
                if compressed or len(data) != offloaded['bytes'] or sha(data) != offloaded['sha256']:
                    raise ValueError('Offloaded bytes differ from the owned offload receipt')
                observation['offload_target'] = offloaded['target']
                observation['offload_verified_sha256'] = offloaded['sha256']
            decoded = None
            if validate_json:
                decoded = [json.loads(line) for line in data.splitlines() if line] if jsonl else json.loads(data)
            if expected_sha is not None and sha(data) != expected_sha:
                raise ValueError('Primary F5 does not match its milestone SHA-256')
            if expected_bytes is not None and len(data) != expected_bytes:
                raise ValueError('Primary F5 does not match its milestone byte count')
            if str(relative).endswith('.png') and (data[:8] != b'\x89PNG\r\n\x1a\n' or data[-8:-4] != b'IEND'):
                raise ValueError('PNG is not complete yet')
            target = str(relative) + ('.gz' if compressed else '')
            action = owned.write(target, data)
            report['files'][target] = dict(source_relative=str(relative), bytes=len(data), sha256=sha(data),
                                           action=action, **observation)
            return decoded
        except (OSError, ValueError, EOFError) as error:
            report['issues'].append(dict(source_relative=str(relative), kind='limit' if isinstance(error, CopyLimit) else 'not_copied',
                                         reason=str(error), previous_destination_preserved=True))
            return None

    small = ['plan.json', 'progress.json', 'continuity_progress.json', 'controller_result.json',
             'continuity_result.json', 'cadence.json', 'prepared.json', 'native/command.json']
    small += [str(path.relative_to(source)) for path in sorted(source.glob('source_binding*.json'))]
    for relative in dict.fromkeys(small):
        value = copy(relative, validate_json=True)
        if relative == 'continuity_result.json' and value is not None:
            report['native_result_present'] = True
            report['reported_native_passed'] = value.get('passed')
    value = copy('continuity_milestones.jsonl', jsonl=True, validate_json=True)
    if value is not None:
        milestone_rows = value
    # Only primary F5 paths named in complete milestone records are eligible.
    seen = set()
    for row in milestone_rows:
        checkpoint = row.get('checkpoint', {})
        try:
            path = Path(checkpoint['file'])
            if not path.is_absolute():
                path = source / path
            path = Path(os.path.abspath(path))  # Validate the original name; only the owned offload may resolve elsewhere.
            if path.parent != source / 'native/milestones' or not re.match(r'^[0-9]{3}_.*\.mc0$', path.name):
                raise ValueError('Milestone does not name an owned primary F5')
            relative = str(path.relative_to(source))
            if relative not in seen:
                seen.add(relative)
                copy(relative, expected_sha=checkpoint['sha256'], expected_bytes=checkpoint.get('bytes'))
        except (KeyError, TypeError, ValueError) as error:
            report['issues'].append(dict(kind='invalid_milestone', reason=str(error)))
    copy('native/checkpoints/latest_verified.mc0')
    for path in sorted((source / 'native/snaps').glob('*.png')):
        copy(str(path.relative_to(source)))
    for relative in ('observations.jsonl', 'live_events.jsonl', 'native/run.log'):
        copy(relative, compressed=True, jsonl=relative.endswith('.jsonl'))
    for relative in ('captures.jsonl', 'visual_captures.jsonl', 'visual_brackets.jsonl', 'checkpoint_cleanup.jsonl'):
        path = source / relative
        if path.is_file():
            # Small event tables remain convenient text; large ones use the same deterministic gzip.
            copy(relative, compressed=path.stat().st_size > 256 * 1024, jsonl=True)
    report['copy_status'] = 'PARTIAL_COPY' if report['issues'] else 'COPIED_AVAILABLE_EVIDENCE'
    report['destination_bytes_before_receipt'] = tree_bytes(destination)
    report['free_bytes_before_receipt'] = shutil.disk_usage(destination).free
    owned.write('copy_receipt.json', json_bytes(report), metadata=True)
    return report


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=Path('/tmp/cliffhanger-continuity/run01'))
    parser.add_argument('--destination', type=Path,
        default=Path('/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/run01_live'))
    parser.add_argument('--max-mib', type=int, default=80)
    parser.add_argument('--min-free-mib', type=int, default=25)
    from offload_milestones import DEFAULT_ROOT, DEFAULT_RECEIPT
    parser.add_argument('--offload-receipt', type=Path, default=DEFAULT_RECEIPT)
    parser.add_argument('--offload-root', type=Path, default=DEFAULT_ROOT)
    args = parser.parse_args(argv)
    receipt = args.offload_receipt if args.offload_receipt.exists() else None
    report = checkpoint_run(args.source, args.destination, args.max_mib * MIB, args.min_free_mib * MIB,
                            offload_receipt=receipt, offload_root=args.offload_root)
    print(json.dumps({key: report[key] for key in ('copy_status', 'destination', 'issues', 'native_success_claim')}, indent=2))
    return 0 if report['copy_status'] == 'COPIED_AVAILABLE_EVIDENCE' else 2


if __name__ == '__main__':
    raise SystemExit(main())
