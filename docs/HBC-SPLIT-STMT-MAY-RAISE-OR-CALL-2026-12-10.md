# HBC-SPLIT-STMT-MAY-RAISE-OR-CALL-2026-12-10

Round 199 (local, not pushed, 2026-12-10): the whole top-level
function `stmt_may_raise_or_call` moved to new
`src/stmt_may_raise_or_call.rs` (117 lines: 78-line header +
1 blank + 1 import line + 1 blank + the 36-line fn). The fn
(L17106-L17141, 36 lines by brace count) is the per-statement
trace-elision predicate: the `pure` closure
(`|e: &Expr| !expr_may_raise_or_call(e, env, sigs)`) and the
`match s` with arms Assign|Local (silent only when the target
is a plain scalar slot -- `off > 0` and `Ty::I64 | Ty::F64 |
Ty::Bool | Ty::NumLocal` -- AND the rhs is pure AND the rhs
type is statically scalar; an off==0 target is a memvar whose
store routes through `cg_memvar_put`, and a Dyn rhs, literal
NIL included, materializes through a coercion helper), Ret
(`None` silent; `Some(e)` silent only when pure and
statically scalar), If|While (silent only when the complete
condition type is statically `Bool` -- purity is not enough,
a literal NIL is pure yet Dyn, and the fallback calls
`hbc_dyn_to_log` for ANY Dyn-typed value), For (silent only
when all three bounds are pure and both ends are `I64`),
Exit|Loop (always silent -- false), and the default arm
(everything else -- calls, `?` output, sends -- keeps its
trace write, true). It has NO own comment above it: the blank
is L17105; the comment block L17092-L17103 + the enum L17104
document the `CgFrame` enum above (lesson 195), and the
comment L17143+ documents the ovf jump / `f64_intmul_guard`
below ("The jump an overflowing fixed-i64 operation takes"
names the overflow jump, not this fn), so the move is
fn-only + one blank. The splice removes the fn + the blank
below it (L17142) = 37 lines, leaving exactly one blank
(L17105) between the enum (L17104) and the L17143 comment
(now L17106). One mod line added after
`mod expr_may_raise_or_call;` (hbc.rs L173): `mod
stmt_may_raise_or_call;` (hbc.rs L174). hbc.rs: 27,621 ->
27,585 lines (-36 net).

Audit (`~/workspace/hr-gate199/audit199.py`, AUDIT199 OK,
246 checks): braces 6/6 code-only (strings stripped before
comments, lesson 190; depth returns to 0 only at the last
line); ZERO `return` (word-boundary regex, lesson 119),
ZERO `break`, ZERO `continue`; TWO closures, both moving
verbatim (lesson 120): `|e: &Expr|` (captures only `env` /
`sigs`, parameters of the fn) and `|v|` (the Assign-arm
`env.iter().rev().find`, captures only `id`, a match-arm
binding); the `|` counts are noisy -- `Ty::I64 | Ty::F64 |
Ty::Bool | Ty::NumLocal` alternations in `matches!` args
and the `Stmt::Assign(_, id, e) | Stmt::Local(_, id, e)`
arm pattern are NOT closures (lesson 194); TWO `match`
keywords (`match s`, inner `match e`; the `matches!` macro
does not count, lesson 187 -- 4 `matches!` occurrences),
EIGHT `=>`, ZERO nested fn items. Free names in CODE:
`Stmt`, `Expr`, `CgLocal`, `Sig`, `Ty`, `expr_ty` (5 uses),
`expr_may_raise_or_call` (1 call, already qualified --
round 198 qualified the `pure` line when it moved
`expr_may_raise_or_call` out, so the body moves truly
verbatim). `cg_memvar_put` appears ONLY in a comment (the
Assign-arm note) -- not a code free name. The module needs
the one import line:
`use super::{expr_may_raise_or_call, expr_ty, CgLocal, Expr, Sig, Stmt, Ty};`
Labels: the fn emits NO labels at all -- it returns bool
and emits no asm: no dot-labels, no numeric labels, no
`fresh_lbl`, no `call hbc_` in code (the `hbc_dyn_to_log`
mention is inside a comment). Call sites: ONE external,
hbc.rs L17535 (the trace gate in `cg_stmts`), qualified to
the module path (module name == fn name, round-160 lesson
(2)); post-move it lands at L17499. No other src file calls
the fn (`expr_may_raise_or_call.rs` mentions the name in
prose comments only, 3x).

