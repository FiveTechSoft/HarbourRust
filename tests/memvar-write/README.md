# Explicit scalar MEMVAR stores

Ordinary Linux statement syntax `M->name := expr` / `MEMVAR->name := expr`
(and the statement spelling `=`) uses the existing scalar MEMVAR write path.
The qualifier bypasses a homonymous local. A pre-existing dynamic binding is
updated; a missing binding is created in the current PRIVATE frame. The RHS is a single value leaf, read once before the write.
No new storage helper or calling convention. This does not declare a bare name.

Destination indices, dynamic destination names, compound expressions, and
nonordinary-Linux profiles remain outside this increment. The RHS is a typed
integer, float, logical or string literal or variable, or literal NIL. A
string variable may own a value computed separately; the store takes a copy.
Calls and other compound expressions stay rejected for every result type; even
an integer-result call can retain owned temporaries when a later argument
Breaks. Explicit MEMVAR reads on the RHS also remain outside the allowlist:
a missing binding uses the existing read error path, not a recoverable read
contract. Collections and generic Dyn sources remain rejected.

Run `python3 tests/memvar-write/check.py HARBOUR_ROOT CANDIDATE BASELINE` with
Harbour pinned at `694428e1c12f726675b19324d62167fa77d68185`. It verifies both
ELF modes, three strict final allocation balances, and the unmodified
`tests/vars.prg`. That original still does not compile in HarbourRust: the
first error moves from the forced scalar write to the separate file-scope
MEMVAR indexed write inside `arrvar`. The original runs only in Harbour.
