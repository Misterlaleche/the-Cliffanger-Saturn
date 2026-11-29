#!/usr/bin/env python3
"""Declared R07 final gate: original per-module process isolation."""
import ast
import hashlib
import json
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
OUT = Path('/tmp/cliffhanger-r07/final_tests')
DIRECTORIES = ('tests', 'phase34/tests', 'phase567/tests', 'phase567/reference')
R05 = Path('/tmp/cliffhanger-r05/github_checkpoint_final/evidence/validation/final_tests')

def now():
    return datetime.now(timezone.utc).isoformat()

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def save(name, value):
    target = OUT/name
    temporary = target.with_name(target.name+'.tmp')
    temporary.write_text(json.dumps(value, indent=2)+'\n')
    temporary.replace(target)

def discover():
    modules = []
    for directory in DIRECTORIES:
        modules += sorted(str(p.relative_to(ROOT)) for p in (ROOT/directory).rglob('test*.py') if p.is_file())
    return modules

def source_groups(modules):
    suffixes = {'.c', '.h', '.inc', '.py', '.json', '.md', '.tsv', '.ld'}
    groups = {
        'production': set(), 'cpu': set(), 'core': set(), 'rom': {'project/cd/PROGRAM.BIN'},
        'test_modules': set(modules), 'test_support_and_oracles': set(),
    }
    prior = json.loads((R05/'source_receipt.json').read_text())
    groups['production'].update(prior['production_input_sha256_before'])
    for directory, group in [('phase567/cpu', 'cpu'), ('project/logic/core', 'core')]:
        groups[group].update(str(p.relative_to(ROOT)) for p in (ROOT/directory).rglob('*')
                             if p.is_file() and p.suffix in suffixes and '__pycache__' not in p.parts)
    groups['production'].update(groups['cpu'] | groups['core'])
    for directory in (*DIRECTORIES, 'tools/phase567_perf', 'tools/phase2_overlay'):
        groups['test_support_and_oracles'].update(
            str(p.relative_to(ROOT)) for p in (ROOT/directory).rglob('*')
            if p.is_file() and p.suffix in suffixes and '__pycache__' not in p.parts)
    return {key: sorted(paths) for key, paths in groups.items()}

def hashes(groups):
    return {key: {path: digest(ROOT/path) for path in paths} for key, paths in groups.items()}

assert not (OUT/'summary.json').exists(), 'Refusing to replace an existing final gate'
OUT.mkdir(parents=True, exist_ok=True)
started, start_clock = now(), time.monotonic()
modules = discover()
accepted = Path('/tmp/cliffhanger-r06/final_tests')
old_summary = json.loads((accepted/'summary.json').read_text())
old_sources = json.loads((accepted/'source_receipt.json').read_text())['source_sha256_before']['test_modules']
assert set(old_sources) <= set(modules), 'An original test module is missing'
assert all(digest(ROOT/p) == value for p, value in old_sources.items()), 'An original test module changed'
new_modules = sorted(set(modules)-set(old_sources))
assert new_modules == ['tests/test_stage567_actor_words.py']
new_test_methods = sum(sum(isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name.startswith('test')
                           for node in ast.walk(ast.parse((ROOT/p).read_text()))) for p in new_modules)
expected_tests = old_summary['tests'] + new_test_methods
integrations = {}
for name in ['integration.json']:
    path=Path('/tmp/cliffhanger-r07')/name
    data=json.loads(path.read_text())
    for item in data['files']:
        assert digest(ROOT/item['path']) == item['sha256'], 'Integrated source mismatch: '+item['path']
    integrations[name] = {'sha256': digest(path), 'contents': data}
groups = source_groups(modules)
before = hashes(groups)
commands = []
for module in modules:
    path=Path(module)
    command=['/usr/bin/python3','-B','-m','unittest','discover','-s',str(path.parent),'-p',path.name,'-v']
    commands.append({'module':module,'cwd':str(ROOT),'source_sha256':digest(ROOT/module),'command':command})
save('commands.json', commands)
save('inputs_before.json', {'recorded_at_utc':started,'groups':groups,'sha256':before})
save('integration_receipts.json', integrations)
save('discovery.json', {'directories':DIRECTORIES,'modules':modules,'module_count':len(modules),
                       'r05_modules_unchanged':len(old_sources),'new_modules':new_modules,
                       'expected_tests':expected_tests,'expected_test_count_basis':'Accepted R06 count plus test methods in the one added module.'})
