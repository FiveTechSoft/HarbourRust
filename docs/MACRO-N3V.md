# MACRO-N3V: `ValType(&text)`

`ValType` over a macro expression now compiles. The macro result is a run-time value; its tag gives the letter (N, C, L, U for the values the evaluator produces today). The result is released after the letter is taken, like the existing ValType over method results. Before, the compiler stopped with "`ValType` over this expression is not measured in this PoC".

Own fixtures (tests/macro-n3v/ok, 8): compile and equal to a fresh capture of the oracle (harbour/core 694428e1c, -gtstd): NIL, integer, string, logical and float text, a literal text inside IF, a PRIVATE text, and a 2,000,000 iteration loop. The loop program was also run alone and its peak resident memory was 9144 KB, so the result is not leaked per iteration (a single measurement, not a leak harness).

Not done: the same over macro results that need the evaluator in hrmacro.c (calls, arrays, blocks).
