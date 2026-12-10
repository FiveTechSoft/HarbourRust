# Fixture writer for tests/dbf-reccount. A minimal dBASE III table with one
# character field and three rows, the middle one marked deleted, to exercise
# RecCount() (physical count: deleted rows included).
import os, struct, sys

os.makedirs(sys.argv[1], exist_ok=True)
rows = [(False, 'alpha'), (True, 'gone'), (False, 'omega')]
hdr = bytearray(65)
hdr[0] = 0x03
hdr[1], hdr[2], hdr[3] = 26, 12, 8
struct.pack_into('<I', hdr, 4, len(rows))
struct.pack_into('<H', hdr, 8, 65)
struct.pack_into('<H', hdr, 10, 7)
hdr[32:34] = b'NM'
hdr[43] = ord('C')
hdr[48] = 6
hdr[64] = 0x0D
out = bytes(hdr)
for deleted, name in rows:
    rec = bytearray(7)
    rec[0] = 0x2A if deleted else 0x20
    rec[1:7] = name.ljust(6).encode('ascii')
    out += bytes(rec)
out += b'\x1a'
open(os.path.join(sys.argv[1], 'rc.dbf'), 'wb').write(out)
hdr2 = bytearray(hdr)
struct.pack_into('<I', hdr2, 4, 0)
open(os.path.join(sys.argv[1], 'vacia.dbf'), 'wb').write(bytes(hdr2) + b'\x1a')
