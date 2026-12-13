# Pre-existing display-width limit vs Harbour (registered 2026-10-31)

For the measured 10-digit literal `2147483647`, the historical LLVM
scalar profile printed the local in 10 columns. Harbour @694428e1
(`-gtstd`) printed it in 11 columns, including one leading space. A
fresh run also shows that `AAdd` retains the field width on copying this
value, while `x + 1` prints in 10 columns. The captures distinguish
preservation of a literal's formatting from a computed result; they do
not prescribe the reference runtime's storage layout. See
[srcclean1 oracle captures](srcclean1-oracle.md).

Independent audit (same probe, source sha256
ec4cc4ca1e081c7e4fb010eac0ad4bbd12220ee03eb2940b1a51476ee75f31e0) across four
commits, plus this agent's three-binary cross-check (probe /tmp/wv.prg, source
sha256 b5498106593e6961b94c1dbf1972e754282699022ab96e24ec0da9c1df4ed64a):

| commit / build   | hbc sha256 (prefix) | `? x` where `x := 2147483647` |
|------------------|---------------------|-------------------------------|
| 6e65a2e (pre-arrays) | beed0456459e | `2147483647` (w10) |
| 5085ee9 (piece-1a base) | 76a05dc409a3 | `2147483647` (w10) |
| 37873e4 (verifier-built) | 977e321d25ac | `2147483647` (w10) |
| 7b5387a / current | c3c3090026ad | `2147483647` (w10) |
| Harbour oracle   | -                  | ` 2147483647` (w11) |

`? x+1` (runtime-computed) prints w10 everywhere including the oracle.
Attribution: PRE-EXISTING at the pre-arrays tag 6e65a2e; NOT introduced by
the piece-1a scalar/dyn width split. The only width delta the split
introduced vs 5085ee9 is DArrDyn literal cells w10->w11 (oracle-justified,
verifier-confirmed "mixed cell Max exacto"). Status: registered limit, not a
regression; any fix requires runtime per-item display-length metadata and is
a separate proposal, not part of the arrays slice.
