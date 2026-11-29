#!/usr/bin/env python3
"""Rebuild diagnostic media from the verified, already linked selector-only image.

The original build's compile and overlay receipts stay unchanged. This creates
a new directory and reruns the original disc/readback/ISO/CDDA gates only.
"""
import hashlib
import json
import shutil
import sys
from pathlib import Path

ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
SOURCE = Path('/tmp/cliffhanger-r07/bench/split_f7')
OUTPUT = Path('/tmp/cliffhanger-r07/bench/split_f7_retry')
sys.path.insert(0, str(ROOT))
import build_late_perf as driver


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


assert not OUTPUT.exists()
receipt = json.loads((SOURCE/'rebuild_receipt.json').read_text())
original_receipt_sha = sha(SOURCE/'rebuild_receipt.json')
assert receipt['memory_admission']['passed']
assert sha(SOURCE/'resources/S2CPU.BIN') == 'cce738de1e7e4ba12ba0a99b4c80aa58a5e3d95c19e348ed2372ef4bd114d979'
OUTPUT.mkdir(); (OUTPUT/'tmp').mkdir()
for name in ('game.elf', 'game.raw', 'game.map'):
    assert sha(SOURCE/name) == receipt['artifacts'][name]['sha256']
    shutil.copy2(SOURCE/name, OUTPUT/name)
for name in ('game.res', 'memory_admission.json'):
    shutil.copy2(SOURCE/name, OUTPUT/name)
for directory in ('resources', 'diagnostic'):
    shutil.copytree(SOURCE/directory, OUTPUT/directory)
receipt['format'] = 'r07-disc-restaging-from-verified-linked-image-1'
receipt['status'] = 'RESTAGING'
receipt['disc_only_rebuild'] = {
    'original_build': str(SOURCE), 'original_receipt_sha256': original_receipt_sha,
    'reason': 'Repeat native comparison with original default ff speed token 10; first run used 10.0',
    'resident_and_overlay_recompiled': False,
    'original_compilation_identity_preserved': True,
}
receipt['executed_commands'] = []
driver.disc(OUTPUT, driver.base.tool_environment(OUTPUT), receipt)
for field in ('disc_payloads_verified', 'virtual_members_verified', 'phase34_resource_sha256'):
    original = json.loads((SOURCE/'rebuild_receipt.json').read_text())[field]
    assert receipt[field] == original, field
receipt['artifacts'] = {
    name: {'bytes': (OUTPUT/name).stat().st_size, 'sha256': sha(OUTPUT/name)}
    for name in ('game.elf', 'game.raw', 'game.map', 'game.bin', 'game.cue')
}
assert sha(SOURCE/'rebuild_receipt.json') == original_receipt_sha
receipt['status'] = 'PASS'
driver.base.save(OUTPUT/'rebuild_receipt.json', receipt)
print('Original disc gates passed; all payload identities match retained selector-only build.')
