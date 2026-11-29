#!/usr/bin/env python3
"""Compile two immutable 68000 actor regions through the accepted primitive.

This is deliberately not an instruction implementation. Every generated label
calls the pinned, always-inline er_aot_instruction with a constant PC and opcode.
The compiler removes the opcode decoder; the original operand validation,
memory operations, CCR calculation, cycle accounting and retirement survive.

The enclosing er09_run must perform its original readiness check and retain its
one final fault synchronization. See the generated declaration for the complete
inner-batch protocol. No modified ROM or semantic source is accepted.
"""
from pathlib import Path
import argparse
import hashlib
import json
import re
import tempfile


PINNED_INPUTS = {
    'project/cd/PROGRAM.BIN':
        '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe',
    'project/logic/fast_cpu.inc':
        'ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c',
    'project/logic/fast_fault.inc':
        'ddb3f41d5f4ef3b04858b18d6501f8509ff736e5644e9d4ea12549d59f640cd8',
    'project/logic/legacy_membership.inc':
        '8916733fd547c46e2dbca99905eea122598568de62f90a68acf8c3c024902a03',
}

# Independent static instruction inventory from the pinned ROM disassembly.
# It is data, not an opcode decoder or a replacement for the accepted core.
# Manager: evidence/r04/profile/hotspots/ghidra/range_060510.asm.txt, lines 1-62.
# Tail: the 16 actual heads at 06090a..06093e in the same World v3 program.
REGIONS = (
    (0x60510, 0x60608, (
        4, 6, 6, 4, 2, 4, 2, 4, 2, 4, 6, 2, 4, 2, 6, 6,
        4, 4, 2, 2, 2, 4, 4, 4, 4, 4, 4, 4, 6, 2, 4, 4,
        2, 6, 4, 4, 2, 6, 8, 2, 6, 6, 6, 2, 6, 4, 6, 6,
        2, 6, 2, 6, 2, 4, 2, 4, 2, 6, 4, 4, 4, 2,
    )),
    (0x6090a, 0x60940, (4, 4, 2, 2, 4, 2, 2, 4, 4, 6, 4, 4, 4, 2, 4, 2)),
)
DECL = 'phase567/cpu/er_native_actor_decl.inc'
BODY = 'phase567/cpu/er_native_actor_aot.inc'
MANIFEST = 'phase567/cpu/er_native_actor_manifest.json'


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def input_bytes(root):
    result = {}
    for relative, expected in PINNED_INPUTS.items():
        data = (root / relative).read_bytes()
        actual = sha256(data)
        if actual != expected:
            raise ValueError(f'SHA256 pin mismatch for {relative}: {actual} != {expected}')
        result[relative] = data
    if len(result['project/cd/PROGRAM.BIN']) != 0x100000:
        raise ValueError('Pinned ROM size must be exactly 1048576 bytes')
    return result


def word(rom, pc):
    return int.from_bytes(rom[pc:pc + 2], 'big')


def exit_after_retirement(op):
    return (op == 0x4e75 or (op & 0xffc0) in (0x4e80, 0x4ec0)
            or (op & 0xff00) == 0x6100)


def instruction_inventory(rom):
    instructions = []
    for start, end, lengths in REGIONS:
        pc = start
        for length in lengths:
            op = word(rom, pc)
            item = {'pc': pc, 'opcode': op, 'length': length,
                    'bytes': rom[pc:pc + length].hex(),
                    'control_exit': exit_after_retirement(op)}
            if (op & 0xf000) == 0x6000:
                displacement = op & 255
                if displacement:
                    if displacement & 128:
                        displacement -= 256
                    if length != 2:
                        raise ValueError(f'Branch length inventory mismatch at {pc:06x}')
                else:
                    displacement = word(rom, pc + 2)
                    if displacement & 0x8000:
                        displacement -= 0x10000
                    if length != 4:
                        raise ValueError(f'Branch length inventory mismatch at {pc:06x}')
                item['successors'] = sorted({pc + length, pc + 2 + displacement})
            else:
                item['successors'] = [pc + length]
            instructions.append(item)
            pc += length
        if pc != end:
            raise ValueError(f'Instruction inventory ends at {pc:06x}, expected {end:06x}')
    if len(instructions) != 78 or len({i['pc'] for i in instructions}) != 78:
        raise ValueError('Actor inventory must contain exactly 78 unique heads')
    return instructions


