#!/usr/bin/env python3
"""Observe a seven-stage Saturn route through ordinary keys and read-only F5 capture."""
import argparse
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

from controller import Controller
from native_reader import NativeReader, digest
from transport import Channel

HERE = Path(__file__).resolve().parent
BACKEND_SHA = '10239aa85627b789ab9a366c10d5e155d4eb0780f9ab8e6454069acf588a7a37'


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True)+'\n')


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('cue','elf','output'):
        parser.add_argument('--'+name, type=Path, required=True)
    workspace=HERE.parents[2]
    parser.add_argument('--runtime',type=Path,default=workspace/'runtime_mednafen/AppDir')
    parser.add_argument('--bios',type=Path,default=workspace/'project_sources/04-mpr-17933.bin')
    parser.add_argument('--maximum-host-seconds',type=float,default=3605)
    parser.add_argument('--fast-forward',type=float,default=10)
    parser.add_argument('--record-audio',action='store_true')
    parser.add_argument('--verify-restart',action='store_true',default=None,
                        help='Verify a fresh phase-1 game through the menu (default for an unbounded release run).')
    parser.add_argument('--stop-after-phase',choices=(3,4,5,6,7),type=int)
    parser.add_argument('--stop-after-tick',type=int,help='First observed absolute board tick at or above the limit.')
    parser.add_argument('--diagnostic-initialization',action='store_true',
                        help='The tested disc initializes its own diagnostic scene at boot. No savestates are loaded.')
    parser.add_argument('--continue-interrupted-run',type=Path,
                        help='Separate diagnostic continuation using the validated original F5 from this run receipt.')
    parser.add_argument('--prepare-only',action='store_true',help='Validate inputs and compile the original key backend, without launching Mednafen.')
    return parser.parse_args()


