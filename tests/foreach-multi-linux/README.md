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
- plain `x := v` on a `for each` variable writes through to the element, as in Harbour (`assign_writeback`); on arrays of strings a statically-known string value writes through via an ownership clone (`assign_string_array`), while a non-string value there keeps the ORIGINAL loop-variable diagnostic (`assign_string_scalar_rejected`).

Per-target note: `x := v` on a `for each` variable is lowered to the
write-back only when the collection can take it (a plain variable of a
writable kind, Linux native). Everywhere else - Windows/Mac, borrowed
or indexed collections, unsupported shapes - the assignment keeps the
ORIGINAL diagnostic "cannot assign to the `for` loop variable", so
every pre-existing negative (t483, t40 family) keeps its exact
message; see the t340 posneg row. Explicit `x:__enumvalue(v)` syntax
keeps its own richer diagnostics.

Write-back ownership: array cells and hash entries differ.
- ARRAYS free old payloads of tags 2 AND 4 before the store: in a
  string-holding dynamic array a tag-2 cell is an OWNED copy the array
  made (the all-strings literal and the AAdd string arm, hk254, store
  {tag 2, hbc_strcpy copy}); tag 4 is the generic owned string.
- HASHES free tag 4 only. Every hash-writing path was audited:
  * hash literal with a string value stores hbc_strcpy's copy as TAG 4
    (own source, the HashLit codegen: `call hbc_strcpy; mov $4, %eax`);
  * hb_HSet / h[k] := v take integer, NIL, a Dyn (which MOVES in as-is),
    or a string literal stored as tag 4;
  * hb_HFill and the hb_HSetDef default are integer/NIL only.
  A tag 2 can reach a hash entry only as a Dyn that MOVED in while
  holding the global tag-2 BORROWED view (for example a `for each`
  variable over a string array); borrowed views are never freed, so the
  write-back must skip tag 2 - freeing it would free the string array's
  cell. Fixture enumvalue_hash_tag2_borrowed (own probe h_tag2) stores
  exactly such a value and overwrites it; the borrowed string survives.
  No path stores an OWNED tag 2 in a hash, so nothing leaks.
- STRING write-back (own probes s_lit/s_rw): the value must be a
  statically-known string (Ty::Str/StrOwn); scalars would break the
  all-strings invariant (enumvalue_write_stringarray_rejected). The RHS
  is cloned with hbc_strcpy BEFORE the old cell payload is freed, so
  `x := upper(x)` can read the very cell it overwrites, and the cell
  stores {tag 2, owned copy} - the string-array convention the indexed
  overwrite frees on the next store. The write-back also refreshes the
  loop variable's own slot: Harbour prints the NEW value for `? x`
  right after `x := v` (own oracle probe xa2), and x holds a borrowed
  view of the new cell, exactly what the loop head loads.
