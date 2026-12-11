# HarbourRust round 24 — eleventh split of src/hbc.rs: self_slot_store to src/self_slot.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–23 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-TOKENIZER-2026-12-08.md,
docs/HBC-SPLIT-TOK-2026-12-08.md,
docs/HBC-SPLIT-SCAN-LINE-2026-12-08.md,
docs/HBC-SPLIT-PARSE-SEND-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,266 lines before this round and still the largest
maintainability risk in the repo. Round 23 named `self_slot_store`
(~30 lines, pure `Tok`) as the next smallest parser helper.

- `src/self_slot.rs` (new, 46 lines): `self_slot_store` moved verbatim,
  comments included, as `pub(crate)`. It parses the index groups after
  `::m[` for `i] := e`, `i][j] := e` and `i,j] := e`. Free variables are
  only `Tok` (re-exported at the crate root); no `Ty`, no `Expr`, no
  compiler-global state. Callers use the qualified path
  `self_slot::...` (repo convention).
- `src/hbc.rs`: 51,266 -> 51,241 lines. One `mod self_slot;` line added;
  the function (26 lines incl. its comment) removed; the 2 call sites
  inside `parse_stmts` qualified as
  `self_slot::self_slot_store(...)`. The store itself (alias temp
  `hbc_slotalias_` + `ArrSet`/`ArrSet2`) stays in `parse_stmts`; only
  the shape check moved. Nothing else was separable here: the function
  was already self-contained, so nothing was left behind and nothing
  was forced.

## Reachability of the moved code (verified, not assumed)

No manifest program reaches the success path of `self_slot_store` in
this increment, and the gate sample was built to prove it rather than
assume it:

- `::n := { 1, 2 }` (non-empty literal), a local array, and a function
  returning an array are all named rejections (DATA holding an array /
  scalar-only INIT / static array return). Passing an array into the
  method as an argument is blocked by the dynamic-increment boundary
  screen; a `Dyn` local cannot be re-typed to an array.
- The only activation idiom is the B2 array-DATA profile from the
  CHANGELOG: `::a := {}` (empty literal) plus `AAdd`, after which
  `::a[i] := e` stores through the alias. Its only exercisers are the
  tok2 fixtures: `o6` (`::a[2] := 99`), `g1` (`::a[2][1] := 30` and
  `::a[1,2] := 20`), plus `o4` for the read path. All 8 tok2 positives
  are in the gate sample and in `tests/tok2/check.sh` (ALL GREEN).
- `fd1` `d11`/`d12`/`e01` fail earlier at the INIT scalar-only check
  and are kept in the sample as rejection anchors (stderr identity),
  not as store exercisers.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 44-program sample: the first 30
non-AFill `pos2` manifest rows, the 8 tok2 positives (`i2 c1 s1 m1 o4
o6 g1 k2`), 3 fd1 rejection anchors (`d11 d12 e01`), plus t1523, t1534
and t1711. Result: 41/41 `.s` identical; the same 3 programs fail to
compile in both trees (all deliberate compile-time rejections — DATA
INIT scalar-only), with stderr byte-identical for all 44 and rc
identical. Compiler stdout is identical modulo the snapshot directory
name embedded in hbc's own `-> out.s` line. The pre-move binary sha256
was `b53e334a…36246` (identical to round 23's post-move binary,
confirming the tree was untouched since); the post-move binary is
`fd7163a4…a9be61fa`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, 9 warnings (unchanged from
  rounds 8–23).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523 (73 bytes) / t1534 (26 bytes) byte-exact against
  their Linux expectations, all in normal and `--instrument` modes.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- `tests/tok2/check.sh`: ALL GREEN (8 positives equal to fresh oracle
  captures).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r24`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r24`), sole failure t230 (`t230_registry_guard`),
  pre-existing and expected — see the round-14 note: t230 is an
  instrument-only guard (overflows the >16384 live-allocations
  register); in normal mode there is no register and the program prints
  17000 with rc 0. Not a regression, not fixed here.

## Method (unchanged from rounds 14–23)

1. Check free variables / import paths with `grep` over the whole
   `src/` tree, not just `hbc.rs` (here: `Tok` only; both call sites
   are inside `parse_stmts`).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- `parse_param_names` (17 lines, only `check_ident`) is the next
  smallest parser helper.
- The expression parser `P` (`impl P`, ~1,100 lines) is the big parser
  step; do not force it into one round — split it by precedence level
  if attempted.
- The scan cluster (`dbf_scan_expand` + `SCAN_SEQ` / `LAST_LOCATE` /
  `SCAN_ST`) remains the other major step, still deferred.
