"""Behavioral contracts for the frozen R06 transformation.

Breaks caught: losing fallback addresses, removing an instruction body, accepting
an unknown frozen source, silently changing Board, or nondeterministic output.
Runtime access semantics are exercised separately by the C differential probe.
"""
from __future__ import annotations

import hashlib
import importlib.util
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = Path(__file__).resolve().parents[1]
ROOT = Path(os.environ.get("ER_NATIVE_SOURCE_ROOT", str(HERE.parent / "r06_base"))).resolve()
GENERATOR = HERE / "tools/native_cpu/unify_pages.py"


class UnifyPagesTests(unittest.TestCase):
    def test_differential_preparation_accepts_exact_function_boundaries(self):
        with tempfile.TemporaryDirectory(prefix="r06-dedup-probe-", dir=HERE) as name:
            output = Path(name)
            generated = subprocess.run(
                [sys.executable, str(GENERATOR), "--root", str(ROOT), "--output", str(output)],
                text=True, capture_output=True,
            )
            self.assertEqual(generated.returncode, 0, generated.stderr)
            prepared = subprocess.run(
                [sys.executable, str(HERE / "tests/native_cpu/run_page_differential.py"),
                 "--baseline", str(ROOT), "--candidate-file", str(output / "phase567/cpu/er_native_pages.inc"),
                 "--prepare-only"], text=True, capture_output=True,
            )
            self.assertEqual(prepared.returncode, 0, prepared.stderr)

    def test_generated_artifacts_preserve_both_original_paths(self):
        with tempfile.TemporaryDirectory(prefix="r06-dedup-test-", dir=HERE) as name:
            output = Path(name)
            result = subprocess.run(
                [sys.executable, str(GENERATOR), "--root", str(ROOT), "--output", str(output)],
                text=True, capture_output=True,
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            spec = importlib.util.spec_from_file_location("unify_pages_tested", GENERATOR)
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            original = (ROOT / "project/logic/translated.inc").read_text()
            generated = (output / "phase567/cpu/er_native_pages.inc").read_text()
            manifest = module.generate(ROOT, output, check=True)
            self.assertEqual(manifest["paired_page_count"], 28)
            self.assertEqual(manifest["entry_head_count"], 609)
            self.assertEqual(manifest["read_sites"], 662)
            self.assertEqual(manifest["write_sites"], 460)
            before = module.functions(original)
            after = module.functions(generated)
            self.assertEqual(len(after), 125)
            self.assertFalse(any(name.endswith("_generic") for name in after))
            for page in module.PAIRED_PAGES:
                fast, generic = module.restore_variants(after[f"fp{page}"]["text"], page)
                self.assertEqual(fast, before[f"fp{page}"]["text"], page)
                self.assertEqual(generic, before[f"fp{page}_generic"]["text"], page)
            for name, function in before.items():
                if function["page"] not in module.PAIRED_PAGES:
                    self.assertEqual(after[name]["text"], function["text"], name)
            board = (ROOT / "project/logic/board.c").read_text()
            adapted = (output / "phase567/cpu/er_native_board.inc").read_text()
            self.assertEqual(module.restore_board(adapted), board)
            wrapper = (ROOT / "phase567/cpu/er567_board.c").read_text()
            output_wrapper = (output / "phase567/cpu/er567_board.c").read_text()
            self.assertEqual(module.restore_wrapper(output_wrapper), wrapper)
            hashes = {str(p.relative_to(output)): hashlib.sha256(p.read_bytes()).hexdigest()
                      for p in output.rglob("*") if p.is_file()}
            module.generate(ROOT, output)
            self.assertEqual(hashes, {str(p.relative_to(output)): hashlib.sha256(p.read_bytes()).hexdigest()
                                      for p in output.rglob("*") if p.is_file()})

    def test_wrong_baseline_is_rejected_without_publishing_artifacts(self):
        with tempfile.TemporaryDirectory(prefix="r06-dedup-pin-", dir=HERE) as name:
            root = Path(name) / "root"
            output = Path(name) / "output"
            for relative in ("project/logic/translated.inc", "project/logic/board.c",
                             "project/tools/compact_dispatch.py", "phase567/cpu/er567_board.c"):
                target = root / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, target)
            source = root / "project/logic/translated.inc"
            source.write_text(source.read_text().replace("cycles+=16;", "cycles+=18;", 1))
            result = subprocess.run(
                [sys.executable, str(GENERATOR), "--root", str(root), "--output", str(output)],
                text=True, capture_output=True,
            )
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("translated SHA256", result.stderr)
            self.assertFalse(output.exists())


if __name__ == "__main__":
    unittest.main()
