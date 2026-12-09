#!/usr/bin/env python3
# Generador propio para sondeos de escritura memo (MEMO-2). Escribe w.dbf+w.dbt (0x83, bloques de 512)
# con 3 registros: memo corto, memo de varios bloques, memo vacio. Uso: gen2.py OUTDIR
import os, struct, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
BLOCK = 512
texts = [b"alpha", b"b" * 700, None]
dbt = bytearray(BLOCK); nxt = 1; refs = []
for t in texts:
    if t is None:
        refs.append(b" " * 10); continue
    data = t + b"\x1a\x1a"; n = -(-len(data) // BLOCK)
    dbt += data.ljust(n * BLOCK, b"\0"); refs.append(str(nxt).rjust(10).encode()); nxt += n
dbt[0:4] = struct.pack("<I", nxt); dbt[4:8] = struct.pack("<I", BLOCK); dbt[8:15] = b"Harbour"
fields = [(b"ID", b"N", 3, 0), (b"NOTE", b"M", 10, 0), (b"TAG", b"C", 4, 0)]
rec = 1 + sum(f[2] for f in fields); hdr = 32 + 32 * len(fields) + 2
d = bytearray(struct.pack("<BBBBIHH", 0x83, 126, 12, 9, len(texts), hdr, rec)); d += bytes(20)
for n, t, w, dec in fields:
    d += n.ljust(11, b"\0") + t + bytes(4) + bytes([w, dec]) + bytes(14)
d += b"\x0d\x00"
for i in range(len(texts)):
    d += b" " + str(i + 1).rjust(3).encode() + refs[i] + b"t" + str(i + 1).encode().ljust(3)
d += b"\x1a"
open(os.path.join(out, "w.dbf"), "wb").write(bytes(d))
open(os.path.join(out, "w.dbt"), "wb").write(bytes(dbt))
print("gen ok", nxt)
