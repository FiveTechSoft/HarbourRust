# Own minimal DBF: two three-byte character fields and two distinct orders.
import struct
from pathlib import Path

header = bytearray(97)
struct.pack_into('<BBBBIHH', header, 0, 3, 126, 1, 1, 2, len(header), 7)
for pos, name, offset in [(32, b'LAST', 1), (64, b'FIRST', 4)]:
    header[pos:pos + len(name)] = name
    struct.pack_into('<cIB', header, pos + 11, b'C', offset, 3)
header[-1] = 13
Path('names.dbf').write_bytes(header + b' ZEDANN ABEMIA\x1a')
