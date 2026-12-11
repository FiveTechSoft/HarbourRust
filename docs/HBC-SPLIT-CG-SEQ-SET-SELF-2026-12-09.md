# HBC-SPLIT-CG-SEQ-SET-SELF-2026-12-09

Round 147 (2026-12-09): the four inline arms at the top of
`cg_expr_inner` moved whole to new `src/cg_seq_set_self.rs`
(279 lines) as four dispatch arms + four catch-alls, same shape
as rounds 54-146. No commit, no push.

## What moved

- `Expr::Seq(es)` L15486-L15518 (33 lines) -> `cg_seq_builtin`
- `Expr::Set(id, rhs)` L15519-L15597 (79 lines) -> `cg_set_builtin`
- `Expr::SelfObj` L15598-L15601 (4 lines) -> `cg_selfobj_builtin`
- `Expr::SelfGet(name)` L15602-L15622 (21 lines) ->
  `cg_selfget_builtin`

The four arms are contiguous and in that order; Seq is the FIRST
arm of the match (prev line `match e {`); the next arm after
SelfGet is the Call / `cg_dynchain` dispatch arm. They were NOT
collapsed into one dispatcher (rounds 144/146 precedent).

hbc.rs: 29,342 -> 29,214 lines (-128 net: 137-line span ->
8 dispatch/catch-all lines + 1 `mod` line). Post-splice,
verified by re-reading the written file (round-125 lesson):
dispatch arms L15487-L15494, prev line L15486 `match e {`,
next arm L15495 dynchain, `mod cg_seq_set_self;` at L127.

## Audit (~/workspace/hr-gate147/audit147.py, AUDIT147 OK)

- Each pattern hits exactly once in the `cg_expr_inner` span.
  Other `Expr::Seq` / `Expr::Set` / `Expr::SelfObj` /
  `Expr::SelfGet` hits in hbc.rs are in different functions.
- Braces 11/11 (Seq), 34/34 (Set), 2/2 (SelfObj), 9/9
  (SelfGet), raw counts including format `{}` pairs.
- `return`/`break`/`continue` (word-boundary regex): Seq
  0/0/0, Set return=1 (Dyn scalar branch), SelfObj 0/0/0,
  SelfGet return=2 (SETGET route, Obj branch); 0 break /
  0 continue in all four. The returns are equivalent from the
  dispatcher because the match closes as the last statement of
  `cg_expr_inner` (round-74/77/120 precedent, re-verified from
  the function tail).
- Closures (round-120 lesson): Seq none; Set `|v|` in
  `env.iter().find(|v| v.name == *id)` (free {id}, a dispatcher
  parameter); SelfObj `|x|` (free {}); SelfGet `|x|` (free {}),
  `|c|` in `CUR_METHOD_CLASS.with(|c| c.get())` (free {}) and
  `DISPATCH_SLOT.with(|c| c.set(slot as i64))` (free {slot}, a
  body local). All move verbatim. Two audit-script fixes during
  the round: the must-not-use check ignores field access
  (`.name` in `v.name` is not the `name` parameter), and the
  closure checker ignores keywords/primitive types (`as i64`).
- Parameter use (script counts): Seq es 4, env 3, sigs 3,
  strs 4, out 9, target 2 (loop var `e` is a body local, not
  whole `e`); Set id 1, rhs 4, env 4, sigs 3, strs 4, out 33,
  target 3; SelfObj env 2, out 1; SelfGet name 4, whole `e` 1
  (`expr_ty(e, ...)`), env 4, sigs 2, strs 1, out 4, target 1.
- Free names resolve via `use super::{...}` (cg_send.rs:68
  already imports most of them): Seq expr_ty, cg_f64_load,
  cg_value, cg_dyn_stack_release, dyn_expr_owned, Ty; Set
  expr_ty, cg_expr, cg_value, cg_dyn_clone_if_str,
  cg_dyn_free_old, cg_i64_tagged, i64_meta_ref, dyn_expr_owned,
  fresh_lbl, Ty; SelfObj none; SelfGet CUR_METHOD_CLASS,
  virtual_lookup, method_lookup, DISPATCH_SLOT, cg_expr_inner,
  data_lookup, cg_obj_slot_read, expr_ty, Ty.
- Exhaustivity (round-137 lesson): all four patterns are
  unguarded, but the dispatch arms carry `if
  cg_seq_set_self::handles_*()` (always true), and guards do
  not count, so EACH dispatch arm has its own catch-all
  (`Expr::Seq(_) => unreachable!(...)`, etc.). The four
  `handles_*` names are distinct in one module (handles_seq /
  handles_set / handles_selfobj / handles_selfget).
- `id: &String` (cg_inc.rs:93 precedent), `rhs: &Box<Expr>`
  (cg_lnot_dyn precedent), `name: &String`.
- Verbatim: 0 lines different in all four inverse checks
  (31 + 77 + 2 + 19 body lines), checked in move147.py BEFORE
  writing hbc.rs (round-122 lesson). Module brace balance
  61/61.

## Markers

