# Object FOR EACH (S12a/S12b/S12c) — Harbour's enumeration protocol

Own probes fe1-fe5 against the pinned oracle (harbour/core 694428e1, binary-only,
`hbmk2 -gtstd`): an object collection in `FOR EACH x IN o` drives the class
protocol `o:__enumStart(@x, lDescend)` / `o:__enumSkip(@x, lDescend)` /
`o:__enumStop()`. The loop variable passes BY REFERENCE: the class sets each
value by plain assignment to its parameter. `__enumStop` runs on every exit
(natural, `exit`, .F.-start). The pre-loop value of x is restored (the loop
retypes x to a hidden slot; the outer slot is never written).
`x:__enumindex()` is the hidden 0-based counter; `x:__enumvalue()` reads the
current value.

S12c (own probes d10-d18 against the same pinned oracle): a class WITHOUT a
custom `__enumSkip` gets Harbour's DEFAULT enumerator. The loop enumerates the
DATA members in declaration order (inherited first), the counter is 1-based
(`x:__enumindex()` is 1..nData; DESCEND runs nData..1), and x is an owned clone
of the DATA cell loaded before each iteration. A custom `__enumStart` still
RUNS (side effects, correct lDescend) and its return gates the loop, but the
value it writes into x is discarded - values always come from the DATA load.
A custom `__enumStop` runs on natural end and EXIT, not on BREAK. With no DATA
the body never runs. `x:__enumvalue(v)` (and the lowered `x := v`) writes BOTH
the loop variable AND the object's DATA[counter] member (own probe d17b); the
cell gets its own clone. A custom `__enumStop` is OPTIONAL in the fully-custom
mode (custom start+skip, no stop: the S12a path without the stop send).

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
- obj_default: no protocol methods at all: DATA in declaration order,
  1-based __enumindex, x restored NIL after the loop (probe d10).
- obj_default_descend: default enumerator, DESCEND reverses the order (d11).
- obj_default_start: custom __enumStart alone: it runs, its x-write is
  discarded, values come from DATA (d12).
- obj_default_startgate: custom __enumStart returning .F. gates the loop off
  (d13).
- obj_default_stop: custom __enumStop alone runs on natural end and on EXIT;
  values are DATA (d14).
- obj_default_break: default enumerator + BREAK: __enumStop does NOT run, x
  restored (d15).
- obj_default_empty: a class with no DATA enumerates zero iterations (d16).
- obj_default_writeback: `x:__enumvalue(v)` on the default enumerator writes
  the DATA member AND the in-body x (d17b).
- obj_default_inherit: inherited DATA enumerates parent-first (d18).
- obj_custom_nostop: custom start+skip, no stop: the S12a fully-custom path
  (0-based index), stop send skipped (d12b).
- obj_default_noproto: one-DATA class with no protocol methods (converted
  from the old obj_rej_noprotocol negative: its premise died with S12c).
- obj_default_payloads: DATA holding float, string and NIL enumerate as
  owned clones (probe f1c, C2 gap 1).
- obj_default_wbtypes: write-back of float and string into DATA members
  (probe f2d).

## Named rejections (this increment)

- obj_rej_nested: nested object `for each`.
- obj_rej_return: `return` inside an object `for each` body (the __enumStop
  unwind on return is pending; own probe fe3: Harbour runs __enumStop).
- obj_rej_wbshape: write-back of a value shape outside the Dyn-assignment
  increment (e.g. a codeblock) is a named rejection.
- obj_rej_enumkey: __enumkey on an object enumerator stays a named
  rejection (own probe fe5).
- obj_isfirst_default / obj_isfirst_descend: S12d. On the DEFAULT
  enumerator __enumisfirst/__enumislast are positional on the 1-based
  DATA index (isfirst idx==1, islast idx==nData), direction-independent
  (own probes e1/e2: DESCEND visits idx 3 first and islast shows .T.
  there).
- obj_isfirst_startgate: a custom __enumStart alone keeps the DEFAULT
  positional semantics (own probe g3).
- obj_isfirst_custom / obj_isfirst_custom_desc / obj_isfirst_custom_single:
  with a custom __enumSkip the observers track the hidden 0-based
  counter: isfirst = idx<=iif(descend,0,1), islast = idx>=1 (own probes
  g2/e10/g1; single iteration shows .T. .F.).
- obj_base: __enumbase yields the enumerated object as a tag-16 Dyn
  pair; `?` prints blank like the oracle (own probe g5). Member sends on
  the result stay Dyn-dispatch named rejections (registered divergence:
  the oracle resolves base():a, own probes e3/e6). After the loop the
  observers fall back to the restored-slot behavior; the oracle raises
  BASE/1005 there (own probe e5, registered divergence).
- obj_base_assign / obj_base_arg / obj_base_twice / obj_base_reassign /
  obj_base_twoenum: C2 ownership amendment. The tag-16 pair is borrowed
  and registry-owned: every release path (cg_dyn_free_old, the owned-Dyn
  discard protocol, the epilogue per-type frees) covers tags 4/8/13 and
  floats only, and no store path converts 16 into owned 13 (the 13
  stores are driven by static Ty::Obj, never by a Dyn pair). Assignment
  into a Dyn local, passing as a function argument, double assignment,
  reassignment to an owned string (which frees the old pair) and a
  second enumeration over the same object all match the oracle
  byte-for-byte (own probes h1-h5).
- obj_isfirst_startgate_fx: a start-only custom whose output DIFFERS
  from the plain default (own probe h6): the custom start's side effect
  prints, and its mutation of a DATA member is visible when the default
  enumerator reaches that cell. C2 noted g3 prints the same rows as e1;
  this fixture pins the observable difference.
- obj_rej_skiponly: a custom __enumSkip without a custom __enumStart. The
  oracle runs it while the counter stays in range and raises BASE/1132 past
  the DATA range (own probes d12c/d12d); hbc rejects it by name.
- obj_rej_wbarr: array write-back on the DEFAULT enumerator: the value
  would land in a DATA member whose cells hold scalars only in this
  increment (construction of array/object DATA is rejected at New()); the
  tag-8 cell escaped the DATA release machinery (own probe f2c: the oracle
  stores it - C2 gap 1, registered divergence). The custom protocol keeps
  the array form (the collection is untouched there, obj_array).
- obj_rej_wbcallret: the owned-Dyn-from-call variant of the array
  write-back (x:__enumValue(MakeArr()), C2 amendment 2). Probes f7/f8/f8b/d3
  showed every construction path in this increment is screened earlier
  (write-back shape gate, iif scalar-shape gate, static-array-return gate,
  Dyn-array copy type error), so the runtime tag-8/13/16 check
  (hbc_fedatawb_error, class-conditional emission) is a structural
  backstop no reachable program can trigger; the oracle stores the f7
  array (registered divergence, same family as f2c).
- obj_rej_subclass_default: default-mode subclass that adds DATA or
  overrides a protocol method (own probe f6: the oracle runs it).
- obj_rej_classdata / obj_rej_accessassign: CLASSDATA and ACCESS/ASSIGN
  member declarations hit the pre-existing class-declaration subset
  rejection (own probes f4b/f5c/f5d: the oracle's default enumerator skips
  CLASS DATA and reads/writes the RAW cell, bypassing ACCESS/ASSIGN -
  registered for the slice that admits those declarations).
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
