# HBC-SPLIT-EXPR-MAY-RAISE-OR-CALL-2026-12-10

Round 198 (local, not pushed, 2026-12-10): the whole top-level
function `expr_may_raise_or_call` moved to new
`src/expr_may_raise_or_call.rs` (141 lines: 79-line header +
1 blank + 1 import line + 1 blank + the 6-line comment + the
53-line fn). The fn (L17111-L17163, 53 lines by brace count)
is the trace-elision predicate: the `scalar` closure
(`|t: Ty| matches!(t, Ty::I64 | Ty::F64 | Ty::Bool |
Ty::NumLocal)`) and the `match e` with arms Var (silent only
as a plain scalar local: a Dyn casilla materializes through
`hbc_dyn_to_log` / `hbc_dyn_to_i64`, and an off==0 slot is a
memvar whose reads call `hrmacro_lookup` and whose writes go
through `cg_memvar_put`), Int|Float|FloatV|Log|Nil (false),
Bin (`+`/`-` recurse when both operands are scalar; `*`
recurses only for I64 x I64, a non-I64 operand carries the
guarded decimal-sum call `hbc_f64range_error`; `/`, `%`, `^`
are named error paths), Cmp (Contains first, then scalar
operands), LAnd|LOr (only statically-Bool operands stay
silent), LNot (only a statically-Bool operand stays silent),
and the default arm (calls, indexing, ++/--, sequences,
strings and anything else keep their trace write). Its
6-line comment L17105-L17110 DOES move with it: the comment
documents this fn (lesson 190 -- "Per-statement trace
elision: the trace slot is observed only by operations that
raise and by calls ... so a statement that provably cannot
raise and contains no call can skip its trace write" names
exactly this fn's contract -- the trace-elision predicate --
not the `CgFrame` enum above it, whose doc block is
L17088-L17102, lesson 195, and not `stmt_may_raise_or_call`
below it). The splice removes the blank (L17104) + the
comment + the fn = 60 lines, leaving exactly one blank
(L17105) between the enum (L17104) and
`fn stmt_may_raise_or_call` (L17106). One mod line added
after `mod arena_return_rewind;` (hbc.rs L172): `mod
expr_may_raise_or_call;` (hbc.rs L173). hbc.rs: 27,680 ->
27,621 lines (-59 net).

Audit (`~/workspace/hr-gate198/audit198.py`, AUDIT198 OK,
246 checks): braces 14/14 code-only (strings stripped
first, lesson 190); SIX `return` in the span
(word-boundary regex, lesson 119) -- all `return true;`,
each internal to the fn's OWN body inside its own match
arms, so a whole-fn verbatim move preserves them
(precedent 186; also rounds 194/197); ZERO `break`, ZERO
`continue`; TWO closures, both moving verbatim (lesson
120): `|t: Ty|` (the `scalar` helper, captures nothing --
only its own parameter `t`) and `|v|` (the Var-arm find,
captures only `id`, a parameter of the fn). The `|` counts
are noisy: `Ty::A | Ty::B` alternations in `matches!`
args, `'+' | '-'`, and the `Expr::LAnd(a, b) |
Expr::LOr(a, b)` arm pattern are NOT closures (lesson
194). TWO `match` keywords (`match e`, inner `match op`;
the `matches!` macro does not count, lesson 187), TEN
`=>`, ZERO nested fn items. Free names in CODE:
`expr_ty` (7 uses), `Ty`, `Expr`, `CgLocal`, `Sig`,
`CmpOp`. `cg_memvar_put` appears ONLY in a comment (the
Var-arm note "its writes cg_memvar_put") -- NOT a code
free name, so no import for it. The module needs the one
import line: `use super::{expr_ty, CgLocal, CmpOp, Expr,
Sig, Ty};` (precedent `cg_abs_dyn.rs`). Labels: the fn
emits NO labels at all -- it returns bool and emits no
asm: no dot-labels, no numeric labels, no `fresh_lbl`, no
runtime call in code (the `hbc_dyn_to_log`,
`hbc_dyn_to_i64`, `hrmacro_lookup`, `hbc_f64range_error`
mentions are all inside comments). The audit passed first
pass except two own slips, corrected in the script: the
`expr_ty::` count is 7, not 6 (the LNot arm was forgotten),
and the return-lines check was vacuous (`or True`) -- it
now asserts the real list [17125, 17134, 17142, 17145,
17152, 17156]. It is called from 3 external sites, all
qualified to the module path (round-160 lesson (2)):
`expr_may_raise_or_call::expr_may_raise_or_call(...)`,
now at hbc.rs:17107 (the `pure` closure inside
`stmt_may_raise_or_call`), hbc.rs:18183 (the While-header
trace gate in `cg_stmts`), and src/bin_concat.rs:8
(`bin_concat::selected`; `bin_concat` uses `use super::*;`,
so the module name is in scope there). The 9 internal
recursive calls (5 lines: L17130 x2, L17135 x2, L17146 x2,
L17153 x2, L17157) stay bare inside the module. No other
src file calls the fn (`arena_return_rewind.rs` mentions
the name in prose only, 2x).

