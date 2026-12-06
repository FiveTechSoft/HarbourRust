# asmtable baseline (ASMTABLE4)

New baseline. Not comparable with the earlier ASMTABLE1-3 tables: the kernels and the script were written again from scratch.

Kernels (same work in .prg and .rs, outputs compared after removing spaces and newlines):
- sum: 50e6 iterations, `s := s + i - (i - 1) * 2`.
- calls: 20e6 iterations calling `f(x)` that returns `x + 1`.
- array16: 3e6 x 16 updates of a 16-element local array.
Rust side: `rustc -O`, `#[inline(never)]` on the kernel, `black_box` on the loop value (sum, calls) or on the array each outer iteration (array16), wrapping arithmetic. Without `black_box` rustc removes most of sum and array16 (0.9 ms for array16), which is not equal work.

Run: `LLVMDIR=experiments/llvm-scalar HARBOUR_LLVM_LIB=<LLVM23 shared library> python3 bench/asmtable/run_asm4.py <hbc> bench/asmtable` (RUNS=15, ROUNDS=3 interleaved; the script builds in the kernel directory, so copy it first).
Columns: instructions and bytes of the kernel function(s) in the final binary (objdump; calls includes f), whole-process time in ms (min and median), output equality.
Three columns: hbc (default asm backend), hbc `--experimental-llvm`, rustc -O.

Measured on bcd0b963 (Linux x86-64, 2 vCPU Intel Xeon, rustc 1.100.1, LLVM 23 from the Rust toolchain; hbc built with rustc opt-level=1), two full runs, numbers equal within noise:

kernel   | instructions hbc/LLVM/Rust | bytes hbc/LLVM/Rust | time ms min hbc/LLVM/Rust | median hbc/LLVM/Rust | output equal
sum      | 112/34/22 | 489/270/85 | 90.8/13.1/27.8 | 93.1/13.2/27.9 | True
calls    | 99/45/33 | 484/345/98 | 72.6/26.0/11.3 | 73.0/31.4/11.4 | True
array16  | 177/122/100 | 1023/944/527 | 157.4/25.8/13.5 | 158.4/26.0/13.6 | True

Limits: three kernels, one machine, one run of the whole process (includes start-up and print). The LLVM path accepts only the scalar subset. Rust with `black_box` is a conservative reference, not the fastest Rust.
