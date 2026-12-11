# HBC-SPLIT-DYN-LIVE-2026-12-10

Round 172 (local, not pushed, 2026-12-10): the twins
`dyn_live_ck` (L15719-L15721) and `dyn_live_cg` (L15722-L15724),
3 lines each, moved whole, each to its own new module:
`src/dyn_live_ck.rs` (68 lines, measured) and
`src/dyn_live_cg.rs` (57 lines, measured). Both are the same
single-`matches!` predicate over different env types: true when
the send's receiver is a variable whose INNERMOST binding is a
Dyn slot
(`matches!(e, Expr::Send(o, _, _) if matches!(o.as_ref(),
Expr::Var(p) if env.iter().rev().find(|v| v.name == *p)
.is_some_and(|v| v.ty == Ty::Dyn)))`); the bodies are
byte-identical. The 3-line DYNSEND2b comment L15716-L15718
moves WITH `dyn_live_ck`: it sits directly above it with no
blank between and documents the SHARED predicate (round-170
note: it "documents dyn_live_ck/cg", i.e. the shared semantics,
not one twin alone); `dyn_live_cg` has NO comment of its own
(its fn line follows `dyn_live_ck`'s close directly), so its
module states the shared semantics in one line and points at
`src/dyn_live_ck.rs` instead of duplicating the comment. The
splice removes comment + both fns + trailing blank
L15716-L15725 (10 lines), so exactly one blank (L15715)
remains between `object_dyn_slots`' close (L15714) and the
Layout-pass comment (round-169 splice shape: comment + fn +
trailing blank, here with two fns). Two `mod` lines are added
after `mod collect_byref_variants;` (L151): `mod dyn_live_ck;`
(L152) and `mod dyn_live_cg;` (L153). hbc.rs 28,190 -> 28,182
lines.

Audit (`~/workspace/hr-gate172/audit172.py`, AUDIT172 OK, 87
checks): braces 1/1 per 3-line fn (strings and comments
stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); TWO closures per fn, both moving verbatim with the
body (round-120): `find(|v| v.name == *p)` captures `p`,
bound by the `Expr::Var(p)` pattern in this same body, and
`is_some_and(|v| v.ty == Ty::Dyn)` captures nothing -- no
closure captures anything outside the moved fn. LESSON
(172): the first audit pass claimed 0 `|` bars and failed 8
of its own checks -- the body has FOUR bars (two `|v|`
closures), and the param counts (`e` 1 / `env` 1) hold only
on the BODY line, since the signature line holds the second
occurrence of each; both counts were corrected to body-only
and the audit re-run green before the move. Free names
exactly {`Expr`, `Ty`, `Local`} for ck and {`Expr`, `Ty`,
`CgLocal`} for cg (the `Expr::`/`Ty::*` variants, the `_`
wildcard pattern, the fn's own name, the pattern bindings,
the method names after `.`, the `matches!` macro and the
field accesses `.name`/`.ty` are not free names, rounds
159/162/163/164 lessons), so each module needs exactly one
`use super` statement (`use super::{Expr, Local, Ty};` /
`use super::{CgLocal, Expr, Ty};`); `Local` (hbc.rs:4391)
and `CgLocal` (hbc.rs:14909) both have `name: String` /
`ty: Ty` fields; 0 labels, 0 `fresh_lbl`, never taken as a
value (every occurrence is followed by `(`). Call-site map
by full name over all of `src/` (comments+strings stripped,
definition excluded): `dyn_live_ck` TWO bare calls, both in
hbc.rs itself -- L6600 (`type_expr` Call-arg arm: a Dyn send
is an admissible argument to a one-arg builtin such as
ValType) and L9924 (checker Send arm:
`method_results::check`) -- qualified to
`dyn_live_ck::dyn_live_ck(...)`; `dyn_live_cg` THREE bare
calls, all in already-moved modules via
`use super::{..., dyn_live_cg, ...}` -- cg_valtype.rs:156
(ValType arm), cg_send.rs:329 (cg_send dispatcher),
expr_ty.rs:183 (expr_ty Send arm) -- qualified to
`dyn_live_cg::dyn_live_cg(...)`, while the three `use super`
lines stay textually identical (round-160 lesson (2): the
imported name now denotes the MODULE, and only the call site
qualifies). No `_helper` suffix (no same-named fn/module
anywhere). `mod dyn_live_ck;` / `mod dyn_live_cg;` at hbc.rs
L152/L153, right after `mod collect_byref_variants;`.

Prose update (round-165 lesson (2)): `concat_assigned_in.rs:7`
pointed at the moving comment with a line range that was
already stale ("L15714-L15716"; the comment is L15716-L15718
today). The move updates it to name `src/dyn_live_ck.rs`
with NO line number; the rest of that header is the dated
round-170 record of its own splice and is left untouched.
`collect_byref_variants.rs:7-11` is likewise a dated
round-171 historical record of that splice (its "(L15724)"
blank pointer goes stale in this round too) and is left
untouched, like every other round note -- this note records
the new geometry instead. Comment-only mentions left in
place: cg_valtype.rs:30, cg_send.rs:34/56,
concat_assigned_in.rs:10, collect_byref_variants.rs:10.

Move (`~/workspace/hr-gate172/move172.py`, MOVE172 OK, 60
checks): every slice verified verbatim BEFORE any file was
written (round-122 lesson); call-site substitution is
code-only with a string-skipping scanner (round-168 lesson
(1) -- needed on cg_valtype.rs:156, whose line also holds
the `"&"` string literal); post-checks confirm the splice
region (`}` / blank / Layout-pass comment), the mod lines,
zero bare calls anywhere in `src/`, the qualified call sites,
the unchanged `use super` import lines, the updated
concat_assigned_in.rs:7, and both new files byte-identical
to the verified text.

Coverage (`~/workspace/hr-gate172/probe172.py`, PROBE172 OK
on the before binary and on the after binary, 0 failures;
43 probes x 2 modes: the 3 new probes plus the round-171
probes and the round-170/169 controls, copied verbatim).
New probes in `~/workspace/hr-gate172/probes/`, markers
counted INSIDE one function segment of the `.s` (the
dynamic-emit markers also occur elsewhere in the file, so
whole-file counts would not discriminate):
- p172-dynlive (run): TRUE path, both twins. Two UNRELATED
  classes A/B both define Ping, so `receiver_pin_class`
  ("ping") is ambiguous (Err) and `method_results::init`
  registers (callit, o); the Dyn param o passes `dyn_live_ck`
  (checker L9924) and `dyn_live_cg` (cg_send L329). Dynamic
  emit in the `hbc_fn_callit` segment: 1 `jne hbc_type_error`,
  2 `lea hrobj_desc_N(%rip), %rcx` (one per class choice --
  `%rcx`, not the `%rdi` of object construction), 1 `call
  hbc_type_error`; stdout `"\n         7\nNIL\n         9\nNIL"`
  (7 for A, 9 for B; `? callit(...)` prints NIL after each).
  Same markers in normal and instrument mode.
- p172-dynlive-valtype (run): TRUE path via the other
  checker arm: `? ValType(o:Ping())` inside callit exercises
  `dyn_live_ck` at hbc.rs L6600 and `dyn_live_cg` in
  cg_valtype.rs:156; same 1/2/1 segment markers; stdout
  `"\nN\nNIL\nN\nNIL"` (ValType of the I64 result is "N").
- p172-static (run): FALSE path (control). Same classes and
  method, but the receiver is a static Obj local (`LOCAL o :=
  A()`), so `method_results::send` is false and the send
  takes the static vtable path: 0 dynamic markers in the
  `hbc_fn_main` segment; stdout `"\n         7\n         9"`.
- Shadow: NO admissible probe (documented, precedent
  169/151). A same-named inner binding would make `dyn_live`
  false while `method_results::send` stays true, but the
  checker rejects both ways to spell it: `LOCAL o := 5`
  inside the IF block is a "duplicate local `o`" error, and
  `FOR o := 1 TO 2` is a "`for` loop variable `o` reuses a
  non-integer or read-only slot" error. The DYNSEND2b
  innermost-wins clause is covered by the static control
  instead (innermost binding Obj, not Dyn).

Verification (all logs in `~/workspace/hr-gate172/`):
`cargo build --release` OK (9 warnings, as before);
`cargo test --release` 142/142; hello (50 bytes) and
`t1711_dyn_cstr_collision_pos` byte-exact vs expectation in
both modes (`bytecheck172.sh`, `bytecheck172.log`). LESSON
(172): the first bytecheck run failed all four checks -- it
ran with cwd=`hr-gate172` (the script uses relative
`tests/...` paths, so it must run from the repo root,
round-170 lesson (2)) AND the blind `sed 171->172` copy had
renamed the fixture to the nonexistent `t1721_...`; both
fixed by hand (script corrected to `t1711`, run from the
repo root) and re-run green. Assembler-identity gate
(`gate172.sh`, list of 586 programs = the round-171 list
plus the 3 new probe programs): 0 differences in instrument
mode (453 with `.s`) and in normal mode (454 with `.s`).
Full manifest, runner rebuilt in the persistent workspace
(`run-manifest172`, round-162 lesson): instrument 1993/1993
before and after (`gen/linux-full-instrument-r172-before` /
`-after`, header `instrument\ttrue`, `results.tsv` 1998
lines = 5 header + 1993 rows); normal 1992/1993 before and
after, the only failing row being t230 (`tests/
t230_registry_guard.prg`, the instrument-only guard -- the
known normal-mode ceiling, not a regression)
(`gen/linux-full-normal-r172-before` / `-after`, header
`instrument\tfalse`); before/after `results.tsv` diffs are
empty in both modes (`manifest-diff-instrument172.log`,
`manifest-diff-normal172.log`). Label-collision audit
(`tools/audit_labels.py`, `audit-labels172-after.log`): 533
templates, 1564 occurrences, 0 collisions -- identical to
rounds 160-171; the moved fns emit no labels.

Accumulated unpushed patch: 13 modified files + 162 new
notes + 149 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,182 lines. Remote main is still b229508
(verified at the end of round 171, no rebase in this round);
the next push must rebase over b229508. Round 173 started
(next candidate by position, post-splice: `cg_dyn_free_old`
(L15727-L15742, 16 lines, emits `.Ld8a`/`.Ld8z` via
`fresh_lbl()`); `cg_expr`/`cg_stmts` remain the known
blocked cases; follow-up fix (not a move): the missing
Stmt::Try arm in the three byref walks --
collect_byref_variants, scan_byref_stmts,
byref_names_in -- plus the missing IdxCompound arm in
scan_byref_expr).
