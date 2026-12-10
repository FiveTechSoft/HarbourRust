# Fixture writer for tests/dbf-types3. The table is hand-built to the dBASE III
# layout hbc opens: an 'I' (binary integer) field of width 8, the on-disk form
# the reference implementation writes for a Currency field under DBFNTX
# (little-endian int64 scaled by 10^decimals, decimals 4 there).
import os, struct, sys

def write_table(path, fields, rows, version=0x03):
    n = len(fields)
    header_len = 32 + 32 * n + 1
    rec_len = 1 + sum(w for _, _, w, _ in fields)
    hdr = bytearray(header_len)
    hdr[0] = version
    hdr[1], hdr[2], hdr[3] = 26, 12, 8
    struct.pack_into('<I', hdr, 4, len(rows))
    struct.pack_into('<H', hdr, 8, header_len)
    struct.pack_into('<H', hdr, 10, rec_len)
    off = 32
    for name, typ, width, dec in fields:
        nb = name.encode('ascii')
        hdr[off:off + len(nb)] = nb
        hdr[off + 11] = ord(typ)
        hdr[off + 16] = width
        hdr[off + 17] = dec
        off = off + 0x20
    hdr[header_len - 1] = 0x0D
    out = bytes(hdr)
    for deleted, values in rows:
        rec = bytearray(rec_len)
        rec[0] = 0x2A if deleted else 0x20
        pos=1
        for (name, typ, width, dec), val in zip(fields, values):
            if val is not None and isinstance(val, int):
                rec[pos:pos + width] = val.to_bytes(8, 'little', signed=True)
            elif val is not None:
                rec[pos:pos + width] = str(val).rjust(width).encode('ascii')
            pos += width
        out += bytes(rec)
    out += b'\x1a'
    open(path, 'wb').write(out)

os.makedirs(sys.argv[1], exist_ok=True)
base = os.path.join(sys.argv[1], 'yt.dbf')
write_table(base,
    [('NM', 'C', 6, 0), ('YY', 'I', 8, 4)],
    [(False, ['alpha', 125000]), (False, ['beta', None]), (True, ['gone', -25000])])
