import hashlib
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import offload_milestones as offload
import checkpoint_run_evidence as mirror

HERE = Path(__file__).resolve().parent


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


class OffloadTests(unittest.TestCase):
    def fixture(self, directory):
        root = Path(directory)
        source = root / 'run'
        (source / 'native/milestones').mkdir(parents=True)
        (source / 'native/checkpoints').mkdir()
        target = root / 'owned-shm'
        receipt = root / 'offload.json'
        self.add(source, '000_fresh_title.mc0', b'original primary')
        self.add(source, 'after_image_0001.mc0', b'original bracket', bracket=True)
        return source, target, receipt

    def add(self, source, name, raw, bracket=False):
        path = source / 'native/milestones' / name
        path.write_bytes(raw)
        record = dict(file=str(path), sha256=sha(raw), bytes=len(raw))
        log = source / ('visual_brackets.jsonl' if bracket else 'continuity_milestones.jsonl')
        with log.open('a') as stream:
            stream.write(json.dumps({'after_f5' if bracket else 'checkpoint': record}) + '\n')
        return path

    def test_hardlink_survives_and_repeat_keeps_exact_target(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            source, target, receipt = self.fixture(directory)
            primary = source / 'native/milestones/000_fresh_title.mc0'
            auxiliary = source / 'native/checkpoints/active.mc0'
            os.link(primary, auxiliary)
            original_inode = auxiliary.stat().st_ino
            report = offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertEqual(report.get('status'), 'COMPLETE_FOR_CAPTURED_RECORDS')
            self.assertTrue(primary.is_symlink())
            self.assertEqual(primary.read_bytes(), b'original primary')
            self.assertFalse(auxiliary.is_symlink())
            self.assertEqual(auxiliary.stat().st_ino, original_inode)
            self.assertEqual(auxiliary.read_bytes(), b'original primary')
            row = report['entries'][str(primary)]
            self.assertEqual(row['source_nlink_before'], 2)
            self.assertEqual(row['original_nlink_after_replace'], 1)
            self.assertEqual(row['unlinked_original_inode_allocated_bytes'], 0)
            inode = (target / primary.name).stat().st_ino
            report = offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertEqual(report['moved_this_invocation'], 0)
            self.assertEqual((target / primary.name).stat().st_ino, inode)

    def test_sha_mismatch_never_replaces_original(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            source, target, receipt = self.fixture(directory)
            primary = source / 'native/milestones/000_fresh_title.mc0'
            primary.write_bytes(b'wrong bytes')
            report = offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertEqual(report.get('status'), 'PARTIAL')
            self.assertFalse(primary.is_symlink())
            self.assertEqual(primary.read_bytes(), b'wrong bytes')
            self.assertNotIn(str(primary), report['entries'])

    def test_new_completed_file_during_copy_is_left_for_next_invocation(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            source, target, receipt = self.fixture(directory)
            unlogged = source / 'native/milestones/after_image_9999.mc0'
            unlogged.write_bytes(b'not yet committed in log')
            if not hasattr(offload, 'copy_verified'):
                self.fail('Verified-copy primitive is not implemented yet')
            real = offload.copy_verified
            created = []

            def simultaneous_file(*args, **kwargs):
                if not created:
                    created.append(self.add(source, '010_finished.mc0', b'new concurrent completed file'))
                return real(*args, **kwargs)

            with patch.object(offload, 'copy_verified', side_effect=simultaneous_file):
                report = offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertEqual(report['status'], 'COMPLETE_FOR_CAPTURED_RECORDS')
            self.assertFalse(created[0].is_symlink())
            self.assertFalse(unlogged.is_symlink())
            offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertTrue(created[0].is_symlink())
            self.assertFalse(unlogged.is_symlink())

    def test_mirror_accepts_only_receipted_symlink_and_rejects_changed_target(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            source, target, receipt = self.fixture(directory)
            report = offload.offload_run(source, target, receipt, min_free_bytes=0)
            self.assertEqual(report.get('status'), 'COMPLETE_FOR_CAPTURED_RECORDS')
            destination = Path(directory) / 'mirror'
            report = mirror.checkpoint_run(source, destination, min_free_bytes=0,
                offload_receipt=receipt, offload_root=target)
            self.assertEqual(report['copy_status'], 'COPIED_AVAILABLE_EVIDENCE')
            saved = destination / 'native/milestones/000_fresh_title.mc0'
            self.assertEqual(saved.read_bytes(), b'original primary')
            rogue = source / 'native/milestones/011_unregistered.mc0'
            unregistered_target = target / rogue.name
            unregistered_target.write_bytes(b'unregistered bytes')
            rogue.symlink_to(unregistered_target)
            with (source / 'continuity_milestones.jsonl').open('a') as stream:
                stream.write(json.dumps({'checkpoint': dict(file=str(rogue), bytes=18, sha256=sha(b'unregistered bytes'))}) + '\n')
            report = mirror.checkpoint_run(source, destination, min_free_bytes=0,
                offload_receipt=receipt, offload_root=target)
            self.assertEqual(report['copy_status'], 'PARTIAL_COPY')
            self.assertFalse((destination / 'native/milestones/011_unregistered.mc0').exists())
            (target / '000_fresh_title.mc0').write_bytes(b'target changed')
            report = mirror.checkpoint_run(source, destination, min_free_bytes=0,
                offload_receipt=receipt, offload_root=target)
            self.assertEqual(report['copy_status'], 'PARTIAL_COPY')
            self.assertEqual(saved.read_bytes(), b'original primary')


if __name__ == '__main__':
    unittest.main()