def prepare(args):
    bounded=args.stop_after_phase is not None or args.stop_after_tick is not None
    if args.verify_restart and bounded:
        raise ValueError('Bounded capture and verified restart are separate endpoints')
    if args.verify_restart is None:
        args.verify_restart=not bounded and not args.diagnostic_initialization
    if args.stop_after_tick is not None and args.stop_after_tick<1:
        raise ValueError('The tick boundary must be positive')
    if not 30 <= args.maximum_host_seconds <= 14400 or not 1<=args.fast_forward<=32:
        raise ValueError('Host timeout must be 30..14400 s and fast-forward 1..32')
    cue, elf, runtime, bios, out = (getattr(args,k).resolve() for k in ('cue','elf','runtime','bios','output'))
    files = [cue,elf,bios,runtime/'bin/mednafen',runtime/'shared/bin/mednafen']
    bins = [cue.parent/m.group(1) for m in re.finditer(r'^\s*FILE\s+"([^"]+)"\s+',cue.read_text(),re.M)]
    if not bins:
        raise ValueError('CUE contains no quoted FILE records')
    files += bins
    for path in files:
        if not path.is_file():
            raise FileNotFoundError(path)
    if digest(HERE/'originals/host_keys.c') != BACKEND_SHA:
        raise ValueError('Original backend source identity changed')
    reader = NativeReader(elf)
    continuation=None
    if args.continue_interrupted_run:
        if args.diagnostic_initialization:raise ValueError('Choose the interrupted release run or an initialized diagnostic disc')
        previous=args.continue_interrupted_run.resolve()
        proof=json.loads((previous/'interruption_receipt.json').read_text())
        bundled=proof.get('packaged_checkpoint')
        state=previous/bundled['file'] if bundled else Path(proof['selected_checkpoint'])
        row=reader.read(state)
        if (row['sha256']!=proof['selected_sha256'] or row['board_ticks']!=proof['selected_tick'] or
            row['screen']!=4 or not row['code_loaded']):raise ValueError('Invalid source F5')
        command_file=previous/'native/command.json'
        if not command_file.is_file():command_file=previous/'command.json'
        prior_command=json.loads(command_file.read_text())['command']
        identities=proof['current_binary_hashes']
        original_elf=[p for p in identities if p.lower().endswith('.elf')]
        if len(original_elf)!=1:raise ValueError('Interrupted run must identify one exact ELF')
        original_cue=Path(prior_command[-1]);original_runtime=Path(prior_command[0]).parents[1]
        original_files=[original_cue,Path(original_elf[0]),Path(prior_command[prior_command.index('-ss.bios_na_eu')+1]),
                        original_runtime/'bin/mednafen',original_runtime/'shared/bin/mednafen',
                        *(original_cue.parent/b.relative_to(cue.parent) for b in bins)]
        for current,prior in zip(files,original_files,strict=True):
            if digest(current)!=identities.get(str(prior)):
                raise ValueError('Continuation input differs from interrupted run: '+str(current))
        continuation=dict(file=str(state),sha256=row['sha256'],board_ticks=row['board_ticks'],
                          game_phase=row['game_phase'],video_clock=row['video_clock'],previous_run=str(previous))
        files.append(state)
    out.mkdir(parents=True,exist_ok=False)
    native = out/'native'
    native.mkdir()
    (native/'checkpoints').mkdir()
    if continuation:
        (native/'mcs').mkdir()
        shutil.copyfile(continuation['file'],native/'mcs/checkpoint.mc0')
        if digest(native/'mcs/checkpoint.mc0')!=continuation['sha256']:raise ValueError('Source copy differs')
    sources = out/'sources'
    sources.mkdir()
    for name in ('run_route.py','controller.py','native_reader.py','transport.py'):
        shutil.copy2(HERE/name,sources/name)
    shutil.copytree(HERE/'originals',sources/'originals',ignore=shutil.ignore_patterns('__pycache__'))
    shutil.copy2(HERE/'originals/host_keys.c',native/'host_keys.c')
    subprocess.run(['cc','-shared','-fPIC','-O2',str(native/'host_keys.c'),'-ldl','-o',str(native/'host_keys.so')],check=True)
    command = [str(runtime/'bin/mednafen'),'-video.driver','softfb','-video.fs','0',
               '-video.frameskip','0','-sound','1','-sound.driver','sdl','-sound.rate','44100',
               '-soundrecord',str(native/'output.wav'),'-ss.cart','none','-ss.region_autodetect','0',
               '-ss.region_default','na','-ss.bios_na_eu',str(bios),'-ss.correct_aspect','0',
               '-ss.h_overscan','1','-ss.h_blend','0','-ss.slstart','0','-ss.slend','239',
               '-ss.xscale','1','-ss.yscale','1','-command.togglenetview','',
               '-filesys.fname_state','checkpoint.%X','-ss.dbg_cem','full',
               '-autosave','0','-filesys.state_comp_level','6']
    for key,scan in [('a',89),('b',90),('c',91),('x',92),('y',93),('z',94),('start',40),('left',80),('right',79),('up',82),('down',81)]:
        command += ['-ss.input.port1.gamepad.'+key,'keyboard 0x0 '+str(scan)]
    command += ['-ffspeed',str(args.fast_forward),'-command.fast_forward','keyboard 0x0 43']
    if not args.record_audio:
        command[command.index('-sound')+1]='1'
        index=command.index('-soundrecord');del command[index:index+2]
    if continuation:command+=['-command.load_state','keyboard 0x0 64']
    command.append(str(cue))
    identities = {str(path):digest(path) for path in files}
    source_hashes = {str(path.relative_to(sources)):digest(path) for path in sorted(sources.rglob('*')) if path.is_file()}
    plan=dict(controller='all-stages-ordinary-v1',cache_mode='full',maximum_host_seconds=args.maximum_host_seconds,
              diagnostic_initialization=args.diagnostic_initialization,verify_restart=args.verify_restart,
              stop_after_phase=args.stop_after_phase,stop_after_tick=args.stop_after_tick,
              state_loads=bool(continuation),continuation=continuation,state_bytes_modified=False,emulated_memory_writes=False,
              input_sha256=identities,source_sha256=source_hashes,backend_library_sha256=digest(native/'host_keys.so'))
    write_json(out/'plan.json',plan)
    write_json(native/'command.json',dict(command=command,fast_forward=args.fast_forward,**plan))
    return out,native,reader,command,plan


