import contextlib
import gzip
import io
import json
import os
from pathlib import Path
import tempfile
import unittest

import run_continuity as driver
from infrastructure import PINS, derive, sha

HERE = Path(__file__).resolve().parent
SOURCE = Path(os.environ.get('ER_CONTINUITY_SOURCE_ROOT', str(HERE.parent / 'continuous_r06/work')))


class DriverContract(unittest.TestCase):
    def test_cli_excludes_state_loads_diagnostics_and_partial_endpoints(self):
        common = sum(([flag, '/unused'] for flag in
            ('--source-root', '--source-receipt', '--cue', '--elf', '--runtime', '--bios', '--output')), [])
        for extra in ('--continue-interrupted-run', '--diagnostic-initialization', '--stop-after-phase'):
            with self.subTest(extra=extra), contextlib.redirect_stderr(io.StringIO()):
                with self.assertRaises(SystemExit):
                    driver.parse_args(common + [extra, '7'])
        parsed = driver.parse_args(common)
        self.assertFalse(parsed.record_audio)
        self.assertTrue(parsed.verify_restart)
        self.assertIsNone(parsed.continue_interrupted_run)
        self.assertFalse(parsed.diagnostic_initialization)

    def test_runtime_derivation_is_reversible_and_unchanged_parsers_remain_identical(self):
        products, proof = derive(SOURCE)
        for name, pairs in proof['changes'].items():
            inverse = products[name].decode()
            for pair in reversed(pairs):
                inverse = inverse.replace(pair['after'], pair['before'], 1)
            self.assertEqual(sha(inverse.encode()), PINS[name])
        for name in ('native_reader.py', 'transport.py', 'originals/inspect_edrandy_state.py'):
            self.assertEqual(sha(products[name]), PINS[name])

    def make_store(self, directory, budget=16):
        output = Path(directory)
        (output / 'native/checkpoints').mkdir(parents=True)
        (output / 'native/snaps').mkdir()
        return driver.EvidenceStore(output, budget)

    def row(self, store, name, data=b'original F5 bytes'):
        path = store.native / 'checkpoints' / name
        path.write_bytes(data)
        return dict(file=str(path), sha256=sha(data), board_ticks=10, displayed_tick=8)

    def test_two_periodic_images_without_new_milestone_have_distinct_after_f5s(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            store = self.make_store(directory)
            for i in range(2):
                row = self.row(store, 'capture%d.mc0' % i)
                png = store.native / 'snaps' / ('image%d.png' % i)
                png.write_bytes(b'PNG fixture ' + bytes([i]))
                store.screenshot(dict(file=str(png), sha256=driver.digest(png)), row, [])
                store.note(row)
            records = [json.loads(line) for line in (store.output / 'visual_brackets.jsonl').read_text().splitlines()]
            self.assertEqual(len(records), 2)
            self.assertNotEqual(records[0]['after_f5']['file'], records[1]['after_f5']['file'])
            self.assertTrue(all(Path(record['after_f5']['file']).is_file() for record in records))

    def test_pruning_keeps_primary_bytes_and_records_only_owned_auxiliary_deletion(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            store = self.make_store(directory, 8 / (1024 * 1024))
            first = self.row(store, 'first.mc0', b'first')
            store.note(first)
            primary = store.milestone(dict(milestone='active_phase', phase=1), first)
            second = self.row(store, 'second.mc0', b'second')
            store.note(second)
            self.assertFalse(Path(first['file']).exists())
            self.assertEqual(Path(primary['checkpoint']['file']).read_bytes(), b'first')
            self.assertTrue(Path(second['file']).is_file())
            receipt = json.loads((store.output / 'checkpoint_cleanup.jsonl').read_text())
            self.assertEqual(receipt['sha256'], sha(b'first'))

    def test_milestone_refuses_checkpoint_outside_owned_directory(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            store = self.make_store(directory)
            external = Path(directory) / 'unowned.mc0'
            external.write_bytes(b'not a driver snapshot')
            with self.assertRaises(ValueError):
                store.milestone(dict(milestone='forbidden'), dict(file=str(external), sha256=driver.digest(external)))
            self.assertTrue(external.exists())

    def test_modified_disc_bin_is_rejected_even_when_elf_and_cue_match(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            folder = Path(directory)
            root = folder / 'source'; root.mkdir()
            records = {}
            for name in PINS:
                relative = 'tools/phase567_native/' + name
                data = (SOURCE / relative).read_bytes()
                target = root / relative; target.parent.mkdir(parents=True, exist_ok=True); target.write_bytes(data)
                records[relative] = dict(bytes=len(data), sha256=sha(data))
            inventory = json.dumps(dict(files=records)).encode()
            packed = gzip.compress(inventory)
            archive = folder / 'inventory.json.gz'; archive.write_bytes(packed)
            provenance = dict(status='PASS', baseline_commit_reference=driver.COMMIT,
                architecture_generated=False, root=str(root), inventory=str(archive),
                inventory_compressed_sha256=sha(packed), inventory_json_sha256=sha(inventory))
            receipt = folder / 'source_receipt.json'; receipt.write_text(json.dumps(provenance))
            cue = folder / 'game.cue'; cue.write_text('FILE "game.bin" BINARY\n TRACK 01 MODE1/2352\n')
            elf = folder / 'game.elf'; elf.write_bytes(b'ELF fixture')
            disc = folder / 'game.bin'; disc.write_bytes(b'original production disc')
            build = dict(status='BUILT_REQUIRES_NATIVE_VALIDATION', diagnostic_initialization=None,
                phase567_acceleration=True, frozen_r03_baseline=False,
                artifacts={path.name: dict(sha256=driver.digest(path)) for path in (cue, elf, disc)},
                supplementary_resources={'S2CPU.BIN': dict(sha256=driver.OVERLAY_SHA)},
                compiled_source_identity={'tools/phase567_native/controller.py': PINS['controller.py']})
            build_path = folder / 'rebuild_receipt.json'; build_path.write_text(json.dumps(build))
            args = driver.parse_args(['--source-root', str(root), '--source-receipt', str(receipt),
                '--cue', str(cue), '--elf', str(elf), '--runtime', str(folder), '--bios', str(folder),
                '--output', str(folder / 'run')])
            driver.preflight(args)
            disc.write_bytes(b'modified disc')
            with self.assertRaises(ValueError):
                driver.preflight(args)


if __name__ == '__main__':
    unittest.main()
