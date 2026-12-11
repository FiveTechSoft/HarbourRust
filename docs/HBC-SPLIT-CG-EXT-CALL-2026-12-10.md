# HBC-SPLIT-CG-EXT-CALL-2026-12-10

Round 174 (local, not pushed, 2026-12-10): `cg_ext_call`
(L15733-L15805), 73 lines, moved whole to its own new module
`src/cg_ext_call.rs` (142 lines, measured). The fn is the
Extend-System C boundary: it returns false unless the id is an
EXTERNAL name with no signature entry, then marshals each
argument to a 16-byte Dyn casilla pushed left to right (I64
{0, v}, Bool {3, b}, Str as an OWNED clone via hbc_strcpy freed
right after the call, Dyn passthrough with a borrowed casilla
for a Dyn-held array, F64 via hbc_float_new, Block as a tag-7
code pointer, ByRef as the address of the Dyn casilla with
marker tag 10), pushes a final 16-byte argc slot for hb_pcount,
calls the thunk hbc_fn_<name>, and releases the owned string
clones (hbc_freestr) and Dyn-owned temps (cg_dyn_stack_release)
before restoring the stack; it returns true. The 9-line
"Extend-System C boundary" comment L15724-L15732 moves WITH the
fn: it sits directly above it with no blank between and
documents exactly this fn's contract (marshal to 16-byte Dyn
casillas, owned string clones, final argc slot, H2.0 thunk
decision). The 4-line "Layout pass" comment L15719-L15722 stays
in hbc.rs: it documents the layout pass above
(`object_dyn_slots` closes L15717; "the codegen walk below
rebuilds the exact same env, so offsets match"), not this fn.
The splice removes comment + fn + trailing blank L15724-L15806
(83 lines) and KEEPS the blank L15723, so exactly one blank
remains between the Layout comment and the obj_fresh comment
(this round's splice shape: unlike round 173, where the moved
comment sat directly under the Layout comment, here a blank
separates them, so the TRAILING blank is the one deleted --
otherwise the two blanks would double up). One `mod` line is
added after `mod cg_dyn_free_old;` (L154): `mod cg_ext_call;`
(L155). hbc.rs 28,162 -> 28,080 lines.

Audit (`~/workspace/hr-gate174/audit174.py`, AUDIT174 OK, 65
checks, first pass): braces 14/14 on the 73-line fn (strings
and comments stripped); ONE return -- the internal `return
false` on the guard line L15734 (round-163 shape: the fn
returns from itself, not from a dispatcher; the tail is the
plain expression `true`); ONE `continue`, inside the fn's own
`for` loop (ByRef arm), moving verbatim with the loop
(round-120); ZERO `break`. THREE closures, moving verbatim
with the body (round-120): `|v|` (sigs guard) and `|c|`
(EXTERNS guard) capture only param `id`, `|x|` (ByRef env
lookup) captures only local `vn`. Bars on the code-stripped
span: 9 = 6 closure bars + 1 or-pattern bar (`Ty::Str |
Ty::StrOwn`) + 2 from `||` on the guard line (round-172
lesson (1): count bars by script, not by hand). Free names
exactly {CgLocal, EXTERNS, Expr, Sig, Target, Ty,
cg_dyn_stack_release, cg_f64_load, cg_value, dyn_expr_owned,
expr_ty} (the `format!` macro, the method names after `.`, the
params/locals/closure params, the `String`/`Vec` std types in
the signature and the fn's own name are not free names, rounds
159/162/163/164 lessons; `_` is a wildcard pattern, round-164;
`expr_ty`/`cg_value` are path ROOTS -- `expr_ty::expr_ty` /
`cg_value::cg_value` -- so the audit uses a per-occurrence
rule: an identifier is free unless THIS occurrence is preceded
by `.`/`::` or followed by `!`. The global `::name` rule of
audit173 would have hidden both module imports). So the module
needs exactly one `use super` statement
(`use super::{cg_dyn_stack_release, cg_f64_load, cg_value,
dyn_expr_owned, expr_ty, EXTERNS, CgLocal, Expr, Sig, Target,
Ty};`, lowercase fns/modules first, then the thread_local,
then the CamelCase types -- the order of
cg_generic_call_builtins.rs:67). EXTERNS is the thread_local at
hbc.rs:4173; cg_f64_load is the top-level fn at hbc.rs:590;
dyn_expr_owned at hbc.rs:15860; cg_dyn_stack_release at
hbc.rs:15882; expr_ty and cg_value are already-moved modules.
Labels: ZERO `.L` markers in the raw span -- the fn emits no
fresh labels (no fresh_lbl call; the per-call thunk labels live
in emit_asm), so no label-collision question arises at all.
Parameter use (body lines, signature excluded): id 3, args 2,
env 8, sigs 8, strs 6, out 18, target 6. Call-site map by full
name over all of `src/` (comments+strings stripped, definition
excluded): ONE bare call, in the already-moved module
cg_generic_call_builtins.rs:84, qualified to
`cg_ext_call::cg_ext_call(...)`, while its `use super` line
stays textually identical (round-160 lesson (2): the imported
name now denotes the MODULE, and only the call site qualifies).
No bare call in hbc.rs itself. Comment-only mentions left in
place (no line numbers, still valid):
cg_generic_call_builtins.rs:38, :56 and :61. No live
line-number pointer to the fn anywhere in `src/`. No `_helper`
suffix (no same-named fn/module anywhere).

Move (`~/workspace/hr-gate174/move174.py`): every slice
verified verbatim BEFORE any file was written (round-122
lesson); the new module is built from the exact hbc.rs span
(comment + fn) with only `pub(crate) ` added to the signature,
so the long format lines are never retyped; call-site
substitution is code-only with a string-skipping scanner
(round-168 lesson (1)). MOVE174 OK (38 checks, first pass):
post-total 28080, mod line at L155, splice region verified
against the real splice by content search (obj_fresh comment
at L15725; blank / Layout last line / Layout first line /
blank / `}` at the predicted relative offsets -- lesson 173
on verifying post-check indices against the real splice).

Coverage (`~/workspace/hr-gate174/probe174.py`, PROBE174 OK
on the before binary and on the after binary, 0 failures;
62 probes x 2 modes: the 10 new probes plus the round-173
probes and the round-172/171/170/169 controls, copied
verbatim). New probes use the `extend/demo/` programs already
in the repo (no new fixtures): a new `ext` kind compiles to
`.s` (whole-file marker counts), assembles with `as`, links
with `ld` plus the demo `.o` files (built once in
`~/workspace/hr-gate174/extobj/`, `-fno-stack-protector`: this
toolchain's default stack protector needs `__stack_chk_fail`,
which the freestanding bridge does not provide -- the first
link run failed on myext.o/apieval.o/apiitem.o) and `hbhbr.o`,
then runs with exact stdout + rc asserted; the link recipe is
docs/EXTEND-BRIDGE.md ("Build"). Marker counts are identical
in normal and instrument modes. The `hbc_fn_` total counts one
extra `call hbc_fn_main` from _start; the freestr /
float_release / `.Lhashdrop` totals also include print-temp
and epilogue emissions from other helpers, so they are
whole-file measured totals, not arm-exclusive markers
(round-156 lesson (3) on contaminated markers); the
discriminating markers are the per-arm tag counts plus the run
stdout:
- p174-extdemo (run): I64 (hbr_add 20,3 and 7), Str
  (hbr_shout), Bool (hbr_describe(..., .T.)), 0-arg
  (hbr_describe()): hbc_fn 6, tag10 0, tag7 0, tag3 2, tag0 5,
  strcpy 2, float_new 0, freestr 9, float_release 5, hashdrop
  5; stdout `"\n        23\n         7\nHELLO BRIDGE\nstr,num,log\n"`.
- p174-apiecho (run): F64 arm (HBR_ECHO(3.5), (3.14159),
  (1.5+2.25) x2): hbc_fn 9, tag0 6, float_new 6, freestr 21,
  float_release 13, hashdrop 12; stdout `"\n         3.5\n         3.5\n         3.14159\n         3.14159\n         3.75\n         3.75\n         3.50\n        42 hola          3.5 .T.\n        42 hola          3.5 .T.\n        42 hola          3.14159 .T.\n        42 hola          3.75 .T.\n        42 hola          3.50 .T."`.
- p174-apif64 (run): F64 arm + Dyn return of HBR_PI: hbc_fn
  10, tag0 4, strcpy 2, float_new 4, freestr 22,
  float_release 14, hashdrop 10; stdout `"\n         3.14\nN\n         3.50\n         1.57\n        16\n         3\n.T. .F. .T.\n         12340067895.00"`.
- p174-apiref (run): ByRef arm (7x @u/@d/@l, tag 10): hbc_fn
  11, tag10 7, tag0 4, strcpy 7, freestr 29, float_release
  26, hashdrop 8; stdout `"\n         6\nstored C\n         6.28\n.F.\n.T. .F.\n         1          0\n      9216"`.
  Note HBR_PI is declared here but defined in apif64.c, so
  the link needs both apiref.o and apif64.o.
- p174-apiarr (run): Dyn-held array arm (Dyn locals holding
  arrays, read-only contract) + one ByRef (@a): hbc_fn 18,
  tag10 1, tag0 3, strcpy 5, freestr 33, float_release 29,
  hashdrop 18; stdout `"\n         3\n        35\nNNN\n      3503\n.T.\n     32768\n.T.\n    300002\n.T. .F.\n        35\nCNLU\n         4\n         0\n.T.\n.T.\n.T."`.
- p174-apieval (run): Block arm (tag 7, 3x) + one I64
  (HBR_BINFO(42)): hbc_fn 5, tag7 3, tag0 1, freestr 6,
  float_release 4, hashdrop 4; stdout `"\n        13\n      4096\n.T.\n         2"`.
- p174-apievalnil (reject): a NIL-returning block cannot cross
  (checker: only INTEGER-returning blocks cross); compile rc 1,
  `error: line 4: only codeblocks whose body returns an INTEGER
  cross the C Extend boundary in this increment
  (docs/EXTEND-BRIDGE.md)`.
- p174-apievalbad (runfail): hb_evalPutParam accepts only
  INTEGER parameters in this increment; markers hbc_fn 2, tag7
  1, freestr 3, float_release 1, hashdrop 1; run rc 1.
- p174-apiitem (run): mixed arms incl. a Dyn-owned temp
  release (HBR_ECHO(HBR_RET35())) via cg_dyn_stack_release:
  hbc_fn 16, tag3 1, tag0 12, strcpy 5, float_new 1, freestr
  33, float_release 26, hashdrop 17; stdout `"\n         2.50\nbuilt in C\n        42 hola          3.5 .T. NIL\n      1024\nabcdef notstr\nU N C\n.T.\n.T.\n.T.\n.T."`.
- p174-apistorref (runfail): hb_stor* over a @ byref holding
  an array is not in this increment; markers hbc_fn 2, tag10
  1, strcpy 1, freestr 8, float_release 5, hashdrop 1; run
  rc 1. (apithreads.prg not probed: threads + timing; it is
  in the identity gate list, compile-only.)
LESSON (174): the probe runner builds the program path as
probe-name + '.prg'; repo fixtures whose stem differs from the
probe name (p174-extdemo vs extdemo.prg) need a stem mapping
(`name[5:]` for the `p174-` prefix) -- the first probe174 run
failed all 10 new probes on a "cannot read" compile error
before the mapping was added.

Verification (all logs in `~/workspace/hr-gate174/`):
`cargo build --release` OK (9 warnings, as before, full
rebuild from touched sources); `cargo test --release`
142/142 before and after; hello (50 bytes) and
`t1711_dyn_cstr_collision_pos` byte-exact vs expectation in
both modes (`bytecheck174.sh`, `bytecheck174.log`).
Assembler-identity gate (`gate174.sh`, list of 604 programs
= the round-173 list plus the 11 extend/demo programs):
0 differences in instrument mode (469 with `.s`) and in
normal mode (471 with `.s`). Full manifest, runner rebuilt
in the persistent workspace (`run-manifest174`, round-162
lesson): instrument 1993/1993 before and after
(`gen/linux-full-instrument-r174-before` / `-after`, header
`instrument\ttrue`, `results.tsv` 1998 lines = 5 header +
1993 rows, 1993 `pass=true`); normal 1992/1993 before and
after, the only failing row being t230 (`tests/
t230_registry_guard.prg`, the instrument-only guard -- the
known normal-mode ceiling, not a regression)
(`gen/linux-full-normal-r174-before` / `-after`, header
`instrument\tfalse`); before/after `results.tsv` diffs
contain only the compiler-path header line
(`manifest-diff-instrument174.log`,
`manifest-diff-normal174.log`). Label-collision audit
(`tools/audit_labels.py`, `audit-labels174-after.log`): 533
templates, 1564 occurrences, 0 collisions -- identical to
rounds 160-173; the moved fn emits no labels at all.

Accumulated unpushed patch: 13 modified files + 164 new
notes + 151 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,080 lines. Remote main is bb98fa5 (verified in
vivo at the close of round 173, no rebase in this round);
the next push must rebase over bb98fa5 (not a6770a8,
b229508, c61b28d, 72a9782 or 920a742). Round 175 started
(next candidate by position, post-splice: `obj_fresh`
(L15728-L15730, 3 lines, the Obj-typed call/send freshness
predicate); 14 bare call sites by survey -- 8 in hbc.rs
(L15131, L18079, L18261, L18277, L18403, L19531, L19776,
L19789) and 6 in already-moved modules (cg_send.rs:361 and
:385, cg_generic_call_builtins.rs:294 and :310,
cg_mutex_builtins.rs:175, cg_threadstart_builtins.rs:116);
`cg_expr`/`cg_stmts` remain the known blocked cases;
follow-up fix (not a move): the missing Stmt::Try arm in
the three byref walks -- collect_byref_variants,
scan_byref_stmts, byref_names_in -- plus the missing
IdxCompound arm in scan_byref_expr).
