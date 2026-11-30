"""Derive the existing native observer with narrowly audited host-only changes."""
import hashlib
import json
from pathlib import Path

PINS = {
    'run_route.py': '7d38d1425ff24a152ae2ebab278b33ea6772fed6c9e7e990d1be9399b7ac9720',
    'controller.py': 'c278896065c249dce5efc19fff5ba6ce167d2f63e1a1487f5ac234b96c6ac564',
    'native_reader.py': '0bfe17953ea06dfdbbbcdc45d2c9b57a5a76cd09759bdec0c1a6096c740f6569',
    'transport.py': '0e3e1e31c749819175e794948a1efaf26099db3ada4cd3b031ab90497f9012f9',
    'originals/host_keys.c': 'a02cdeeec5d916cb0e6f583621718320fabe870d3d0806e604ae6cb9fdb5c53e',
    'originals/inspect_edrandy_state.py': '88668c2dbc7732d3a6b2921f453a417fafcb366fbfce71eb3caff6f81b7013ee',
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def derive(source_root):
    base = Path(source_root) / 'tools/phase567_native'
    originals = {name: (base / name).read_bytes() for name in PINS}
    for name, raw in originals.items():
        if sha(raw) != PINS[name]:
            raise ValueError('Native infrastructure source pin mismatch: ' + name)
    products = dict(originals)
    changes = {}

    def edit(name, pairs):
        value = products[name].decode()
        for old, new in pairs:
            if value.count(old) != 1:
                raise ValueError('Ambiguous derivation anchor: ' + name)
            value = value.replace(old, new, 1)
        inverse = value
        for old, new in reversed(pairs):
            if inverse.count(new) != 1:
                raise ValueError('Ambiguous inverse anchor: ' + name)
            inverse = inverse.replace(new, old, 1)
        if inverse.encode() != originals[name]:
            raise ValueError('Derivation changed additional bytes: ' + name)
        products[name] = value.encode()
        changes[name] = [{'before': old, 'after': new} for old, new in pairs]

    edit('originals/host_keys.c', [
        ('add(3665.0,0x100,0);', '/* Python owns the bounded host timeout and audited SDL_QUIT. */'),
    ])
    edit('controller.py', [('self.next_id=100000', 'self.next_id=1000000000')])
    edit('run_route.py', [
        (PINS['originals/host_keys.c'], sha(products['originals/host_keys.c'])),
        ('30 <= args.maximum_host_seconds <= 3605', '30 <= args.maximum_host_seconds <= 14400'),
        ('Host timeout must be 30..3605 s', 'Host timeout must be 30..14400 s'),
        ("command[command.index('-sound')+1]='0'", "command[command.index('-sound')+1]='1'"),
        ("'-filesys.state_comp_level','6'", "'-filesys.state_comp_level','0'"),
        ("if ack['id'] >= 100000:", "if ack['id'] >= 1000000000:"),
        ("last_screenshot_tick=latest['board_ticks']", "last_screenshot_tick=latest['board_ticks']\n                        controller.screenshot_done(active['artifact'],latest)"),
        ("                    if terminal_stage in ('f9','f5') or elapsed >= next_capture:",
         "                    if terminal_stage is None and controller.screenshot_pending:\n                        kind='f9'\n                    if terminal_stage in ('f9','f5') or elapsed >= next_capture or controller.screenshot_pending:"),
    ])
    manifest = dict(format='edrandy-continuity-host-derivation-1', original_sha256=PINS,
                    derived_sha256={name: sha(raw) for name, raw in products.items()},
                    exact_inverse_verified=True, changes=changes,
                    game_source_changes=False, state_load_support_enabled=False)
    return products, manifest


def materialize(source_root, destination):
    products, manifest = derive(source_root)
    destination = Path(destination)
    destination.mkdir(parents=True, exist_ok=False)
    for name, raw in products.items():
        path = destination / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    (destination / 'derivation.json').write_text(json.dumps(manifest, indent=2, sort_keys=True) + '\n')
    return manifest
