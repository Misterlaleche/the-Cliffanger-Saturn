#!/usr/bin/env python3
"""Offload only completed F5 milestones; never touch active checkpoints or the emulator."""
import argparse
from contextlib import nullcontext
from datetime import datetime, timezone
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import tempfile

FORMAT = 'edrandy-milestone-offload-1'
OWNER = '.milestone_offload_owner.json'
DEFAULT_ROOT = Path('/dev/shm/cliffhanger-continuity/run01-milestones')
DEFAULT_RECEIPT = Path(__file__).resolve().parent / 'run01_milestones_offload.json'
NAME = re.compile(r'(?:[0-9]{3}_[A-Za-z0-9_]+|after_image_[0-9]{4,})\.mc0\Z')


def utc():
    return datetime.now(timezone.utc).isoformat()


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def sync_directory(path):
    fd = os.open(path, os.O_RDONLY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def atomic_json(path, value):
    path = Path(path)
    if path.is_symlink():
        raise ValueError('Receipt/owner path cannot be a symlink')
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix='.offload_receipt_', dir=path.parent)
    try:
        with os.fdopen(fd, 'w') as stream:
            json.dump(value, stream, sort_keys=True, indent=2)
            stream.write('\n'); stream.flush(); os.fsync(stream.fileno())
        os.replace(temporary, path)
        sync_directory(path.parent)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def source_path(source, value):
    path = Path(value)
    if not path.is_absolute():
        path = source / path
    path = Path(os.path.abspath(path))  # Keep the final symlink's name, not its target.
    if path.parent != source / 'native/milestones' or not NAME.fullmatch(path.name):
        raise ValueError('Only primary/after-image files directly in native/milestones are eligible')
    return path


def snapshot_records(source):
    records, captures = {}, {}
    for name, key in (('continuity_milestones.jsonl', 'checkpoint'), ('visual_brackets.jsonl', 'after_f5')):
        path = source / name
        if not path.exists():
            continue
        if path.is_symlink():
            raise ValueError('Milestone JSONL cannot be a symlink')
        with path.open('rb') as stream:
            raw = stream.read(os.fstat(stream.fileno()).st_size)
        complete = raw[:raw.rfind(b'\n') + 1]
        captures[name] = dict(bytes_read=len(raw), complete_bytes=len(complete),
                              sha256=hashlib.sha256(complete).hexdigest())
        for line in complete.splitlines():
            row = json.loads(line)[key]
            candidate = source_path(source, row['file'])
            expected = dict(sha256=row['sha256'], bytes=row['bytes'])
            if not re.fullmatch('[0-9a-f]{64}', expected['sha256']) or not isinstance(expected['bytes'], int) or expected['bytes'] < 0:
                raise ValueError('Invalid original milestone identity')
            previous = records.setdefault(str(candidate), expected)
            if previous != expected:
                raise ValueError('Conflicting original identities for one milestone')
    return records, captures


def load_authorizations(receipt, source, destination):
    receipt, source, destination = Path(receipt).resolve(), Path(source).resolve(), Path(destination).resolve()
    raw = receipt.read_bytes()
    report = json.loads(raw)
    owner_path = destination / OWNER
    if owner_path.is_symlink() or not owner_path.is_file():
        raise ValueError('Offload destination has no ordinary ownership marker')
    owner = json.loads(owner_path.read_text())
    expected = dict(format=FORMAT, source=str(source), destination=str(destination), receipt=str(receipt), uid=os.getuid())
    if (owner != expected or report.get('format') != FORMAT or report.get('source') != str(source) or
            report.get('destination') != str(destination) or report.get('owner_sha256') != digest(owner_path)):
        raise ValueError('Offload receipt/ownership binding differs from this run and destination')
    return dict(report=report, source=source, destination=destination,
                receipt=str(receipt), receipt_sha256=hashlib.sha256(raw).hexdigest())


def authorized_link(path, authorization, verify_hash=True):
    path = source_path(authorization['source'], path)
    record = authorization['report']['entries'].get(str(path))
    if not record or record.get('state') not in ('COPY_VERIFIED_READY', 'LINKED'):
        raise ValueError('Symlink is not enumerated in the owned offload receipt')
    target = Path(record['target'])
    if (not path.is_symlink() or os.readlink(path) != str(target) or
            target.parent != authorization['destination'] or target.name != path.name or
            target.is_symlink() or not target.is_file() or target.resolve() != target):
        raise ValueError('Offload symlink or target leaves the exact owned location')
    data_stat = target.stat()
    link_stat = path.lstat()
    if (data_stat.st_size != record['bytes'] or data_stat.st_uid != record['source_uid'] or
            data_stat.st_gid != record['source_gid'] or link_stat.st_uid != record['source_uid'] or
            link_stat.st_gid != record['source_gid']):
        raise ValueError('Offloaded target size/default ownership changed')
    if verify_hash and digest(target) != record['sha256']:
        raise ValueError('Offloaded target SHA-256 changed')
    return record


