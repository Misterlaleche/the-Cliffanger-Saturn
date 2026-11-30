"""Read a known resource from the flat MODE1/2352 ISO root.

This reader is separate from the frozen 1 MiB boot-file reader, whose checks are
unchanged. A resource is bounded by its exact authenticated source length.
"""
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read_resource(path, name, expected_bytes):
    require(type(expected_bytes) is int and expected_bytes >= 0, 'Invalid expected resource length')
    path = Path(path)
    with path.open('rb') as stream:
        disk_bytes = path.stat().st_size
        def payload(lba, size):
            require(lba >= 0 and size >= 0, 'Negative resource extent')
            require((lba + (size + 2047) // 2048) * 2352 <= disk_bytes, 'Resource extent outside disc')
            result = bytearray()
            while size:
                count = min(size, 2048)
                stream.seek(lba * 2352 + 16)
                chunk = stream.read(count)
                require(len(chunk) == count, 'Truncated resource sector')
                result.extend(chunk)
                lba += 1
                size -= count
            return bytes(result)
        descriptor = payload(16, 2048)
        require(descriptor[:7] == b'\x01CD001\x01', 'Missing primary ISO descriptor')
        root = descriptor[156:190]
        lba = int.from_bytes(root[2:6], 'little')
        size = int.from_bytes(root[10:14], 'little')
        require(lba == int.from_bytes(root[6:10], 'big')
                and size == int.from_bytes(root[14:18], 'big'), 'Inconsistent root extent')
        require(size <= 1024 * 1024, 'Unexpected root directory size')
        directory = payload(lba, size)
        matches = []
        position = 0
        while position < len(directory):
            length = directory[position]
            if not length:
                position = (position // 2048 + 1) * 2048
                continue
            require(length >= 34 and position + length <= len(directory), 'Malformed resource record')
            record = directory[position:position + length]
            require(33 + record[32] <= length, 'Malformed resource filename')
            filename = record[33:33 + record[32]].decode('ascii').split(';')[0].upper()
            if filename == name.upper() and not record[25] & 2:
                extent = int.from_bytes(record[2:6], 'little')
                count = int.from_bytes(record[10:14], 'little')
                require(extent == int.from_bytes(record[6:10], 'big')
                        and count == int.from_bytes(record[14:18], 'big'), 'Inconsistent resource extent')
                require(count == expected_bytes, 'Resource length differs from the authenticated source')
                matches.append((extent, count))
            position += length
        require(len(matches) == 1, 'Expected exactly one root resource: ' + name)
        extent, count = matches[0]
        return payload(extent, count), {'lba': extent, 'bytes': count, 'sector_bytes': 2352}
