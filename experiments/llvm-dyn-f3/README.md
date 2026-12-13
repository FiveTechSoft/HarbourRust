# Dyn F3: private numeric base-case probe

Base: published `9b2487d7f86a6216e719f7358674761812d65bc2`. Add `--experimental-llvm-dyn-f3` to either LLVM mode, instead of F1 or F2. Linux x86-64 only. This admits a top-level `IF` with numeric `<`, an optional `ELSE` and `ENDIF`, and permits an existing F2 loop in an arm. Arms can write previously initialized numeric locals and join without exposing branch-local declarations. No nested `IF`, `IF` in a loop, `ELSEIF`, return from an arm, return value, argument, user call, `FOR`, recursion, reference, or array.

The independent probe covers `n < 2` with -3, 0, and 1; the iterative path with 2, 3, 10, and 94 (promotion); and a skipped `IF` without `ELSE`. It assigns to a local instead of returning from a function. The pinned original fixture (`93732a58377061fcb844f00b11f61c39a41f084477effcc8c46164107e04ae81`) still requires a parameter and a return value in the iterative function, and its driver requires `FOR`, user calls and a recursive routine. It was not run or used as source for this probe.

## Reproduction

Apply the private patch to the base above. With Rust 1.100.1, the LLVM 23.1.5 shared library selected by `HARBOUR_LLVM_LIB`, GNU binutils 2.38 and Python 3.10:

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f3
python3 experiments/llvm-dyn-f3/check.py /tmp/hbc-f3 /path/to/evidence/captures
```

Both trace modes emit IR, verify before and after optimization, emit an object, link ELF, and run with the exact 98 bytes of stdout from the pinned Harbour GTSTD Linux executable, empty stderr, and exit 0. The existing F1 and F2 flags still reject the F3 probe. The F2 and F1 scripts and captures reproduce previous regressions; for F1 additionally build the base compiler from the commit listed above and use the same capture paths as the v4 evidence. Private candidate, not a release or a compatibility claim for the original.
