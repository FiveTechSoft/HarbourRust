# memory-linux: Memory(n) (S16)

`Memory(n)` returns the constant table of the pinned oracle build (harbour/core
694428e1c12f726675b19324d62167fa77d68185, `hbmk2 -gtstd`), measured for n in -2..2100
(`memory_table`, which also covers Memory(), Memory("a"), Memory(NIL), Memory(1.5)) and for
edge types (`memory_edge`): numbers truncate toward zero (1003.9 -> 1003), non-numbers act as 0,
extra arguments are ignored, huge integers give 0.

    n in 0..4 or 101..104 -> 9999     1003 -> 200     1004 -> 6400     1005 -> 10     else 0

Implementation: when a program calls `Memory(` and defines no function of that name, the
compiler appends an ordinary Harbour-source FUNCTION Memory to the program before parsing
(no new codegen). A user-defined Memory wins (`memory_user`; no oracle capture for this one, its .expected is pinned from the implementation - only memory_table and memory_edge are oracle-checked); programs that
do not mention a Memory call are byte-identical to the base (asm gate).

Declared limits (oracle accepts, we reject with existing named messages): more than 5
arguments (`memory_rej_args`), and an array or other argument kinds the user-function
parameter inference does not admit (`memory_rej_array`: `Memory({})`).
Original example memory.prg now compiles and its output is byte-identical to the oracle.
