# Private Linux x86-64 scalar procedure-stack cut

Base: `5e730eb8a96cd77ccc8eb04bdc4edce0ad6141dc`. No changes to signature admission, native code generation, or the runtime sidecar. In the scalar experiment, `ProcName([i64])` is supported as a direct formatted output item, as an immediate argument of `Empty`, and in formatted-output concatenations whose only leaves are procedure names, string literals and `hb_eol()`. These consumers do not expose `ProcName` to local string storage, returns, or general string arguments. `ProcLine([i64])` returns an integer. The existing constant `ProcLine()` / `ProcLine(0)` lowering remains unchanged. A separate procedure chain is emitted only for programs asking for a name or using an explicit nonzero or variable level. It records ASCII uppercase names and statement source lines; the signed low 32 bits of the I64 level select the frame. An absent nonnegative level yields empty name and line 0; a negative level yields `PROCNAME` and line 0. Traces for panic output remain separate. This cut excludes blocks, generated overload symbols, externs, startup hooks, macros, threads, and calls in repeated `FOR TO/STEP` expressions when the procedure chain is in use. Windows and Darwin retain their earlier admissions.

```sh
rustc --edition=2021 src/hbc.rs -o /tmp/hbc-proc-candidate
# Build the same entry point from the pinned clean base into /tmp/hbc-proc-base.
export HARBOUR_LLVM_LIB=/path/to/libLLVM.so.23.1
python3 experiments/llvm-scalar/check_proc_stack.py \
  /tmp/hbc-proc-base /tmp/hbc-proc-candidate /path/to/evidence/captures
```

`variable` and `numeric` are authored probes, independently run under the pinned Harbour GTSTD executable (`694428e1c12f726675b19324d62167fa77d68185`), with compile and run status 0 under 5 seconds. Both captures contain 148 stdout bytes and empty stderr. The separate `range` capture has 258 stdout bytes and empty stderr, and distinguishes depth -1, 2^31 and 2^32. The separate `consumers` capture has 66 stdout bytes and empty stderr; it exercises `Empty` in a WHILE, formatted concatenation with `hb_eol()`, and single evaluation of `ProcLine(depth++)`. The gate checks hashes, base rejection before IR, LLVM verification, ELF link, exact output channels and process status for both trace settings, and unchanged code and runtime behavior for existing controls. The original fixture was not read or run by the author. Do not infer original parity from these probes.
