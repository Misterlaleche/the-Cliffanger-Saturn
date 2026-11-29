#!/usr/bin/env python3
"""Specialize pinned R06 geometry instructions without lowering CPU semantics.

The fixed inventory records instruction heads actually executed by the accepted
F5/F6/F7 profile. Missing heads deliberately use the unchanged generic executor.
Every specialized operation is the original er_aot_instruction primitive; every
native edge checks the published CPU PC before jumping. No guessed instruction
length, branch semantics, cycle charge, or flags implementation is emitted.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re

SOURCE_PINS = {
    'project/cd/PROGRAM.BIN': '899cda0a02f78a2adca384162d868a86c0523e904f99f68b64bcdab308538ffe',
    'project/logic/fast_cpu.inc': 'ab418ab892402c73ddccc90231efb0981e5da1e5bd8634c3340a0fd43e82ef1c',
    'project/logic/fast_fault.inc': 'ddb3f41d5f4ef3b04858b18d6501f8509ff736e5644e9d4ea12549d59f640cd8',
    'project/logic/legacy_membership.inc': '8916733fd547c46e2dbca99905eea122598568de62f90a68acf8c3c024902a03',
}
HEAD_WORDS = '''0022f6:026d 0022fc:026d 002302:2b47 002306:2b47 00230a:2b47 00230e:7000 002310:7200 002312:343c
002316:3602 002318:966e 00231c:3d43 002320:3602 002322:966e 002326:3d43 00232a:3602 00232c:946e
002330:3d42 002334:966e 002338:3d43 00233c:342e 002340:362e 002344:43f9 00234a:2071 00234e:43f9
002354:2271 002358:45f8 00235c:286d 002360:99fc 002366:7800 002368:7a00 00236a:381c 00236c:3a1c
00236e:0c44 002372:6700 002376:082d 00237c:6702 00237e:4444 002380:d86d 002384:da6d 002388:2404
00238a:2605 00238c:d46e 002390:d66e 002394:1d43 002398:0242 00239c:0243 0023a0:0882 0023a4:6740
0023a6:0883 0023aa:673a 0023ac:e44a 0023ae:e74b 0023b0:d642 0023b2:3030 0023b6:672e 0023b8:162e
0023bc:0243 0023c0:1b7c 0023c6:7400 0023c8:1400 0023ca:e70a 0023cc:0244 0023d0:d842 0023d2:342e
0023d6:2672 0023da:1833 0023de:9803 0023e0:1004 0023e2:6000 0023e6:2404 0023e8:2605 0023ea:d46e
0023ee:d66e 0023f2:1d43 0023f6:0242 0023fa:0243 0023fe:0882 002402:673e 002442:da6e 002446:3605
002448:0243 00244c:e44b 00244e:47f9 002454:3033 002458:670e 002468:7800 00246a:7a00 00246c:381c
00246e:3a1c 002470:0c44 002474:6700 002902:026d 002908:026d 00290e:2b47 002912:2b47 002916:2b47
00291a:7000 00291c:7200 00291e:343c 002922:3602 002924:966e 002928:3d43 00292c:3602 00292e:966e
002932:3d43 002936:3602 002938:946e 00293c:3d42 002940:966e 002944:3d43 002948:7c00 00294a:342e
00294e:0882 002952:6704 002954:3c3c 002958:362e 00295c:0883 002960:6704 002966:43f9 00296c:2071
002970:43f9 002976:2271 00297a:47f8 00297e:2473 002982:2673 002986:286d 00298a:99fc 002990:6000
002994:026d 00299a:026d 0029a0:2b47 0029a4:2b47 0029a8:2b47 0029ac:7000 0029ae:7200 0029b0:343c
0029b4:3602 0029b6:966e 0029ba:3d43 0029be:3602 0029c0:966e 0029c4:3d43 0029c8:3602 0029ca:946e
0029ce:3d42 0029d2:966e 0029d6:3d43 0029da:7c00 0029dc:342e 0029e0:0882 0029e4:6704 0029e6:3c3c
0029ea:362e 0029ee:0883 0029f2:6704 0029f8:43f9 0029fe:2071 002a02:2271 002a06:47f8 002a0a:2473
002a0e:2673 002a12:286d 002a16:99fc 002a1c:7800 002a1e:7a00 002a20:381c 002a22:3a1c 002a24:0c44
002a28:6700 002a2c:082d 002a32:6702 002a34:4444 002a36:d86d 002a3a:da6d 002a3e:2404 002a40:2605
002a42:d46e 002a46:d66e 002a4a:bd42 002a4c:1d42 002a50:1d43 002a54:0242 002a58:0243 002a5c:0882
002a60:673a 002a62:0883 002a66:6734 002a68:e44a 002a6a:e74b 002a6c:d642 002a6e:3030 002a72:6728
002a74:162e 002a78:182e 002a7c:0243 002a80:1b7c 002a86:7400 002a88:1400 002a8a:e70a 002a8c:0244
002a90:d842 002a92:1832 002a96:9803 002a98:1004 002a9a:604c 002a9c:d86e 002aa0:da6e 002aa4:bf44
002aa6:3404 002aa8:3605 002aaa:0242 002aae:0243 002ab2:0882 002ab6:6730 002ae8:7800 002aea:7a00
002aec:381c 002aee:3a1c 002af0:0c44 002af4:6700 002af8:082d 002afe:6702 002b00:4444 002b02:d86d
002b06:da6d 002b0a:2404 002b0c:2605 002b0e:d46e 002b12:d66e 002b16:bd42 002b18:1d42 002b1c:1d43
002b20:0242 002b24:0243 002b28:0882 002b2c:673a 002b2e:0883 002b32:6734 002b34:e44a 002b36:e74b
002b38:d642 002b3a:3230 002b3e:6728 002b40:162e 002b44:182e 002b48:0243 002b4c:1b7c 002b52:7400
002b54:1401 002b56:e70a 002b58:0244 002b5c:d842 002b5e:1832 002b62:9803 002b64:1204 002b66:604c'''
SPANS = ((0x2376, 0x2478), (0x2a1c, 0x2b68))
HEADS = tuple((pc,op) for pc,op in
             (tuple(int(x,16) for x in item.split(':')) for item in HEAD_WORDS.split())
             if any(start <= pc < end for start,end in SPANS))


def sha(data):
    return hashlib.sha256(data.encode() if isinstance(data, str) else data).hexdigest()


def successors(rom, index):
    """Hints only: actual CPU PC is checked before following every edge."""
    pc, op = HEADS[index]
    admitted = {h for h, _ in HEADS}
    targets = []
    if op & 0xf000 == 0x6000:
        displacement = op & 255
        if displacement:
            if displacement & 128:
                displacement -= 256
            following = pc + 2
        else:
            displacement = int.from_bytes(rom[pc+2:pc+4], 'big', signed=True)
            following = pc + 4
        targets = [following, (pc+2+displacement) & 0xffffffff]
    elif index + 1 < len(HEADS) and HEADS[index+1][0] - pc <= 10:
        targets = [HEADS[index+1][0]]
    return list(dict.fromkeys(target for target in targets if target in admitted))


def prove_admission(root):
    text = (root/'project/logic/legacy_membership.inc').read_text()
    match = re.search(r'er_legacy_buckets_16\[3336\]\s*=\s*\{([^}]+)\}', text, re.S)
    if not match:
        raise ValueError('Legacy membership identity mismatch')
    buckets = [int(v,0) for v in re.findall(r'0[xX][0-9a-fA-F]+|\b\d+\b', match[1])]
    if len(buckets) != 3336:
        raise ValueError('Legacy membership identity mismatch')
    for pc,op in HEADS:
        legacy = pc < 0x68400 and buckets[pc>>7] & (1<<((pc>>4)&7))
        phase2 = (0x68ff2<=pc<0x69370 and (pc<0x6904e or
                  0x69298<=pc<0x692c8 or 0x692d4<=pc<0x69304 or pc>=0x69310))
        raster = 0xb920<=pc<0xb94e
        polling = pc in (0x4d66,0xb1c4)
        if pc&1 or pc>0xffff6 or legacy or phase2 or raster or polling:
            raise ValueError('Geometry head crosses original priority boundary: %06x'%pc)
    return {'legacy_membership_intersections': [], 'phase2_priority_intersections': [],
            'raster_priority_intersections': [], 'polling_priority_intersections': [],
            'readiness_owner': 'original er09_run', 'fault_sync_owner': 'original er09_run'}


def generate(root, output, check=False):
    root, output = Path(root).resolve(), Path(output).resolve()
    for relative, digest in SOURCE_PINS.items():
        path = root/relative
        if not path.is_file() or sha(path.read_bytes()) != digest:
            raise ValueError('R06 source SHA256 pin mismatch: ' + relative)
    rom = (root/'project/cd/PROGRAM.BIN').read_bytes()
    if len(rom) != 1048576 or len(HEADS) != 150 or tuple(sorted(set(HEADS))) != HEADS:
        raise ValueError('Geometry inventory identity mismatch')
    admission = prove_admission(root)
    # All generic streaming helpers are tied to these other PC families.
    for pc, op in HEADS:
        if int.from_bytes(rom[pc:pc+2], 'big') != op:
            raise ValueError('Geometry opcode identity mismatch')
        if pc == 0x9b20 or 0x6836c <= pc < 0x683fc or pc in (0x68716, 0x6b82e):
            raise ValueError('Pending streaming instruction is not admissible')

    decl = [
        '/* Generated by gen_geometry_aot.py. Exact observed heads only. */',
        'static __attribute__((noinline,noclone,optimize("O2"))) int er_native_geometry_run(unsigned pc);',
        'static __attribute__((always_inline)) inline int er_native_geometry_candidate(unsigned pc)',
        '{', ' static const unsigned char masks[8]={1,2,4,8,16,32,64,128};',
        ' if(pc&1u)return 0;',
    ]
    bitmaps = []
    for number, (start, end) in enumerate(SPANS):
        bits = [0]*((end-start+15)//16)
        for pc, _ in HEADS:
            if start <= pc < end:
                index = (pc-start)//2
                bits[index//8] |= 1 << (index%8)
        bitmaps.append(bits)
        decl.extend([
            ' {',
            '  static const unsigned char bits[]={' + ','.join('0x%02x'%v for v in bits) + '};',
            '  unsigned offset=pc-0x%xu;'%start,
            '  if(offset<0x%xu)return !!(bits[offset>>4]&masks[(offset>>1)&7u]);'%(end-start),
            ' }',
        ])
    decl += [' return 0;', '}', '']

    body = [
        '/* Generated by gen_geometry_aot.py from pinned ROM instruction heads.',
        ' * Include after the original accepted er_aot_instruction definition.',
        ' * This is an inner batch: the containing er09_run owns readiness and',
        ' * the sole fault synchronization. 0=no retirement/stop batch;',
        ' * 1=progress/ordinary exit; 3=progress/rejection or device boundary.',
        ' * A zero return may include a read-only original preflight. Never retry',
        ' * that instruction within the same generic batch. */',
        'static __attribute__((noinline,noclone,optimize("O2"))) int er_native_geometry_run(unsigned pc)',
        '{', ' int progressed=0,result;', ' unsigned pending=0;', ' switch(pc){',
    ]
    body += [' case 0x%xu:goto geometry_%06x;'%(pc,pc) for pc, _ in HEADS]
    body += [' default:return 0;', ' }']
    for index, (pc, op) in enumerate(HEADS):
        body.extend([
            'geometry_%06x:;'%pc,
            ' result=er_aot_instruction(0x%xu,0x%04xu,&pending);'%(pc,op),
            ' if(result!=1)return result?3:(progressed?3:0);',
            ' progressed=1;',
            ' if(cpu.cycles_remaining<=0)return 1;',
        ])
        body.extend(' if(cpu.pc==0x%xu)goto geometry_%06x;'%(target,target)
                    for target in successors(rom,index))
        body.append(' return 1;')
    body += ['}', '']
    files = {
        'phase567/cpu/er_native_geometry_decl.inc': '\n'.join(decl),
        'phase567/cpu/er_native_geometry_aot.inc': '\n'.join(body),
    }
    manifest = {
        'format': 'edrandy-native-geometry-aot-1', 'source_sha256': SOURCE_PINS,
        'head_count': len(HEADS), 'head_pcs': [pc for pc,_ in HEADS],
        'admission': admission,
        'regions': [{'start': start, 'end_exclusive': end,
                     'head_count': sum(start <= pc < end for pc,_ in HEADS)} for start,end in SPANS],
        'execution_policy': 'Unchanged er_aot_instruction with literal PC/opcode; guarded direct native successors; budget checked after each retirement',
        'fault_sync': 'Only containing er09_run synchronizes; no-sync inner function',
        'pending_streams': 'Excluded by pinned PC inventory and pinned primitive',
        'profile_scope': 'Fixed actually executed heads from accepted F5/F6/F7 instrumented profiles; omitted heads retain generic path',
        'generated_files_sha256': {name:sha(content) for name,content in files.items()},
        'performance_claim': 'None; require actual linked admission and paired native measurements',
    }
    files['tools/native_cpu/geometry_aot_manifest.json'] = json.dumps(manifest,indent=2)+'\n'
    for name, content in files.items():
        target=output/name
        if check:
            if not target.is_file() or target.read_text() != content:
                raise ValueError('Generated geometry output differs: ' + name)
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            temporary=target.with_name(target.name+'.tmp')
            temporary.write_text(content)
            temporary.replace(target)
    return manifest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root',type=Path,required=True)
    parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    manifest=generate(args.root,args.output,args.check)
    print(json.dumps({key:manifest[key] for key in ('head_count','regions','generated_files_sha256')},indent=2))


if __name__ == '__main__':
    main()
