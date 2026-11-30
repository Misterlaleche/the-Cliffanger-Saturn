#!/usr/bin/env python3
"""Package explicitly listed binary artifacts and verify every ZIP member.

This packages existing results; it does not rebuild or reclassify evidence.
The specification records original paths. Supply a relocated specification if
those paths are unavailable, preserving the expected hashes.
"""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import zipfile


def digest(stream):
    result = hashlib.sha256()
    for block in iter(lambda: stream.read(1024 * 1024), b''):
        result.update(block)
    return result.hexdigest()


def file_sha(path):
    with Path(path).open('rb') as stream:
        return digest(stream)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--spec', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--receipt', required=True, type=Path)
    args = parser.parse_args()
    spec = json.loads(args.spec.read_text())
    args.output.mkdir(parents=True, exist_ok=True)
    results = []
    for item in spec['archives']:
        target = args.output / item['filename']
        if target.exists():
            raise FileExistsError(target)
        seen = set()
        for entry in item['files']:
            name = entry['path']
            if name in seen or PurePosixPath(name).is_absolute() or '..' in PurePosixPath(name).parts:
                raise ValueError('Duplicate or unsafe archive path: ' + name)
            if name in ('README.md', 'CONTENTS_SHA256.json'):
                raise ValueError('Reserved archive member: ' + name)
            seen.add(name)
            source = Path(entry['source'])
            if source.stat().st_size != entry['bytes'] or file_sha(source) != entry['sha256']:
                raise ValueError('Input identity changed: ' + str(source))
        contents = dict(spec['identity'], files=item['files'])
        with zipfile.ZipFile(target, 'w', compression=zipfile.ZIP_DEFLATED,
                             compresslevel=6, allowZip64=True) as archive:
            archive.writestr('README.md', item['readme'])
            archive.writestr('CONTENTS_SHA256.json', json.dumps(contents, indent=2) + '\n')
            for entry in item['files']:
                archive.write(entry['source'], entry['path'])
        with zipfile.ZipFile(target) as archive:
            if archive.testzip() is not None:
                raise ValueError('ZIP CRC failed: ' + str(target))
            for entry in item['files']:
                with archive.open(entry['path']) as stream:
                    if digest(stream) != entry['sha256']:
                        raise ValueError('Archived bytes differ: ' + entry['path'])
        row = dict(filename=target.name, bytes=target.stat().st_size,
                   sha256=file_sha(target), members=len(item['files']) + 2,
                   crc_verified=True, payload_sha256_verified_after_compression=True)
        results.append(row)
        print(json.dumps(row), flush=True)
    args.receipt.parent.mkdir(parents=True, exist_ok=True)
    args.receipt.write_text(json.dumps(dict(format='cliffanger-r07-binary-delivery-receipt-v1',
        spec_sha256=file_sha(args.spec), archives=results), indent=2) + '\n')


if __name__ == '__main__':
    main()
