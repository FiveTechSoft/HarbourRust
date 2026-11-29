# Object FOR EACH (S12a) — Harbour's enumeration protocol skeleton

Own probes fe1-fe5 against the pinned oracle (harbour/core 694428e1, binary-only,
`hbmk2 -gtstd`): an object collection in `FOR EACH x IN o` drives the class
protocol `o:__enumStart(@x, lDescend)` / `o:__enumSkip(@x, lDescend)` /
`o:__enumStop()`. The loop variable passes BY REFERENCE: the class sets each
value by plain assignment to its parameter. `__enumStop` runs on every exit
(natural, `exit`, .F.-start). The pre-loop value of x is restored (the loop
retypes x to a hidden slot; the outer slot is never written).
`x:__enumindex()` is the hidden 0-based counter; `x:__enumvalue()` reads the
current value.

## Positive fixtures (.expected generated from the oracle, byte-identical)

- obj_basic: values through the protocol, 0-based __enumindex, x restore.
- obj_descend_exit: DESCEND flag, LOOP runs __enumSkip, EXIT runs __enumStop,
  x restore.
- obj_enumvalue: __enumvalue() == current value.
- obj_empty: .F.-start skips the body, __enumStop still runs, x restore.
- obj_strings: string values through the protocol (owned-casilla clone/free
  discipline in the hidden slot and in the by-ref write-through).
- obj_nested_array: an ARRAY for-each nested inside an object for-each body.
- obj_array: an all-scalar-literal ARRAY payload written into the loop
  variable by the protocol method (tag-8 Dyn cell, like a bare local's
  `x := {..}`), indexed writes through the by-ref parameter (`x[i] := v`
  inside __enumSkip), indexed reads in the body.
- obj_restore_array: the pre-loop value restored when it is an array (cloned
  into the hidden slot, freed on exit; the outer slot keeps the reference).
- obj_break_str: BREAK with string payloads in the hidden slot; the clone is
  freed on the unwind, __enumStop does not run, x restored (oracle-matched).
- obj_break_value: `BREAK(x)` with the loop variable (string payload) as the
  break value: the value is cloned before the hidden slot is freed, the
  RECOVER variable receives it (oracle-matched).
- obj_break_inner: a BEGIN SEQUENCE INSIDE the loop body catches a BREAK
  raised in the body; the loop continues (TRY-depth counter keeps the
  hidden-slot free off this path) and __enumStop runs on the natural end.
- obj_break_recover: BREAK inside the inner RECOVER body unwinds outward past
  the loop: the hidden slot is freed, __enumStop does not run, x restored.
- obj_writeback: `x:__enumvalue(v)` write-back is a plain assignment to the
  loop variable (own probe p5b: the collection is untouched).
- obj_values: floats, logicals, integers and DATA reads written into the loop
  variable (float write is a heap-boxed Dyn: boxed per write, old payload
  released; oracle-identical).
- obj_break: BREAK out of the body toward an outer BEGIN SEQUENCE. Measured on
  the oracle: __enumStop does NOT run and x is restored; hbc matches.
- obj_inherit: a subclass inheriting the protocol (no override) iterated
  through base- and subclass-typed variables.
- obj_override: a subclass that overrides __enumStart, iterated through a
  variable whose declared class is that subclass (static target is exact).

## Named rejections (this increment)

- obj_rej_nested: nested object `for each`.
- obj_rej_return: `return` inside an object `for each` body (the __enumStop
  unwind on return is pending; own probe fe3: Harbour runs __enumStop).
- obj_rej_wbshape: write-back of a value shape outside the Dyn-assignment
  increment (e.g. a codeblock) is a named rejection.
- obj_rej_isfirst: __enumisfirst/__enumislast/__enumkey/__enumbase on an object
  enumerator (own probe fe5: Harbour's object-enum first/last state does not
  track the class protocol).
- obj_rej_noprotocol: the collection's class must declare __enumStart,
  __enumSkip and __enumStop.
- obj_rej_object: an OBJECT written into the loop variable by the protocol
  method (the by-ref store has no object form; a borrowed object would need
  a retain/release pair across the pointee). Compile-time named; oracle runs.
- obj_rej_subclass: the variable's declared class has a subclass overriding a
  protocol method: the by-ref call binds to the declared class, so virtual
  dispatch would be needed (oracle runs the override). Named at compile time.
- obj_rej_arity: `__enumSkip(x)` declared with one parameter. The oracle
  accepts it; hbc requires exactly (x, lDescend) on __enumStart/__enumSkip.

## Known limitations (registered)

- HASH payloads are not in this increment (string-key indexing `x["a"]` is
  outside the Dyn machinery; the payload store would be accepted but reads
  reject, so the form stays out).
- A Dyn value already holding an array, copied into the loop variable
  (`x := d`), keeps the generic runtime type error - parity with a plain
  Dyn-to-Dyn array copy between locals (own probe d3).
- Indexed DATA reads (`::a[i]`) remain a pre-existing parser limitation
  (unrelated to the protocol).
- The `--instrument` asm-text target does not accept object-for-each programs
  yet (the synthetic `@` protocol sends reach an emit path that only the
  direct targets handle); the asm-hash gate corpus is unaffected.
- The static-class binding of the synthetic protocol sends is exact only when
  no subclass of the variable's declared class overrides a protocol method
  (rejected by name otherwise: obj_rej_subclass). Sends in user code that
  spell `@` keep their pre-S12a dispatch.
- A string write and a float write to the loop variable inside ONE protocol
  method body are rejected by the checker with the generic type mismatch
  (pre-existing Dyn-parameter rule, not S12a; separate methods work).
- Runtime ERRORS (not BREAK) unwinding out of the loop body through an outer
  TRY still skip the hidden-slot free (the free is on the Break emission
  path only) and __enumStop; not probed against the oracle. A BREAK executed
  by a CALLEE (a function the body calls) takes the same runtime-unwind path
  and leaks the hidden slot the same way; registered, not probed.

Run: python3 check.py /path/to/hbc
