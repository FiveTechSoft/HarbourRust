# Dyn F6: private iterative FOR wrapper

Base: `46236df066e1cc38603a273be9f6db670a280fdd`. Use `--experimental-llvm-dyn-f6` in place of other Dyn slice flags, with an existing LLVM mode on Linux x86-64.

This cut adds a top-level, non-nested `FOR i := <signed i64 literal> TO <signed i64 literal>` and bare `NEXT` to `Main`. The counter is declared before the loop. The implicit step is one and the upper bound is inclusive. The body may print a numeric item and assign other initialized numeric locals, including a direct one-argument call to the existing leaf. F6 rejects `i64::MIN` at either endpoint: its decimal source spelling is lowered as binary64 by the shared parser, and promoted FOR counters are out of scope. Even an empty range with this endpoint is rejected. F6 also rejects the upper bound `i64::MAX`, since its final counter increment would overflow. No explicit STEP, dynamic bounds, counter mutation in the body, nested FOR, FOR in the leaf, early exits, recursion, byref or arrays. This is not a claim about the original `fib.prg`: the tests use independently authored probes and the original was not run.

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f6
# Set HARBOUR_LLVM_LIB to the LLVM 23.1.5 shared library.
python3 experiments/llvm-dyn-f6/check.py /tmp/hbc-f6 /path/to/evidence/captures
```

Both trace modes emit IR, pass LLVM verification, emit an object, link ELF and run with exact stdout, empty stderr and exit 0 versus the pinned Linux x86-64 Harbour GTSTD oracles. The wrapper produced 18 output fields (218 bytes). The width/limit control produced six fields (97 bytes). The wrapper proves an empty range, a one-element range, inclusive endpoints, ordered iteration, post-loop counter state and leaf-result promotion at 93/94. The width probe checks the initial literal field, the later calculated fields, and the highest admitted upper bound. Twenty-four F6 rejection runs passed, including the lower and upper minimum and the upper maximum. The evidence includes a separate oracle capture of the rejected empty range; it is not a parity result. The previously published F1-F5 local gates and 27 native/scalar controls also passed. Private evidence only.