def interval(args,controller,row):
    if controller.phase not in ('HOLD','FINISHED') or row is None:
        return 0.25
    if controller.coin_down or controller.coin_anchor is not None:
        return 0.12
    remaining=max(0,controller.next_coin_tick-row['board_ticks'])
    return min(.6,max(.15,remaining/(60*args.fast_forward)))


def cadence(rows):
    """Sum distinct observed PLAY intervals within a stage. Use NTSC VBLANK as time."""
    result={}
    for a,b in zip(rows,rows[1:]):
        if 5 in (a.get('screen'),b.get('screen')):break
        phase=b.get('game_phase')
        if not all(r.get('code_loaded') and r.get('screen')==4 and r.get('game_phase')==phase and
                   not r.get('paused') and not r.get('diagnostic_panel') for r in (a,b)):continue
        fields=b['video_clock']-a['video_clock']
        logic=b['board_ticks']-a['board_ticks']
        presents=b['presented_states']-a['presented_states']
        if fields<=0 or logic<0 or presents<0:continue
        item=result.setdefault(str(phase),dict(vblanks=0,logic_ticks=0,presented_states=0,intervals=0))
        item['vblanks']+=fields;item['logic_ticks']+=logic;item['presented_states']+=presents;item['intervals']+=1
    for item in result.values():
        seconds=item['vblanks']*37609/2250000
        item['emulated_seconds']=seconds
        item['logic_ticks_per_emulated_second']=item['logic_ticks']/seconds
        item['presented_states_per_emulated_second']=item['presented_states']/seconds
    return result


def retain(row,previous,terminal):
    if terminal or row.get('screen')==6:return True
    keys=('code_loaded','screen','game_phase','confirmed_clear','active_track','resident_section')
    if previous is None or any(row.get(k)!=previous.get(k) for k in keys):return True
    return row.get('screen')==4 and row['board_ticks']//3000!=previous['board_ticks']//3000


