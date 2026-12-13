# Dyn F2: private DO WHILE candidate

Base: published `52c6d13242f4ccea91771498f589dbc53e41dd52`. Add `--experimental-llvm-dyn-f2` to `--experimental-llvm` or `--experimental-llvm-no-trace` on Linux x86-64, instead of `--experimental-llvm-dyn-f1`.

F2 admits pre-test `DO WHILE` / `WHILE` with a numeric strict `<` comparison and `ENDDO`, plus standalone prefix `++local`. Local cells must be declared and initialized outside the loop. It preserves the F1 numeric cells and display rules. Comparison uses signed i64 for two integer cells and binary64 when either cell is promoted. Nested loops, early exit, expression-level increment, IF, FOR, returns with values, arguments, user calls, recursion, references and arrays are not in this cut.

This is an independently authored test of the recurrence kernel, not a port of `fib.prg`. The pinned fixture (SHA-256 `93732a58377061fcb844f00b11f61c39a41f084477effcc8c46164107e04ae81`) needs a function argument, a base case and a return value around the kernel. Its wrapper additionally needs a FOR and calls both the iterative and recursive functions. The original was not run on F2. Only the published MIT tree, factual syntax inventory and raw executable captures of the two own probes were used.

## Reproduce privately

Unpack the companion evidence archive. Export `HARBOUR_LLVM_LIB` pointing to the LLVM 23.1.5 shared library shipped with rustc 1.100.1. The measured host used GNU binutils 2.38 and Python 3.10.12.

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f2
python3 experiments/llvm-dyn-f2/check.py /tmp/hbc-f2 /path/to/evidence/captures
```

The script checks IR emission, LLVM verification and object emission, static ELF linking, and execution separately. Both own probes match the pinned Linux x86-64 GTSTD oracle (pin `694428e1c12f726675b19324d62167fa77d68185`): each has 13 output fields, 173 stdout bytes, empty stderr and exit 0 in each trace mode. Cases include a recurrence, an initially false condition, a loop across the signed integer range, and a mixed comparison at the binary64 conversion boundary. The probes differ only in the spelling of the counter update. A third probe checks the minimum negative literal on the right of `<`: the loop is skipped and stdout matches all 11 oracle bytes in both modes. The candidate exits 0 with empty stderr; only oracle stdout was supplied for that probe. The positive out-of-range counterpart is rejected. The F2 script checks 28 rejections.

Run the unchanged F1 v4 gate with the previous private F1 captures, the candidate and a base compiler built from the exact published SHA above. All 3,848 F1 stdout rows per mode, 27 native/scalar controls and 34 F1 rejections pass; one historic F1 capture of 3,060 lines lacks oracle stderr. No release or general Fibonacci compatibility claim.