MOVE198: the first run ABORTED pre-write on three wrong
pre-checks of the recursive calls (lines 17135/17146/17153
carry TWO calls each, joined by `||`, not one -- 9
recursive calls in total, not 6; the audit's line list was
right, its "6 internal" count was wrong, both corrected);
the second run ABORTED pre-write on three wrong post-check
indices (the mod insert at L173 shifts the enum region +1,
so post-move the enum is at L17104, the blank at L17105 and
`stmt_may_raise_or_call` at L17106 -- the header's
post-move line numbers were corrected too). The tree was
intact both times, lesson 122 working as designed; the
third run was MOVE198 OK, all checks pass. The module is
141 lines. The splice was verified directly with sed/grep
(lesson 125): `mod expr_may_raise_or_call;` at hbc.rs:173,
exactly one blank at L17105 between the `CgFrame` enum
(L17104) and `fn stmt_may_raise_or_call` (L17106), call
sites at 17107/18183 and bin_concat.rs:8.

Coverage (`~/workspace/hr-gate198/probes/`, probe198.py,
PROBE198 OK on the before binary first, then on the after
binary, 276 probes x 2 modes -- 21 new + 255
round-197/196/195/194/193/192/191/190/189/188/187/186/
185/184/183/182/181/180/179/178/177/176/175/174/173/172/
171/170/169 controls). The marker is the trace-string
prefix "  at ", emitted as bytes `32,32,97,116,32` in the
string tables (strings are `.byte`, not `.ascii`; measured
first with measure198.py on the before binary): 1 fn-entry
trace per function + 1 per traced statement + 1 per ovf
stub of an untraced checked-I64 stmt (ovf_jump). The
runtime helpers appended to every .s contain no "  at "
string. All 8 arms are pinned (trace = whole-file count):
p198-var-i64 (Var scalar-local arm + literal arms: the
LOCAL is traced because the var is not in `env` yet, `a :=
2` untraced, `? a` traced: trace 3, prints 2),
p198-var-dyn (Var Dyn arm: LOCAL d traced, `d := 7` traced
-- a Dyn slot is not plain -- `? d` traced: trace 4,
prints 7), p198-var-memvar (Var memvar arm, off==0:
PRIVATE traced, `n := 2` traced, `? n` traced: trace 4,
prints 2), p198-bin-plus (Bin `+` I64 arm, pure: 2 LOCALs
traced, the assign untraced + 1 ovf stub, `? a` traced:
trace 5, prints 3), p198-bin-minus (same shape with `-`:
trace 5, prints -1), p198-bin-mul-i64 (Bin `*` I64 arm,
pure: assign untraced + 1 ovf stub -- I64 `*` IS checked,
an own slip corrected in measure198: the first derivation
said trace 4 -- trace 5, prints 12), p198-bin-mul-f64
(Bin `*` non-I64 arm, return true: assign traced, no stub:
trace 5, prints 3.0), p198-bin-div (Bin `/` arm, `_ =>
true`: assign traced: trace 5, prints 3.50),
p198-cmp-eq (Cmp Eq I64 arm, pure: 3 LOCALs traced, assign
untraced, `? c` traced: trace 5, prints .F.),
p198-cmp-contains (Cmp Contains arm, return true: 3 LOCALs
+ assign + `? c` traced: trace 6, prints .T.),
p198-land-bool (LAnd Bool operands, pure: 3 LOCALs traced,
assign untraced, `? c` traced: trace 5, prints .F.),
p198-land-dyn (LAnd Dyn operand, return true: LOCAL a,
LOCAL d, `d := .F.` (Dyn, not plain), LOCAL c, assign,
`? c` all traced: trace 7, prints .F.), p198-lnot-bool
(LNot Bool operand, pure: 2 LOCALs traced, assign
untraced, `? b` traced: trace 4, prints .F.),
p198-lnot-dyn (LNot Dyn operand, return true: LOCAL d, `d
:= .T.`, LOCAL b, assign, `? b` traced: trace 6, prints
.F.), p198-ret-i64 (Stmt::Ret pure-I64 arm, via the `pure`
closure -- call site L17166 pre-move -- plus the Bin `+`
ovf stub inside F: Main entry + F entry + `? F()` + LOCAL
a + ovf stub: trace 5, prints 3), p198-if-bool (Stmt::If
Bool cond, untraced: entry + LOCAL + `? "yes"` + `?
"done"`: trace 4, prints yes/done), p198-if-nil (Stmt::If
Dyn cond, traced: entry + LOCAL d + IF + `? "yes"` + `?
"no"` + `? "done"`: trace 6 -- both branches' `?` stmts
are compiled, both traced; run rc 1, BASE/1066
conditional -- NIL is not a condition), p198-while-int
(While over `a < 3`: a Cmp expression's TYPE is Bool, so
it is pure and untraced, with NO header trace -- an own
slip corrected in measure198: the first derivation said
trace 6 with 2 While traces; the decoded trace strings
show only entry + LOCAL + ovf stub (`a := a + 1`) + `? a`:
trace 4, prints 3; this pins the L18242 call site by
ABSENCE of the header trace), p198-while-bool (While over
a Bool LAnd, untraced: entry + 2 LOCALs + ovf stub + `?
n`: trace 5, prints 2), p198-for-i64 (Stmt::For I64 bounds,
untraced: entry + LOCAL n + ovf stub + `? n`: trace 4,
prints 3), p198-call (default arm, Call rhs, return true:
Main entry + F entry + LOCAL a + assign + `? a`: trace 5,
prints 42).

