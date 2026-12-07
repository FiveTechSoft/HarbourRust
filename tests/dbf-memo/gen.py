#!/usr/bin/env python3
"""Writes the memo-table fixtures (dBASE III with memo: version 0x83 .dbf plus a 512-byte-block .dbt) from
scratch. usage: gen.py OUTDIR. One sub-directory per variant, each holding mm.dbf and mm.dbt."""
import os, struct, sys
out = sys.argv[1]
BLOCK = 512
texts = [b"short", b"abcdefghij" * 70, None, b"x\x1ay\r\nz", b"q" * 510, b"r" * 512]
tags = [b"aa", b"bb", b"cc", b"dd", b"ee", b"ff"]
def build(refs_override=None):
    dbt = bytearray(BLOCK); nxt = 1; refs = []; end = BLOCK
    for t in texts:
        if t is None:
            refs.append(b" " * 10); continue
        data = t + b"\x1a\x1a"; n = -(-len(data) // BLOCK)
        dbt += data.ljust(n * BLOCK, b"\0"); end = len(dbt) - n * BLOCK + len(data); refs.append(str(nxt).rjust(10).encode()); nxt += n
    dbt = dbt[:end]  # the file ends right after the last terminator, as the oracle writes it
    dbt[0:4] = struct.pack("<I", nxt); dbt[4:8] = struct.pack("<I", BLOCK); dbt[8:15] = b"Harbour"
    fields = [(b"ID", b"N", 3, 0), (b"NOTE", b"M", 10, 0), (b"TAG", b"C", 4, 0)]
    rec = 1 + sum(f[2] for f in fields); hdr = 32 + 32 * len(fields) + 2
    d = bytearray(struct.pack("<BBBBIHH", 0x83, 126, 12, 7, len(texts), hdr, rec)); d += bytes(20)
    for n, t, w, dec in fields:
        d += n.ljust(11, b"\0") + t + bytes(4) + bytes([w, dec]) + bytes(14)
    d += b"\x0d\x00"
    for i in range(len(texts)):
        r = refs_override[i] if refs_override else refs[i]
        d += b" " + str(i + 1).rjust(3).encode() + r + tags[i].ljust(4)
    d += b"\x1a"
    return bytes(d), bytes(dbt)
def put(name, dbf, dbt):
    p = os.path.join(out, name); os.makedirs(p, exist_ok=True)
    open(os.path.join(p, "mm.dbf"), "wb").write(dbf)
    if dbt is not None: open(os.path.join(p, "mm.dbt"), "wb").write(dbt)
dbf, dbt = build()
put("ok", dbf, dbt)
def ref(first):  # replace the block reference of record 1 only
    d = bytearray(build()[0]); o = 130 + 1 + 3  # first record: delete flag, ID, then NOTE
    d[o:o + 10] = first; return bytes(d)
put("past_end", ref(b"       999"), dbt)
put("zeros", ref(b"0000000000"), dbt)
put("block0", ref(b"         0"), dbt)
put("padded", ref(b"0000000002"), dbt)
put("dbt_cut", dbf, dbt[:0x300])
put("dbt_header_only", dbf, dbt[:BLOCK])
put("bad_ref_letters", ref(b"  abcdefgh"), dbt)
put("bad_ref_left", ref(b"2         "), dbt)
put("no_dbt", dbf, None)