def prove_admission(inputs, instructions):
    """Check every priority boundary in the pinned original er09_run."""
    text = inputs['project/logic/legacy_membership.inc'].decode()
    match = re.search(r'er_legacy_buckets_16\[3336\]\s*=\s*\{([^}]+)\}', text, re.S)
    if not match:
        raise ValueError('Pinned legacy membership array identity mismatch')
    buckets = [int(value, 0) for value in re.findall(r'0[xX][0-9a-fA-F]+|\b\d+\b', match[1])]
    if len(buckets) != 3336:
        raise ValueError('Pinned legacy membership array size mismatch')
    for instruction in instructions:
        pc, op = instruction['pc'], instruction['opcode']
        legacy = pc < 0x68400 and buckets[pc >> 7] & (1 << ((pc >> 4) & 7))
        phase2 = (0x68ff2 <= pc < 0x69370 and
                  (pc < 0x6904e or 0x69298 <= pc < 0x692c8 or
                   0x692d4 <= pc < 0x69304 or pc >= 0x69310))
        raster = 0xb920 <= pc < 0xb94e
        poll = pc in (0x4d66, 0xb1c4)
        if pc & 1 or pc > 0xffff6 or legacy or phase2 or raster or poll:
            raise ValueError(f'Actor head intersects an original priority boundary: {pc:06x}')
        # Complete ER11_PENDING entry set in the pinned semantic primitive.
        pending = ((pc, op) in ((0x9b20, 0x34d0), (0x6b82e, 0x536d), (0x68716, 0x0c52))
                   or (0x6836c <= pc < 0x683fc and op == 0x9398))
        if pending:
            raise ValueError(f'Actor head can return a pending opcode: {pc:06x}')
    return {
        'legacy_membership_intersections': [],
        'phase2_priority_intersections': [],
        'raster_priority_intersections': [],
        'polling_priority_intersections': [],
        'pending_stream_intersections': [],
        'readiness_owner': 'original er09_run',
        'fault_sync_owner': 'original er09_run',
        'opcode_identity': 'whole immutable PROGRAM.BIN SHA256 pin',
        'extension_fetches': 'unchanged original ER09_FETCH16 calls inside er_aot_instruction',
    }


