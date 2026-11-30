#!/usr/bin/env python3
"""Build the fixed current-checkpoint profile and a fresh uninstrumented control.

All dependencies are rebuilt from a pinned complete source tree. The bundled
replay template and expected hashes remove any historical workspace dependency.
"""
import argparse
import difflib
import hashlib
import json
import re
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def once(s, old, new):
    if s.count(old) != 1:
        raise ValueError(f'Expected one exact diagnostic anchor: {old[:100]!r}, got {s.count(old)}')
    return s.replace(old, new, 1)

def function_span(source, name):
    # All target definitions start at a line boundary and have no preprocessor
    # directive between their declarator and opening brace.
    pattern = re.compile(r'(?m)^(?P<sig>[^\n;{}#]*\b'+re.escape(name)+r'\s*\([^;{}]*?\))\s*\{')
    found = list(pattern.finditer(source))
    if len(found) != 1:
        raise ValueError((name, len(found)))
    m = found[0]
    # Preserve comments and strings while finding the matching closing brace.
    token = re.compile(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|[{}]', re.S)
    depth = 1
    for t in token.finditer(source, m.end()):
        if t.group() == '{': depth += 1
        elif t.group() == '}': depth -= 1
        if depth == 0:
            start=m.start();sig=m.group('sig')
            if sig.lstrip().startswith(name+'('):
                previous=source.rfind('\n',0,start-1)+1
                sig=source[previous:start]+sig;start=previous
            return start, m.end(), t.end(), sig
    raise ValueError('Unterminated function '+name)

def wrap(source, name, wrapper_body):
    start, opening, end, sig = function_span(source, name)
    implementation = re.sub(r'\b'+re.escape(name)+r'(?=\s*\()', 'rp_impl_'+name, sig, count=1)
    original = source[start:end]
    body = source[opening:end]
    replacement = sig+';\n'+implementation+'\n{'+body+'\n'+sig+'\n{\n'+wrapper_body+'\n}'
    changed = source[:start]+replacement+source[end:]
    assert changed[:start]+original+changed[start+len(replacement):] == source
    return changed

def route(source, name, args, route_id, cpu='cpu', pointer=False, extra=''):
    c = cpu+'->' if pointer else cpu+'.'
    return wrap(source, name, f' unsigned token=rp_enter({route_id},pc,{c}cycles_remaining);\n int result=rp_impl_{name}({args});\n {extra}\n rp_leave(token,{c}cycles_remaining,result,{c}pc);return result;')

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source', type=Path, required=True,
                   help='Complete source tree of checkpoint 808d2ea; kept separate from R06 and later candidates')
    p.add_argument('--output', type=Path, required=True)
    a=p.parse_args();root=a.source.resolve();out=a.output.resolve()
    if out.is_relative_to(root):
        raise ValueError('Keep diagnostic output outside the pinned source tree')
    pins_path=HERE/'pins.json';pins=json.loads(pins_path.read_text())
    inputs={str(root/rel):expected for rel,expected in pins['source_files'].items()}
    for fixture in pins['phases'].values():
        inputs[str(root/fixture['checkpoint_path'])]=fixture['checkpoint_sha256']
    changed=[str(p) for p,h in inputs.items() if not Path(p).is_file() or sha(p)!=h]
    if changed:raise ValueError('Pinned checkpoint source/fixture mismatch: '+', '.join(changed))
    replay=HERE/'replay.template.c'
    if sha(replay)!=pins['replay_template_sha256']:
        raise ValueError('Pinned replay template differs')
    template=replay.read_text()
    inverse=once(template,'#include "@BOARD_SOURCE@"','#include "../../phase567/cpu/er567_board.c"')
    inverse=once(inverse,'\n er_scale_install_trusted(erov_entry);','')
    begin=inverse.index(' char final_path[4096];')
    end=inverse.index(' return ferror(stdout)?8:0;',begin)
    inverse=inverse[:begin]+inverse[end:]
    if inverse!=(root/'tools/phase567_perf/replay.c').read_text():
        raise ValueError('Replay template no longer reconstructs the pinned original replay')
    out.mkdir(parents=True,exist_ok=False)
    originals={};modified={};transforms=[]
    def get(rel):
        if rel not in originals: originals[rel]=(root/rel).read_text()
        return modified.get(rel, originals[rel])
    def save(rel,s):
        modified[rel]=s
    adapter='phase567/cpu/er567_board.c'
    board='phase567/cpu/er_native_board.inc'
    fast='phase567/cpu/er_local_fast.inc'
    pages='phase567/cpu/er_native_pages.inc'
    context='phase567/cpu/er_scale_overlay_context.inc'
    core='project/logic/core/src/m68k/m68k.c'
    prefix='#include "'+str(HERE/'residual_profile.h')+'"\n'
    save(adapter, prefix+route(get(adapter),'er_fast','pc','RP_OUTER'))
    save(pages, route(get(pages),'translated','pc','RP_LEGACY'))
    phase2='project/logic/phase2_cpu.inc'
    save(phase2, route(get(phase2),'phase2_translated','pc','RP_PHASE2'))
    raster='project/logic/raster_cpu.inc'
    save(raster, route(get(raster),'er09_raster','pc','RP_RASTER'))
    actor='phase567/cpu/er_scale_actor.inc'
    # The public resident entry is split over two declarator lines.
    s=get(actor)
    s=once(s,'#define SCALE_DATA(w,n,a,v) ((void)0)','#define SCALE_DATA(w,n,a,v) rp_direct((w),(n),(a))')
    s=route(s,'er_scale_actor','pc,ctx','RP_ACTOR','ctx->cpu',True)
    save(actor,s)
    scroll='phase567/cpu/er567_scroll_bulk.c'
    s=get(scroll)
    s=once(s,'#define ER567_BULK_DATA(w,n,a,v) ((void)0)','#define ER567_BULK_DATA(w,n,a,v) rp_direct((w),(n),(a))')
    s=route(s,'er567_scroll_bulk','pc,ctx','RP_SCROLL','ctx->cpu',True)
    s=once(s,' c->cycles_remaining-=(int)(groups*(reverse?62u:60u));',' c->cycles_remaining-=(int)(groups*(reverse?62u:60u));\n rp_extra(RP_X_SCROLL_GROUPS,groups);')
    save(scroll,s)
    # Board helpers distinguish top-level requests from nested resolution calls.
    s=get(board)
    for name,width,write,helper in [('fr1',1,0,'RP_H_FR1'),('fr2',2,0,'RP_H_FR2'),('fr4',4,0,'RP_H_FR4'),('fw1',1,1,'RP_H_FW1'),('fw2',2,1,'RP_H_FW2'),('fw4',4,1,'RP_H_FW4')]:
        if write: body=f' rp_access_begin({helper},1,{width},a);rp_impl_{name}(a,v);rp_access_end();'
        else: body=f' rp_access_begin({helper},0,{width},a);unsigned value=rp_impl_{name}(a);rp_access_end();return value;'
        s=wrap(s,name,body)
    s=wrap(s,'read16',' rp_access_begin(RP_H_READ16,0,2,a);u16 value=rp_impl_read16(unused,a);rp_access_end();return value;')
    s=wrap(s,'put',' rp_access_begin(RP_H_PUT,1,2,a);rp_impl_put(a,d,mask);rp_access_end();')
    s=once(s,'            line=next-1;','            rp_extra(RP_X_SKIPPED_SCANLINES,next-line-1);\n            line=next-1;')
    save(board,s)
    # Separate generic opcode/extension fetch from ordinary data callbacks.
    s=get(fast)
    s=once(s,'#define ER09_FETCH16(a) ER09_R2(a)', '''static inline unsigned rp_generic_fetch(unsigned a)
{unsigned old=rp_intent;rp_intent=RP_FETCH;rp_region_pc=cpu.pc;rp_fetch(0,a==cpu.pc);unsigned v=ER09_R2(a);rp_intent=old;return v;}
#define ER09_FETCH16(a) rp_generic_fetch(a)''')
    s=wrap(s,'er10_resolve',' int result=rp_impl_er10_resolve(e,code,size,next,changed,changed_value,access);rp_decode(code,size,access,result);return result;')
    s=route(s,'er11_stream','pc,op,pending','RP_GENERIC_STREAM')
    instruction_body=''' int budget=cpu.cycles_remaining;rp_region_pc=pc;
 unsigned token=rp_enter(RP_GENERIC_INSTRUCTION,pc,budget);
 int delegated=pending && ((op==0x34d0u && pc==0x9b20u) ||
   (op==0x9398u && pc-0x6836cu<0x90u)
#ifdef ER13_HAVE_STREAM
   || (er13_overlay_executor && ((op==0x536du && pc==0x6b82eu) || (op==0x0c52u && pc==0x68716u)))
#endif
 );
 int result=rp_impl_er09_instruction(pc,op,pending);
 rp_instruction(pc,op,result,delegated,budget-cpu.cycles_remaining);
 rp_leave(token,cpu.cycles_remaining,result,cpu.pc);return result;'''
    s=wrap(s,'er09_instruction',instruction_body)
    run_body=''' unsigned token=rp_enter(RP_GENERIC_RUN,pc,cpu.cycles_remaining);
 rp_last_generic_result=99;
 int result=rp_impl_er09_run(pc);
 unsigned next=cpu.pc,why=RP_X_RUN_OTHER;
 if(cpu.cycles_remaining<=0)why=RP_X_RUN_BUDGET;
 else if((next==0x4d66u&&cpu.ppc==0x4d70u)||(next==0xb1c4u&&cpu.ppc==0xb1ccu))why=RP_X_RUN_POLL;
 else if(next<0x68400u&&(er_legacy_buckets_exact[next>>4]&er_legacy_masks[(next>>1)&7u]))why=RP_X_RUN_LEGACY;
 else if((next>=0x68ff2u&&next<0x69370u)&&(next<0x6904eu||(next>=0x69298u&&next<0x692c8u)||(next>=0x692d4u&&next<0x69304u)||next>=0x69310u))why=RP_X_RUN_PHASE2;
 else if(next>=0xb920u&&next<0xb94eu)why=RP_X_RUN_RASTER;
 else if(rp_last_generic_result==3)why=RP_X_RUN_PREFIX;
 else if(!result||rp_last_generic_result==0)why=RP_X_RUN_DECLINE;
 rp_extra(why,1);rp_leave(token,cpu.cycles_remaining,result,next);return result;'''
    s=wrap(s,'er09_run',run_body)
    save(fast,s)
    s=get(context)
    fetch='''#ifndef ER_SATURN
static u16 rp_overlay_fetch(u32 a)
{unsigned old=rp_intent;rp_intent=RP_FETCH;rp_fetch(1,0);u16 v=fr2(a);rp_intent=old;return v;}
#endif
'''
    s=once(s,'static const Er13OverlayContext er13_overlay_context={',fetch+'static const Er13OverlayContext er13_overlay_context={')
    s=once(s,' 0,fr2,',' 0,rp_overlay_fetch,')
    save(context,s)
    overlay='phase567/cpu/er567_overlay.c'
    save(overlay,prefix+route(get(overlay),'erov_entry','pc,ctx,opcode,pending','RP_OVERLAY','ctx->cpu',True))
    for rel,name,args,rid in [
      ('phase567/cpu/er567_actor_full.inc','er567_actor_full','pc,ctx','RP_OVERLAY_ACTOR'),
      ('phase567/cpu/er567_collision.inc','er567_collision','ctx,pc','RP_COLLISION'),
      ('phase567/cpu/er567_scroll.inc','er567_scroll_word','ctx,pc','RP_SCROLL_WORD'),
      ('phase567/cpu/er567_scroll.inc','er567_scroll_long','ctx,pc','RP_SCROLL_LONG'),
      ('phase567/cpu/er567_map_continuation.inc','er567_map_pairs','ctx,pc','RP_MAP')]:
        save(rel,route(get(rel),name,args,rid,'ctx->cpu',True))
    s=get(core)
    s=wrap(s,'m68k_fetch',' unsigned old=rp_intent;rp_intent=RP_FETCH;rp_fetch(2,cpu->pc==cpu->ppc);u16 v=rp_impl_m68k_fetch(cpu);rp_intent=old;return v;')
    # m68k_step_ex also includes exception and idle processing; preserve that
    # distinction in the counters rather than calling every step an instruction.
    s=wrap(s,'m68k_step_ex',' unsigned token=rp_enter(RP_CORE,cpu->pc,cpu->cycles_remaining);unsigned old=rp_intent,old_depth=rp_access_depth;rp_impl_m68k_step_ex(cpu,check_exceptions);rp_intent=old;rp_access_depth=old_depth;rp_leave(token,cpu->cycles_remaining,1,cpu->pc);')
    s=once(s,'if (er_poll_unchanged(cpu->pc)) {cpu->cycles_remaining=0;return;}','if (er_poll_unchanged(cpu->pc)) {rp_extra(RP_X_CORE_POLL,1);rp_extra(RP_X_CORE_POLL_CHARGE,cpu->cycles_remaining);cpu->cycles_remaining=0;return;}')
    s=once(s,'int m68k_execute(M68kCpu* cpu, int cycles_requested) {','int m68k_execute(M68kCpu* cpu, int cycles_requested) {\n    rp_extra(RP_X_EXECUTE,1);rp_extra(RP_X_EXECUTE_REQUESTED,cycles_requested);')
    save(core,prefix+s)
    # The template differs from the pinned original only by private trusted
    # publication and diagnostic endpoint output, verified above by inversion.
    s=once(template,'@BOARD_SOURCE@',str(out/'source'/adapter))
    s=once(s,'board.ticks=start;','board.ticks=start;rp_first_tick=start+40;rp_end_tick=end;')
    s=once(s,'  board_step(p,s);','  rp_active=(t>start+40u);\n  board_step(p,s);rp_end_job();')
    s=once(s,' return ferror(stdout)?8:0;',' rp_dump(argv[4]);\n return ferror(stdout)?8:0;')
    (out/'replay.c').write_text(s)
    (out/'baseline.c').write_text(once(template,'@BOARD_SOURCE@',str(root/adapter)))
    # Repoint only generated local copies. Every included original remains read-only.
    destinations={str((root/rel).resolve()):out/'source'/rel for rel in modified}
    include_rx=re.compile(r'(?m)^(\s*#\s*include\s*)"([^"]+)"')
    def rewrite(rel,s):
        def repl(m):
            name=m.group(2);original=(root/rel).parent/name
            if not original.exists(): original=root/'project/logic'/name
            if not original.exists(): return m.group(0)
            resolved=original.resolve();target=destinations.get(str(resolved),resolved)
            return m.group(1)+'"'+str(target)+'"'
        return include_rx.sub(repl,s)
    for rel,s in modified.items():
        dst=out/'source'/rel;dst.parent.mkdir(parents=True,exist_ok=True);dst.write_text(rewrite(rel,s))
    (out/'instrumentation.patch').write_text(''.join(''.join(difflib.unified_diff(originals[rel].splitlines(True),modified[rel].splitlines(True),fromfile='original/'+rel,tofile='diagnostic/'+rel)) for rel in modified))
    logic=root/'project/logic';frozen=out/'frozen.o'
    common=['cc','-O2','-std=gnu99','-DER_TRANSLATE','-DER13_OVERLAY_HOST_TEST','-DER_EXPORT','-DER_SCALE_RESIDENT_KERNELS','-I'+str(logic),'-I'+str(logic/'core/include')]
    core_sources=[root/rel for rel in pins['core_c_sources']]
    sources=[out/'replay.c',out/'source'/overlay,frozen,
             *[destinations.get(str(x.resolve()),x) for x in core_sources],HERE/'residual_profile.c']
    commands=[
        [*common,'-c',str(logic/'phase34_overlay.c'),'-o',str(frozen)],
        ['objcopy','--redefine-sym','erov_entry=er567_frozen_overlay',str(frozen)],
        [*common,str(out/'baseline.c'),str(root/overlay),str(frozen),*map(str,core_sources),'-o',str(out/'baseline')],
        [*common,*map(str,sources),'-o',str(out/'profile')],
    ]
    receipt={'format':'cliffanger-portable-current-host-profile-build-v1',
             'checkpoint_commit':pins['checkpoint_commit'],'source':str(root),'commands':commands,
             'input_sha256':inputs,'source_file_sha256':pins['source_files'],'pins_sha256':sha(pins_path),
             'selected_checkpoint_files_verified':len(pins['selected_checkpoint_files']),
             'frozen_callback_source_unchanged':True,'trusted_install_preserved':True,
             'native_timing_claim':False,'completed_commands':[],
             'tool_sha256':{p.name:sha(p) for p in [Path(__file__).resolve(),HERE/'residual_profile.c',HERE/'residual_profile.h',replay,pins_path]}}
    try:
        for index,command in enumerate(commands):
            with (out/f'compile_{index}.log').open('w') as log:
                r=subprocess.run(command,cwd=root,stdout=log,stderr=subprocess.STDOUT)
            receipt['completed_commands'].append({'index':index,'returncode':r.returncode})
            if r.returncode:raise RuntimeError(f'Host compile command {index} failed: see compile_{index}.log')
        receipt['originals_unchanged']=all(sha(p)==h for p,h in inputs.items())
        if not receipt['originals_unchanged']:raise ValueError('Pinned inputs changed during compilation')
        receipt.update(passed=True,compile_exit=0,binary_sha256=sha(out/'profile'),
                       control_binary_sha256=sha(out/'baseline'),frozen_object_sha256=sha(frozen))
        control={'format':'cliffanger-portable-current-host-control-v1','source':str(root),
                 'checkpoint_commit':pins['checkpoint_commit'],'commands':commands[:3],
                 'input_sha256':inputs,'source_file_sha256':pins['source_files'],
                 'pins_sha256':sha(pins_path),'passed':True,'trusted_install':True,'disabled':False,
                 'originals_unchanged':True,'binary_sha256':sha(out/'baseline'),
                 'replay_source_sha256':sha(out/'baseline.c'),'host_timing_is_saturn_performance':False}
        (out/'baseline_receipt.json').write_text(json.dumps(control,indent=2)+'\n')
    except Exception as error:
        receipt.update(passed=False,error=str(error))
        raise
    finally:
        receipt['originals_unchanged']=all(Path(p).is_file() and sha(p)==h for p,h in inputs.items())
        receipt['diagnostic_sha256']={str(p.relative_to(out)):sha(p) for p in sorted(out.rglob('*')) if p.is_file() and p.name!='build_receipt.json'}
        (out/'build_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
    print(json.dumps({'passed':True,'output':str(out),'originals_unchanged':receipt['originals_unchanged'],
                      'profile':str(out/'profile'),'baseline':str(out/'baseline')}))

if __name__=='__main__':main()
