# Speed against Harbour: recorded measurements

Ratio = Harbour time / HarbourRust time, from measurements already recorded in this repo. They were NOT re-run for the commit that carries this file: they come from older compiler commits (see the sources) and from different machines, so treat them as indicative of the typed native path, not as a current measurement. Nothing here is estimated; a kernel with no recorded measurement has no row.

Synthetic kernels, Windows 11 x86-64, compiler `06b45e1`, Harbour 3.2.0 (r2607071000, MinGW-w64 gcc 16.2.0), median of 3 runs, seconds (`docs/PERF-VS-HARBOUR-2026-11-15.md`):

| kernel | HarbourRust | Harbour | speedup |
|---|---|---|---|
| loop_int (200000 x `s := s + i`) | 0.005 | 0.098 | 19.3x |
| str (20000 concatenations) | 0.005 | 0.083 | 17.2x |
| arr (100000 `AAdd`) | 0.006 | 0.088 | 14.6x |
| func (500000 calls) | 0.009 | 0.149 | 17.4x |
| hash (50000 `hb_hSet`) | 0.005 | 0.089 | 18.5x |
| strops (20000 rounds SubStr/Upper/Lower/StrTran) | 0.013 | 0.097 | 7.2x |

String concatenation loop `s := s + "x"`, Linux, Harbour 3.2.1dev (core 694428e1) built with `hbmk2 -gtstd`, after the concatenation fix, median ms of 11 runs (`docs/BENCH-strcat.md`):

| N | HarbourRust | Harbour | speedup (derived) |
|---|---|---|---|
| 200000 | 0.99 | 10.94 | 11.1x |
| 400000 | 1.51 | 23.66 | 15.7x |

The speedup column is derived here by dividing the recorded medians; it is not copied from the source. At N=20000 the same document records 0.28 ms against 2.18 ms (median of 21 timed runs, 7.8x derived). Before that fix HarbourRust was about 59x slower on this loop (median 148.75 ms against 2.54 ms at N=20000, 21 timed runs; the file's conclusion says ~63x, which comes from an earlier round recorded in the same file (158.7 vs 2.5 ms)); that history is in the same file.

Limits: one machine per table, small synthetic kernels. Table 1 was measured on one Windows 11 machine while the native test battery and an unrelated local model server were running in the background. For table 1 Harbour was linked by hand with the compiler and linker command lines taken from `hbmk2 -traceonly`, because hbmk2 failed its C-compiler probe on that machine, and both programs print their result with `OutStd` instead of `?`. HarbourRust times in table 1 are 5 to 13 ms, close to the resolution of the measurement (median of 3 runs), so the larger ratios carry the most rounding error. The harness sources for table 1 are not committed. The tables do not cover DBF/RDD, dates or macro execution, where HarbourRust has known gaps, and they compare the typed native path with Harbour's dynamic VM on sources both accept. This is not a general throughput claim and says nothing about programs using unsupported features.
