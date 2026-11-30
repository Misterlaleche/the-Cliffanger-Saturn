#!/usr/bin/env python3
"""Small in-memory compression experiment on real, immutable native F5 files."""
import gzip
import hashlib
import json
from pathlib import Path
import platform
import statistics
import time
import zlib

ROOT = Path('/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/run01_live')
INPUTS = [ROOT / 'native/checkpoints/latest_verified.mc0',
          ROOT / 'native/milestones/005_active_phase_phase_4.mc0']
OUTPUT = Path(__file__).with_name('compression_measurements.json')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    report = dict(format='native-F5-compression-host-experiment-1', python=platform.python_version(),
                  zlib_compile=zlib.ZLIB_VERSION, zlib_runtime=zlib.ZLIB_RUNTIME_VERSION,
                  platform=platform.platform(), repeats=3, files=[],
                  scope='Host compression only; no emulator run, no emulated cadence measurement, no cause assigned to the previous executor loss')
    for path in INPUTS:
        original = path.read_bytes()
        raw = gzip.decompress(original)
        entry = dict(file=str(path), original_bytes=len(original), original_sha256=sha(original),
                     raw_bytes=len(raw), raw_sha256=sha(raw), methods={})
        for codec in ('gzip', 'zlib'):
            runs = {1: [], 6: []}
            for repeat, order in enumerate(((6, 1), (1, 6), (6, 1))):
                for level in order:
                    wall, cpu = time.perf_counter_ns(), time.process_time_ns()
                    encoded = gzip.compress(raw, compresslevel=level, mtime=0) if codec == 'gzip' else zlib.compress(raw, level=level)
                    cpu_ns, wall_ns = time.process_time_ns()-cpu, time.perf_counter_ns()-wall
                    decoded = gzip.decompress(encoded) if codec == 'gzip' else zlib.decompress(encoded)
                    if decoded != raw:
                        raise ValueError('Lossless round-trip failed')
                    runs[level].append(dict(repeat=repeat, wall_ms=wall_ns/1e6, cpu_ms=cpu_ns/1e6,
                                           bytes=len(encoded), sha256=sha(encoded), exact_roundtrip=True,
                                           matches_original_compressed_bytes=encoded==original))
            result = {}
            for level, rows in runs.items():
                result[str(level)] = dict(samples=rows, median_wall_ms=statistics.median(row['wall_ms'] for row in rows),
                                         median_cpu_ms=statistics.median(row['cpu_ms'] for row in rows), bytes=rows[0]['bytes'])
            result['level1_wall_time_reduction_percent'] = 100*(1-result['1']['median_wall_ms']/result['6']['median_wall_ms'])
            result['level1_cpu_time_reduction_percent'] = 100*(1-result['1']['median_cpu_ms']/result['6']['median_cpu_ms'])
            result['level1_size_increase_percent'] = 100*(result['1']['bytes']/result['6']['bytes']-1)
            result['median_wall_saved_ms'] = result['6']['median_wall_ms']-result['1']['median_wall_ms']
            entry['methods'][codec] = result
        entry['source_unchanged'] = sha(path.read_bytes()) == entry['original_sha256']
        if not entry['source_unchanged']:
            raise ValueError('Original F5 changed during experiment')
        report['files'].append(entry)
    OUTPUT.write_text(json.dumps(report, indent=2, sort_keys=True)+'\n')
    print(json.dumps([dict(file=Path(row['file']).name, raw_bytes=row['raw_bytes'],
                          gzip={k:v for k,v in row['methods']['gzip'].items() if k not in ('1','6')},
                          gzip_median_ms={level:row['methods']['gzip'][level]['median_wall_ms'] for level in ('1','6')},
                          gzip_bytes={level:row['methods']['gzip'][level]['bytes'] for level in ('1','6')},
                          level6_identical_to_original=all(x['matches_original_compressed_bytes'] for x in row['methods']['gzip']['6']['samples']))
                      for row in report['files']],indent=2))


if __name__ == '__main__':
    main()