def copy_verified(stream, target, expected, min_free_bytes):
    before = os.fstat(stream.fileno())
    if before.st_size != expected['bytes']:
        raise ValueError('Original milestone size differs from its completed JSONL record')
    if target.is_symlink():
        raise ValueError('Refusing an existing symlink in the owned target directory')
    temporary = None
    if target.exists():
        if not target.is_file() or target.stat().st_size != expected['bytes'] or digest(target) != expected['sha256']:
            raise ValueError('Existing target differs; no target or source will be replaced')
        existing = target.stat()
        if (existing.st_uid, existing.st_gid, stat.S_IMODE(existing.st_mode)) != (before.st_uid, before.st_gid, stat.S_IMODE(before.st_mode)):
            raise ValueError('Existing target ownership or permissions differ from the original')
        output_context = nullcontext(None)
    else:
        if shutil.disk_usage(target.parent).free - before.st_size < min_free_bytes:
            raise ValueError('Insufficient destination free space for a complete verified copy')
        fd, temporary = tempfile.mkstemp(prefix='.offload_copy_', dir=target.parent)
        output_context = os.fdopen(fd, 'wb')
    checksum = hashlib.sha256()
    try:
        with output_context as output:
            while chunk := stream.read(1024 * 1024):
                checksum.update(chunk)
                if output is not None:
                    output.write(chunk)
            if checksum.hexdigest() != expected['sha256']:
                raise ValueError('Original milestone SHA-256 differs from its completed JSONL record')
            if output is not None:
                output.flush(); os.fchmod(output.fileno(), stat.S_IMODE(before.st_mode)); os.fsync(output.fileno())
                copied = os.fstat(output.fileno())
                if (copied.st_uid, copied.st_gid) != (before.st_uid, before.st_gid):
                    raise ValueError('Default copied-file ownership differs from the source')
        if temporary is not None:
            if digest(temporary) != expected['sha256']:
                raise ValueError('Read-back verification of the target copy failed')
            os.link(temporary, target)  # Create without overwriting any existing target.
            os.unlink(temporary); temporary = None
            sync_directory(target.parent)
    finally:
        if temporary is not None and os.path.exists(temporary):
            os.unlink(temporary)


def same_file(first, second):
    return all(getattr(first, name) == getattr(second, name) for name in
               ('st_dev', 'st_ino', 'st_size', 'st_mtime_ns', 'st_mode', 'st_uid', 'st_gid'))


