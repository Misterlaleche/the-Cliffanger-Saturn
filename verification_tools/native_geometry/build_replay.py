#!/usr/bin/env python3
"""Build the full-state host replay with separate object/geometry observations.

Only the diagnostic replay is generated. Product sources, original expectations,
the frozen overlay and the interpreter are not modified by this tool.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def once(text, old, new):
    if text.count(old) != 1:
        raise ValueError('Original replay structure differs: ' + old[:100])
    return text.replace(old, new, 1)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--disable-stage567-cpu', action='store_true')
    args = parser.parse_args()
    root, out = args.source.resolve(), args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    snapshot = out / 'source'
    (snapshot / 'phase567/cpu').mkdir(parents=True)
    # Immutable original core remains where its identity is recorded below.
    (snapshot / 'project').symlink_to(root / 'project', target_is_directory=True)
    inputs = {}
    for directory in ('phase567/cpu', 'project/logic', 'tools/phase567_perf'):
        for path in sorted((root / directory).rglob('*')):
            if path.is_file() and path.suffix in ('.c', '.h', '.inc', '.py'):
                inputs[str(path)] = sha(path)
    for path in (root / 'phase567/cpu').iterdir():
        if path.is_file() and path.suffix in ('.c', '.h', '.inc'):
            shutil.copy2(path, snapshot / 'phase567/cpu' / path.name)
    replay = (root / 'tools/phase567_perf/replay.c').read_text()
    replay = once(replay, '#include "../../phase567/cpu/er567_board.c"',
                  'static void native_group_record(unsigned id);\nstatic void geometry_group_record(unsigned id);\n'
                  '#define ER_NATIVE_OBJECT_GROUP(id) native_group_record(id)\n#define ER_NATIVE_GEOMETRY_GROUP(id) geometry_group_record(id)\n'
                  '#include "' + str(snapshot / 'phase567/cpu/er567_board.c') + '"')
    replay = once(replay, 'static unsigned char rom_data[1048576];', '''
static unsigned char rom_data[1048576];
static unsigned native_group_ids[256],native_group_counts[256],native_group_count;
static unsigned geometry_group_ids[256],geometry_group_counts[256],geometry_group_count;
static unsigned native_measuring;
static void geometry_group_record(unsigned id)
{
 if(!native_measuring)return;
 unsigned i=0;while(i<geometry_group_count&&geometry_group_ids[i]!=id)++i;
 if(i==256)exit(22);
 if(i==geometry_group_count){geometry_group_ids[i]=id;++geometry_group_count;}
 ++geometry_group_counts[i];
}
static void native_group_record(unsigned id)
{
 if(!native_measuring)return;
 unsigned i=0;while(i<native_group_count&&native_group_ids[i]!=id)++i;
 if(i==256)exit(21);
 if(i==native_group_count){native_group_ids[i]=id;++native_group_count;}
 ++native_group_counts[i];
}
''')
    replay = once(replay, 'board.ticks=start;',
                  'board.ticks=start;\n er_scale_install_trusted(erov_entry);')
    replay = once(replay, '  board_step(p,s);',
                  '  native_measuring=(t>start+40);\n  board_step(p,s);')
    finish = r'''
 char final_path[4096];
 if(snprintf(final_path,sizeof final_path,"%s.final.erb",argv[4])>=(int)sizeof final_path)return 11;
 board_capture(final_path);
 char info_path[4096];
 if(snprintf(info_path,sizeof info_path,"%s.info.json",argv[4])>=(int)sizeof info_path)return 12;
 FILE *info=fopen(info_path,"w");if(!info)return 13;
 fprintf(info,"{\"overlay_active_at_end\":%s,\"terminal_tick\":%u,\"native_object_groups\":{",
   er13_overlay_executor==erov_entry?"true":"false",board.ticks);
 for(unsigned i=0;i<native_group_count;++i)
  fprintf(info,"%s\"%u\":%u",i?",":"",native_group_ids[i],native_group_counts[i]);
 fputs("},\"native_geometry_groups\":{",info);
 for(unsigned i=0;i<geometry_group_count;++i)
  fprintf(info,"%s\"%u\":%u",i?",":"",geometry_group_ids[i],geometry_group_counts[i]);
 fputs("}}\n",info);
 if(fclose(info))return 14;
'''
    replay = once(replay, ' return ferror(stdout)?8:0;',
                  finish + ' return ferror(stdout)?8:0;')
    (out / 'replay.c').write_text(replay)
    logic = root / 'project/logic'
    common = ['cc', '-O2', '-std=gnu99', '-DER_TRANSLATE', '-DER13_OVERLAY_HOST_TEST',
              '-DER_EXPORT', '-DER_SCALE_RESIDENT_KERNELS', '-I' + str(logic),
              '-I' + str(logic / 'core/include')]
    if args.disable_stage567_cpu:
        common.append('-DER567_DISABLE_CPU')
    commands = [
        [*common, '-c', str(logic / 'phase34_overlay.c'), '-o', str(out / 'frozen.o')],
        ['objcopy', '--redefine-sym', 'erov_entry=er567_frozen_overlay', str(out / 'frozen.o')],
        [*common, str(out / 'replay.c'), str(snapshot / 'phase567/cpu/er567_overlay.c'),
         str(out / 'frozen.o'), *map(str, sorted((logic / 'core/src/m68k').glob('*.c'))),
         '-o', str(out / 'replay')],
    ]
    receipt = dict(format='edrandy-native-regions-host-build-v1', geometry_observer=True, source=str(root),
                   commands=commands, input_sha256=inputs,
                   trusted_install=True, disabled=args.disable_stage567_cpu,
                   host_timing_is_saturn_performance=False)
    try:
        for index, command in enumerate(commands):
            with (out / f'compile_{index}.log').open('wb') as log:
                subprocess.run(command, cwd=root, stdout=log, stderr=subprocess.STDOUT, check=True)
        receipt['binary_sha256'] = sha(out / 'replay')
        receipt['originals_unchanged'] = all(sha(path) == value for path, value in inputs.items())
        if not receipt['originals_unchanged']:
            raise ValueError('Source changed during the build')
        receipt['passed'] = True
    except Exception as error:
        receipt.update(passed=False, error=str(error))
        raise
    finally:
        receipt['snapshot_sha256'] = {str(path.relative_to(out)): sha(path)
            for path in sorted(snapshot.rglob('*')) if path.is_file() and not path.is_symlink()}
        receipt['replay_source_sha256'] = sha(out / 'replay.c')
        (out / 'build_receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps(dict(passed=True, replay=str(out / 'replay'), sha256=receipt['binary_sha256'])))


if __name__ == '__main__':
    main()
