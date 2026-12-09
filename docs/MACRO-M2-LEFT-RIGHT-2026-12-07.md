# M2 Left/Right Builtin Increment (2026-12-07)

## Scope

Adds `Left()` and `Right()` builtins to the M2 macro dispatcher as IDs 7 and 8, extending the builtin catalog from 6 to 8 functions.

## Implementation

### Runtime C (`runtime/hrmacro.c`)

- **builtin_id()**: Extended names array to include "LEFT" and "RIGHT", loop bound increased from 6 to 8.
- **call_error()**: Added error messages for IDs 7 and 8:
  - `BASE/1108  Argument error: LEFT`
  - `BASE/1109  Argument error: RIGHT`
- **evaluate_call()**: Added validation clause for IDs 7 and 8:
  - Arity must be exactly 2
  - argv[0] must be string (tag 4)
  - argv[1] must be numeric (tag 0 or 5)

### Assembly Shims (`src/macro_call_shims.s`)

- **Dispatch**: Added `cmp $7,%edi / je .Lhrm_call_left` and `cmp $8,%edi / je .Lhrm_call_right`.
- **Handlers**: 
  - `.Lhrm_call_left`: Loads string pointer from argv[0], extracts length, loads count from argv[1] (converting float to int if needed), calls `hbc_left`.
  - `.Lhrm_call_right`: Same pattern, calls `hbc_right`.

### Production Helpers (`src/hbc.rs`)

Both `hbc_left` and `hbc_right` already exist as embedded assembly helpers:
- **Signature**: `rdi/rsi = borrowed string (pointer, length), rdx = count -> OWNED copy`
- **Behavior**: 
  - `hbc_left`: Returns owned copy of the leftmost rdx bytes (clamped; rdx <= 0 yields empty copy).
  - `hbc_right`: Returns owned copy of the rightmost rdx bytes (clamped; rdx <= 0 yields empty copy).
- Both tail into `hbc_strcpy` for the actual copy.

## Semantics

Oracle-measured behavior (Harbour 3.2):
- `Left(cString, nLength)`: Returns the leftmost nLength bytes of cString.
- `Right(cString, nLength)`: Returns the rightmost nLength bytes of cString.
- Edge cases:
  - `nLength <= 0`: Returns empty string.
  - `nLength > len(cString)`: Returns full string.
  - Float argument: Truncates toward zero (e.g., `Left("ABC", 2.7)` = `Left("ABC", 2)` = "AB").

## Testing

Test programs in `tests/macro/m2/leftright/`:
- **a01_values.prg**: Exercises Left/Right with various counts including edge cases (0, negative, >len, float).
- **a02_error_cases.prg**: Tests wrong arity (1 arg, 3 args) and wrong types (numeric first arg).
- **checkleftright.py**: Differential gate comparing hbc output against official Harbour 3.2 (mingw64, native Windows).

## Unconfirmed Error Codes

The error codes `BASE/1108` and `BASE/1109` are placeholders based on the pattern of existing builtins (UPPER=1102, LOWER=1103, CHR=1104, SPACE=1105, ASC=1107). These need confirmation against a real Harbour oracle.

## Next Steps

1. Confirm error codes BASE/1108 and BASE/1109 against Harbour oracle.
2. Run differential tests once hbc.exe is rebuilt with the new changes.
3. Regenerate `generated/hrmacro.s` with the MinGW GCC 10 recipe.
4. Extend to additional builtins (SubStr, Str, Val, etc.) as part of the M2 catalog expansion.

## Files Modified

- `runtime/hrmacro.c`: builtin_id(), call_error(), evaluate_call()
- `src/macro_call_shims.s`: dispatch and handlers for IDs 7/8
- `tests/macro/m2/leftright/a01_values.prg`: new
- `tests/macro/m2/leftright/a02_error_cases.prg`: new
- `tests/macro/m2/leftright/checkleftright.py`: new

## Commit

`M2-LEFTRIGHT-1: add Left/Right builtins (IDs 7,8) to M2 dispatcher`

## Addendum 2026-12-09: blob regeneration, shim fix and native verification

The "Next Steps" above were never executed until now, and two of them
revealed real gaps:

1. **The embedded blob was stale.** `generated/hrmacro.s` still recorded
   source sha `b8bf9643...` (the Chr/Asc state); this increment, M2 Space
   (`f735178b`) and M3 field-first (`fb57f37a`) changed `runtime/hrmacro.c`
   without regenerating it. Regenerated 2026-12-09 with
   `tests/generate_macro_asm.py` and the bundled MinGW-W64 16.2.0 (the same
   compiler as the recipe); new source sha `e5673233...`.
2. **The shim handlers were broken.** With the names finally reaching the
   dispatcher, `a01_values.prg` returned empty strings for integer counts and
   segfaulted (0xC0000005) on the float count: `.Lhrm_call_left`/`.Lhrm_call_right`
   loaded `16(%rdx)` (argv[1] tag) instead of `24(%rdx)` (argv[1] payload),
   unlike the correct Round handler. Both fixed.
3. **Native Windows PE verification (release build, opt-level=1):** a01 prints
   all 15 documented values; a02 ends on stderr with `Error BASE/1108  Argument
   error: LEFT`, rc=1; Space byte-exact (0/3/-1/2.9 -> 0/3/0/2); Chr/Asc
   fixtures still pass; `values.prg` runs with `hb_memcheck()` = 0.

Still open: BASE/1108/BASE/1109 are unconfirmed against a real Harbour oracle
and `checkleftright.py` was not run (no Harbour 3.2 install on this host; the
recorded gate environment is in REPRODUCE.md). The debug-profile compiler
build overflows its stack on `values.prg`; use the recorded release recipe.