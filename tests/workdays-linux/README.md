# Typed `ft_Workdays` on native Linux

Use `python3 tests/workdays-linux/check.py HBC_CANDIDATE HBC_BASE HARBOUR_CORE`.
Base is `d232372a8fc4e078e11b0eabe57fceb8c1a7d28f`. Build external Harbour 3.2
`694428e1c12f726675b19324d62167fa77d68185` and its `contrib/hbnf/hbnf.hbp` first.
The pinned tree supplies the original `contrib/hbnf/tests/workdays.prg`; the
checker validates its SHA-256 digest without copying source into this project.

Exactly two typed Date expressions, once each and left to right. Count
weekdays inclusively in either order. The result is a Dyn number: same day or
zero count yields an integer, otherwise an owned F64 with two display decimals.
An empty date acts as Julian day zero only in this function; two empty dates
yield integer 1. Date addition/subtraction and parsing are unchanged.
This uses the existing numeric cell and release paths, not an injected prelude.

The gate separates original argv parity (16 decisive cases in each ELF mode),
the own typed fixture (including format, user-call passage and effects order),
and 1000 iterations each of result discard, copy, overwrite and release with
zero pending allocations. It also checks user/EXTERNAL dispatch and rejects
wrong arity, non-Date arguments, Windows target and LLVM.
