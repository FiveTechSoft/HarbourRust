# hb1 - hb_FNameSplit and hb_NumToHex (oracle-parity package)

Own MIT implementations measured against the Linux oracle binary only
(probes before code; no Harbour source read).

## hb_FNameSplit(cPath, @cDir, @cName, @cExt, @cDrive) -> NIL

Linux rules (captures p1-p4):
- dir = up to and including the LAST '/'; backslash is not a separator;
  drive is always "".
- The remainder splits at its last '.' only when that dot is not the
  remainder's first byte; ext keeps its dot and may be a bare ".".
- The input path is capped at 263 bytes BEFORE splitting.
- An embedded NUL byte stops the scan.
- 1 to 4 by-ref outputs; every output becomes an owned string (possibly
  empty); the call itself returns NIL.

Named rejections (compile-time, pinned in tests/manifest.txt):
path not a typed string; an output that is not a `@` variable; repeated
output variables; outputs that are not dynamic LOCALs (STATICs and
parameters); arity outside 1-5.

## hb_NumToHex(n [, nWidth]) -> cHex

Captures nth, nth2, nth3:
- natural form: zero is "0"; a non-negative value renders with its
  minimal nibble count; a negative value renders as 16 two's-complement
  digits. Uppercase.
- width form: w = max(nWidth, 1); w <= 16 masks the value to w*4 bits
  and renders exactly w digits; w > 16 renders the 16 digits zero-padded
  left to w; the width is capped at 32
  (oracle-measured, capture nthw).

Named rejections: non-integer arguments; arity outside 1-2.
