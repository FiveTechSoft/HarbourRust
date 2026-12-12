# Owned string results from local `Eval` calls

On ordinary native Linux, a function-local `LOCAL name := { ... }` can return an owned string from a `+` expression over borrowed literal string arguments. The local must be mentioned only as the direct block argument of built-in `Eval` calls with the exact arity. The block body may print before returning. It cannot capture other variables, escape, alias, be reassigned, or cross the callback/native bridge. No argument coercion, dynamic arity, new runtime entry point, or change to the block pointer representation is involved. The existing native pair carries the owned pointer and byte length; existing string consumers and discards release it.

Run from a clean build with the pinned Harbour 3.2 oracle (`694428e1c12f726675b19324d62167fa77d68185`), including GTSTD:

```
python3 tests/local-eval-string/check.py ./hbc /path/to/hbmk2
```

The checker compares exact stdout, stderr and return code in both ELF modes, then checks allocation balance after the workers end. It runs 1,000 discarded plus 1,000 consumed results per mode, and checks two simultaneous live results. It also covers the existing scalar return kinds and checks that out-of-profile cases are not admitted. The fixtures are independent of Harbour source. The original `tests/codebloc.prg` is broader and remains unsupported.
