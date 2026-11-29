#!/usr/bin/env python3
"""Run unchanged original tests against the independently copied CPU candidate.

Only build-input paths are redirected; test bodies, original core, fixture data,
oracle comparisons, and assertions are unchanged. Capture all commands/results.
"""
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import shutil
import subprocess
import sys
import unittest

sys.dont_write_bytecode = True
WORK = Path('/tmp/cliffhanger-r07/memory')
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
variant, kind = sys.argv[1:]
assert variant == 'split_direct'
modules = {
    'actor_full':'test_stage567_actor_full.py',
    'actor_prefix':'test_stage567_actor_prefix.py',
    'scroll':'test_stage567_scroll_fusion.py',
    'cpu':'test_stage567_cpu.py',
    'map':'test_stage567_map_cpu.py',
    'collision':'test_stage567_collision_cpu.py',
}
assert kind in modules
cpu = WORK/variant/'phase567/cpu'
out = WORK/variant/'tests'/kind
out.mkdir(parents=True,exist_ok=True)
test_source = ROOT/'tests'/modules[kind]
support = ROOT/'tools/phase567_perf'
inputs = [test_source, *sorted(cpu.glob('*')),
          *sorted(support.glob('*.c')), *sorted(support.glob('*.inc')),
          *sorted((ROOT/'project/logic/core/src/m68k').glob('*.c'))]


def hashes():
    return {str(path):hashlib.sha256(path.read_bytes()).hexdigest()
            for path in inputs if path.is_file()}


before = hashes()
sys.path.insert(0,str(ROOT))
spec = importlib.util.spec_from_file_location('r07_original_'+kind,test_source)
test = importlib.util.module_from_spec(spec)
spec.loader.exec_module(test)
override = {}
if kind in ('actor_full','actor_prefix'):
    test.CPU = cpu
    override['test.CPU'] = str(cpu)
elif kind == 'scroll':
    test.OVERLAY_SOURCE = cpu/'er567_overlay.c'
    override['test.OVERLAY_SOURCE'] = str(test.OVERLAY_SOURCE)
elif kind in ('cpu','map'):
    from tools.phase567_perf import host_build
    # Test ROOT/LOGIC were imported before this builder-only substitution.
    # The builder keeps its original LOGIC and receives the original probe path.
    host_build.ROOT = WORK/variant
    override['host_build.ROOT'] = str(host_build.ROOT)
else:
    # The collision probe includes its candidate by relative source path. Copy
    # the untouched oracle into an isolated layout with read-only dependencies.
    layout = WORK/'collision_support'
    staged = layout/'tools/phase567_perf'
    staged.mkdir(parents=True,exist_ok=True)
    for filename in ('collision_differential.c','collision_original_pcs.inc'):
        shutil.copy2(support/filename,staged/filename)
        assert (staged/filename).read_bytes() == (support/filename).read_bytes()
    (layout/'phase567').mkdir(exist_ok=True)
    for source,destination in ((ROOT/'project',layout/'project'),
                               (cpu,layout/'phase567/cpu')):
        if not destination.exists():
            destination.symlink_to(source,target_is_directory=True)
        assert destination.resolve() == source.resolve()
    override[str(support/'collision_differential.c')] = str(staged/'collision_differential.c')

original_run = subprocess.run
commands = []


def logged_run(command,*args,**kwargs):
    actual = list(command) if not isinstance(command,str) else command
    if kind == 'collision' and isinstance(actual,list):
        actual = [override.get(str(arg),arg) for arg in actual]
    if not kwargs.get('capture_output') and 'stdout' not in kwargs and 'stderr' not in kwargs:
        kwargs['capture_output'] = True
    result = original_run(actual,*args,**kwargs)
    def decoded(value):
        return value.decode(errors='replace') if isinstance(value,bytes) else (value or '')
    number = len(commands)
    (out/f'{number}.stdout.log').write_text(decoded(result.stdout))
    (out/f'{number}.stderr.log').write_text(decoded(result.stderr))
    commands.append({'command':[str(arg) for arg in actual] if isinstance(actual,list) else actual,
                     'cwd':str(kwargs.get('cwd',Path.cwd())),
                     'returncode':result.returncode})
    return result


subprocess.run = logged_run
stream = io.StringIO()
suite = unittest.defaultTestLoader.loadTestsFromModule(test)
result = unittest.TextTestRunner(stream=stream,verbosity=2).run(suite)
after = hashes()
assert before == after, 'Test/oracle/candidate input changed'
(out/'unittest.log').write_text(stream.getvalue())
(out/'commands.json').write_text(json.dumps(commands,indent=2)+'\n')
receipt = {'variant':variant,'suite':kind,'original_test_source':str(test_source),
           'test_count':result.testsRun,'failure_count':len(result.failures),
           'error_count':len(result.errors),'passed':result.wasSuccessful(),
           'build_input_overrides':override,'inputs_sha256_before':before,
           'inputs_sha256_after':after,
           'scope':'Unchanged original assertions/oracles; only build input paths redirected.'}
(out/'result.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(stream.getvalue(),end='')
for number,command in enumerate(commands):
    output = (out/f'{number}.stdout.log').read_text().strip()
    if output:
        print(f'command {number}: {output}')
raise SystemExit(0 if result.wasSuccessful() else 1)