Move (`~/workspace/hr-gate199/move199.py`, MOVE199 OK first
pass after two own slips caught pre-write, tree intact both
times, lesson 122): (1) the first run asserted the `pure`
line bare, but round 198 had already qualified it -- the
audit and the script were corrected to the already-qualified
form, and the body therefore moves truly verbatim (no
mechanical rewrite inside the module); (2) the second run's
post-checks used pre-mod-insert indices for the enum/blank/
comment above the splice (the mod insert at L173 shifts
them +1) -- corrected to enum L17104 / blank L17105 /
comment L17106 post-move; (3) a module self-check scanned
the header comment too, where the bare call form is cited
in prose -- restricted to the fn body. All pre- and
post-checks pass on the final run; the splice is fn +
trailing blank only, the `mod` line lands after `mod
expr_may_raise_or_call;`, the single call site qualifies,
no bare call remains in hbc.rs, no duplicate definition.

Coverage probes (`~/workspace/hr-gate199/probe199.py`,
PROBE199 OK on the before binary AND on the after binary,
290 probes x 2 modes -- 14 new + 276 round-198/197/196/
195/194/193/192/191/190/189/188/187/186/185/184/183/182/
181/180/179/178/177/176/175/174/173/172/171/170/169
controls). The marker is the trace-string prefix "  at ",
emitted as bytes 32,32,97,116,32 in the string tables: 1
fn-entry trace per function + 1 per traced statement + 1
per ovf stub of an untraced checked-I64 stmt. FALSE means
UNTRACED: Assign plain scalar pure (p199-assign-i64, trace
3, prints 2), Ret None (p199-ret-none, trace 2, prints x),
Exit (p199-exit, trace 4, prints 2), Loop (p199-loop, trace
4, prints 4). TRUE means traced: Assign Dyn slot
(p199-assign-dyn, trace 4, prints 7), Assign memvar
(p199-assign-memvar, trace 4, prints 2), Assign call rhs
(p199-assign-call, trace 5, prints 42), Assign Dyn rhs
(p199-assign-dynrhs, trace 4, prints NIL), Ret Dyn
(p199-ret-dyn, trace 6, prints 7), If Dyn (p199-if-dyn,
trace 6, prints yes/done), While Dyn (p199-while-dyn, trace
9, prints 2 -- the WHILE stmt trace AND the While-header
gate trace, hbc.rs L18183, the round-198 call site), For
Dyn bound (p199-for-dyn, trace 7, prints 3), bare call
statement (p199-call-stmt, trace 5, prints in/done), `?`
statements (p199-qout, trace 3, prints 1/2). All 8 arms
pinned. Two own slips corrected in measure199: Exit/Loop
contribute 0, not 1 (false = untraced); while-dyn is 9,
not 8 (header trace). New probes measured on the before
binary (`measure199.py`, `measure199-before.log`) in both
modes with identical trace counts and run output.

Verification (all logs in `~/workspace/hr-gate199/`):
build OK (9 warnings, full rebuild after `touch` of the
sources, lesson 129) before and after;
`cargo test --release` 142/142 after;
hello and t1711 byte-identical before/after in both modes
(the hello stdout diff is only the output path embedded in
hbc's own message, round-34 lesson); t1711 run output
identical and matching the Linux expectation in both modes;
assembler-identity gate (`gate199.sh`, list199.txt 827
programs = 813 + the 14 new probes): instrument 827
programs, 643 with .s, 0 differences; normal 827 programs,
645 with .s, 0 differences; full manifest on the after
binary: --instrument 1993/1993 (results.tsv 1993 rows, all
pass=true), normal 1992/1993 (only t230_registry_guard
fails -- the instrument-only guard, the known normal-mode
ceiling, not a regression); label audit
(`tools/audit_labels.py`): 533 templates, 1564 occurrences,
0 collisions (unchanged).

Accumulated unpushed patch: 15 modified files + 189 docs
(184 HBC-SPLIT notes) + 176 modules; hbc.rs 52,081 (HEAD)
-> 27,585 lines. Remote HEAD moved again during the round:
7954e3c -> 33e1db8 (ls-remote 2026-12-10) -- next push must
rebase over 33e1db8, not 7954e3c. Round 200 next candidate:
`f64_intmul_guard` (post-move L17119-L17123, 5 lines, WITH
its 12-line comment L17107-L17118, which documents this
fn's guard; free names `fresh_lbl` + `String`; 0 returns,
0 closures, 0 match; 4 call sites, all in
`src/cg_f64_bin.rs`, which already imports the name via
`use super::{..., f64_intmul_guard, ...}` -- the sites will
need qualifying to the module path).
