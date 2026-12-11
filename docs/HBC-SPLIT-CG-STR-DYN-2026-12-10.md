# HBC-SPLIT-CG-STR-DYN-2026-12-10

Round 161 (2026-12-10): the whole top-level helper function
`cg_str_dyn` moved to new `src/cg_str_dyn_helper.rs` (86 lines:
41-line header + `use super::{...}` + blank + 1-line moved
header comment + 41-line function), the last of the three
Dyn helpers named by round 158 (cg_ntos_dyn in 159,
cg_cstr_dyn in 160). No commit, no push.

Round 160's candidate named exactly this one next:
`cg_str_dyn` (L15461-L15501 post-splice, 41 lines, measured
by brace count in round 158) <- `src/cg_str_dyn.rs:120`
(import L100). The audit (audit161.py, AUDIT161 OK)
confirms `cg_str_dyn` is separable whole, so it moved in
this round. `cg_expr` / `cg_expr_inner` still offer nothing
(re-audited: `cg_expr` keeps a mid-function `return;`);
`cg_stmts` stays BLOCKED.

## What moved

- `cg_str_dyn` L15461-L15501 (41 lines, re-measured by
  brace count in audit161.py -- the round-158 figure was
  exact) -> `pub(crate) fn cg_str_dyn` in
  `src/cg_str_dyn_helper.rs`. Signature
  `fn cg_str_dyn(args:&[Expr],env:&[CgLocal],sigs:&[Sig],
  strs:&mut Vec<String>,out:&mut String,target:Target)`:
  evaluates the Dyn operand once, evaluates width/dec FIRST
  (their effects and throws win over the kind error),
  protects an owned operand with a landing pad while they
  run, then dispatches on the runtime payload tag (tag 0/9
  int -> integer field rendering, tag 5 float -> float
  rendering; any other tag -> the catchable type error under
  TRY, BASE/1099 message and exit otherwise). The header
  comment L15460 moves WITH the function: it describes only
  this function ("Dyn is checked at runtime. Static
  nonnumeric arguments keep BASE rejection."), round-159/160
  precedent. The `if args.len()!=3{...}else{...}` branch and
  the two `if pad{...}` blocks moved verbatim, including the
  multiline `if owned{...}` one-liners and the `for` loop
  line that evaluates the extra arguments.
- Its single call site, `src/cg_str_dyn.rs:120` (the arm
  dispatcher moved in round 124), is now qualified
  `cg_str_dyn_helper::cg_str_dyn(...)`. The arm's
  `use super::{...}` (L100) is re-pointed `cg_str_dyn` ->
  `cg_str_dyn_helper`, importing the MODULE (round-160
  lesson (2): importing the function path would bind the
  function name and the module-qualified call site could
  not resolve). The arm's header prose (d)/(e) is updated
  in the same edit: (d) said the helper "stays in hbc.rs
  (L16055)" and now says it moved to its own module in
  round 161, called via the module path (the L16055 figure
  was stale anyway); (e) now imports `cg_str_dyn_helper`
  by name. Other modules' historical prose is untouched.
- `mod cg_str_dyn_helper;` added at hbc.rs L83, right after
  `mod cg_str_dyn;` (L82). hbc.rs: 28,830 -> 28,789 lines
  (-41 net: 42 lines removed -- comment + function -- 1 mod
  line added). `str_needs_f64` now at L15462 (was L15503).

## Correction to the round-160 note's prediction

Round 160's "Next candidate" said the module-name ==
function-name case applies for `cg_str_dyn` -- "import the
MODULE (line textually unchanged) and qualify the call site".
That assumed the new module could be named `cg_str_dyn`.
It cannot: a module named `cg_str_dyn` ALREADY exists
(`src/cg_str_dyn.rs`, the dispatcher moved in round 124,
mod at hbc.rs L82). The correct move is the round-159
precedent (`cg_ntos_dyn` -> `cg_ntos_dyn_helper.rs`): the
new module is `src/cg_str_dyn_helper.rs`, the arm's import
line DOES change text (`cg_str_dyn` -> `cg_str_dyn_helper`)
and the call site is qualified with the helper module path.
The audit caught this before the move (its "module name
cg_str_dyn TAKEN by dispatcher" check).

## Separability audit (audit161.py, before touching anything)

- No `return` / `break` / `continue` on code lines
  (word-boundary regex, comments stripped first,
  round-119/149 lesson) -- the function only appends to
  `out`, so no return-equivalence argument is needed; the
  call site keeps its shape, only qualified with the module
  path (round-157/158 precedent).
- Closures: exactly 2 `|` bars on code lines, both the
  single `|v|` in `STR_ORIGIN_USED.with(|v| v.set(true))`;
  it captures nothing (parameter v only, round-120 lesson),
  so it moves verbatim. Braces 13/13 on code lines, 38/38
  raw (the extra 25 are `{k}` / `{}` / `{chk}` inside
  format strings).
- Parameter use on code lines: args 9, env 3, sigs 3,
  strs 3, out 20, target 3 -- every parameter is used.
  (Hand counts said out 18; the script is authoritative:
  the `for` line carries out twice, cg_expr + push_str,
  and L15463's cg_expr carries one more.)
- Free names exactly {dyn_expr_owned, fresh_lbl, cg_expr,
  cg_dyn_stack_release, lit_origin, STR_ORIGIN_USED,
  CgLocal, Expr, Sig, Target} -- the same 10 as round 160's
  sibling helper -- so the new module needs exactly one
  `use super::{...}` statement with those 10 names (all
  defined in hbc.rs: dyn_expr_owned L16555, fresh_lbl L768,
  cg_expr, cg_dyn_stack_release L16577, lit_origin L18420,
  STR_ORIGIN_USED thread_local L228 + the types).
  `STR_ORIGIN_USED` / `lit_origin` already have another
  -module user (cg_cstr_dyn.rs, round 160), so the `super::`
  visibility is proven, not assumed. The free-name set
  needs `for` / `in` / `len` / `_` in KNOWN (the `for` loop
  and the `match args.len(){1=>0,2=>1,_=>3}` arm), or the
  audit over-counts free names -- caught by the audit's
  own exact-set check before the move.
- ONE call site in the whole src/ tree, searched by the
  FULL function name `cg_str_dyn(` (round-158 lesson (2):
  never a suffix). No other module holds a body chunk (the
  `.Lsdynfloat` render line is unique to this function).
- Labels: the EXACT templates (ten: the six `dyn` branch
  labels plus the pad / no-pad / width / end labels) are
  emitted ONLY by this function: 22 occurrences on 10
  source lines (regex `\.Lsd(yn\w*|ev|np|end|yw)\{k?\}` on
  comment-stripped lines -- labels live INSIDE string
  literals, so strings must NOT be stripped, or the check
  is vacuous as in round 159). The `.Lsd` PREFIX is shared,
  so a bare `\.Lsd...` regex is too broad: the
  macro-contract code emits `.Lsdf_*` (hbc.rs L16303-16325)
  -- excluded by the alternation (no `f` branch) and by
  the `{k}` / `{}` suffix. The dispatcher module's own
  header prose mentions the label families WITHOUT the
  suffix, so it does not match either. The labels are the
  asm marker (round-124 probes). The new module's header
  does not name the labels literally (round-149 lesson).

## Harness slips (audit / move-script miscounts, fixed before or at the move)

None this round: audit161.py passed on its first run
(AUDIT161 OK, 34 checks) and move161.py on its first run
(MOVE161 OK). Two counts the audit verified rather than
assumed: out is used 20x on code lines, not 18x (hand
count missed the `for` line's double use and L15463's
cg_expr); the label occurrences are 22, not 19 (hand count
missed that the pad / no-pad / width lines carry each
label twice -- jump target and definition on one line).
The bytecheck was run from the repo root (round-157
lesson (3) remembered, not re-learned).

## Verification (all logs in ~/workspace/hr-gate161/)

- Build OK release, full rebuild (touch + rebuild 1m25s,
  build161-before.log), 9 warnings identical to before
  (build161-before.log 1m25s; before binary sha 3c3723b7...,
  identical to round 160's after binary, confirming the tree
  is exactly the round-160 end state; after binary sha
  4a6b123c...; build161-after.log 1m23s, 9 warnings).
- cargo test 142/142 (cargotest161.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck161.log).
- Coverage: PASS in both modes, before and after
  (probe161.py, FAILURES: 0): 10 probes -- the 8 round-124
  probes (Dyn int `Str(n)` -> "        42", 6 labels; Dyn
  float -> "         1.5", 6; Dyn width `Str(n, 5)` ->
  "   42", 10 labels, pad path; Dyn owned temp
  `Str(n + 1, 5)` -> "   43", 10; Dyn dec `Str(f, 6, 2)` ->
  "  1.50", 9, pad without width label; Dyn bad tag
  `Str(s)` on a string -> "Error BASE/1099  Argument
  error: STR", rc 1, 6 labels) plus 2 NEW Dyn-via-function
  -result probes (round-160 pattern: `Str(GetN())` ->
  "        42", 6 labels; `Str(GetF())` -> "         1.5",
  6 labels), negative controls (typed int / F64: zero
  branch labels, generic / f64 arm), plus the 2 compile
  rejections (`Str(n, 1, 2, 3)` "`str` takes 1 to 3
  arguments"; `Str("hi")` "must be an integer or a float")
  and the 4 fixtures (values.prg 86 Dyn labels, 29 output
  lines; strfx.prg 28 labels, 4 stripped lines;
  strfmt.prg 0 labels, the sibling f64 arm; accumulate.prg
  0 labels, typed). Probe directories byte-identical before
  vs after (diff -r --exclude='*.bin' probe-before
  probe-after: no differences).
- Assembler gate 515/515 PASS in both modes (list161.txt =
  list160.txt 505 + 10 str probes; gate161-instrument.log:
  515 programs, 384 with .s, 0 differences;
  gate161-normal.log: 515 programs, 385 with .s,
  0 differences).
- Full manifest --instrument: 1993/1993 (header instrument
  true; results.tsv 1998 lines = 5 header + 1993 rows, all
  pass true). Full manifest normal: 1992/1993 (header
  instrument false; results.tsv 1998 lines; only FAIL
  t230_registry_guard, the instrument-only guard -- the
  known ceiling, not a regression).
- Label-collision audit (tools/audit_labels.py):
  533 templates, 1564 occurrences, 0 collisions --
  identical to round 160; the moved helper emits no new
  labels.
- Remote verified at start and end: 920a742, no changes;
  no rebase or merge.

## Accumulated patch

10 modified files + 151 new notes + 137 new modules; real
figure hbc.rs 52,081 (HEAD) -> 28,789 lines.

## Next candidate

`str_needs_f64` (L15462-L15464 post-splice, 3 lines + its
1-line header comment L15461: "The float path: a float
value, or any explicit dec argument."). Pure predicate
(`args.len()==3 || expr_ty(&args[0],env,sigs)==Ty::F64`),
no return / break / continue, no closures; free names
`expr_ty`, `Ty`, `Expr`, `CgLocal`, `Sig` (5 imports).
TWO call sites: `src/cg_str_f64.rs:111` (in `handles`,
import L101) and `src/hbc.rs:15664` (in `cg_str_builtin`,
the StrZero branch). No module named `str_needs_f64`
exists yet, so the new module CAN take the helper's own
name -- module name == function name, import the MODULE
(`use super::{str_needs_f64, ...}` in cg_str_f64.rs is
textually unchanged, now importing the module) and qualify
BOTH call sites `str_needs_f64::str_needs_f64(...)`
(round-160 lesson (2)). Note: `cg_str_builtin` itself
contains a `return;` -- that is the CALLER, not the moved
predicate; moving the predicate does not touch it. The
three Dyn helpers named by round 158 are now all moved;
the Str batch's remaining whole-function candidates after
this one are the bigger `check_str_num_args` and
`cg_str_builtin` (both need their own audit; neither is
assumed separable).
