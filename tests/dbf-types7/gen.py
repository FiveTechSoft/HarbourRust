#!/usr/bin/env python3
# Generador propio TYPES-7: tabla u.dbf (0x03) con un campo timestamp '@' ancho 8,
# 2 registros: 2026-12-10 07:30:00.123 y blanco (8 bytes cero). Uso: gen.py OUTDIR
import os, struct, sys
out = sys.argv[1] if len(sys.argv) > 1 else "."; os.makedirs(out, exist_ok=True)
h = bytearray(32 + 32 + 1); h[0] = 3; h[1], h[2], h[3] = 26, 12, 10
struct.pack_into('<I', h, 4, 2); struct.pack_into('<HH', h, 8, 65, 9)
f = bytearray(32); f[0:2] = b"TF"; f[11] = 0x40; f[16] = 8
h[32:64] = f; h[64] = 0x0D
J = 2461385; MS = 7*3600000 + 30*60000 + 123
r1 = b" " + struct.pack("<ii", J, MS); r2 = b" " + b"\0" * 8
open(os.path.join(out, "u.dbf"), "wb").write(bytes(h) + r1 + r2 + b"\x1a")
print("gen ok", J, MS)
