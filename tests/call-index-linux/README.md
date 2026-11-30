# call-index-linux: indexing a call result, `f(args)[i]` (S17)

`F()[2]`, `G(k)[i] + 1`, `IF F()[1] == 4`, nested `G(n)[G(0)[2] + 1]` in expression position.
`call_index_basic.expected` is an oracle capture (harbour/core 694428e1, `hbmk2 -gtstd`).

Lowering: the parser rewrites `f(args)[i]` into a call of an appended plain Harbour function
`__hbc_aidx(a, i)` (`RETURN a[i]`), added once per program that uses the form. The existing
array-parameter and ownership rules therefore apply to the temporary array; the 4M-temporary
loop in the fixture stays at ~9.6 MB (check.py bound 64 MB), so the temporary is released.

Reservations (C2 on S17), all with oracle captures where the oracle accepts:
- double parse: parse() resets every state it owns (module statics, variadic headers, macro and
  I/O flags, memvars per function); CLASSES/THREADS/MUTEX/DBF flags are set after parse (checker and
  codegen), so the second parse carries nothing. Proof: call_index_class_memory (class + f()[i]
  + Memory(n) in one program) is byte-identical to the oracle.
- collision: the helper name is the first of `__hbc_aidx`, `__hbc_aidx_1`, ... that does not occur in
  the source text, so a user function named `__hbc_aidx` keeps its meaning (call_index_user_helper,
  oracle capture; the first S17 panicked there).
- `f()[i, j]` is lowered as `f()[i][j]` (oracle: same access); subarrays are not supported by this
  compiler at all, so both forms on an array of arrays are named rejections (rej_nested, rej_comma).
- non-integer index (`f()[2.0]`): the oracle truncates (2.0 -> 20, 1.9 -> 10, 2.5 -> 20); ours is a named
  rejection (rej_float), same rule as a plain `a[2.0]` in this compiler.

Declared limits (oracle accepts, we reject or differ):
- arrays of strings and arrays of arrays: named rejection (call_index_rej_strings, rej_nested, rej_comma);
- non-integer index: named rejection;
- out-of-range index raises the bound error with an extra helper frame in the call stack
  (message class matches; frame list differs);
- statement forms (`f()[i] := e`) are unchanged (still rejected).
