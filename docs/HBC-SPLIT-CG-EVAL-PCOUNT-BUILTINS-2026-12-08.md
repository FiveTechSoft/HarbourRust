# HBC split: eval / pcount / hb_pvalue arms of cg_expr_inner (round 73, 2026-12-08)

The `eval` / `pcount` / `hb_pvalue` arms of `cg_expr_inner`
were separable whole and moved to a new module
`src/cg_eval_pcount_builtins.rs` (121 lines) as dispatcher
`handles` + `cg_eval_pcount_builtin`, same shape as rounds
54-72. One arm in `cg_expr_inner` placed exactly where `eval`
was. `hbc.rs`: **32,301 -> 32,220 lines** (-81 net).

## What moved

Old `hbc.rs` lines 17617-17699 (83 lines, 3 arms, 3 names), the
contiguous run right after the round-72 bit/misc run (the
`DArrNew` / `HashLit` / `BlockLit` arms in between are other
`Expr` variants, not `Call` arms, so the three `Call` arms are
contiguous with each other):

- `eval` (25 lines): evaluates ALL arguments left to right
  (string arguments become string-table entries, extras are
  pushed then discarded above the block arity `k`), then calls
  the block pointer indirectly with the standard convention
  (`call *%r11`, closure env via `hbc_blk_` prologue).
- `pcount` (4 lines): `PCOUNT_FRAME_OFF` frame slot into
  `%rax`, tag 1 in `%edx`; asserts the frame offset is set.
- `hb_pvalue` (54 lines): `hb_PValue(n)` over the enclosing
  function's declared parameters as Dyn casillas; out-of-range
  index is NIL (tag 1). Per-parameter-type load: I64 (tagged),
  F64 (`hbc_float_new`), Bool (tag 3), RefI64 (through the
  owner's slot, meta-ref aware), Str/StrOwn and RefStrOwn
  (copied via `hbc_strcpy`, tag 4), Dyn (shared casilla with
  string-clone contract).

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- Each name occurs exactly once in `cg_expr_inner`, in its own
  guard (checked by program over the 87 top-level arms;
  `~/workspace/hr-gate73/audit73.py`), and no earlier
  dispatcher `handles` disjunction includes any of them (no
  other module mentions the three names). The `iif || eval`
  guard at line 15089 is in `cg_expr`, a different function
  (it computes an integer-format flag), not a competing arm.
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed.
- Free identifiers: `cg_dyn_clone_if_str`, `cg_expr`,
  `cg_i64_tagged`, `expr_ty`, `fresh_lbl`, `i64_meta_ref`,
  `is_builtin` (all via `super::`), plus the thread-locals
  `CUR_FN` and `PCOUNT_FRAME_OFF` and the AST/codegen types
  `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`. (`cg_func` appears
  once in the span but only inside a comment.)
- Verbatim: reconstructing the arms from the dispatcher
  reproduces the original span with **0 lines different**
  (inverse check in `~/workspace/hr-gate73/move73.py`, before
  writing anything).

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). No guard was parenthesised, so no `unused_parens` tweak
was needed (unlike round 55), and every chain line is on its
own line with its own trailing newline (round-60 lesson). The
chain and the function are both closed (round-67 lesson: brace
balance verified on code lines only, comments and string
literals excluded, before compiling -- round-68 lesson).
Harness slip, none touching the tree: the first run of the move
script failed its own prev-line assert (line 17616 is the `}`
closing the `BlockLit` arm, not the dispatcher); the assert was
fixed to check that close plus the real dispatcher line, and the
move then passed on the first try.

## Assembler-identity gate: PASS, 222/222

Sample (`~/workspace/hr-gate73/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 189 `tests/` `.prg` mentioning any of the 3
names as a word (case-insensitive) + t1523/t1534/t1711. `.s` byte
for byte, rc and stderr identical; `*.stdout` excluded (round-34
lesson); a `.s` absent on both sides counts as identical (round-56
lesson). **222 programs, 142 with `.s`, 0 differences**, in
`--instrument` mode. Before binary `77994c69...` (post-round-72,
same sha as the round-72 after binary, confirming the tree
intact), saved as `~/workspace/hr-gate73/hbc-before`; after binary
`fc42855e...`. Arms exercised in the emitted code: eval's
indirect `call *%r11` in 69 `.s` (132 occurrences), hb_pvalue's
`.Lpv` labels in 15 `.s`, pcount in 18 of the 29 mentioning
programs that produced `.s` (the rest are rejection cases,
compared via rc/stderr).

## Verification (rustc 1.100.1)

- Build OK in 1m32s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, "1.75 0.25 1.5"), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); t1523/t1534
  compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r73/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r73/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 63 new notes +
48 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,220). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote is `fd228c1` ("Add runtime support files and d04
delete-with-index test"). It touches nothing in our patch. No
rebase done; the next push must rebase onto `fd228c1`, not
`69fc839`.

## Next candidates

The arm right after this run is `INTERNAL_CELL_INC` (the
cell-increment arm, a large arm with an early `return;` in its
shared-local branch and a fall-through path otherwise). The
round-54-72 return rule is satisfiable here in principle -- the
match IS the last statement of `cg_expr_inner` (its tail closes
the match and then the function, nothing follows), so a `return;`
in a dispatcher would be equivalent -- but the arm's size and
two-path structure still need their own separability study, no
forcing. After it come the generic `Call` arm and the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236, generic
`Call` 385, `Bin` 263), each with its own study, no forcing.
