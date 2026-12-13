# Dyn F4 private experiment

Apply this incremental patch on top of the previously delivered private F3 patch over `9b2487d7f86a6216e719f7358674761812d65bc2`. The local pre-F4 tree constructed from those inputs was `73d4583b8f26c522f10687f7fd45320efedb1550`. Leave the reviewed F3 candidate untouched. Add `--experimental-llvm-dyn-f4` instead of F1, F2 or F3, with one of the existing LLVM trace flags on Linux x86-64.

This prototype transports the numeric aggregate unchanged in both directions for a direct assignment call in `Main` to one optional numeric leaf, with a single initialized local by value and a final `RETURN local`. `Main` keeps the process entry and return ABI. The callee gets an independent parameter slot and restores the caller's trace frame. No function control flow, recursive calls, other calls, FOR, byref or arrays in this cut. The original Fibonacci fixture was not exercised.

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f4
# Set HARBOUR_LLVM_LIB to the LLVM 23.1.5 shared library.
python3 experiments/llvm-dyn-f4/check.py /tmp/hbc-f4 /path/to/evidence/captures
```

The supplied standalone probe matches GTSTD Linux from pinned Harbour `694428e1c12f726675b19324d62167fa77d68185`: 13 fields, 197 stdout bytes, empty stderr, exit 0, in both trace modes. The test checks IR, LLVM verification, ELF linking and exact execution separately. F1, F2 and F3 still reject this probe, and their existing checks pass. See the private design note for the limits and the next step toward the original.
