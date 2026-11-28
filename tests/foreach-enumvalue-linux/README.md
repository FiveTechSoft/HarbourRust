Own fixtures (not Harbour source) for `x:__enumvalue()` read and write-back
inside FOR EACH over a dynamic array, Linux native target only: scalars into
plain arrays and hashes, strings into arrays of strings (ownership clone).
`.expected` files are the raw stdout of the pinned oracle (harbour 694428e1,
hbmk2 -gtstd) for the same program. Run: `python3 tests/foreach-enumvalue-linux/check.py ./hbc`.
Not wired into CI or run_battery.sh. Deferred: __enumbase.
String write-back: enumvalue_write_string_array pins the explicit form;
assign_string_rw pins plain `x := upper(x)` - the RHS is cloned BEFORE the old
cell payload is freed (aliasing) and the loop variable itself is refreshed, as
in Harbour (own probes s_lit/s_rw/xa2). A non-string value into a string array
is rejected (enumvalue_write_stringarray_rejected: the all-strings invariant).
descend.prg pins FOR EACH ... DESCEND (own probe fe_desc2): Harbour iterates
last-to-first with real indices; __enumisfirst/islast are index-based.
