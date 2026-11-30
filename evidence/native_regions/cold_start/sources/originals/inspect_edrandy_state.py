#!/usr/bin/env python3
"""Read-only Edward Randy counters from Mednafen native F5 checkpoints.
WorkRAMH is byte-swapped to Saturn byte order, then symbols are resolved from
this exact build's ELF. Never writes emulator state or memory.
"""
from pathlib import Path
import argparse,gzip,json,struct,subprocess,re
STAGES=('logic','maps','sprites','slave','sound','vram','cd')
SCREENS=('title','select','options','starting','play','finished','error')

def symbols(elf):
    data=subprocess.check_output(['nm','-S','-n',str(elf)],text=True)
    result={}
    for m in re.finditer(r'^([0-9a-fA-F]+) ([0-9a-fA-F]+) [A-Za-z] _([^\s]+)$',data,re.M):
        name=m.group(3).split('.')[0]
        result[name]=int(m.group(1),16)
        if name=='er_perf':result['er_perf_size']=int(m.group(2),16)
    return result

def state_fields(state):
    b=Path(state).read_bytes()
    if b[:2]==b'\x1f\x8b':b=gzip.decompress(b)
    assert b[:8]==b'MDFNSVST','not native Mednafen state'
    w,h=struct.unpack_from('<II',b,24);pos=32+w*h*3;sections={}
    while pos+36<=len(b):
        name=b[pos:pos+32].split(b'\0')[0].decode('ascii');size=struct.unpack_from('<I',b,pos+32)[0]
        start=pos+36;end=start+size;assert end<=len(b),(name,size)
        fields={};p=start
        while p<end:
            nl=b[p];key=b[p+1:p+1+nl].decode('ascii');n=struct.unpack_from('<I',b,p+nl+1)[0]
            v=p+nl+5;assert v+n<=end,(name,key,n)
            fields[key]=b[v:v+n];p=v+n
        sections[name]=fields;pos=end
    assert pos==len(b),('state trailing bytes',pos,len(b))
    return sections

def memory(state):
    for section in state_fields(state).values():
        if 'WorkRAMH' in section:
            raw=bytearray(section['WorkRAMH']);assert len(raw)==1048576
            raw[0::2],raw[1::2]=raw[1::2],raw[0::2]
            return raw
    raise ValueError('state has no WorkRAMH')

def inspect(state,sym):
    raw=memory(state)
    def num(addr,n=4):
        off=addr-0x06000000
        assert 0<=off<len(raw)-n+1,(hex(addr),n)
        return int.from_bytes(raw[off:off+n],'big')
    def s(name,n=4):return num(sym[name],n) if name in sym else None
    o={'file':str(state)}
    for name in ('screen','age','video_clock','presented_states','omitted_states','misses','active_track','diagnostic_panel','timing','cursor'):
        o[name]=s(name)
    for name in ('paused','confirmed_clear','losing','track_started','working_logic','demo'):
        o[name]=s(name,1)
    if o['screen'] is not None and o['screen']<7:o['screen_name']=SCREENS[o['screen']]
    a=sym['board'];o['board_ticks']=num(a+53288);o['player_x']=num(a+32800+0x1504,2);o['player_y']=num(a+32800+0x1508,2)
    if 'er_perf' in sym:
        p=sym['er_perf'];o['perf']={}
        for i,stage in enumerate(STAGES):
            o['perf'][stage]=dict(zip(('last_ms','max_ms','total_ms','count'),(num(p+i*16+j*4) for j in range(4))))
        o['perf'].update({name:num(p+112+i*4) for i,name in enumerate(('logic_tenths','presented_tenths','max_gap_ms','cache_drops','base_vblank','base_logic','base_presented','last_ms'))})
        if sym.get('er_perf_size',0)>=168:
            o['perf'].update({name:num(p+144+i*4) for i,name in enumerate(('cd_last_kind','cd_last_id','cd_last_tick','cd_peak_kind','cd_peak_id','cd_peak_tick'))})
    for name,n in [('__jo_cd_play_end_fad',4),('__jo_cd_play_next_fad',4),('__jo_cd_stream_owner',1)]:o[name]=s(name,n)
    if '__jo_audio_cd' in sym:o['jo_audio_cd_words']=[num(sym['__jo_audio_cd']+4*i) for i in range(5)]
    cdb=state_fields(state).get('CDB',{})
    keys=('CurPosInfo.status','CurPosInfo.fad','CurPosInfo.rel_fad','CurPosInfo.tno','CurPosInfo.is_cdrom','CurPosInfo.repcount','CurSector','DrivePhase','CurPlayStart','CurPlayEnd','CurPlayRepeat','PlayRepeatCounter','PlayCmdRepCnt','PlayEndIRQType','CDDABuf_Count','PauseCounter','DT.Active')
    o['cdb']={k:int.from_bytes(cdb[k],'little') for k in keys if k in cdb}
    # Status values are defined by Mednafen 1.32.1 src/ss/cdb.cpp.
    status_names=('busy','pause','standby','play','seek','scan','open','no_disc','retry','error','fatal')
    st=o['cdb'].get('CurPosInfo.status')
    if st is not None and st<len(status_names):o['cdb']['status_name']=status_names[st]
    o['application_state_valid']=o['screen'] is not None and o['screen']<7 and o['board_ticks']<10000000
    return o

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--elf',type=Path,required=True);p.add_argument('states',type=Path,nargs='+');p.add_argument('--output',type=Path);p.add_argument('--brief',action='store_true');a=p.parse_args()
    sym=symbols(a.elf);data=[inspect(f,sym) for f in a.states]
    if a.output:a.output.write_text(json.dumps({'elf':str(a.elf),'symbols':{k:hex(v) for k,v in sym.items() if k in ('screen','board','er_perf','misses','active_track')},'snapshots':data},indent=2)+'\n')
    for o in data:
        if a.brief:
            pf=o.get('perf',{});st=lambda s:pf.get(s,{})
            cd=o['cdb']
            print(Path(o['file']).name, o.get('screen_name',o['screen']), 'tick',o['board_ticks'],'xy',o['player_x'],o['player_y'],'CD',o['misses'],'music',o['active_track'],o['track_started'],'drive',cd.get('status_name'),cd.get('CurPosInfo.tno'),cd.get('CurPosInfo.fad'),'fps',pf.get('logic_tenths'),pf.get('presented_tenths'),'maxgap',pf.get('max_gap_ms'),'logic',st('logic').get('max_ms'),'CDmax',st('cd').get('max_ms'),'drops',pf.get('cache_drops'))
        else:print(json.dumps(o,indent=2))
