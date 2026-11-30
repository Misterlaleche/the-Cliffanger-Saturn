"""Export the observed original opening as native sprites and sparse changes.

No game CPU code or bitmap video is played by the Saturn runtime. The bundled
read-only MAME observation supplies timing/placement/palettes; every texture pen
is decoded from the user-supplied, manifest-checked original World ver. 3 ROM.
"""
from pathlib import Path
import argparse,hashlib,io,json,lzma,struct,sys,wave
from decimal import Decimal,ROUND_FLOOR,ROUND_CEILING
import numpy as np

HEADER=struct.Struct('>4s10H10I')
COMMAND=struct.Struct('>hhHHHH')
VRAM=0x10000
FONT_FIRST,FONT_END=0x36800,0x37400
FIRST,LAST=1,2431
WORDS=17424

def sha(data):return hashlib.sha256(data).hexdigest()
def align(n,boundary=32):return (n+boundary-1)&-boundary

class Atlas:
    def __init__(self):
        self.data=bytearray(); self.images=[];self.keys={}
    def add(self,pens,x,y,pal,flip=0):
        yy,xx=np.nonzero(pens)
        if len(yy)==0:return None
        width=(int(xx.max()-xx.min())+8)&-8
        left=min(int(xx.min()),pens.shape[1]-width)
        top,bottom=int(yy.min()),int(yy.max())+1
        crop=pens[top:bottom,left:left+width]
        x+=pens.shape[1]-left-width if flip&1 else left
        y+=pens.shape[0]-bottom if flip&2 else top
        if x>=256 or x+width<=0 or y>=240 or y+len(crop)<=0:return None
        packed=((crop[:,::2]<<4)|crop[:,1::2]).tobytes()
        size=(width//8<<8)|len(crop)
        key=(size,packed)
        if key not in self.keys:
            current=VRAM+len(self.data)
            if current<FONT_END and current+len(packed)>FONT_FIRST:
                self.data.extend(bytes(FONT_END-current))
            self.keys[key]=(VRAM+len(self.data))//8
            self.images.append((self.keys[key],crop.copy()))
            self.data.extend(packed);self.data.extend(bytes(-len(self.data)%8))
        return (x+32,y,self.keys[key],size,pal,flip)

def palette(row):
    w=row[13328:].reshape(-1,2).astype(np.uint32)
    return ((w[:,1]>>3&31)|((w[:,1]>>11&31)<<5)|((w[:,0]>>3&31)<<10)).astype(np.uint16)

def commands(row,frame,atlas,gfx,keep_cabinet=False,clip=None):
    commands={}
    ctrl=row[:16].reshape(2,8).astype(int)
    assert not(ctrl[0,0]&128)
    def add(slot,pens,x,y,pal,flip=0):
        if clip is not None:
            if flip&2:pens=pens[::-1];flip&=1
            lo=max(0,clip[0]-y);hi=min(len(pens),clip[1]-y)
            if hi<=lo:return
            pens=pens[lo:hi];y+=lo
        cmd=atlas.add(pens,x,y,pal,flip)
        if cmd is not None:commands[slot]=cmd
    for k in (2,1,0):
        c=ctrl[k//2];shift=8*(k%2)
        mode=(c[6]>>shift)&255
        assert not(mode&0x23)
        if not(c[5]>>shift&128):continue
        size=8 if mode&128 else 16
        assert size==(8 if k==0 else 16)
        xs,ys=c[1+2*(k%2):3+2*(k%2)]
        assert xs==ys==0
        rows=row[9232+1024*k:9232+1024*(k+1)]
        maps=row[1040+2048*k:1040+2048*(k+1)]
        bank=4096 if k>=2 and ((c[7]>>shift)&0xf0)==0 else 0
        group=1<<((c[5]>>(shift+3))&15)
        for ty in range(0,32):
            y=ty*size-8
            lo=max(0,-y);hi=min(size,240-y)
            if hi<=lo:continue
            if k==0 and not keep_cabinet and (y<16 or y>=224):continue
            d=np.array([int(rows[(ty*size+dy)//group]) if mode&0x40 else 0 for dy in range(lo,hi)])
            cuts=np.r_[0,np.flatnonzero(d[1:]!=d[:-1])+1,len(d)]
            for part,(a,b) in enumerate(zip(cuts,cuts[1:])):
                dx=int(d[a])%(size*64)
                assert dx%size==0
                for tx in range(256//size):
                    sx=(tx+dx//size)%64
                    index=ty*64+sx if size==8 else (sx&31)+32*ty+1024*(sx//32)
                    word=int(maps[index]);code=(word&4095)+bank;pal=(word>>12)+(0,16,32)[k]
                    pens=gfx[min(k,2)][code][lo+a:lo+b]
                    add((0 if k==2 else 1 if k==1 else 3,ty,tx,part),pens,tx*size,y+lo+a,pal)
    for n,(yy,code,xx,unused) in enumerate(row[16:1040].reshape(-1,4).astype(int)):
        if not code:continue
        if yy&0x1000 and frame&1:continue
        count=1<<((yy>>9)&3)
        x=240-((xx&255)-(xx&256));y=240-((yy&255)-(yy&256))-8-(count-1)*16
        # Do not invent horizontal wrapping: MAME uses the signed nine-bit coordinate.
        assert xx>>14==0,('sprite priority',frame,n,hex(xx))
        flip=(1 if yy&0x2000 else 0)|(2 if yy&0x4000 else 0)
        for col in range(1+bool(yy&0x800)):
            base=(code&-count)-col*count
            pens=gfx[3][np.arange(base,base+count)%len(gfx[3])].reshape(count*16,16)
            add((2,n,col,0),pens,x-col*16,y,48+((xx>>9)&31),flip)
    return commands

def raster_commands(row,frame,atlas,gfx,events,keep_cabinet=False):
    if not events:return commands(row,frame,atlas,gfx,keep_cabinet)
    result={};first=0
    bands=[]
    for last,state in events:
        end=min(240,last-7) # Driver update_partial includes the current line.
        if end>first:bands.append((first,end,state));first=end
    if first<240:bands.append((first,240,row))
    for top,bottom,state in bands:
        for key,value in commands(state,frame,atlas,gfx,keep_cabinet,(top,bottom)).items():
            # Adjacent clipped pieces keep their original draw ordering.
            # Only an original column/tile crossing a latch needs a new slot.
            while key in result:key=(*key[:3],key[3]+16)
            result[key]=value
    return result

def render(commands,atlas,pal,bg):
    out=np.full((240,320),0,np.uint16);out[:,32:288]=bg
    images=dict(atlas.images)
    for slot,cmd in sorted(commands.items()):
        x,y,src,size,p,flip=cmd
        pens=images[src]
        if flip&1:pens=pens[:,::-1]
        if flip&2:pens=pens[::-1]
        x0=max(32,x);x1=min(288,x+pens.shape[1]);y0=max(0,y);y1=min(240,y+pens.shape[0])
        if x0>=x1 or y0>=y1:continue
        pp=pens[y0-y:y1-y,x0-x:x1-x]
        view=out[y0:y1,x0:x1];mask=pp!=0
        view[mask]=pal[p*16+pp[mask].astype(int)]
    return out

def native_count(items):
    count=0
    for c in items.values():
        height=c[3]&255;offset=0
        while offset<height:
            h=height-offset
            h=64 if h>=64 else 32 if h>=32 else 16 if h>16 else h
            top=c[1]+(height-h-offset if c[5]&2 else offset)
            count+=top<240 and top+h>0
            offset+=h
    return int(count)

def cabinet_mask(rows,frame,gfx):
    """Only the deliberately removed INSERT COIN/Credit glyph footprints.

    The original can change a cabinet tile while the first visible scanline
    is being drawn. Adjacent observed states bound those glyph footprints;
    background/story pixels elsewhere, including these rows, remain checked.
    """
    mask=np.zeros((240,256),dtype=bool)
    for index in range(max(0,frame-2),min(len(rows),frame+1)):
        words=rows[index,1040:3088]
        for y in (0,8,224,232):
            ty=(y+8)//8
            for tx in range(32):mask[y:y+8,tx*8:tx*8+8]|=gfx[0][int(words[ty*64+tx])&4095]!=0
    return mask

def audio_bank(root):
    sources=[(root/'project/cd/FXBANK.BIN',0x35),
             (root/'phase567/generated/audio/F7FX0.BNK',0x1a)]
    entries=[];payload=bytearray();provenance=[]
    for source,wanted in sources:
        data=source.read_bytes();count=struct.unpack_from('>I',data)[0];base=4+count*12
        matches=[struct.unpack_from('>HHII',data,4+12*i) for i in range(count)
                 if struct.unpack_from('>H',data,4+12*i)[0]&0x7fff==wanted]
        if len(matches)!=1:raise ValueError('Original effect missing or duplicated: '+hex(wanted))
        flags,rate,offset,size=matches[0];sample=data[base+offset:base+offset+size]
        if len(sample)!=size:raise ValueError('Truncated original effect')
        if wanted==0x1a and sha(sample)!='f5bac77df644da747a17748d0bb3d3ea2a105962b79359aaafa0561f530a0fcd':
            raise ValueError('Original effect1A differs from verified F7 capture')
        entries.append((flags,rate,len(payload),size));payload.extend(sample);payload.extend(bytes(-len(payload)%4))
        provenance.append(dict(command=f'{wanted:02X}',source=str(source.relative_to(root)),
                               source_sha256=sha(data),sample_sha256=sha(sample),bytes=size,rate=rate))
    return struct.pack('>I',len(entries))+b''.join(struct.pack('>HHII',*e) for e in entries)+payload,provenance

def opening_music(root):
    """Keep every original PCM sample overlapping the complete0F interval.

    This independent clean-reset capture has no inputs or injected commands.
    The preceding35 explosions and following1A effect lie outside the selected
    interval. Decimal timestamp conversion avoids binary-float boundary drift.
    """
    source=root/'evidence/r09_startup/original_entrance_audio.wav'
    data=source.read_bytes()
    if sha(data)!='d89c52d8611bd5df245a69c7c92718a03835eee72821447ccc9290651e3ccf5c':
        raise ValueError('Original opening audio capture identity')
    log=root/'asset_sources/Verificacion/R09/startup/source/commands.tsv'
    commands=log.read_bytes()
    if sha(commands)!='396173e4a8cff1e1998e4438a0a5b3d938180b1d5321d5561873915cfcad7298':
        raise ValueError('Original opening audio command observation identity')
    events=[(int(frame),Decimal(seconds),int(command,16))
            for frame,seconds,command in (line.split('\t') for line in commands.decode().splitlines()[1:])]
    starts=[i for i,e in enumerate(events) if e[2]==0x0f]
    if len(starts)!=1:raise ValueError('Original opening0F cue extent')
    index=starts[0];first=events[index];last=events[index+1]
    if (first[0],last[0],last[2])!=(963,2343,1):
        raise ValueError('Original opening0F stop boundary')
    if any(first[1]<=time<last[1] and command!=0x0f for _,time,command in events):
        raise ValueError('Another original sound overlaps the opening music')
    with wave.open(io.BytesIO(data),'rb') as capture:
        if (capture.getnchannels(),capture.getsampwidth(),capture.getframerate(),capture.getcomptype())!=(2,2,44100,'NONE'):
            raise ValueError('Original opening PCM format')
        rate=capture.getframerate();capture_samples=capture.getnframes()
        start=int((first[1]*rate).to_integral_value(rounding=ROUND_FLOOR))
        end=int((last[1]*rate).to_integral_value(rounding=ROUND_CEILING))
        if not 0<=start<end<=capture_samples:raise ValueError('Original opening PCM bounds')
        capture.setpos(start);pcm=capture.readframes(end-start)
    if len(pcm)!=(end-start)*4:raise ValueError('Original opening PCM truncated')
    padding=(-(end-start))%588
    output=io.BytesIO()
    with wave.open(output,'wb') as track:
        track.setnchannels(2);track.setsampwidth(2);track.setframerate(rate)
        track.writeframes(pcm+bytes(padding*4))
    result=output.getvalue()
    metadata=dict(original_command='0F',physical_track=14,file='project/tracks/13_0F_INTRO.wav',
                  bytes=len(result),sha256=sha(result),source=str(source.relative_to(root)),
                  source_sha256=sha(data),source_capture_samples=capture_samples,
                  command_log=str(log.relative_to(root)),command_log_sha256=sha(commands),
                  source_start_state=first[0],source_end_state=last[0],
                  source_start_seconds=str(first[1]),source_end_seconds=str(last[1]),
                  original_interval_seconds=str(last[1]-first[1]),
                  source_start_sample=start,source_end_sample_exclusive=end,source_pcm_samples=end-start,
                  source_pcm_sha256=sha(pcm),rate=rate,channels=2,sample_bits=16,
                  conversion='None; original little-endian signed stereo PCM copied unchanged',
                  boundary_rounding='floor(start*44100), ceil(stop*44100); all overlapping source samples retained',
                  resampled=False,normalized=False,other_commands_in_interval=[],
                  excluded_effects=['35 before0F','1A after stop01'],tail_silence_samples=padding,
                  total_samples=end-start+padding,sectors=(end-start+padding)//588,
                  pcm_sha256=sha(pcm+bytes(padding*4)),
                  original_twelve_tracks_unchanged=True)
    return result,metadata

def build(root,verify=False):
    source=root/'asset_sources/Verificacion/R09/startup/source'
    provenance=json.loads((source/'provenance.json').read_text())
    compressed=(source/'startup_states.bin.xz').read_bytes()
    if sha(compressed)!=provenance['states_xz_sha256']:raise ValueError('Startup source archive identity')
    raw=lzma.decompress(compressed)
    if sha(raw)!=provenance['states_sha256'] or len(raw)!=(LAST+1)*WORDS*2:
        raise ValueError('Startup source observation identity/extent')
    rows=np.frombuffer(raw,dtype='>u2').reshape(-1,WORDS)
    raster_raw=lzma.decompress((source/'raster_states.bin.xz').read_bytes())
    if sha(raster_raw)!=provenance['raster_states_sha256']:raise ValueError('Opening raster observation identity')
    stride=16+WORDS*2
    if len(raster_raw)%stride:raise ValueError('Opening raster observation extent')
    raster={}
    for off in range(0,len(raster_raw),stride):
        state,screen_frame,line,hpos=struct.unpack_from('>4I',raster_raw,off)
        if screen_frame!=state-1 or not 8<=line<248:raise ValueError('Original raster latch coordinates')
        snapshot=np.frombuffer(raster_raw,dtype='>u2',count=WORDS,offset=off+16)
        raster.setdefault(state,[]).append((line,snapshot))
    decoder=root/'asset_sources/Arcade/extraccion_R05';sys.path.insert(0,str(decoder))
    from arcade import graphics
    rom=root/'asset_sources/Arcade/roms/edrandy.zip'
    gfx=graphics(rom)
    events={}
    for line in (source/'commands.tsv').read_text().splitlines()[1:]:
        tick,seconds,command=line.split('\t');tick=int(tick)
        if FIRST<=tick<=LAST:events.setdefault(tick,[]).append(int(command,16))
    atlas=Atlas();previous={};previous_palettes={};patches=[];slots=set();lut_keys={};luts=[]
    max_commands=0;max_active=0;reference_hash=hashlib.sha256();checked=0;ignored=0
    reference=None;verification_atlas=Atlas()
    if verify:
        reference=lzma.open(source/'reference_rgb32.bin.xz','rb')
        reference.read(256*240*4) # callback1 precedes the first source state.
    for frame in range(FIRST,LAST+1):
        row=rows[frame-1];pal=palette(rows[frame])
        if np.any(row[1040+3*2048:1040+4*2048]):raise ValueError('Opening bottom plane is no longer blank')
        current=raster_commands(row,frame,atlas,gfx,raster.get(frame,[]))
        max_commands=max(max_commands,native_count(current));max_active=max(max_active,len(current))
        slots.update(current)
        changes=[(key,current.get(key,(0,0,0,0,0,0))) for key in sorted(set(previous)|set(current))
                 if previous.get(key)!=current.get(key)]
        palette_changes=[]
        for source_bank in sorted(set(c[4] for c in current.values())):
            original=pal[source_bank*16:source_bank*16+16].astype('>u2').tobytes()
            # Pen zero is transparent; the original opaque background is a polygon.
            key=b'\0\0'+original[2:]
            if key not in lut_keys:lut_keys[key]=len(luts);luts.append(key)
            index=lut_keys[key]
            if previous_palettes.get(source_bank)!=index:
                palette_changes.append((int(source_bank),index));previous_palettes[source_bank]=index
        patches.append((int(pal[1280]),changes,palette_changes,events.get(frame,[])))
        previous=current
        if reference is not None:
            data=reference.read(256*240*4)
            if len(data)!=256*240*4:raise ValueError('Truncated independent MAME reference')
            expected=np.frombuffer(data,dtype=np.uint32).reshape(240,256)
            expected=((expected>>19&31)|((expected>>11&31)<<5)|((expected>>3&31)<<10)).astype(np.uint16)
            actual=render(raster_commands(row,frame,verification_atlas,gfx,raster.get(frame,[]),True),verification_atlas,pal,int(pal[1280]))[:,32:288]
            excluded=cabinet_mask(rows,frame,gfx);ignored+=int(np.count_nonzero(excluded))
            differences=int(np.count_nonzero((expected!=actual)&~excluded))
            if differences:raise ValueError(f'Original callback{frame+1}: {differences} unequal RGB555 pixels')
            reference_hash.update(expected.astype('>u2').tobytes());checked+=1
    if reference:reference.close()
    slots=sorted(slots);slot_index={key:i for i,key in enumerate(slots)}
    if len(slots)>2048 or max_commands>630:raise ValueError('Opening exceeds native command budget')
    atlas.data.extend(bytes(-len(atlas.data)%32));lut_off=len(atlas.data)
    atlas.data.extend(b''.join(luts))
    if VRAM+len(atlas.data)>0x80000:raise ValueError('Opening exceeds existing VDP1 texture RAM')
    index_off=64;stream_off=index_off+(len(patches)+1)*4;stream=bytearray();indices=[]
    for bg,changed,pal_changed,sounds in patches:
        indices.append(stream_off+len(stream));stream.extend(struct.pack('>4H',bg,len(changed),len(pal_changed),len(sounds)))
        for key,c in changed:stream.extend(struct.pack('>H',slot_index[key])+COMMAND.pack(*c))
        for pair in pal_changed:stream.extend(struct.pack('>HH',*pair))
        for sound in sounds:stream.extend(struct.pack('>H',sound))
        stream.extend(bytes(-len(stream)%4))
    indices.append(stream_off+len(stream));atlas_off=align(stream_off+len(stream))
    if atlas_off>0x60000:raise ValueError('Opening timeline exceeds bounded pregame scratch')
    total=atlas_off+len(atlas.data)
    header=HEADER.pack(b'EIN1',1,64,320,240,len(patches),len(slots),len(luts),max_commands,0,0,
                       index_off,stream_off,atlas_off,len(atlas.data),lut_off,total,FIRST,6000000,103024,128)
    bank=header+b''.join(struct.pack('>I',offset) for offset in indices)+stream
    bank+=bytes(atlas_off-len(bank))+atlas.data
    fx,fx_sources=audio_bank(root)
    music,music_source=opening_music(root)
    metadata=dict(format='EIN1',version=1,first_state=FIRST,last_state=LAST,ticks=len(patches),
                  first_render_callback=FIRST+1,last_render_callback=LAST+1,
                  handoff_title_first_state=2432,source_handoff_has_no_duplicate_state=True,
                  arcade_clock=[6000000,103024],saturn_tick_ratio=[37609,38634],
                  commands_from_read_only_original_observation=True,texture_pens_from_original_rom=True,
                  visible_line_latches=len(raster_raw)//stride,raster_states_sha256=sha(raster_raw),
                  raster_states=list(sorted(raster)),
                  frame_skip=False,input_writes=False,memory_writes=False,state_load=False,
                  removed_elements=['INSERT COIN cabinet text','Credit-00 cabinet text'],
                  preserved_elements=['Data East logo and original fades','Max Power Ranking',
                                      'original story entrance, panels and dialogue'],
                  viewport=[320,240],native_artwork=[32,0,256,240],scale='1:1',
                  slots=len(slots),max_active_commands=max_active,max_vdp1_pieces=max_commands,
                  renderer_extra_commands=3,texture_shapes=len(atlas.keys),texture_bytes=lut_off,
                  lut_count=len(luts),lut_bytes=len(luts)*32,contrast_preapplied=False,
                  vdp1_start=VRAM,vdp1_end=VRAM+len(atlas.data),font_hole=[FONT_FIRST,FONT_END],
                  prefix_bytes=atlas_off,stream_bytes=len(stream),file_bytes=len(bank),
                  low_wram_start=0x00200000,low_wram_bytes=atlas_off+len(slots)*12+256,
                  low_wram_lifetime='Cold opening only; pointers revoked before assets_init loads PROGRAM',
                  heap_bytes=0,expansion_ram_bytes=0,
                  rom_sha256=sha(rom.read_bytes()),states_sha256=sha(raw),intro_sha256=sha(bank),
                  introfx_sha256=sha(fx),introfx_bytes=len(fx),audio_effect_sources=fx_sources,
                  audio_events=[dict(state=k,commands=[f'{v:02X}' for v in val]) for k,val in sorted(events.items())],
                  music=music_source,
                  original_pixel_verification=dict(checked_frames=checked,unequal_pixels=0 if verify else None,
                      compared_pixels=checked*256*240-ignored,excluded_cabinet_glyph_pixels=ignored,
                      exclusion='Only INSERT COIN/Credit glyph footprints in deliberately removed rows; all remaining artwork pixels checked',
                      rgb555_sha256=reference_hash.hexdigest() if verify else None,
                      reference_sha256=provenance['reference_xz_sha256'] if verify else None))
    return bank,fx,music,metadata

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project',type=Path,default=Path(__file__).resolve().parents[3])
    parser.add_argument('--verify-original',action='store_true')
    args=parser.parse_args();root=args.project.resolve()
    bank,fx,music,metadata=build(root,args.verify_original)
    manifest=(json.dumps(metadata,indent=2)+'\n').encode()
    for path,data in [(root/'project/cd/INTRO.BIN',bank),(root/'project/cd/INTROFX.BIN',fx),
                      (root/'project/tracks/13_0F_INTRO.wav',music),
                      (root/'asset_sources/Verificacion/R09/startup/manifest.json',manifest)]:
        path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(data)
    pins=dict(schema=1,files={'project/cd/INTRO.BIN':dict(bytes=len(bank),sha256=sha(bank)),
                             'project/cd/INTROFX.BIN':dict(bytes=len(fx),sha256=sha(fx)),
                             'project/tracks/13_0F_INTRO.wav':dict(bytes=len(music),sha256=sha(music))},
              source_manifest='asset_sources/Verificacion/R09/startup/manifest.json',
              source_manifest_sha256=sha(manifest),rom_sha256=metadata['rom_sha256'],
              states_sha256=metadata['states_sha256'],audio_effect_sources=metadata['audio_effect_sources'],
              music=metadata['music'])
    (root/'project/startup_assets.json').write_text(json.dumps(pins,indent=2)+'\n')
    print(json.dumps({k:metadata[k] for k in ['ticks','file_bytes','low_wram_bytes','heap_bytes','vdp1_end',
                                            'max_vdp1_pieces','introfx_bytes','original_pixel_verification']},indent=2))

if __name__=='__main__':main()

