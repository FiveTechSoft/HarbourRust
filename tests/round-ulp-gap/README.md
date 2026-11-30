# Round(x, d) near half boundaries: measured SILENT gap

`round_ulp.prg` calls Round on doubles 0 to 12 ulps below the exact half
boundary (n + 0.5) / 10^d, for d = 0..3 and several magnitudes (468 calls).
`round_ulp.oracle` is a fresh capture of the pinned Harbour binary
(hbmk2 -gtstd). `round_ulp.ours` is the current compiler's output.
Ten calls differ in both directions. Examples (Harbour vs this compiler):
Round(0.49999999999999983, 0) is 1 vs 0; Round(1.4999999999999998, 0) is 2 vs 1;
Round(0.024999999999999998, 2) is 0.02 vs 0.03. All differences are within a few ulps of a half
boundary at small magnitude. The lift model in hbc_round was not derived from
an oracle grid, so this is a known SILENT gap, not yet fixed. Re-derive from
captures before relying on Round near half boundaries.
