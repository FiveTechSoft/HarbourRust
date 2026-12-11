# HBC-SPLIT-HASH-CELL-BORROW-2026-12-10

Round 188 (local, not pushed, 2026-12-10): the whole top-level
function `hash_cell_borrow` moved to new
`src/hash_cell_borrow.rs` (78 lines: 73-line header + 5-line
code -- one `use super` line and the 3-line fn). The fn
(L15738-L15740, 3 lines by brace count) is the tiny predicate
directly above the round-187 splice point: it is true only
for `Expr::Index` into a Hash-typed local (latest env entry
wins, `.rev()`). It has NO own comment above it (the 4-line
"Layout pass" comment L15733-L15736 stays in hbc.rs; it
documents the layout pass); the blank above the fn (L15737)
is KEPT and the trailing blank L15741 is SPLICED with the fn
(4 lines total), so exactly one blank remains between the
Layout comment and the comment "// Module STATIC array
cells..." (L15742, fn `const_array_init` L15743).
`mod hash_cell_borrow;` at hbc.rs L164, right after
`mod cg_concat_snapshot_ex;`. hbc.rs: 27,855 -> 27,852 lines
(-3 net: 4 removed, 1 mod line added).

Audit (`~/workspace/hr-gate188/audit188.py`, AUDIT188 OK, 41
checks, first pass): braces 1/1 raw, 1/1 code; ZERO
`return` / ZERO `break` / ZERO `continue` (word-boundary
regex, lesson 119), so no return-equivalence argument is
needed at all (round-164/167 shape); no `match` / no `=>`
in the span (`matches!` is a macro, excluded by the
word-boundary regex); ONE closure `|x| ...` capturing only
`v`, a match-bound identifier (lesson 120/178 shape:
arm-bound captures move verbatim); ZERO nested fn items;
free names exactly {`Expr`, `CgLocal`, `Ty`}, so the module
needs exactly one `use super` statement. Labels: ZERO (the
fn emits nothing). The fn gains pub(crate): it is called
from exactly 1 site -- hbc.rs:16750, inside the
`dyn_cell_borrow` closure in `cg_print_items` (the `?`
snapshot path). The module is named the same as the fn, so
the site qualifies to the module path (round-160 lesson
(2)): `hash_cell_borrow::hash_cell_borrow(e,env)`; hbc.rs
imports nothing new -- the name now denotes the MODULE
(same shape as `dyn_expr_owned::dyn_expr_owned` and
`expr_ty::expr_ty` inside hbc.rs itself). FOUR live line
pointers were rewritten WITHOUT a line number (round-165
lesson (2), round-181 precedent): cg_concat_snapshot.rs:10
("(closes L15733)"), cg_concat_snapshot_ex.rs:11 ("(closes
L15739)"), cg_dyn_clone_if_str.rs:9 ("(closes L15732)"),
cg_dyn_stack_release.rs:15-16 ("starts directly at
L15752"). The other mentions of the name in module headers
(cg_concat_snapshot_ex.rs:6, cg_dyn_stack_release.rs:17)
and in docs/ are round-179/180/181/187 historical geometry
prose, not live pointers, and stay untouched (round-182
precedent).

FINDING (pre-existing, not fixed here): `hash_cell_borrow`
is currently UNOBSERVABLE in its two consumers, verified
in the audit (checks `owned-no-index-arm`,
`owned-fallthrough-false`, `exprty-hash-dyn`). Its only
consumer is the `dyn_cell_borrow` closure, used at the `?`
snapshot guard (hbc.rs:16866: `expr_ty == Ty::Dyn &&
!(dyn_expr_owned(e) && !dyn_cell_borrow(e, env))`) and at
the release guard (hbc.rs:17158: `dyn_expr_owned(e) &&
!cell_borrow`). But `dyn_expr_owned` has NO `Expr::Index`
arm (it falls through to `_ => false`), and
`hash_cell_borrow` is true ONLY for `Expr::Index` into a
Hash -- so both guards are already decided by
`owned=false` for every input where the fn could return
true, and `expr_ty(Index into Hash)` is `Ty::Dyn` in all
cases. The snapshot/clone-free path for a hash cell is
therefore taken regardless of the fn's value. The move is
still verbatim and safe (a pure 3-line predicate); the gate
+ manifest verify byte-identity, and the new probes pin the
snapshot behaviour of the path itself. The dead-guard
cleanup (make the guards actually consult the borrow, or
delete the closure's first disjunct) is a separate change,
not this round.

Coverage (probes in `~/workspace/hr-gate188/probes/`,
verified on the before binary, PROBE188 OK on both
binaries, 151 probes x 2 modes -- 4 new + 147 round-187
controls, 302 probe runs per binary):
- p188-hashsnap: `? h["k"], Zap(h)` with `h["k"]` first
  "old-value", `Zap` storing "bad-value" (float_clone 1,
  Lprclone def 1, seq_push/pop 1; stdout 'old-value after'
  -- the snapshot clone preserves the pre-mutation value
  even though `Zap` runs before printing).
- p188-hashint: same shape with 42/99 (float_clone 1,
  Lprclone def 1, seq_push/pop 1; stdout '42' and '7' in
  10-column fields -- the int survives the mutation too).
- p188-hashsingle: single-item `? h["k"]` (float_clone 1,
  Lprclone def 1, seq_push/pop 0; stdout 'solo').
- p188-darrdyn: sibling-disjunct control `? a[1], Zap(a,
  "bad-value")` over a DArrDyn literal (float_clone 3,
  Lprclone def 1, seq_push/pop 1; stdout 'old-value
  after').

Probe-design findings, measured on the before binary:
(1) A one-param mutator with a NUMERIC key rejects at
compile time: `h[10] := "bad-value"` inside the helper pins
the parameter DArrS (string value, pin_params `ArrSet`
rule) and `h[10] := 99` pins it DArr -- both reject the
hash argument ("argument 1 of `zap` must be an array of
strings / a dynamic array, got a hash"). A STRING key pins
Hash instead (`p["key"] := v` rule, oracle hk11), which is
why all hash fixtures use `h["k"]`. (2) The DArrDyn
control needs the new value as a SECOND parameter
(`Zap(a, v)`, `a[1] := v`): `str_evidence` of a bare
parameter is false, so no DArrS pin fires. (3) A codeblock
mutator `Eval({|| a[1] := "bad-value" })` is a parse reject
("expected `,` or `}` in the codeblock body, got
Some(Assign)" -- codeblock bodies take no assignment).
(4) No probe can discriminate the fn's own return value:
both consumers short-circuit on `dyn_expr_owned(Index) =
false` (see FINDING above) -- the probes pin the snapshot
behaviour of the path, and the gate + manifest carry the
byte-identity proof. (5) `Change` as a helper name is
unusable for the same pin reason as `Zap` with a numeric
key, not because it collides with a builtin -- the first
`Change(h)` failure was the DArrS pin, identical to the
`Zap` failure before the string-key fix.

Verification (logs in `~/workspace/hr-gate188/`):
- Build OK after the move (1m 25s, 9 warnings -- same count
  as before); `cargo test --release` 142/142; `git diff
  --check` clean (`build188-after.log`,
  `cargotest188-after.log`).
- PROBE188 OK on the before binary and on the after binary
  (151 probes x 2 modes; `probe188-before.log`,
  `probe188-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck188.log`, run from the repo root, lesson 185).
- Assembler-identity gate over 720 programs (same list as
  round 187): 0 differences in both modes -- instrument 551
  with `.s`, normal 553 with `.s`
  (`gate188-instrument-after.log`,
  `gate188-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 187). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-187 `results.tsv` modulo the 5-line header
  (`manifest188-instrument-after.log`,
  `manifest188-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 187
  (`audit-labels188-after.log`).
- Accumulated patch (local, not pushed): 14 files modified
  + 178 untracked docs files (173 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 165
  new modules; hbc.rs 52,081 (HEAD) -> 27,852 lines. Remote
  HEAD unchanged since round 187: still 63200f0
  ("TYPES-10: native INDEX ON..."), verified this round via
  ls-remote; next push must rebase over 63200f0.

Next candidate (round 189): `const_array_init`
(L15740-L15747 post-move, 8 lines) -- the recursive whole
fn directly below the splice point (`match` on Int / Str /
Log / Nil / ArrLit, self-call in the ArrLit arm). It has 5
external call sites: hbc.rs:1160, 3314 (the same long
`matches!` guard on a static-decl value) and 13418
(`const_lit`), shared_local.rs:155 (inside `leaf`), and
static_decl.rs:84 (via `use super::{const_array_init,
...}` at :43, which stays textually unchanged and will
bind the module; the bare calls must qualify to the module
path, round-160 lesson (2) -- shared_local.rs uses
`use super::*;`, same treatment). The self-call inside the
moved body resolves to the fn itself within its own
module. Live pointer to check in round 189:
static_decl.rs:25 ("`parse_stmts` and `const_array_init`
resolve via `super::`"). The follow-up fix (not a move)
from round 171 is still open: the three byref walks lack a
Stmt::Try arm and `scan_byref_expr` lacks IdxCompound; and
the round-188 finding above (dead `hash_cell_borrow`
guards) is a separate cleanup, not a move.