def run(args):
    out,native,reader,command,plan = prepare(args)
    if args.prepare_only:
        write_json(out/'prepared.json',dict(prepared=True,emulator_launched=False))
        print('Prepared without launching Mednafen:',out,flush=True)
        return 0
    pipe = native/'input.pipe'
    os.mkfifo(pipe)
    runtime = args.runtime.resolve()
    env = dict(os.environ,SDL_VIDEODRIVER='dummy',SDL_AUDIODRIVER='dummy',
               MEDNAFEN_HOME=str(native),LD_LIBRARY_PATH=str(runtime/'lib'),
               LD_PRELOAD=str(native/'host_keys.so'),SHARUN_ALLOW_LD_PRELOAD='1',ER_INPUT_PIPE=str(pipe))
    continuation=plan['continuation']
    controller=Controller(args.stop_after_phase,args.stop_after_tick,args.diagnostic_initialization,continuation)
    snapshots, seen, png_seen = [], set(), set()
    if continuation:seen.add(continuation['sha256'])
    load_down=load_up=None
    active = latest = failure = quit_id = None
    terminal_stage = None
    restart_requested=False
    last_screenshot_tick=-1
    next_capture, capture_id = 2.0, 1
    started = time.monotonic()
    with (native/'run.log').open('w') as log, (out/'live_events.jsonl').open('w') as events, (out/'observations.jsonl').open('w') as observations:
        channel = Channel(pipe,native/'run.log',events,allow_state_load=bool(continuation))
        process = subprocess.Popen(command,env=env,cwd=native,stdout=log,stderr=subprocess.STDOUT)
        (native/'pid').write_text(str(process.pid)+'\n')
        print('Mednafen PID',process.pid,'output',out,flush=True)

        def send(kind, scan, reason):
            nonlocal capture_id
            event = dict(id=capture_id,type=kind,scan=scan,reason=reason,
                         trigger_f5_file=latest.get('file') if latest else None,
                         trigger_f5_sha256=latest.get('sha256') if latest else None)
            capture_id += 1
            channel.send(event)
            return event['id']

        def pump():
            for ack in channel.pump():
                if ack['id'] >= 1000000000:
                    controller.ack(ack['id'],ack['type'],ack['scan'])

        try:
            while process.poll() is None:
                pump()
                elapsed = time.monotonic()-started
                if continuation and elapsed>=1:
                    if load_down is None:load_down=send(768,64,'Load the verified, unmodified original F5 from the interrupted release run')
                    elif load_down in channel.acked and load_up is None:load_up=send(769,64,'Release F7 after acknowledged original state load')
                if elapsed > args.maximum_host_seconds:
                    raise TimeoutError('Controller host limit reached before successful terminal capture')
                if active and active['down'] in channel.acked and active['artifact'] is None:
                    if active['kind'] == 'f5':
                        for path in sorted((native/'mcs').glob('checkpoint.mc*')):
                            try:
                                raw = path.read_bytes()
                                signature = hashlib.sha256(raw).hexdigest()
                                if signature in seen:
                                    continue
                                # Parsing a private byte-for-byte copy prevents reading a file
                                # concurrently rewritten by Mednafen. Milestone copies are retained.
                                temporary = native/'checkpoints/capture.pending'
                                temporary.write_bytes(raw)
                                row = reader.read(temporary,signature)
                            except (OSError,EOFError,gzip.BadGzipFile,AssertionError,UnicodeError,ValueError):
                                continue
                            destination = native/'checkpoints'/('%03d_%08.3f.mc0' % (len(snapshots),elapsed))
                            kept=retain(row,latest,terminal_stage is not None)
                            if kept:
                                temporary.replace(destination)
                            else:
                                temporary.replace(native/'checkpoints/latest_verified.mc0')
                            row.update(file=str(destination) if kept else None,host_seconds=elapsed,
                                       capture_key_id=active['down'],checkpoint_retained=kept)
                            seen.add(signature)
                            snapshots.append(row)
                            latest = row
                            observations.write(json.dumps(row,sort_keys=True)+'\n')
                            observations.flush()
                            active['artifact'] = dict(file=row['file'],sha256=signature,retained=kept)
                            active['up'] = send(769,62,'Release F5 after complete original checkpoint')
                            for action in controller.observe(row):
                                channel.send(action)
                            write_json(out/'progress.json',dict(host_seconds=elapsed,phase=controller.phase,
                                       screen=row.get('screen_name'),game_phase=row.get('game_phase'),tick=row['board_ticks'],coin_pulses=controller.coin_pulses))
                            break
                    else:
                        for path in sorted((native/'snaps').glob('*.png')):
                            if path in png_seen:continue
                            data = path.read_bytes()
                            signature = hashlib.sha256(data).hexdigest()
                            if data[:8] != b'\x89PNG\r\n\x1a\n' or data[-8:-4] != b'IEND':
                                continue
                            png_seen.add(path)
                            active['artifact'] = dict(file=str(path),sha256=signature)
                            active['up'] = send(769,66,'Release F9 after complete original screenshot')
                            break
                if active and active['up'] in channel.acked:
                    with (out/'captures.jsonl').open('a') as trace:
                        trace.write(json.dumps(dict(active,completed_host_seconds=elapsed),sort_keys=True)+'\n')
                    if active['kind']=='f9' and latest is not None:
                        last_screenshot_tick=latest['board_ticks']
                        controller.screenshot_done(active['artifact'],latest)
                    if terminal_stage == 'f9' and active['kind'] == 'f9':
                        terminal_stage = 'f5'
                    elif terminal_stage == 'f5' and active['kind'] == 'f5':
                        bounded=controller.phase=='CAPTURED'
                        expected_screen=4 if restart_requested or bounded else 5
                        if not controller.terminal_ready or latest['screen'] != expected_screen:
                            raise ValueError('Fresh final F5 does not confirm terminal application state')
                        if bounded and not controller.captured_target(latest):
                            raise ValueError('Fresh final F5 does not confirm the requested phase/tick boundary')
                        if args.verify_restart and not restart_requested and latest.get('age',0)<=20:
                            terminal_stage='f5'
                        elif args.verify_restart and not restart_requested:
                            for action in controller.restart(latest):channel.send(action)
                            restart_requested=True
                            terminal_stage=None
                        else:
                            terminal_stage='done'
                            quit_id=send(256,0,'Quit after original terminal capture and requested restart verification')
                    active = None
                    next_capture = elapsed+interval(args,controller,latest)
                if active and elapsed-active['started'] > 20:
                    raise TimeoutError('Native capture or release ACK timeout')
                if active is None and quit_id is None:
                    if controller.terminal_ready and terminal_stage is None:
                        terminal_stage = 'f9'
                    kind = terminal_stage if terminal_stage in ('f9','f5') else 'f5'
                    if terminal_stage is None and latest and latest.get('screen')==4 and latest.get('game_phase') in (2,3,4,5,6,7):
                        screenshot_interval=600 if latest.get('game_phase')==7 and latest.get('confirmed_clear') else 2400
                        if latest['board_ticks']-last_screenshot_tick>=screenshot_interval:
                            kind='f9'
                    if terminal_stage is None and controller.screenshot_pending:
                        kind='f9'
                    if terminal_stage in ('f9','f5') or elapsed >= next_capture or controller.screenshot_pending:
                        scan = 62 if kind == 'f5' else 66
                        active = dict(kind=kind,down=send(768,scan,'Request original '+kind.upper()),
                                      up=None,artifact=None,started=elapsed)
                time.sleep(0.02)
            pump()  # Capture the delivery ACK for SDL_QUIT after normal process exit.
            if terminal_stage != 'done' or quit_id not in channel.acked or process.returncode != 0:
                raise RuntimeError('Native process exited without acknowledged successful terminal shutdown')
        except (Exception,KeyboardInterrupt) as exc:
            failure = type(exc).__name__+': '+str(exc)
            # Ordinary key releases and SDL_QUIT only; never reboot or restart.
            try:
                for scan in (40,43,89,90,93,62,66):
                    send(769,scan,'Failure cleanup key release')
                send(256,0,'Failure cleanup SDL_QUIT')
                deadline = time.monotonic()+5
                while process.poll() is None and time.monotonic()<deadline:
                    channel.pump()
                    time.sleep(0.02)
            except Exception:
                pass
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
        finally:
            channel.close()
    text = (native/'run.log').read_text(errors='replace')
    match = re.search(r'CPU Cache Emulation Mode:\s*([^\r\n]+)',text)
    cache_mode = match.group(1).strip() if match else None
    unchanged = all(Path(path).is_file() and digest(path)==value for path,value in plan['input_sha256'].items())
    if failure is None and (cache_mode != 'Full' or not unchanged):
        failure = 'Full cache/input identity validation failed'
    result=dict(passed=failure is None,failure=failure,controller=plan['controller'],
                backend_exit_code=process.returncode,host_seconds=time.monotonic()-started,
                protocol=controller.summary(),input_sha256=plan['input_sha256'],inputs_unchanged=unchanged,
                cpu_cache_mode_active=cache_mode,quit_acknowledged=quit_id in channel.acked,
                checkpoint_count=len(snapshots),retained_checkpoints=sum(bool(x['file']) for x in snapshots),
                cadence_by_phase=cadence(snapshots),state_loads=bool(continuation),continuation=continuation,emulated_memory_writes=False,
                state_bytes_modified=False,diagnostic_initialization=args.diagnostic_initialization,
                scope=('Continuation from unmodified original F5; separate process on the exact interrupted release disc/ELF' if continuation else
                       'Separately initialized diagnostic disc' if args.diagnostic_initialization else 'Cold boot from the release disc'),
                bounded=controller.bounded_terminal is not None,physical_saturn_tested=False)
    write_json(out/'controller_result.json',result)
    write_json(out/'cadence.json',result['cadence_by_phase'])
    print(json.dumps({key:result[key] for key in ('passed','failure','backend_exit_code','host_seconds','checkpoint_count')},indent=2),flush=True)
    return 0 if result['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(run(parse_args()))
