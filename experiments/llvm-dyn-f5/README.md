# Dyn F5: private iterative function probe

Apply the incremental patch over the private F4 tree. The local pre-F5 tree built from published `9b2487d7f86a6216e719f7358674761812d65bc2` and the author-delivered F3 and F4 patches was `c073818308927c97456d18dc352ee726684b4577`. Use `--experimental-llvm-dyn-f5` instead of any earlier slice flag, with one of the existing LLVM mode flags on Linux x86-64.

F5 reuses F3 top-level `IF`/`ELSE` and F2 `DO WHILE` within the one F4 leaf. It adds no ABI or numeric rule. It keeps the single numeric local argument by value and a single final `RETURN local`; `RETURN` inside a branch or loop is rejected. The independent probe calls a function with a base case and a recurrence at inputs -3, 0, 1, 2, 3, 10, 92, 93 and 94. A final print checks that reassignment inside the callee did not modify the caller's input.

With rustc 1.100.1, the LLVM 23.1.5 shared library (`HARBOUR_LLVM_LIB`), GNU binutils 2.38 and Python 3.10:

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-f5
python3 experiments/llvm-dyn-f5/check.py /tmp/hbc-f5 /path/to/evidence/captures
```

Both trace modes emit and verify IR, emit object code, link ELF and execute with byte-exact stdout (10 fields, 140 bytes), empty stderr and exit 0 against Linux x86-64 Harbour GTSTD at pin `694428e1c12f726675b19324d62167fa77d68185`. F4 rejects the new probe. F1-F4 gates pass against the existing captures. The F5 gate rejects FOR, recursion, byref, arrays, return inside an arm and local declaration inside an arm.

The original fixture was not run. This does not add its driver FOR or recursive calls, nor a general early return. No release or publication.
