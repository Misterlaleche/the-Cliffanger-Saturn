"""Read-only audit of existing run03 evidence; writes a separate audit receipt."""
from pathlib import Path
import datetime
import gzip
import hashlib
import importlib.util
import json

RUN = Path('/dev/shm/cliffhanger-continuity/run03')
AUDIT = Path('/dev/shm/cliffhanger-continuity/audit_run03')
RUNTIME = Path('/dev/shm/cliffhanger-continuity/continuity_tools_uncompressed/runtime')
SOURCE = Path('/workspace/scratch/5ff592c17efa/native_recovery/continuous_r06/work')
ELF = SOURCE.parent / 'production_r06_run02/game.elf'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def file_record(path):
    data = path.read_bytes()
    return dict(file=str(path), bytes=len(data), sha256=sha(data))


def read_json(path):
    return json.loads(path.read_bytes())


prior = []
for name, expected in (
    ('raw_primary_prefix.json', '36a3e9cb36210ed36372ffe9b06457ad4c31c5fbc70a7724cb91ed40f02c9c1a'),
    ('raw_f6_f7_prefix.json', '3bf9e02dd4a2106bfbf4b213375e8d23b3344dbd0d19b54d30c93d89077b9d68'),
):
    record = file_record(AUDIT / name)
    assert record['sha256'] == expected
    prior.append((record, read_json(AUDIT / name)))