def render_declarations(instructions):
    heads = {instruction['pc'] for instruction in instructions}
    lines = [
        '/* Generated by tools/native_cpu/gen_actor_aot.py. Do not edit.',
        ' * Exact admission for two immutable World v3 actor regions.',
        ' * Include before fast_cpu.inc; include er_native_actor_aot.inc after it.',
        ' * Contract: caller already passed er09_ready(pc), with cpu.pc == pc.',
        ' * 0: nothing retired; stop this generic batch without retrying the head.',
        ' *    Original read-only RTS stack preflight may have occurred once.',
        ' * 1: progress; apply the original er09_run post-retirement boundaries.',
        ' * 3: progress followed by rejection/device boundary; stop this batch.',
        ' * The inner function never synchronizes faults. The enclosing generic',
        ' * batch must perform its original single final er09_sync_fault call.',
        ' * Both opcode and semantic source identities are build-time pinned.',
        ' */',
        '#ifndef ER_NATIVE_ACTOR_DECL_INCLUDED',
        '#define ER_NATIVE_ACTOR_DECL_INCLUDED 1',
        'static const unsigned char er_native_actor_masks[8]={1,2,4,8,16,32,64,128};',
    ]
    for index, (start, end, _) in enumerate(REGIONS):
        bitmap = [0] * ((end - start + 15) // 16)
        for pc in heads:
            if start <= pc < end:
                offset = (pc - start) // 2
                bitmap[offset >> 3] |= 1 << (offset & 7)
        values = ','.join(f'0x{value:02x}' for value in bitmap)
        lines.append(f'static const unsigned char er_native_actor_heads_{index}[{len(bitmap)}]={{{values}}};')
    lines += [
        'static inline int er_native_actor_candidate(unsigned pc)',
        '{',
        ' unsigned offset;',
        ' if(pc&1u)return 0;',
    ]
    for index, (start, end, _) in enumerate(REGIONS):
        lines += [
            f' offset=pc-0x{start:06x}u;',
            f' if(offset<0x{end-start:x}u)return er_native_actor_heads_{index}[offset>>4]&',
            '  er_native_actor_masks[(offset>>1)&7u];',
        ]
    lines += [
        ' return 0;',
        '}',
        'static __attribute__((noinline,noclone,optimize("O2"))) int er_native_actor_run(unsigned pc);',
        '#endif',
        '',
    ]
    return '\n'.join(lines).encode()


def render_body(instructions):
    heads = {instruction['pc'] for instruction in instructions}
    lines = [
        '/* Generated by tools/native_cpu/gen_actor_aot.py. Do not edit.',
        ' * Constant-PC/opcode partial evaluation of the accepted R06 primitive.',
        ' * All extension reads, operand guards, device behavior, CCR and cycles',
        ' * come from er_aot_instruction. Every retirement checks the cycle budget.',
        ' * Admission proof excludes all original priority and pending-stream heads.',
        ' * Only the enclosing generic batch synchronizes the fault latch.',
        ' */',
        '#ifndef ER_NATIVE_ACTOR_DECL_INCLUDED',
        '#error "Include er_native_actor_decl.inc before fast_cpu.inc"',
        '#endif',
        '#ifndef ER_NATIVE_ACTOR_BODY_INCLUDED',
        '#define ER_NATIVE_ACTOR_BODY_INCLUDED 1',
        'static __attribute__((noinline,noclone,optimize("O2"))) int er_native_actor_run(unsigned pc)',
        '{',
        ' unsigned pending;',
        ' int progressed=0;',
        ' /* Pinned actor heads cannot return ER11_PENDING. A nonzero exceptional',
        '  * result is the existing completed-prefix boundary protocol. A failed',
        '  * RTS preflight is not retried, even when no instruction retired. */',
        '#define ER_ACTOR_RETIRE(address,opcode) do { \\',
        ' int result=er_aot_instruction((address),(opcode),&pending); \\',
        ' if(result!=1)return result||progressed?ER11_PREFIX_REJECT:0; \\',
        ' progressed=1;if(cpu.cycles_remaining<=0)return 1; \\',
        '} while(0)',
        ' switch(pc){',
    ]
    for instruction in instructions:
        pc = instruction['pc']
        lines.append(f' case 0x{pc:06x}u:goto L_{pc:06x};')
    lines += [' default:return 0;', ' }']
    for instruction in instructions:
        pc, op = instruction['pc'], instruction['opcode']
        lines += [f'L_{pc:06x}:', f' ER_ACTOR_RETIRE(0x{pc:06x}u,0x{op:04x}u);']
        if not instruction['control_exit']:
            for successor in instruction['successors']:
                if successor in heads:
                    lines.append(f' if(cpu.pc==0x{successor:06x}u)goto L_{successor:06x};')
        lines.append(' return 1;')
    lines += ['#undef ER_ACTOR_RETIRE', '}', '#endif', '']
    return '\n'.join(lines).encode()


def generate(root, output, check=False):
    root, output = Path(root), Path(output)
    inputs = input_bytes(root)
    instructions = instruction_inventory(inputs['project/cd/PROGRAM.BIN'])
    proof = prove_admission(inputs, instructions)
    generated = {DECL: render_declarations(instructions), BODY: render_body(instructions)}
    manifest = {
        'format_version': 1,
        'generator': 'tools/native_cpu/gen_actor_aot.py',
        'generator_sha256': sha256(Path(__file__).read_bytes()),
        'input_sha256': PINNED_INPUTS,
        'generated_files_sha256': {name: sha256(data) for name, data in generated.items()},
        'regions': [{'start': start, 'end_exclusive': end, 'head_count': len(lengths)}
                    for start, end, lengths in REGIONS],
        'head_count': len(instructions),
        'head_pcs': [instruction['pc'] for instruction in instructions],
        'instructions': instructions,
        'admission_proof': proof,
        'return_protocol': {'0': 'no progress; stop without retry',
                            '1': 'progress; original generic post-retirement checks',
                            '3': 'progress; stop at rejection or device boundary'},
    }
    generated[MANIFEST] = (json.dumps(manifest, indent=2, sort_keys=True) + '\n').encode()
    # Validate every input and construct every output before publishing anything.
    if check:
        for name, data in generated.items():
            path = output / name
            if not path.is_file() or path.read_bytes() != data:
                raise ValueError(f'Generated output differs: {name}')
    else:
        for name, data in generated.items():
            path = output / name
            path.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as temporary:
                temporary.write(data)
                temporary_path = Path(temporary.name)
            temporary_path.replace(path)
    return manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, required=True, help='Root with pinned project inputs')
    parser.add_argument('--output', type=Path, required=True, help='Output root for phase567/cpu')
    parser.add_argument('--check', action='store_true', help='Validate all generated bytes without writing')
    args = parser.parse_args()
    manifest = generate(args.root, args.output, check=args.check)
    print(json.dumps({'head_count': manifest['head_count'], 'check': args.check,
                      'manifest': str(args.output / MANIFEST),
                      'generated_files_sha256': manifest['generated_files_sha256']}, sort_keys=True))


if __name__ == '__main__':
    main()
