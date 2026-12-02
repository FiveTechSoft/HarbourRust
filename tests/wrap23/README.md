# tests/wrap23

WRAP23: `?` or `??` text that reaches column 80 on the bottom row (23), with no earlier output or only earlier output on row 0, starts one line earlier in the oracle than hbc used to print it: the wrap scrolls before the row is flushed. Each w_*.prg equals its w_*.oracle, a FRESH oracle capture with trailing blanks stripped (check.sh compares after `$(cat)`, so trailing newlines are stripped as well). The raw, unstripped oracle bytes of every program are not committed to this repository.

Declared, NOT fixed (no fixture; the probes are not committed to this repository): after earlier output on a row other than 0 (`? "a"` or `@ 1,0 SAY "x"`, then SetPos(23,0) and a wrapping `?`), hbc still prints the row one line late (probes w_f4, w_g4). And the oracle ends output that fills column 80 (exactly 80, or 160) with a newline that hbc does not print (probes e0_80, a80, b80, e23_80, c160); the strip comparison hides it.