Branches without an admissible probe, documented not
forced (lesson 184/192): none for the fn's own arms --
every arm has a probe above. The `bin_concat` call site
has no dedicated probe (`bin_concat::selected` needs a
non-Var StrOwn LHS); it is covered by the gate sample,
whose concat programs are byte-identical before/after.

Gate (`~/workspace/hr-gate198/gate198.sh`, list198.txt =
list197.txt, 813 programs): instrument 813 programs, 629
with .s, 0 differences; normal 813 programs, 631 with .s,
0 differences. Build OK (9 warnings, as after round 11),
cargo test 142/142, hello and t1711 byte-identical
before/after in both modes. Full manifest: instrument
1993/1993 (gen/linux-full-instrument-r198, results.tsv
1993 rows, header instrument true); normal 1992/1993
(gen/linux-full-normal-r198, results.tsv 1993 rows,
header instrument false) -- only t230 fails, the known
instrument-only guard, not a regression. Label audit
(tools/audit_labels.py): 533 templates, 1564 occurrences,
0 brute-force, 0 syntactic collisions (unchanged -- the
predicate emits no labels, it only returns bool).

Remote HEAD moved during the round: ls-remote at the end
of round 197 said e471770; ls-remote at the end of this
round says 7954e3c (HEAD and main) -- the next push must
rebase over 7954e3c, not e471770.

Next candidate (round 199): `stmt_may_raise_or_call`
(post-move L17106-L17141, 36 lines): the fn immediately
following the moved one, a whole-fn move. Its span has 0
`return`s, 2 `match`, 8 `=>`, 2 closures (`|e: &Expr|`,
the `pure` closure capturing `env`/`sigs` -- parameters
of the fn -- and `|v|`, the Assign/Local-arm find
capturing `id`, a match-arm binding; the round-199 audit
must verify both captures, lesson 120), `expr_ty` x5,
`cg_memvar_put` comment-only again (no code use). It has
NO own comment above it (the blank L17105 sits above it;
the comment at L17143 documents `ovf_label`/`ovf_jump`,
not this fn), so the move would be fn-only plus one
blank. Arms: Assign/Local (plain scalar target + pure
scalar rhs), Ret, If/While (pure + Bool type), For (pure
I64 bounds), Exit/Loop (false), default (true).