print(json.dumps({'event':'started','modules':len(modules),'expected_tests':expected_tests,'started_utc':started}),flush=True)
results=[]
for item in commands:
    module=item['module'];log_name=module.replace('/','_')+'.log';log_path=OUT/log_name
    t=time.monotonic();began=now()
    with log_path.open('wb') as output:
        process=subprocess.run(item['command'],cwd=ROOT,stdout=output,stderr=subprocess.STDOUT)
    seconds=time.monotonic()-t;text=log_path.read_text(errors='replace')
    ran=re.findall(r'^Ran (\d+) tests? in ([0-9.]+)s\s*$',text,re.M)
    status_lines=re.findall(r'^(OK(?: \([^\n]*\))?|FAILED \([^\n]*\))\s*$',text,re.M)
    status=status_lines[-1] if status_lines else None
    counts={'skipped':0,'failures':0,'errors':0,'expected_failures':0,'unexpected_successes':0}
    for key,label in [('skipped','skipped'),('failures','failures'),('errors','errors'),
                      ('expected_failures','expected failures'),('unexpected_successes','unexpected successes')]:
        match=re.search(re.escape(label)+r'=(\d+)',status or '')
        if match:counts[key]=int(match.group(1))
    tests=int(ran[-1][0]) if ran else 0
    unchanged=digest(ROOT/module)==item['source_sha256']
    result={**item,'started_utc':began,'finished_utc':now(),'exit_code':process.returncode,
            'tests':tests,**counts,'unittest_status':status,'seconds':round(seconds,3),
            'unittest_seconds':float(ran[-1][1]) if ran else None,'log':log_name,'log_sha256':digest(log_path),
            'source_unchanged':unchanged,
            'passed':process.returncode==0 and bool(status and status.startswith('OK')) and tests>0
                     and not any(counts.values()) and unchanged}
    results.append(result)
    save('progress.json',{'complete':False,'completed_modules':len(results),'expected_modules':len(modules),
                         'tests':sum(x['tests'] for x in results),'failed_modules':[x['module'] for x in results if not x['passed']],
                         'results':results})
    print(json.dumps({'event':'module','module':module,'passed':result['passed'],'tests':tests,
                      'seconds':result['seconds'],'completed_modules':len(results)}),flush=True)

after_modules=discover();after_groups=source_groups(after_modules);after=hashes(after_groups)
finished=now();elapsed=time.monotonic()-start_clock
changes={}
for key in sorted(set(before)|set(after)):
    a=before.get(key,{});b=after.get(key,{})
    changes[key]=[path for path in sorted(set(a)|set(b)) if a.get(path)!=b.get(path)]
unchanged={key:not paths for key,paths in changes.items()}
save('inputs_after.json',{'recorded_at_utc':finished,'groups':after_groups,'sha256':after})
save('source_receipt.json',{'started_utc':started,'finished_utc':finished,
                          'commands_sha256':digest(OUT/'commands.json'),
                          'source_sha256_before':before,'source_sha256_after':after,
                          'source_changes':changes,'unchanged':unchanged,
                          'module_discovery_unchanged':modules==after_modules})
totals={key:sum(x[key] for x in results) for key in ['tests','skipped','failures','errors','expected_failures','unexpected_successes']}
passed=(len(results)==len(modules) and all(x['passed'] for x in results) and totals['tests']==expected_tests
        and all(unchanged.values()) and modules==after_modules)
summary={'format':'r07-complete-suite-1','passed':passed,'complete':True,'started_utc':started,'finished_utc':finished,
         'modules':len(results),'expected_modules':len(modules),**totals,'expected_tests':expected_tests,
         'all_completed_modules_passed':all(x['passed'] for x in results),
         'failed_modules':[x['module'] for x in results if not x['passed']],
         'production_source_unchanged':unchanged['production'],'test_sources_unchanged':unchanged['test_modules'],
         'all_protected_sources_unchanged':all(unchanged.values()),'source_changes':changes,
         'module_discovery_unchanged':modules==after_modules,'seconds':round(elapsed,3),
         'sum_module_seconds':round(sum(x['seconds'] for x in results),3),
         'runner':'Each test*.py in tests, phase34/tests, phase567/tests and phase567/reference runs in a separate /usr/bin/python3 -B -m unittest discover -s DIR -p FILE -v process. No skips, original fixture changes or original assertion changes. Four separately added instruction-word tests.',
         'integrated_variant':integrations['integration.json']['contents']['variant'],
         'expected_overlay_package_sha256':integrations['integration.json']['contents']['expected_overlay_sha256'],
         'results':results}
save('summary.json',summary)
save('progress.json',summary)
print(json.dumps({'event':'complete',**{k:summary[k] for k in ['passed','modules','tests','skipped','failures','errors','seconds','all_protected_sources_unchanged','failed_modules']}}),flush=True)
sys.exit(0 if passed else 1)
