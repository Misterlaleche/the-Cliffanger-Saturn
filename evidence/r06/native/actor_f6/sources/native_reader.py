"""Use the supplied read-only F5 decoder unchanged, plus loaded-code qualification."""
import hashlib
from functools import lru_cache
import importlib.util
from pathlib import Path
import struct

ORIGINAL = Path(__file__).resolve().parent/'originals/inspect_edrandy_state.py'
ORIGINAL_SHA = '88668c2dbc7732d3a6b2921f453a417fafcb366fbfce71eb3caff6f81b7013ee'


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


class NativeReader:
    def __init__(self, elf):
        if digest(ORIGINAL) != ORIGINAL_SHA:
            raise ValueError('Original F5 reader identity changed')
        spec = importlib.util.spec_from_file_location('original_f5_reader', ORIGINAL)
        self.reader = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.reader)
        # The inherited inspector asks twice for sections and twice for RAM.
        # Keep only the current private copy, even when consecutive observations
        # use the same temporary filename.
        for name in ("state_fields","memory"):
            setattr(self.reader,name,lru_cache(maxsize=1)(getattr(self.reader,name)))
        self.sym = self.reader.symbols(elf)
        for key in ('board','board_step','screen','video_clock','resources','setup_time','game_phase'):
            if key not in self.sym:
                raise ValueError('Exact ELF lacks required symbol: '+key)
        # Match immutable function bytes in native high RAM; zeroed BSS alone
        # is not evidence that a title screen has booted.
        data = Path(elf).read_bytes()
        if data[:7] != b'\x7fELF\x01\x02\x01':
            raise ValueError('Expected ELF32 big-endian SH image')
        offset = struct.unpack_from('>I', data, 28)[0]
        stride, count = struct.unpack_from('>HH', data, 42)
        address = self.sym['board_step']
        self.marker = None
        for i in range(count):
            kind, off, va, _, size, _, _, _ = struct.unpack_from('>8I', data, offset+i*stride)
            if kind == 1 and va <= address and address+64 <= va+size:
                self.marker = (address, data[off+address-va:off+address-va+64])
        if self.marker is None:
            raise ValueError('board_step signature not present in a loadable ELF segment')

    def read(self,path,signature=None):
        try:
            return self._decode(path,signature)
        finally:
            self.reader.memory.cache_clear()
            self.reader.state_fields.cache_clear()

    def _decode(self,path,signature):
        row = self.reader.inspect(path, self.sym)
        raw = self.reader.memory(path)
        def num(name, width=4):
            offset = self.sym[name]-0x06000000
            return int.from_bytes(raw[offset:offset+width], 'big')
        for name, width in [('resources',1),('setup_time',4),('extra_credits_a',4),('extra_credits_b',4),('game_phase',4),
                            ('displayed_tick',4),('bank_hidden',1),('resident_phase',4),('resident_section',4),
                            ('asset_phase',4),('incomplete_bank',1),('victim_slot',4),('rom_cache_slots',4),('rom_extra',4),
                            ('logic_timer_invalid',4),('logic_timer_wraps',4),('logic_clock_valid',1),
                            ('logic_elapsed_frt',4),('logic_field_span',4)]:
            if name in self.sym:
                row[name] = num(name,width)
        board = self.sym['board']-0x06000000
        row['board_pad'] = int.from_bytes(raw[board+53280:board+53282], 'big')
        row['board_system'] = int.from_bytes(raw[board+53284:board+53286], 'big')
        def ram_word(offset):return int.from_bytes(raw[board+32800+offset:board+32802+offset],'big')
        row['original_scene']={name:ram_word(offset) for name,offset in
            [('mode',0x100),('selector',0x106),('ordinal4',0x11c),('script',0x1e28),
             ('f5_key',0x1e56),('f67_key',0x1e34),('ending_scene',0x140)]}
        if 'frame_state' in self.sym:
            pointer=num('frame_state')
            if 0x06000000<=pointer<=0x060fbc00-27292:
                at=pointer-0x06000000
                row['completed_scene']={name:int.from_bytes(raw[at+off:at+off+2],'big')
                    for name,off in [('mode',26730),('selector',26732),('ordinal4',26734),
                                     ('script',26736),('phase_key',27288)]}
        address, expected = self.marker
        row['code_loaded'] = raw[address-0x06000000:address-0x06000000+64] == expected
        row['sha256'] = signature or digest(path)
        return row
