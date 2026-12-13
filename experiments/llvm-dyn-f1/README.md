# Dyn F1: private candidate for review

Independent MIT work on FiveTechSoft/HarbourRust at `8d9efdd9906491a28c5ca1c2fa568e3051c9997d`. Inputs for compatibility were the pinned Linux x86-64 GTSTD executable's black-box outputs only, including independently authored probes. No oracle source or previous Dyn F1 implementation was used.

Add `--experimental-llvm-dyn-f1` to `--experimental-llvm` or `--experimental-llvm-no-trace` on Linux x86-64. One explicit parameterless `Main`, initialized numeric locals, assignment, local copy, `+`/`-`, single-item `?` and bare `RETURN`. No language-level branches, loops, calls, references, arrays, general Dyn ABI, decimal literals or other operators. Compile-time folding is still the shared parser's existing folding. F1 transports finite dec-0 results of integer constant `+`/`-` overflow and the source spelling `-9223372036854775808` as binary64. Positive `9223372036854775808` and larger source magnitudes are outside this slice. The new runtime cell is used only by F1; it has an i64 payload (integer or double bits), a width, and a tag. A local copy transfers all three fields. Promotion uses checked i64 operations, then independent binary64 conversion of the operands. No libc is linked into the output.

## Private reproduction

Unpack the companion evidence archive and preserve the directory layout under `captures/`. The capture paths below correspond to its subdirectories. Use a Linux x86-64 host with Rust 1.100.1 (LLVM 23.1.5), GNU as/ld/readelf/nm 2.38, and Python 3.10 or equivalent. Apply the patch only to the SHA above. From the patched tree:

```sh
rustc --edition=2021 -C opt-level=1 /path/to/clean-base/src/hbc.rs -o /tmp/hbc-base
rustc --edition=2021 -C opt-level=1 src/hbc.rs -o /tmp/hbc-f1
export HARBOUR_LLVM_LIB=/absolute/path/to/libLLVM.so.23.1-rust-1.100.1-stable
python3 experiments/llvm-dyn-f1/check.py \
  --base /tmp/hbc-base --candidate /tmp/hbc-f1 \
  --blackbox captures/original \
  --copy-capture captures/width-and-copy \
  --extended-capture captures/extended \
  --rounding-capture captures/rounding-discriminate \
  --value-capture captures/cancellation-value \
  --cancel-min-capture captures/cancellation-minimum \
  --cancel-matrix-capture captures/cancellation-matrix \
  --frontend-capture captures/frontend \
  --literal-kind-capture captures/literal-kind
```

The script verifies source and capture hashes, compares stdout, status and stderr where the oracle captured it, and verifies IR before and after optimization using the unchanged AOT driver. It runs the checks with and without trace. It also compares native assembly, native ELF, scalar IR and sidecar, and runtime result against the exact base for nine control programs, including a diagnostic case and the two frontend minima, then exercises unsupported syntax and flag combinations. Any failure in the oracle sets leaves the gate red.

## Result and limit

- Each signed-overflow/width minimum and all 392 matrix rows match byte for byte in both trace modes.
- All 64 width-and-copy outputs match byte for byte in both trace modes, including reads after copying and overwriting the original slot, literal vs calculated width, promoted values, and star-filled output. No stderr and exit 0 in those tests.
- The 280-output extended probe discovered 24 differences in the first candidate. The revised candidate matches all 280 in both modes. It also matches all 28 outputs of the independent rounding-boundary probe. On those 28 rows exact-decimal rounding accounts for 16 rows; a proposed decimal magnitude threshold accounts for 20. The observed binary64-quotient rule accounts for all 28, including outcomes on both sides of a binary64 spacing transition in two decimal scales. No value-specific exceptions. The rendering remains an empirical model for the measured subset.
- With chained cancellation, the v2 exact-integer printing shortcut diverged on 10/3060 rows, all at sixteen decimal positions after promotion. The control adds the exact opposite to an apparently odd result and prints zero; a promoted zero plus or minus the same magnitude reproduces that decimal image. V3 applies the existing last-position rendering rule to the units digit for sixteen-digit promoted values without changing arithmetic or treating the displayed number as the stored value. The 12 controls, the one-line minimum and all 3060 matrix lines match in both modes. The matrix compares stdout and exit status only because its oracle stderr was not captured.
- The two frontend minima match separately and the six-row literal-kind control matches, including arithmetic after copying the literal and a chained constant fold. No shared-parser changes. The bounded regression gate passes all 27 base-vs-candidate mode combinations and all 34 rejections. There is no claim about fib, other targets, the full manifest, or unsupported/untested number and syntax combinations.

Keep this candidate private for review. Do not merge, publish or proceed to fib on the basis of this gate alone. Keep the extended, rounding-boundary and cancellation captures in the regression gate: the original matrix alone did not expose the original rounding gap.
