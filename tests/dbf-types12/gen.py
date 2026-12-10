import datetime as dt
import pathlib
import struct
import sys

# The committed bytes come from the oracle's dbCreate, with its live date cleared.
# Add an own fixed record to test decoding without a wall-clock dependency.
head = bytearray.fromhex(pathlib.Path(sys.argv[1]).read_text())
head[4:8] = struct.pack('<I', 1)
row = b' ' + struct.pack('<II', dt.date(2024, 2, 29).toordinal() + 1721425, 45296123) + b'item  '
pathlib.Path('pinned.dbf').write_bytes(head[:-1] + row + b'\x1a')
