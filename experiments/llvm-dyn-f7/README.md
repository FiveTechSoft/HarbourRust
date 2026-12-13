# Private F7 bounded binary recursion

Base: `00150082a1f0e98545cf1fb661e1db7a74a8586f`. On Linux x86-64 use `--experimental-llvm-dyn-f7` with either existing LLVM trace mode, instead of an earlier Dyn flag.

One recursive helper. It accepts one local numeric cell by value, requiring an integer no larger than 24 at runtime. Its parameter is unchanged, the base case is strictly below two, and the other arm must assign the two self-calls with decrements one and two to different numeric locals, then add them in source order. A single final return passes the complete local cell back. The scope check does not generalize to arbitrary recursion. The fixed cap bounds depth and work; an out-of-scope argument ends with status 1, with the trace chain only when tracing is enabled.

With rustc 1.100.1, GNU binutils 2.38, Python 3.10 and `HARBOUR_LLVM_LIB` set to the LLVM 23.1.5 shared library:

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f7
python3 experiments/llvm-dyn-f7/check.py /tmp/hbc-f7 /path/to/evidence/captures
```

Both modes verify IR, link ELF and match the independent bounded probe's 15 fields (165 stdout bytes), empty stderr and exit 0 against pinned Linux x86-64 Harbour GTSTD. The executable is timed out at five seconds in each run. Additional local rejections check nondecreasing/wrong calls, arity, byref, arrays, and attempts to change the parameter. Tests check the runtime cap, promoted input rejection, and trace chain. F1-F6 local gates also pass, with 27 native/scalar controls.

The original `fib.prg` was not run. Its two helpers, direct sum of both recursive calls (rather than separate assignment statements) and direct printing of call results in the driver are still outside this scope. No publication.
