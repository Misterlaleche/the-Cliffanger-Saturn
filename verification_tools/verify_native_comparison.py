#!/usr/bin/env python3
"""Check native receipt comparison with relocation and deliberately bad inputs."""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--control', type=Path, required=True)
    parser.add_argument('--candidate', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    spec = importlib.util.spec_from_file_location('comparison', Path(__file__).with_name('compare_native.py'))
    comparison = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(comparison)
    assert comparison.compare(args.control, args.candidate)['passed']
    checks = ['actual_pair']
    with tempfile.TemporaryDirectory(prefix='r05-comparison-') as temporary:
        target = Path(temporary) / 'candidate'
        target.mkdir()
        (target/'native').mkdir()
        for name in ('benchmark_summary.json','benchmark_manifest.json','final.erb','native/command.json'):
            shutil.copy2(args.candidate/name, target/name)
        summary = json.loads((target/'benchmark_summary.json').read_text())
        receipt = json.loads((target/'native/command.json').read_text())
        mapping = {path: '/relocated/'+str(i)+'/'+Path(path).name
                   for i,path in enumerate(summary['input_sha256'])}
        launcher = receipt['command'][0]
        executable = str(Path(launcher).parent.parent/'shared/bin/mednafen')
        mapping[launcher] = '/new/emulator/AppDir/bin/mednafen'
        mapping[executable] = '/new/emulator/AppDir/shared/bin/mednafen'
        bios_index = receipt['command'].index('-ss.bios_na_eu')+1
        mapping[receipt['command'][bios_index]] = '/new/firmware/system.rom'
        for path in summary['input_sha256']:
            if '/tools/phase567_perf/' in path:
                mapping[path] = '/new/source/tools/phase567_perf/'+Path(path).name
        summary['input_sha256'] = {mapping[k]:v for k,v in summary['input_sha256'].items()}
        receipt['command'] = [mapping.get(item,item) for item in receipt['command']]
        def save(sync_inputs=True):
            if sync_inputs:
                receipt['input_sha256'] = dict(summary['input_sha256'])
            (target/'benchmark_summary.json').write_text(json.dumps(summary))
            (target/'native/command.json').write_text(json.dumps(receipt))
        def rejects(name, sync_inputs=True):
            save(sync_inputs)
            try:
                comparison.compare(args.control,target)
            except ValueError:
                checks.append(name)
            else:
                raise AssertionError('Incorrectly accepted '+name)
        save()
        assert comparison.compare(args.control,target)['passed']
        checks.append('relocated_paths_and_renamed_bios')
        bios = receipt['command'][bios_index]
        original = summary['input_sha256'][bios]
        summary['input_sha256'][bios] = '0'*64
        rejects('changed_bios_rejected')
        summary['input_sha256'][bios] = original
        save()
        receipt['input_sha256'][bios] = '0'*64
        rejects('inconsistent_command_and_summary_rejected', False)
        receipt['input_sha256'][bios] = original
        original = receipt['backend_library_sha256']
        receipt['backend_library_sha256'] = '0'*64
        rejects('changed_observer_rejected')
        receipt['backend_library_sha256'] = original
        original = receipt['source_sha256']['controller.py']
        receipt['source_sha256']['controller.py'] = '0'*64
        rejects('changed_python_observer_rejected')
        del receipt['source_sha256']['controller.py']
        rejects('missing_python_observer_role_rejected')
        receipt['source_sha256']['controller.py'] = original
        index = receipt['command'].index('-ss.dbg_cem')+1
        original = receipt['command'][index]
        receipt['command'][index] = 'data'
        rejects('changed_cache_option_rejected')
        receipt['command'][index] = original
        data = bytearray((target/'final.erb').read_bytes())
        data[-1] ^= 1
        (target/'different.erb').write_bytes(data)
        original = dict(summary['final_erb'])
        summary['final_erb'].update(file='different.erb', bytes=len(data),
                                    sha256=hashlib.sha256(data).hexdigest())
        rejects('different_receipt_selected_erb_rejected_despite_stale_final_file')
        summary['final_erb'] = original
        (target/'final.erb').write_bytes(data)
        rejects('changed_erb_rejected')
    result = {'passed':True,'checks':checks}
    args.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))


if __name__=='__main__':
    main()
