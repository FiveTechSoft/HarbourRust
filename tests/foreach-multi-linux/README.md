# FOR EACH multi-variable fixtures (Linux native)

Own fixtures for the lockstep multi-enumeration form
`for each x, y in a, b` (Harbour 3.2 semantics pinned by binary-oracle
probes against harbour/core 694428e1c12f726675b19324d62167fa77d68185;
no Harbour sources were consulted):

- one shared 1-based index over as many collections as variables;
- the loop stops at the SHORTEST collection (`multi_shortest`);
- a different number of variables and collections is Harbour E0054,
  rejected at parse time (`multi_count_mismatch_rejected`);
- `descend` walks every collection last-to-first (`multi_descend`);
- `__enumindex` is the shared index; `__enumisfirst`/`__enumislast`
  compare against each variable's OWN collection length
  (`multi_isfirst_islast`);
- arrays, strings and hashes mix freely (`multi_mixed`);
- `x:__enumvalue(v)` writes back into each variable's own dynamic
  array (`multi_write`).

The `.expected` files are raw byte captures of the oracle binary's
stdout for the same sources.

Run against a built compiler from the repository root:

    python3 tests/foreach-multi-linux/check.py ./hbc
- plain `x := v` on a `for each` variable writes through to the element, as in Harbour (`assign_writeback`); on arrays of strings the write-back stays rejected (`assign_string_array_rejected`, now via explicit `:__enumvalue(v)`), because string write-back needs an ownership clone, and the plain `x := v` form there keeps the original loop-variable diagnostic.

Per-target note: `x := v` on a `for each` variable is lowered to the
write-back only when the collection can take it (a plain variable of a
writable kind, Linux native). Everywhere else - Windows/Mac, borrowed
or indexed collections, unsupported shapes - the assignment keeps the
ORIGINAL diagnostic "cannot assign to the `for` loop variable", so
every pre-existing negative (t483, t40 family) keeps its exact
message; see the t340 posneg row. Explicit `x:__enumvalue(v)` syntax
keeps its own richer diagnostics.
