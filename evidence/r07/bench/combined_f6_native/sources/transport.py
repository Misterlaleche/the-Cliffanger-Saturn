"""FIFO host-key delivery with an auditable, strict ACK for each submitted edge."""
import errno
import json
import os
import time


class Channel:
    def __init__(self, pipe, log, events, allow_state_load=False):
        self.pipe, self.events = pipe, events
        self.log = log.open('r')
        self.started = time.monotonic()
        self.expected, self.submitted, self.acked = {}, {}, set()
        self.queue = []
        self.last_sequence = 0
        self.allow_state_load = allow_state_load

    def close(self):
        self.log.close()

    def record(self, kind, **row):
        self.events.write(json.dumps(dict(kind=kind, observed_host_seconds=time.monotonic()-self.started, **row),sort_keys=True)+'\n')
        self.events.flush()

    def send(self, event):
        kind, scan, event_id = event['type'], event['scan'], event['id']
        allowed=(40,43,89,90,93,62,66)+( (64,) if self.allow_state_load else () )
        if not ((kind in (768, 769) and scan in allowed) or (kind == 256 and scan == 0)):
            raise ValueError('Forbidden host event; C, state loads and reset keys are excluded')
        if event_id in self.expected or not event_id:
            raise ValueError('Nonunique host event ID')
        self.expected[event_id] = dict(event)
        self.queue.append(event_id)
        self.record('intent', **event)

    def pump(self):
        while self.queue:
            event_id = self.queue[0]
            event = self.expected[event_id]
            try:
                fd = os.open(self.pipe, os.O_WRONLY | os.O_NONBLOCK)
                try:
                    line = ('%d %d %d\n' % (event['type'],event['scan'],event_id)).encode()
                    if os.write(fd,line) != len(line):
                        raise OSError('Partial FIFO event write')
                finally:
                    os.close(fd)
            except OSError as exc:
                if exc.errno in (errno.ENXIO, errno.EAGAIN):
                    break
                raise
            self.submitted[event_id] = time.monotonic()
            self.queue.pop(0)
            self.record('submitted', **event)
        delivered = []
        while True:
            offset = self.log.tell()
            line = self.log.readline()
            if not line or not line.endswith('\n'):
                self.log.seek(offset)
                break
            if 'ER_HOST_UNPLANNED_KEY' in line:
                self.record('unplanned_key', line=line.strip())
                raise ValueError('Unplanned host keyboard input observed')
            if not line.startswith('ER_HOST_DELIVERY '):
                continue
            ack = json.loads(line.split(' ',1)[1])
            event_id = ack['id']
            if ack['sequence'] <= self.last_sequence:
                raise ValueError('Delivery sequence did not advance')
            self.last_sequence = ack['sequence']
            if event_id == 0 and (ack['type'],ack['scan']) == (512,0):
                self.record('scheduled_delivery', **ack)
                continue
            event = self.expected.get(event_id)
            if event is None or event_id in self.acked or event_id not in self.submitted or (event['type'],event['scan']) != (ack['type'],ack['scan']):
                raise ValueError('Unknown, duplicate or mismatched host delivery')
            self.acked.add(event_id)
            self.record('delivered', **ack, trigger_f5_sha256=event.get('trigger_f5_sha256'))
            delivered.append(ack)
        now = time.monotonic()
        if any(now-since > 20 for event_id,since in self.submitted.items() if event_id not in self.acked):
            raise TimeoutError('Host delivery ACK timeout')
        return delivered
