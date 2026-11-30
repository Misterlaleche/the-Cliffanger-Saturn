#!/usr/bin/env python3
"""Read back all twelve phase 1–7 CDDA tracks from the final single BIN/CUE.

Compare the complete little-endian stereo PCM with the original source WAVs,
independently calculate each INDEX 01 and padded extent, and check every zero
padding byte. JoEngineIsoToBin keeps WAV sample byte order, pads each track to
2352-byte sectors and at least 300 sectors, and excludes logical CUE gaps from
the BIN. No builder/converter implementation is imported by this validator.

Use --iso to anchor the first audio offset to the data-track source size. If
omitted, a sibling .iso is used when available; otherwise the data extent is
derived from BIN size minus independently calculated padded audio extents.
The ISO filesystem payload itself is checked separately by rebuild17.py.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
import struct
import sys

SECTOR_BYTES = 2352
CHUNK_BYTES = 1024 * 1024
SOURCE_NAMES = ('01_08.wav', '02_0C.wav', '03_0A.wav', '04_0D.wav',
                '05_0F.wav', '06_09.wav', '07_11.wav', '08_07.wav', '09_0B.wav',
                '10_04.wav','11_06.wav','12_0E.wav')


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def msf_sector(value):
    match = re.fullmatch(r'(\d{2,}):(\d{2}):(\d{2})', value)
    require(match is not None, 'Invalid CUE time: ' + value)
    minute, second, frame = map(int, match.groups())
    require(second < 60 and frame < 75, 'Invalid CUE time: ' + value)
    return (minute * 60 + second) * 75 + frame


def read_cue(path):
    binary, tracks = None, []
    for number, raw in enumerate(path.read_text(encoding='utf-8').splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith('REM '):
            continue
        where = f'{path.name}:{number}'
        match = re.fullmatch(r'FILE\s+"([^"]+)"\s+BINARY', line)
        if match:
            require(binary is None and not tracks, where + ': expected one BIN FILE')
            binary = (path.parent / match.group(1)).resolve()
            continue
        match = re.fullmatch(r'TRACK\s+(\d+)\s+(MODE1/2352|AUDIO)', line)
        if match:
            require(binary is not None, where + ': TRACK before FILE')
            track = int(match.group(1))
            require(track == len(tracks) + 1, where + ': TRACK numbers are not consecutive')
            require(match.group(2) == ('MODE1/2352' if track == 1 else 'AUDIO'),
                    where + ': incorrect track mode')
            tracks.append({'disc_track': track})
            continue
        match = re.fullmatch(r'(INDEX 01|PREGAP|POSTGAP)\s+(\S+)', line)
        require(match is not None and tracks, where + ': unsupported or misplaced CUE directive')
        key = {'INDEX 01': 'index', 'PREGAP': 'pregap', 'POSTGAP': 'postgap'}[match.group(1)]
        require(key not in tracks[-1], where + ': duplicate ' + match.group(1))
        tracks[-1][key] = msf_sector(match.group(2))
    require(binary is not None and len(tracks) == 13, 'Expected one BIN with one data and twelve audio tracks')
    for track in tracks:
        number = track['disc_track']
        require('index' in track, f'Track {number:02d}: missing INDEX 01')
        require(track.get('pregap', 0) == (150 if number == 2 else 0) and
                track.get('postgap', 0) == (150 if number == 1 else 0),
                f'Track {number:02d}: incorrect logical gap')
    require(tracks[0]['index'] == 0, 'Data track INDEX 01 must be zero')
    return binary, tracks


def inspect_wav(path):
    size = path.stat().st_size
    data, valid_format = None, False
    with path.open('rb') as stream:
        header = stream.read(12)
        require(len(header) == 12, path.name + ': truncated WAV header')
        kind, riff_size, wave = struct.unpack('<4sI4s', header)
        require(kind == b'RIFF' and wave == b'WAVE' and riff_size + 8 == size,
                path.name + ': invalid RIFF/WAVE extent')
        while stream.tell() < size:
            chunk = stream.read(8)
            require(len(chunk) == 8, path.name + ': truncated WAV chunk')
            kind, length = struct.unpack('<4sI', chunk)
            start = stream.tell()
            end = start + length + (length & 1)
            require(end <= size, path.name + ': WAV chunk exceeds file size')
            if kind == b'fmt ':
                require(not valid_format and length >= 16, path.name + ': invalid PCM format chunk')
                fields = struct.unpack('<HHIIHH', stream.read(16))
                require(fields == (1, 2, 44100, 176400, 4, 16),
                        path.name + ': expected stereo PCM16 at 44100 Hz')
                valid_format = True
            elif kind == b'data':
                require(valid_format and data is None and length > 0 and length % 4 == 0,
                        path.name + ': invalid PCM data chunk')
                data = (start, length)
            stream.seek(end)
    require(data is not None, path.name + ': missing PCM data')
    return {'source_name': path.name, 'source_path': str(path),
            'source_wav_sha256': digest(path), 'data_offset': data[0],
            'pcm_bytes': data[1], 'sectors': max(300, (data[1] + SECTOR_BYTES - 1) // SECTOR_BYTES)}


def verify(cue, tracks, iso=None):
    """Return a JSON-compatible successful report; raise ValueError/OSError on failure."""
    cue, tracks = Path(cue).resolve(), Path(tracks).resolve()
    bin_path, cue_tracks = read_cue(cue)
    sources = sorted((p.name for p in tracks.iterdir() if p.is_file() and
                      p.suffix.lower() in ('.wav', '.wave', '.bin', '.mp3')),
                     key=lambda name: (name.upper(), name))
    require(tuple(sources) == SOURCE_NAMES, 'Incorrect source audio files/order: ' + ', '.join(sources))
    wavs = [inspect_wav(tracks / name) for name in SOURCE_NAMES]
    bin_bytes = bin_path.stat().st_size
    require(bin_bytes % SECTOR_BYTES == 0, 'BIN size is not a whole number of sectors')
    audio_sectors = sum(wav['sectors'] for wav in wavs)
    if iso is None and cue.with_suffix('.iso').is_file():
        iso = cue.with_suffix('.iso')
    if iso is not None:
        iso = Path(iso).resolve()
        data_sectors = (iso.stat().st_size + 2047) // 2048
        data_basis = 'source ISO byte size'
    else:
        data_sectors = bin_bytes // SECTOR_BYTES - audio_sectors
        data_basis = 'BIN size minus independently calculated audio extents'
    require(data_sectors > 0 and bin_bytes == (data_sectors + audio_sectors) * SECTOR_BYTES,
            'BIN size does not match expected data and padded audio sectors')
    start = data_sectors
    for entry, wav in zip(cue_tracks[1:], wavs):
        require(entry['index'] == start,
                f'Track {entry["disc_track"]:02d}: INDEX 01 is {entry["index"]}, expected {start}')
        wav.update(disc_track=entry['disc_track'], command_hex=wav['source_name'][3:5],
                   start_sector=start, end_sector=start + wav['sectors'],
                   padded_bytes=wav['sectors'] * SECTOR_BYTES,
                   padding_bytes=wav['sectors'] * SECTOR_BYTES - wav['pcm_bytes'])
        start += wav['sectors']
    with bin_path.open('rb') as disc:
        for wav in wavs:
            source_hash, disc_hash = hashlib.sha256(), hashlib.sha256()
            offset = wav['start_sector'] * SECTOR_BYTES
            disc.seek(offset)
            remaining = wav['pcm_bytes']
            with Path(wav['source_path']).open('rb') as source:
                source.seek(wav['data_offset'])
                while remaining:
                    count = min(remaining, CHUNK_BYTES)
                    expected, actual = source.read(count), disc.read(count)
                    require(len(expected) == count and len(actual) == count,
                            f'Track {wav["disc_track"]:02d}: truncated PCM payload')
                    if expected != actual:
                        first = next(i for i, (a, b) in enumerate(zip(expected, actual)) if a != b)
                        raise ValueError(f'Track {wav["disc_track"]:02d} ({wav["source_name"]}): '
                                         f'PCM mismatch at BIN byte {disc.tell() - count + first}')
                    source_hash.update(expected)
                    disc_hash.update(actual)
                    remaining -= count
            remaining = wav['padding_bytes']
            while remaining:
                count = min(remaining, CHUNK_BYTES)
                padding = disc.read(count)
                require(len(padding) == count and padding.count(0) == count,
                        f'Track {wav["disc_track"]:02d}: invalid zero padding')
                remaining -= count
            wav.update(source_pcm_sha256=source_hash.hexdigest(), disc_pcm_sha256=disc_hash.hexdigest())
    return {'schema': 'edrandy-all-stages-cdda-readback-1', 'passed': True,
            'cue': str(cue), 'cue_sha256': digest(cue), 'bin': str(bin_path),
            'bin_sha256': digest(bin_path), 'bin_bytes': bin_bytes,
            'iso': str(iso) if iso is not None else None, 'data_sectors': data_sectors,
            'data_extent_basis': data_basis, 'audio_tracks_verified': len(wavs),
            'cdda_bytes_verified': audio_sectors * SECTOR_BYTES,
            'sample_byte_order': 'little-endian, unchanged from source WAV PCM',
            'logical_gaps_stored_in_bin': False, 'tracks': wavs,
            'checks': ['all_pcm_bytes_equal', 'all_sector_padding_zero', 'all_index_offsets_exact',
                       'exact_bin_extent', 'nine_source_tracks_in_order', 'track07_command09',
                       'track08_command_hex11', 'logical_gaps_preserved']}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--cue', required=True, type=Path)
    parser.add_argument('--tracks', required=True, type=Path)
    parser.add_argument('--iso', type=Path)
    parser.add_argument('--report', type=Path)
    args = parser.parse_args(argv)
    try:
        report = verify(args.cue, args.tracks, args.iso)
    except (OSError, ValueError, struct.error) as error:
        report = {'schema': 'edrandy-all-stages-cdda-readback-1', 'passed': False, 'error': str(error)}
    rendered = json.dumps(report, indent=2) + '\n'
    if args.report is not None:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(rendered, encoding='utf-8')
    if report['passed']:
        print(rendered, end='')
        return 0
    print('CDDA verification failed: ' + report['error'], file=sys.stderr)
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
