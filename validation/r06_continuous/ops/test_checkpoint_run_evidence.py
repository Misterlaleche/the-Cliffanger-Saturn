import gzip
import hashlib
import json
from pathlib import Path
import tempfile
import unittest

from checkpoint_run_evidence import checkpoint_run

HERE = Path(__file__).resolve().parent


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


class EvidenceCheckpointTests(unittest.TestCase):
    def fixture(self, folder):
        source = Path(folder) / 'source'; source.mkdir()
        (source / 'native/milestones').mkdir(parents=True)
        (source / 'native/checkpoints').mkdir()
        (source / 'native/snaps').mkdir()
        primary = source / 'native/milestones/010_presented_credits.mc0'
        primary.write_bytes(b'exact primary F5')
        (source / 'native/milestones/after_image_0010.mc0').write_bytes(b'excluded auxiliary')
        (source / 'native/checkpoints/latest_verified.mc0').write_bytes(b'exact latest F5')
        milestone = dict(milestone='presented_credits', checkpoint=dict(file=str(primary),
            sha256=sha(primary.read_bytes()), bytes=primary.stat().st_size))
        (source / 'continuity_milestones.jsonl').write_text(json.dumps(milestone) + '\n')
        (source / 'progress.json').write_text('{"phase":"HOLD","tick":123}\n')
        (source / 'observations.jsonl').write_bytes(b'{"tick":1}\n{"tick":2}\n{"tick":')
        (source / 'live_events.jsonl').write_bytes(b'{"id":1}\n')
        (source / 'native/run.log').write_bytes(b'native still running\n')
        png = b'\x89PNG\r\n\x1a\nfixture' + b'IEND' + b'\0\0\0\0'
        (source / 'native/snaps/test.png').write_bytes(png)
        return source, Path(folder) / 'copy'

    def test_copy_primary_010_and_latest_and_trim_live_jsonl_without_source_changes(self):
        with tempfile.TemporaryDirectory(dir=HERE) as folder:
            source, dest = self.fixture(folder)
            before = {str(p.relative_to(source)): sha(p.read_bytes()) for p in source.rglob('*') if p.is_file()}
            report = checkpoint_run(source, dest, min_free_bytes=0)
            self.assertEqual(report.get('copy_status'), 'COPIED_AVAILABLE_EVIDENCE')
            self.assertFalse(report['native_success_claim'])
            self.assertEqual((dest / 'native/milestones/010_presented_credits.mc0').read_bytes(), b'exact primary F5')
            self.assertFalse((dest / 'native/milestones/after_image_0010.mc0').exists())
            self.assertEqual((dest / 'native/checkpoints/latest_verified.mc0').read_bytes(), b'exact latest F5')
            packed = (dest / 'observations.jsonl.gz').read_bytes()
            self.assertEqual(gzip.decompress(packed), b'{"tick":1}\n{"tick":2}\n')
            self.assertEqual(packed[4:8], bytes(4))
            self.assertEqual(report['files']['observations.jsonl.gz']['trailing_bytes_omitted'], len(b'{"tick":'))
            self.assertEqual(before, {str(p.relative_to(source)): sha(p.read_bytes()) for p in source.rglob('*') if p.is_file()})
            self.assertEqual(json.loads((dest / 'copy_receipt.json').read_text())['copy_status'], 'COPIED_AVAILABLE_EVIDENCE')

    def test_repeat_is_deterministic_and_incomplete_json_keeps_previous_copy(self):
        with tempfile.TemporaryDirectory(dir=HERE) as folder:
            source, dest = self.fixture(folder)
            report = checkpoint_run(source, dest, min_free_bytes=0)
            self.assertEqual(report.get('copy_status'), 'COPIED_AVAILABLE_EVIDENCE')
            first = (dest / 'observations.jsonl.gz').read_bytes()
            good = (dest / 'progress.json').read_bytes()
            (source / 'progress.json').write_bytes(b'{"incomplete":')
            report = checkpoint_run(source, dest, min_free_bytes=0)
            self.assertEqual((dest / 'observations.jsonl.gz').read_bytes(), first)
            self.assertEqual((dest / 'progress.json').read_bytes(), good)
            self.assertEqual(report['copy_status'], 'PARTIAL_COPY')

    def test_wrong_primary_hash_and_budget_never_replace_or_delete_evidence(self):
        with tempfile.TemporaryDirectory(dir=HERE) as folder:
            source, dest = self.fixture(folder)
            report = checkpoint_run(source, dest, max_bytes=65536, min_free_bytes=0)
            self.assertEqual(report.get('copy_status'), 'COPIED_AVAILABLE_EVIDENCE')
            saved = dest / 'native/milestones/010_presented_credits.mc0'
            original = saved.read_bytes()
            (source / 'native/milestones/010_presented_credits.mc0').write_bytes(b'changed primary')
            (source / 'native/checkpoints/latest_verified.mc0').write_bytes(b'x' * 70000)
            report = checkpoint_run(source, dest, max_bytes=65536, min_free_bytes=0)
            self.assertEqual(report['copy_status'], 'PARTIAL_COPY')
            self.assertEqual(saved.read_bytes(), original)
            self.assertEqual((dest / 'native/checkpoints/latest_verified.mc0').read_bytes(), b'exact latest F5')
            self.assertTrue(any(item.get('kind') == 'limit' for item in report['issues']))

    def test_existing_unowned_destination_is_refused(self):
        with tempfile.TemporaryDirectory(dir=HERE) as folder:
            source, dest = self.fixture(folder)
            dest.mkdir(); (dest / 'do_not_touch').write_bytes(b'existing user file')
            with self.assertRaises(ValueError):
                checkpoint_run(source, dest, min_free_bytes=0)
            self.assertEqual((dest / 'do_not_touch').read_bytes(), b'existing user file')


if __name__ == '__main__':
    unittest.main()
