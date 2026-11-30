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

## Second grid (round_ulp2.*): 1863 calls, 21 differ

`round_ulp2.prg` calls Round on doubles 0 to 8 ulps below (and, for d > 0, up to one ulp above)
the half boundary (m + 0.5) / 10^d for 47 values of m spread over binades up to 2^40 (d = 0) and
36 values of m for d = 1, 2, 3, 4, 6. `round_ulp2.oracle` is a fresh capture of the pinned Harbour
binary, `round_ulp2.ours` this compiler's output. 21 calls differ, all 1 to 4 ulps below the half
boundary: the compiler rounds down where Harbour rounds up (e.g. 0.4999999999999998, 0 and
1.4999999999999996, 0) and up where Harbour rounds down (e.g. 0.024999999999999994, 2).

Structure observed from the captures (no rule derived): the up/down decision is not a threshold
in ulps or in relative deficit. Inside one binade 12.499999999999995 (3 ulp below) rounds up while
11.499999999999996 (2 ulp below) rounds down. A lift of the form y * (1 + 2^-52) computed in
doubles adds 2 ulps when the mantissa of y is at least 1.5 and 1 ulp below that, which matches
most of the grid but not the 21 calls. One-parameter variants were tried and ruled out
(continuous lift factor, fused multiply-add, 80-bit emulation, 15/16/17-digit decimal
pre-rounding, lift applied to the argument instead of the scaled value, integer-ulp lifts on the
argument, the scaled value or the sum). The gap stays a declared SILENT gap.
