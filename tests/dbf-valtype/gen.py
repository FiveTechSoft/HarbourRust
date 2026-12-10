#!/usr/bin/env python3
"""Writes the ValType fixture: a dBASE III memo table (version 0x83 .dbf plus a 512-byte-block .dbt)
with one numeric, one memo and one character field. usage: gen.py OUTDIR."""
import os, struct, sys
out = sys.argv[1]
BLOCK = 512
texts = [b"short", b"abcdefghij" * 70, None, b"x\x1ay\r\nz", b"q" * 510, b"r" * 512]
tags = [b"aa", b"bb", b"cc", b"dd", b"ee", b"ff"]
dbt = bytearray(BLOCK); nxt = 1; refs = []; end = BLOCK
for t in texts:
    if t is None:
        refs.append(b" " * 10); continue
    data = t + b"\x1a\x1a"; n = -(-len(data) // BLOCK)
    dbt += data.ljust(n * BLOCK, b"\0"); end = len(dbt) - n * BLOCK + len(data); refs.append(str(nxt).rjust(10).encode()); nxt += n
dbt = dbt[:end]
dbt[0:4] = struct.pack("<I", nxt); dbt[4:8] = struct.pack("<I", BLOCK); dbt[8:15] = b"Harbour"
fields = [(b"ID", b"N", 3, 0), (b"NOTE", b"M", 10, 0), (b"TAG", b"C", 4, 0)]
rec = 1 + sum(f[2] for f in fields); hdr = 32 + 32 * len(fields) + 2
d = bytearray(struct.pack("<BBBBIHH", 0x83, 126, 12, 7, len(texts), hdr, rec)); d += bytes(20)
for n, t, w, dec in fields:
    d += n.ljust(11, b"\0") + t + bytes(4) + bytes([w, dec]) + bytes(14)
d += b"\x0d\x00"
for i in range(len(texts)):
    d += b" " + str(i + 1).rjust(3).encode() + refs[i] + tags[i].ljust(4)
d += b"\x1a"
os.makedirs(out, exist_ok=True)
open(os.path.join(out, "mm.dbf"), "wb").write(bytes(d))
open(os.path.join(out, "mm.dbt"), "wb").write(bytes(dbt))