assert file_record(ELF)['sha256'] == prior[0][1]['elf_sha256']
assert file_record(RUNTIME / 'native_reader.py')['sha256'] == prior[0][1]['reader_sha256']
spec = importlib.util.spec_from_file_location('terminal_raw_reader', RUNTIME / 'native_reader.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
reader = module.NativeReader(ELF)


def inspect_state(info, observation):
    path = Path(info['file'])
    assert path.is_file() and not path.is_symlink()
    assert path.parent in (RUN / 'native/milestones', RUN / 'native/checkpoints')
    data = path.read_bytes()
    assert sha(data) == info['sha256'] and len(data) == info['bytes']
    decoded = reader.read(path, info['sha256'])
    differences = [dict(field=k, decoded=v, recorded=observation.get(k))
                   for k, v in decoded.items() if k != 'file' and v != observation.get(k)]
    assert not differences, differences
    memory = reader.reader.memory(path)

    def num(address, width=4):
        offset = address - 0x06000000
        assert 0 <= offset <= len(memory) - width
        return int.from_bytes(memory[offset:offset + width], 'big')

    pointer = num(reader.sym['frame_state'])
    frame = dict(pointer=hex(pointer))
    if 0x06000000 <= pointer <= 0x06100000 - 27292:
        frame.update({k: num(pointer + offset, width) for k, offset, width in (
            ('ticks', 26656, 4), ('valid', 26729, 1), ('mode', 26730, 2),
            ('selector', 26732, 2), ('ordinal4', 26734, 2), ('script', 26736, 2),
            ('phase_key', 27288, 2))})
    tag = num(reader.sym['__jo_vdp1_shown_tag'])
    view = reader.sym['views'] + (tag & 3) * 7972
    shown = dict(shown_tag=tag, index=tag & 3, valid=num(view + 7954, 2),
                 source_tick=num(view + 7960), menu=num(reader.sym['menu'], 1))
    raw = gzip.decompress(data)
    assert raw[:8] == b'MDFNSVST'
    reader.reader.memory.cache_clear()
    reader.reader.state_fields.cache_clear()
    fields = ('application_state_valid', 'code_loaded', 'screen', 'game_phase',
              'board_ticks', 'displayed_tick', 'video_clock', 'completed_scene',
              'original_scene', 'confirmed_clear', 'working_logic', 'age',
              'host_seconds', 'active_track', 'cdb')
    return dict(checkpoint=info, ordinary=True, sha_match=True, size_match=True,
                decoded_differences=differences, raw_frame=frame, shown_view=shown,
                encoding=dict(container='gzip', native_signature='MDFNSVST',
                              raw_bytes=len(raw), raw_sha256=sha(raw)),
                observation={k: observation.get(k) for k in fields})


old_files = {}


def collect_old(value):
    if isinstance(value, dict):
        if isinstance(value.get('file'), str) and value['file'].startswith(str(RUN) + '/') and 'sha256' in value:
            if value['file'] in old_files:
                assert old_files[value['file']]['sha256'] == value['sha256']
            old_files[value['file']] = value
        for child in value.values():
            collect_old(child)
    elif isinstance(value, list):
        for child in value:
            collect_old(child)


for _, document in prior:
    collect_old(document['checks'])
preserved_files = []
for name, expected in sorted(old_files.items()):
    path = Path(name)
    assert path.is_file() and not path.is_symlink()
    actual = file_record(path)
    assert actual['sha256'] == expected['sha256']
    if 'bytes' in expected:
        assert actual['bytes'] == expected['bytes']
    preserved_files.append(actual)

rows, manifests, preserved_prefixes = {}, {}, []
for name in ('continuity_milestones.jsonl', 'visual_brackets.jsonl'):
    data = (RUN / name).read_bytes()
    assert data.endswith(b'\n')
    manifests[name] = dict(bytes=len(data), sha256=sha(data), complete_lines=len(data.splitlines()))
    rows[name] = [json.loads(line) for line in data.splitlines()]
    for prior_ref, document in prior:
        expected = document['manifest_prefixes'][name]
        length = expected.get('bytes', expected.get('complete_prefix_bytes'))
        actual = sha(data[:length])
        assert actual == expected['sha256']
        preserved_prefixes.append(dict(prior_receipt=prior_ref['file'], file=name,
                                       bytes=length, expected_sha256=expected['sha256'], actual_sha256=actual))

result = read_json(RUN / 'continuity_result.json')
milestones = rows['continuity_milestones.jsonl']
assert len(milestones) == 15
for milestone, expected in zip(milestones, result['continuity']['milestones']):
    assert {k: v for k, v in milestone.items() if k not in ('checkpoint', 'observation')} == expected

# The final producer snapshot is in-flight. The unchanged rendering pipeline
# independently retains complete displayed Views. Record that distinction.
anchor_path = RUN / 'native/checkpoints/12005_3646.746.mc0'
anchor_info = file_record(anchor_path)
assert anchor_info['sha256'] == '9a5588963528e8273a9c5683ed7c0fbf64325f3abaebea342eb205d0e815f7f6'
anchor_rows = []
with (RUN / 'observations.jsonl').open() as stream:
    for line_number, line in enumerate(stream, 1):
        observation = json.loads(line)
        if observation.get('sha256') == anchor_info['sha256']:
            anchor_rows.append((line_number, observation))
assert len(anchor_rows) == 1
anchor = inspect_state(anchor_info, anchor_rows[0][1])
anchor['observation_line'] = anchor_rows[0][0]
assert anchor['raw_frame']['valid'] == 1 and anchor['raw_frame']['ticks'] == 160
assert tuple(anchor['raw_frame'][k] for k in ('mode', 'selector', 'ordinal4')) == (8, 8, 0)
assert anchor['observation']['screen'] == 4 and anchor['observation']['game_phase'] == 1
assert anchor['shown_view']['valid'] == 1 and anchor['shown_view']['source_tick'] == 158

expected_names = ['credits_started', 'presented_credits', 'finished',
                  'restart_selection', 'restart_starting', 'restart_phase_one']
checks = []
for milestone in milestones[9:]:
    name = milestone['milestone']
    check = inspect_state(milestone['checkpoint'], milestone['observation'])
    check.update(milestone=name, phase=milestone.get('phase'),
                 first_observed_board_tick=milestone.get('first_observed_board_tick'))
    observation, frame, shown = check['observation'], check['raw_frame'], check['shown_view']
    assert observation['application_state_valid'] and observation['code_loaded']
    if name in ('credits_started', 'presented_credits'):
        assert frame['valid'] == 1 and frame['ticks'] == observation['board_ticks']
        assert tuple(frame[k] for k in ('mode', 'selector', 'ordinal4')) == (20, 24, 28)
        assert observation['screen'] == 4 and observation['game_phase'] == 7 and observation['confirmed_clear'] == 1
        assert shown['valid'] == 1 and shown['source_tick'] == observation['displayed_tick']
        assert observation['displayed_tick'] >= milestone['first_observed_board_tick']
    if name == 'presented_credits':
        assert frame['phase_key'] == 120 and observation['original_scene']['ending_scene'] == 120
    if name == 'finished':
        assert observation['screen'] == 5 and observation['confirmed_clear'] == 1
        assert observation['game_phase'] == 7 and observation['age'] > 20
        assert tuple(observation['original_scene'][k] for k in ('mode', 'selector', 'ordinal4')) == (0, 0, 0)
        assert frame['valid'] == 1 and frame['ticks'] == observation['board_ticks']
    if name == 'restart_selection':
        assert observation['screen'] == 1
    if name == 'restart_starting':
        assert observation['screen'] == 3
    if name == 'restart_phase_one':
        assert observation['screen'] == 4 and observation['game_phase'] == 1
        assert observation['board_ticks'] == 318 and observation['confirmed_clear'] == 0
        assert frame['valid'] == 0 and frame['ticks'] == 317
        assert tuple(observation['original_scene'][k] for k in ('mode', 'selector', 'ordinal4')) == (8, 8, 0)
        assert shown['menu'] == 0 and shown['valid'] == 1
        assert shown['source_tick'] == observation['displayed_tick'] == 315
        assert shown['source_tick'] >= 300 and shown['source_tick'] > anchor['raw_frame']['ticks']
        assert milestone['first_observed_board_tick'] == anchor['raw_frame']['ticks']
        assert observation['active_track'] == 2 and observation['cdb']['CurPosInfo.tno'] == 2
        assert observation['cdb']['status_name'] == 'play'
        check['acceptance_basis'] = 'Valid displayed View tick315, not the in-progress producer snapshot; original valid F1 snapshot160 anchors the new scene.'
    images = []
    for bracket in rows['visual_brackets.jsonl']:
        if not any(x.get('checkpoint', {}).get('sha256') == milestone['checkpoint']['sha256']
                   for x in bracket['requested_milestones']):
            continue
        assert bracket['before_observation']['sha256'] == milestone['checkpoint']['sha256']
        png = bracket['screenshot']
        path = Path(png['file'])
        assert path.parent == RUN / 'native/snaps' and not path.is_symlink()
        data = path.read_bytes()
        assert sha(data) == png['sha256'] and data[:8] == b'\x89PNG\r\n\x1a\n'
        after = inspect_state(bracket['after_f5'], bracket['after_observation'])
        end = after['observation']
        assert end['video_clock'] > observation['video_clock'] and end['screen'] == observation['screen']
        if observation['screen'] == 4:
            assert end['board_ticks'] > observation['board_ticks'] and end['displayed_tick'] > observation['displayed_tick']
        if name == 'presented_credits':
            assert after['raw_frame']['valid'] == 1 and after['raw_frame']['phase_key'] == 120
            assert after['raw_frame']['ticks'] == end['board_ticks']
        if name == 'finished':
            assert tuple(end['original_scene'][k] for k in ('mode', 'selector', 'ordinal4')) == (0, 0, 0)
        if name == 'restart_phase_one':
            assert end['board_ticks'] == 341 and end['game_phase'] == 1
            assert after['raw_frame']['valid'] == 0 and after['raw_frame']['ticks'] == 340
            assert after['shown_view']['valid'] == 1 and after['shown_view']['menu'] == 0
            assert after['shown_view']['source_tick'] == end['displayed_tick'] == 338
            assert tuple(end['original_scene'][k] for k in ('mode', 'selector', 'ordinal4')) == (8, 8, 0)
        images.append(dict(screenshot=png, png_sha_match=True, bracket_kind=bracket['bracket_kind'], after=after))
    assert len(images) == 1
    check['images'] = images
    checks.append(check)
assert [x['milestone'] for x in checks] == expected_names

images, after_files = {}, {}
for bracket in rows['visual_brackets.jsonl']:
    for expected, registry in ((bracket['screenshot'], images), (bracket['after_f5'], after_files)):
        path = Path(expected['file'])
        assert path.is_file() and not path.is_symlink()
        actual = file_record(path)
        assert actual['sha256'] == expected['sha256']
        if 'bytes' in expected:
            assert actual['bytes'] == expected['bytes']
        if str(path) in registry:
            assert registry[str(path)] == actual
        registry[str(path)] = actual
assert len(images) == 57 and len(after_files) == 56

source_binding = read_json(RUN / 'source_binding_before.json')
inventory = json.loads(gzip.decompress(Path(source_binding['inventory']).read_bytes()))
source_evidence = []
for name, relevant in (
    ('project/render.c', ['47-88', '139-149', '501-508', '553-577', '591-596']),
    ('project/main.c', ['314-335']),
    ('sdk/jo_engine/vdp1_command_pipeline.c', ['1686-1691']),
):
    actual = file_record(SOURCE / name)
    assert actual['sha256'] == inventory['files'][name]['sha256']
    source_evidence.append(dict(**actual, relevant_lines=relevant))

receipt = dict(
    format='edrandy-run03-final-raw-capture-checks-1', status='FINAL_COMPONENT_CHECK_COMPLETE',
    run_root=str(RUN), written_at_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    prior_receipts=[x[0] for x in prior], previously_decoded_artifacts_unchanged=preserved_files,
    prior_manifest_prefixes_preserved=preserved_prefixes, manifest_files=manifests,
    primary_count_total=15, new_primary_count_reparsed=6, checks=checks,
    additional_restart_anchor=anchor, source_evidence=source_evidence,
    restart_snapshot_qualification=dict(
        producer_snapshot_valid_at_primary=False, producer_snapshot_valid_at_final_after=False,
        producer_snapshot_ticks=[317, 340], board_ticks=[318, 341],
        valid_completed_anchor_tick=160, valid_displayed_view_source_ticks=[315, 338],
        explanation='The F5 observations caught video_capture_state rewriting its producer buffer. The displayed Views are independent, valid, and tagged315/338. video_world accepts only a complete snapshot and commits its tick to a valid View; VBlank publishes only that shown View. video_reset cleared all Views and displayed_tick during this new game. Therefore presentation beyond tick300 is proven without claiming the currently rewritten snapshots are complete.',
        audit_assertion_disposition='An initial audit-only same-F5 valid-snapshot assertion was rejected by the bytes. Acceptance uses the independently verified displayed-View invariant plus the retained valid new-F1 snapshot160. No game, observer, inputs or runtime acceptance gate changed.'),
    elf_sha256=prior[0][1]['elf_sha256'], reader_sha256=prior[0][1]['reader_sha256'],
    all_bracket_png_files=list(images.values()), all_bracket_after_f5_files=list(after_files.values()),
    image_bracket_count=57, unique_after_f5_count=56,
    shared_final_after_image='game-0055.png and game-0056.png share after_image_0055.mc0 with identical SHA; both PNG records and the immutable state are retained.',
    result_sha256={n: file_record(RUN / n)['sha256'] for n in ('continuity_result.json', 'controller_result.json')},
    issue_count=0, issues=[],
    scope='Raw component:15 primaries decoded across pinned receipts;12 have complete snapshots, title/selection have no snapshot, and final new-F1 has an in-flight producer snapshot explicitly qualified by independent displayed Views. All57 PNG and56 after-image hashes checked;15 milestone brackets plus the retained new-F1 anchor independently decoded. No emulator/tests/benchmark or run/harness/Git changes.',
)
destination = AUDIT / 'raw_terminal_final.json'
with destination.open('x') as stream:
    json.dump(receipt, stream, indent=2, sort_keys=True)
    stream.write('\n')
print(json.dumps(file_record(destination)))
