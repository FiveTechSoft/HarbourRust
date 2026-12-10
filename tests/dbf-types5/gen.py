# Own fixture generator (MIT): writes timestamp-field tables byte by byte.
# usage: python3 gen.py DIR
import struct, sys, os
d = sys.argv[1]
def table(path, typ, width, dec, recs):
    hdr = bytearray(65)
    hdr[0] = 3; hdr[1], hdr[2], hdr[3] = 26, 12, 8
    struct.pack_into('<I', hdr, 4, len(recs))
    struct.pack_into('<H', hdr, 8, 65)
    struct.pack_into('<H', hdr, 10, 1 + width)
    hdr[32:34] = b'TF'; hdr[43] = typ; hdr[48] = width; hdr[49] = dec; hdr[64] = 0x0D
    out = bytes(hdr)
    for r in recs:
        rec = bytearray(1 + width); rec[0] = 0x20
        if r is not None: rec[1:1 + width] = struct.pack('<ii', *r)
        out += bytes(rec)
    open(os.path.join(d, path), 'wb').write(out + b'\x1a')
# rd.dbf: one stored timestamp (2026-12-10 07:30:00.000) and one blank record
table('rd.dbf', 0x40, 8, 0, [(2461385, 27000000), None])
# tdesc.dbf: authentic 'T' descriptor byte (a legacy/hand-made table the oracle opens too)
table('tdesc.dbf', 0x54, 8, 0, [(2461385, 27000000)])
# tw.dbf: empty, for the write fixture
table('tw.dbf', 0x40, 8, 0, [])
# tt.dbf: one blank record, width patched to 4 by check.sh for the rejection case
table('tt.dbf', 0x40, 8, 0, [None])
