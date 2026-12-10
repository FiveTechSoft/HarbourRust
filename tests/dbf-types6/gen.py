# Own fixture generator (MIT): timestamp-field tables for the comparison fixtures.
# usage: python3 gen.py DIR
import struct, sys, os
d = sys.argv[1]
def hdr_bytes(nfields, width, nrecs=0):
    h = bytearray(32 + 32 * nfields + 1)
    h[0] = 3; h[1], h[2], h[3] = 26, 12, 8
    struct.pack_into('<I', h, 4, nrecs)
    struct.pack_into('<H', h, 8, 32 + 32 * nfields + 1)
    struct.pack_into('<H', h, 10, 1 + width)
    h[32 + 32 * nfields] = 0x0D
    return h
# c2f.dbf: two timestamp fields, one record (TF1 2026-12-10 07:30:00.000, TF2 2026-12-11 00:00:00.000)
h = hdr_bytes(2, 16, 1)
h[32:35] = b'TF1'; h[43] = 0x40; h[48] = 8
h[64:67] = b'TF2'; h[75] = 0x40; h[80] = 8
rec = bytearray(17); rec[0] = 0x20
rec[1:9] = struct.pack('<ii', 2461385, 27000000)
rec[9:17] = struct.pack('<ii', 2461386, 0)
open(os.path.join(d, 'c2f.dbf'), 'wb').write(bytes(h) + bytes(rec) + b'\x1a')
# c1.dbf: one timestamp field, two records (same values as TF1/TF2)
h = hdr_bytes(1, 8, 2)
h[32:34] = b'TF'; h[43] = 0x40; h[48] = 8
out = bytes(h)
for r in [(2461385, 27000000), (2461386, 0)]:
    rec = bytearray(9); rec[0] = 0x20; rec[1:9] = struct.pack('<ii', *r)
    out += bytes(rec)
open(os.path.join(d, 'c1.dbf'), 'wb').write(out + b'\x1a')
