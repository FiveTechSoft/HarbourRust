Own fixtures (not Harbour source) for `x:__enumvalue()` read and scalar write-back
inside FOR EACH over a dynamic array, Linux native target only.
`.expected` files are the raw stdout of the pinned oracle (harbour 694428e1,
hbmk2 -gtstd) for the same program. Run: `python3 tests/foreach-enumvalue-linux/check.py ./hbc`.
Not wired into CI or run_battery.sh. Deferred: __enumbase, string payload write-back,
hash containers, DESCEND (own probe fe_desc2: Harbour iterates last-to-first).
descend.prg pins FOR EACH ... DESCEND (own probe fe_desc2): Harbour iterates
last-to-first with real indices; __enumisfirst/islast are index-based.