def offload_run(source, destination, receipt, min_free_bytes=32 * 1024 * 1024):
    source = Path(source).resolve()
    original_directory = source / 'native/milestones'
    destination, receipt = Path(destination).absolute(), Path(receipt).absolute()
    if destination.is_symlink() or receipt.is_symlink() or original_directory.is_symlink() or not original_directory.is_dir():
        raise ValueError('Only ordinary owned directories and receipt files are permitted')
    destination, receipt = destination.resolve(), receipt.resolve()
    if source == destination or source in destination.parents or source == receipt or source in receipt.parents:
        raise ValueError('Target/receipt must be outside the original run')
    receipt.parent.mkdir(parents=True, exist_ok=True)
    with (receipt.parent / (receipt.name + '.lock')).open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        owner = dict(format=FORMAT, source=str(source), destination=str(destination), receipt=str(receipt), uid=os.getuid())
        if not destination.exists():
            destination.mkdir(parents=True)
            atomic_json(destination / OWNER, owner)
        elif ((destination / OWNER).is_symlink() or not (destination / OWNER).is_file() or
              json.loads((destination / OWNER).read_text()) != owner):
            raise ValueError('Existing offload directory is not owned by this exact operation')
        if receipt.exists():
            report = load_authorizations(receipt, source, destination)['report']
        else:
            report = dict(format=FORMAT, source=str(source), destination=str(destination),
                          owner_sha256=digest(destination / OWNER), entries={})
        records, captures = snapshot_records(source)
        report.update(status='IN_PROGRESS', updated_utc=utc(), captured_manifests=captures,
                      moved_this_invocation=0, already_offloaded=0, issues=[],
                      source_free_before=shutil.disk_usage(original_directory).free,
                      scope='Only completed immutable milestones in captured JSONL prefixes; no process, active checkpoints, mcs, logs, source or media changes')
        atomic_json(receipt, report)
        for name, expected in records.items():
            path, target = Path(name), destination / Path(name).name
            try:
                if path.is_symlink():
                    authorization = load_authorizations(receipt, source, destination)
                    row = authorized_link(path, authorization)
                    if (row['sha256'], row['bytes']) != (expected['sha256'], expected['bytes']):
                        raise ValueError('Existing offload conflicts with original milestone identity')
                    report['entries'][name]['state'] = 'LINKED'
                    report['already_offloaded'] += 1
                    continue
                if not path.is_file():
                    raise ValueError('Completed original milestone is missing')
                with path.open('rb') as stream:
                    before = os.fstat(stream.fileno())
                    if not stat.S_ISREG(before.st_mode):
                        raise ValueError('Original milestone is not an ordinary file')
                    copy_verified(stream, target, expected, min_free_bytes)
                    current = path.lstat()
                    if not same_file(before, current) or path.is_symlink():
                        raise ValueError('Original milestone changed while its copy was verified')
                    record = dict(source=name, target=str(target), **expected, state='COPY_VERIFIED_READY',
                        source_dev=before.st_dev, source_inode=before.st_ino, source_nlink_before=current.st_nlink,
                        source_uid=before.st_uid, source_gid=before.st_gid,
                        source_mode=stat.S_IMODE(before.st_mode), source_mtime_ns=before.st_mtime_ns,
                        original_allocated_bytes=before.st_blocks * 512, copied_verified_utc=utc())
                    report['entries'][name] = record
                    atomic_json(receipt, report)  # Durable authorization exists BEFORE the source becomes a link.
                    fd, temporary_link = tempfile.mkstemp(prefix='.offload_link_', dir=original_directory)
                    os.close(fd); os.unlink(temporary_link)
                    try:
                        os.symlink(str(target), temporary_link)
                        link_stat = os.lstat(temporary_link)
                        if (link_stat.st_uid, link_stat.st_gid) != (before.st_uid, before.st_gid):
                            raise ValueError('Default symlink ownership differs from the original')
                        if not same_file(before, path.lstat()) or path.is_symlink():
                            raise ValueError('Original changed before atomic symlink publication')
                        os.replace(temporary_link, path)
                        sync_directory(original_directory)
                        after = os.fstat(stream.fileno())
                        record.update(state='LINKED', linked_utc=utc(), original_nlink_after_replace=after.st_nlink,
                            unlinked_original_inode_allocated_bytes=after.st_blocks * 512 if after.st_nlink == 0 else 0,
                            replacement_symlink_allocated_bytes=path.lstat().st_blocks * 512)
                    finally:
                        if os.path.lexists(temporary_link):
                            os.unlink(temporary_link)
                report['moved_this_invocation'] += 1
                atomic_json(receipt, report)
            except (OSError, ValueError) as error:
                report['issues'].append(dict(source=name, reason=str(error)))
                atomic_json(receipt, report)
        report.update(status='PARTIAL' if report['issues'] else 'COMPLETE_FOR_CAPTURED_RECORDS',
                      source_free_after=shutil.disk_usage(original_directory).free, updated_utc=utc())
        report['observed_source_free_delta_bytes'] = report['source_free_after'] - report['source_free_before']
        report['unlinked_original_inode_allocated_bytes_total'] = sum(
            row.get('unlinked_original_inode_allocated_bytes', 0) for row in report['entries'].values())
        report['free_delta_note'] = 'Filesystem free-space delta includes other processes; inode allocation is counted only when original nlink reached zero, and open readers may defer release.'
        atomic_json(receipt, report)
        return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=Path('/tmp/cliffhanger-continuity/run01'))
    parser.add_argument('--destination', type=Path, default=DEFAULT_ROOT)
    parser.add_argument('--receipt', type=Path, default=DEFAULT_RECEIPT)
    parser.add_argument('--min-free-mib', type=int, default=32)
    args = parser.parse_args()
    result = offload_run(args.source, args.destination, args.receipt, args.min_free_mib * 1024 * 1024)
    print(json.dumps({key: result[key] for key in ('status', 'moved_this_invocation', 'already_offloaded', 'issues',
        'observed_source_free_delta_bytes', 'unlinked_original_inode_allocated_bytes_total')}, indent=2))
    return 0 if not result['issues'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
