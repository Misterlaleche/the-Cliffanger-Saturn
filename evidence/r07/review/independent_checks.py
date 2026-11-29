#!/usr/bin/env python3
"""Focused, read-only source checks for the isolated R07 candidates."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

sys.dont_write_bytecode = True
ROOT = Path('/tmp/cliffhanger-r05/work/Edward_Randy_R04_7_Fases_Fuentes')
WORK = Path('/tmp/cliffhanger-r07')
OUT = WORK / 'review'
BASE = WORK / 'baseline_audit/r06_cpu_originals'
A = WORK / 'memory/split_direct/phase567/cpu'
B = WORK / 'actor_words/candidate/phase567/cpu'
GEN = WORK / 'actor_words/candidate/tools/phase567_perf/gen_actor_words.py'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    OUT.mkdir(exist_ok=True)
    snapshot = json.loads((WORK / 'actor_words/r06_input_snapshot.json').read_text())
    assert all(sha(BASE / row['path']) == row['sha256'] for row in snapshot)
    base_names = {path.name for path in BASE.iterdir() if path.is_file()}
    changed_a = sorted(name for name in base_names if sha(BASE/name) != sha(A/name))
    changed_b = sorted(name for name in base_names if sha(BASE/name) != sha(B/name))
    assert changed_a == ['er567_overlay.c'], changed_a
    assert changed_b == ['er567_actor_full.inc'], changed_b
    assert {p.name for p in A.iterdir() if p.is_file()} == base_names
    assert {p.name for p in B.iterdir() if p.is_file()} == base_names | {'er567_actor_words.inc'}
    expected_b = (BASE/'er567_actor_full.inc').read_text().replace(
        '#include "er567_actor_full_data.inc"',
        '#include "er567_actor_full_data.inc"\n#include "er567_actor_words.inc"'
    ).replace(
        '/* Each fetch resolves the current page again: an indexed data ROM read may\n'
        ' * evict a page, so no instruction-page pointer survives an operand access. */\n'
        '#define ACT_EXT(n) er567_col_raw2(ctx,pc+2u*(n))',
        '/* Pinned immutable instruction words need no ROM page resolution. Actual\n'
        ' * indexed ROM operands still use the original live data helpers below. */\n'
        '#define ACT_EXT(n) er567_actor_words[index+(n)]'
    )
    assert expected_b == (B/'er567_actor_full.inc').read_text()

    fixture = json.loads((ROOT/'tools/phase567_perf/fixtures/actor_full_world_v3.json').read_text())
    rom = (ROOT/'project/cd/PROGRAM.BIN').read_bytes()
    assert len(rom) == 0x100000
    assert hashlib.sha256(rom).hexdigest() == fixture['program_sha256']
    body = rom[fixture['start']:fixture['end_exclusive']]
    assert body == bytes.fromhex(fixture['bytes'])
    assert hashlib.sha256(body).hexdigest() == fixture['sha256']
    words = [int(x,16) for x in re.findall(r'0x([0-9a-f]{4})', (B/'er567_actor_words.inc').read_text())]
    assert len(words) == 137
    assert b''.join(v.to_bytes(2,'big') for v in words) == body
    tags_text = (B/'er567_actor_full_data.inc').read_text()
    tagbody = tags_text.split('static const u8 er567_actor_tags[] = {',1)[1].split('};',1)[0]
    tags = [int(x) for x in re.findall(r'\d+',tagbody)]
    assert len(tags) == len(words)
    heads = [0x62b56+2*i for i,t in enumerate(tags) if t]
    assert heads == fixture['original_instruction_boundaries']
    entries = []
    for i,tag in enumerate(tags):
        if not tag:
            continue
        op = words[i]
        # Only the ACT_EXT calls that exist in the reviewed unmodified kernel.
        max_n = 0
        if tag in {1,7,9,12,13,17}:
            max_n = 1
        elif tag == 3 and op not in {0x1b7c,0x2a87}:
            max_n = 1
        elif tag == 4:
            max_n = 2 if ((op >> 9) & 1) else 1
        elif tag == 8:
            max_n = 2 if (op & 0x38) else 1
        elif tag == 14:
            max_n = 2 if op == 0x0c6d else 1
        next_head = next((j for j in range(i+1,len(tags)) if tags[j]),len(tags))
        assert i+max_n < len(words), (i,tag,max_n)
        assert i+max_n < next_head, (i,tag,max_n,next_head)
        entries.append(dict(pc=f'0x{0x62b56+2*i:06x}',word_index=i,handler=tag,
                            max_ACT_EXT=max_n,last_word_index=i+max_n))
    assert len(entries) == 77

    # Public equivalence: the only removed membership is already owned by
    # the earlier public actor branch. Check 32-bit unsigned boundaries too.
    prefixes = {0x62b56,0x62b5c,0x62b7c}
    def nonactor(pc):
        return (0x518 <= pc < 0xdbe or 0x5d1e0 <= pc < 0x5d360 or
                0x5d38e <= pc < 0x5dd8e or 0x5de40 <= pc < 0x5deda)
    def actor_branch(pc):
        return ((pc-0x62b56) & 0xffffffff) <= 0x110
    candidates = list(range(0x100001)) + [0xffffffff,0xfffffffe,0x80000000,0x7fffffff,0x1000000]
    for pc in candidates:
        original_selected = nonactor(pc) or pc in prefixes
        new_selected = pc in prefixes or nonactor(pc)
        assert original_selected == new_selected
        assert actor_branch(pc) or original_selected == nonactor(pc)
    assert all(actor_branch(pc) for pc in prefixes)

    # Independently verify failure happens before any output open/truncation.
    sentinel = b'pre-existing reviewed output\n'
    target = OUT/'generator_output.inc'
    input_file = OUT/'generator_input.bin'
    bad_inputs = {
        'empty': b'',
        'truncated': rom[:-1],
        'wrong_outside_actor': bytes([rom[0]^1])+rom[1:],
        'wrong_inside_actor': rom[:0x62b56]+bytes([rom[0x62b56]^1])+rom[0x62b57:],
    }
    failures = []
    for label,data in bad_inputs.items():
        input_file.write_bytes(data)
        target.write_bytes(sentinel)
        command = [sys.executable,str(GEN),'--rom',str(input_file),'--output',str(target)]
        result = subprocess.run(command,capture_output=True,text=True)
        assert result.returncode != 0
        assert 'World-v3' in result.stderr
        assert target.read_bytes() == sentinel
        failures.append(dict(case=label,returncode=result.returncode,preserved_existing=True))
    command = [sys.executable,str(GEN),'--rom',str(ROOT/'project/cd/PROGRAM.BIN'),'--output',str(target)]
    subprocess.run(command,check=True,capture_output=True)
    first = target.read_bytes()
    assert first == (B/'er567_actor_words.inc').read_bytes()
    subprocess.run(command,check=True,capture_output=True)
    assert target.read_bytes() == first

    # Retained logs are supporting evidence; verify their pinned source inputs
    # still match before referring to their results.
    test_reports = []
    for path in sorted((WORK/'memory/split_direct/tests').glob('*/result.json')):
        report = json.loads(path.read_text())
        assert report['passed'] and not report['failure_count'] and not report['error_count']
        assert report['inputs_sha256_before'] == report['inputs_sha256_after']
        assert all(sha(Path(name)) == digest for name,digest in report['inputs_sha256_after'].items())
        test_reports.append(dict(suite=report['suite'],tests=report['test_count']))
    a_build = json.loads((WORK/'memory/split_direct/build/build.json').read_text())
    for name,digest in a_build['input_sha256'].items():
        source = Path(name) if Path(name).is_absolute() else ROOT/name
        assert sha(source) == digest, name
    a_manifest = json.loads((WORK/'memory/split_direct/build/S2CPU.manifest.json').read_text())
    assert sha(WORK/'memory/split_direct/build/S2CPU.BIN') == a_manifest['package_sha256']
    assert (a_manifest['context_abi_version'],a_manifest['context_bytes'],a_manifest['entry_offset']) == (3,48,0)
    assert a_manifest['required_block_bytes'] == 23948 <= 24576
    symbols = (WORK/'memory/split_direct/build/symbols.txt').read_text()
    assert not re.search(r'\b_er567_selected\s*$',symbols,re.M)
    assert '_er567_selected_nonactor' in symbols and '_er567_actor_full' in symbols

    report = dict(
        result='PASS', scope='Focused independent source/bounds/generator checks; no native run or full build',
        changed_A=changed_a, changed_B=changed_b,
        exact_B_kernel_delta=True, words=len(words),admitted_heads=len(entries),
        max_table_word_index=max(x['last_word_index'] for x in entries),
        all_extensions_within_original_instruction=True,
        table_and_fixture_sha256=hashlib.sha256(body).hexdigest(),
        program_sha256=hashlib.sha256(rom).hexdigest(),
        routing_pcs_checked=len(candidates),
        generator_failure_cases=failures,generator_valid_output_reproducible=True,
        retained_A_test_inputs_verified=test_reports,
        retained_A_package_bytes=a_manifest['required_block_bytes'],
        retained_A_abi=[a_manifest['context_abi_version'],a_manifest['context_bytes']],
        discarded_direct_selector=True,
        reviewed_sources_sha256={str(p):sha(p) for p in [
            A/'er567_overlay.c',B/'er567_actor_full.inc',B/'er567_actor_full_data.inc',
            B/'er567_actor_words.inc',GEN,
            WORK/'actor_words/candidate/tools/phase567_perf/actor_words_probe.c',
            WORK/'actor_words/candidate/tests/test_stage567_actor_words.py']},
        heads=entries,
    )
    (OUT/'independent_checks.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k not in {'heads','reviewed_sources_sha256'}},indent=2))


if __name__ == '__main__':
    main()