- `.Lsetscalar` occurs 3 times in src/*.rs -- all 3 inside the
  one Set-arm format string (jbe + je + label), so one Dyn Set
  site emits 3 in the .s.
- The SelfGet flat-DATA sequence (`call hbc_float_clone` +
  `jne 83f`) is ALSO emitted by cg_send.rs:388 (Send DATA read,
  round-123 lesson), so SelfGet probes contain NO `o:data`
  Send reads.

## Coverage (~/workspace/hr-gate147/probes/, probe147.py)

13 new probes, all verified mode-stable on the before binary
(0 failures) and again on the after binary (0 failures);
cov-before/ and cov-after/ .s trees byte-identical (excluding
.exe per the round-129 lesson):

- seq_int (`? (1,2,3)` -> "3"; `? (x++, ++x, x), x` -> "3 3")
- seq_f64 (`? (1, 1.5)` -> "1.5"; `? (x++, 2.5), x` -> "2.5 2")
- seq_str (`(Upper("prefix"), s)` / `("a", s)` -> "ALIVE" x2,
  StrOwn last-Var strcpy path)
- seq_dyn (`(1, d)` -> "5"; `(d := 6, d)` -> "6")
- set_int (`(n := 5) + 1, n` -> "6 5")
- set_dyn (`(d := e), d` / `(d := e) + 1, d` -> "5 5" / "6 5";
  two Dyn-Dyn sites, `.Lsetscalar` x6)
- set_str (`(s := "bc"), s` -> "bc bc"; `(t := Upper("bc")), t`
  -> "BC BC")
- set_dyn_neg (`(d := {1,2})` -> rc=1, Limit line,
  `.Lsetscalar` x3)
- selfobj (`RETURN Self`, `o:Who() == o` -> ".T.")
- selfget_data (`RETURN ::n` -> "5", floatclone x1)
- selfget_setget (`RETURN ::v` routes to the getter -> "2",
  floatclone x1 from the ACCESS INLINE)
- selfget_obj (`::child:GetV()` Obj branch -> "42",
  floatclone x1 from Inner.GetV's `::v`)

`?` prints a leading newline, numbers right-aligned in a field
of 10, strings/logicals raw, values separated by one space, no
trailing newline (corrected from the first probe draft).

## Pre-existing findings (not regressions, not of the moved arms)

- The Set arm's RefI64 branch is unreachable from any accepted
  program in this increment: the checker rejects inline `:=`
  through a by-reference parameter (hbc.rs:5976). Tried both
  `FUNCTION F(@n)` (parser rejects the form) and `FUNCTION
  F(n)` + `F(@m)` (checker rejects the inline `:=`). The branch
  moves verbatim and may become reachable if the checker later
  allows it.
- The original tests/setget/sg_selfrw.prg does NOT compile on
  the before binary either (FD1: `+` on DATA member `v` in
  `::v := ::v + 1`), so the SelfGet SETGET probe uses the GetV
  shape (`RETURN ::v`) instead of the bump shape.

## Verification

- Build OK 1m30s rustc 1.100.1, 9 warnings
  (build147-after.log; before binary sha 3c8fd0f5...).
- cargo test 142/142 (cargotest147.log).
- hello byte-exact (50 bytes) and t1711 byte-exact in both
  modes (bytecheck147.log). First bytecheck run reported DIFF
  everywhere because the script was run from outside the repo
  root (round-145 lesson: relative `tests/...` paths fail
  silently); re-run from the repo root, all four green.
- Assembler gate 241/241 PASS in both modes (gate147.sh;
  189 from round 146 + 12 new probes + t929-t939 sequence rows
  + self-super programs + setget programs + sequence-bare +
  seq-owned/inline-dyn memory programs; 195 .s per side in
  each mode; the other 46 are the expected compile
  rejections).
- Neighbor regression: round-146 BlockLit probes, round-145
  DArrNew probes, closure1 (6/6), closure2 (6/6), blockret1
  (2/2), dyndisp (ALL GREEN) -- covcheck146.py on the after
  binary, FAILURES: 0.
- Manifest --instrument: 1993/1993 (gen/linux-full-
  instrument-r147, header instrument true; 1993 rows, all
  pass=true; 0 FAIL lines). Manifest normal: 1992/1993
  (gen/linux-full-normal-r147, header instrument false; 1993
  rows; only FAIL t230_registry_guard, the instrument-only
  guard, not a regression).
- Remote verified at start and end: 920a742, no changes; no
  rebase or merge. No commit, no push. Gate inputs and before
  binary in ~/workspace/hr-gate147/.

## Next candidate

Verified after the splice (script count over the current
`cg_expr_inner` span L15478-L15618): the match now has 130
top-level arms -- 102 one-line dispatchers + 28 unreachable,
0 inline codegen arms left. `cg_expr_inner` is fully split;
Seq/Set/SelfObj/SelfGet were its last four inline arms. The
next step of the roadmap is therefore the next function that
still holds inline codegen -- audit in round 148 (candidates:
the `cg_expr` wrapper, `cg_value`, `cg_f64_load`, or the
statement-level match; measure before choosing).
