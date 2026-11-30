# foreach-arr-linux: `for each` over arrays - `ValType(loopvar)` and `x:__enumbase()` (S13)

Linux-native battery (gated `CURDIR_LINUX_NATIVE`). Positive `.expected` files are
byte captures from the pinned oracle (harbour/core 694428e1c12f726675b19324d62167fa77d68185,
`hbmk2 -gtstd`).

Accepted, inside the loop only: `ValType(x)`, `ValType(x:__enumbase())` and
`Len(x:__enumbase())` on array enumerators (scalar and string arrays, ASCEND and
DESCEND, EXIT, BREAK out of BEGIN SEQUENCE).

Safety design (review C2): the borrowed base pair (Dyn tags 18/19) points at the
loop's stack stash, so it must never be stored. Every form that could keep, return
or pass the base is a named rejection with a negative fixture:
`arr_rej_holder`, `arr_rej_holder_after`, `arr_rej_return`, `arr_rej_store`,
`arr_rej_arg` (loop-variable borrow rule), and growing the collection inside its
loop (`arr_rej_grow`). A hash base is `arr_rej_hash` (oracle: the base is the hash,
ValType "H"). Because no holder can exist, no dead-stack read is reachable.

Declared limits (oracle behavior measured, not implemented): holder forms that
store the base in a local, outlive the loop or alias the container (oracle probes
b2, b6, b7, b9, b10 in the S13 package, deferred to a slot-based slice); array of
arrays (`aadd(a, {..})` is itself outside this increment).
