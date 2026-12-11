# HBC-SPLIT-DYN-EXPR-OWNED-2026-12-10

Round 178 (local, not pushed, 2026-12-10): `dyn_expr_owned`
(fn L15728-L15747), 20 lines, moved whole to its own new
module `src/dyn_expr_owned.rs` (114 lines, measured). The fn
is the Dyn-ownership predicate: a Dyn expression yields an
OWNED cell (the consumer must NOT clone or release it) iff it
is a PRIVATE/PUBLIC memvar read, a Call/Send/SelfGet/Set
result, a Seq ending in an owned value, or a marked Dyn+Dyn
`+`/`-`/`*`; `__enumvalue`/`__enumbase` reads are BORROWED
(false) and everything else defaults false. The fn has NO
comment of its own: the 4-line "Layout pass" comment
L15723-L15726 stays in hbc.rs (it documents the layout pass
above, not this fn, round-175/176/177 precedent). The
__enumvalue / __enumbase / S13 / Bin comments INSIDE the fn
move with it. The splice removes exactly the fn L15728-L15747
(20 lines; there is NO trailing blank -- the
cg_dyn_stack_release comment starts directly at L15748) and
KEEPS the blank L15727, so exactly one blank remains between
the Layout comment and the cg_dyn_stack_release comment. One
`mod` line is added after `mod cg_iif_tagged;` (L158):
`mod dyn_expr_owned;` (L159). hbc.rs 28,030 -> 28,011 lines.

Audit (`~/workspace/hr-gate178/audit178.py`, AUDIT178 OK, 97
checks): raw braces 2/2 on the 20-line fn (the `fn {` and the
`match {`; no format literals), code-only braces 2/2. ZERO
`return` / ZERO `break` / ZERO `continue`, so the
return-from-dispatcher warning does not apply at all. FIVE
closures moving verbatim (round-120 lesson): `|c|` (Var arm),
`|v|` + `|(n, _, _, _)|` (the __enumvalue guard), `|v|` +
`|(n, _, _, _)|` (the __enumbase guard); each captures ONLY
`id`, bound by the match-arm pattern on the SAME line. The
tuple-pattern closures are NOT caught by the simple `|ident|`
regex (round-176 lesson (2)) -- checked by exact line text.
Free names exactly {Expr, CG_MEMVAR_NAMES, ENUM_VALUE_EMIT,
dynplus_marked} (the Seq arm's `map_or(false, dyn_expr_owned)`
is a fn-value SELF-reference, not a free name; `matches!` is
a macro; `eq_ignore_ascii_case` / `is_empty` / `as_ref` /
`with` / `borrow` / `contains` / `iter` / `any` / `last` /
`map_or` are preceded by `.`; variant names are preceded by
`::`). So the module needs exactly one `use super`
statement (`use super::{dynplus_marked, CG_MEMVAR_NAMES,
ENUM_VALUE_EMIT, Expr};`, fn first, then the thread-locals,
then the type -- the order of cg_len_builtins.rs:46).
CG_MEMVAR_NAMES is the thread_local at hbc.rs:271;
ENUM_VALUE_EMIT the thread_local at hbc.rs:10696 (importing
a thread-local static via `use super` is precedented:
ENUM_VALUE_EMIT itself is imported exactly so by
cg_len_builtins.rs:46 and cg_send.rs:69 -- round-171 lesson:
an incomplete `use super` gives E0433); dynplus_marked is
the top-level fn at hbc.rs:401; Expr is the enum at
hbc.rs:791 (NOT 790: the derive attribute sits on L790 --
the audit first failed its own check on this, same class of
bug as round 176 lesson (1)). Labels: ZERO `.L`
occurrences in the raw span. Call sites: SIXTY-SEVEN bare
calls by full-name survey over all of `src/` (definition and
the Seq-arm fn-value self-reference excluded): 41 in hbc.rs
(38 lines; L9073, L9258, L9265 carry TWO calls each) and 26
in 17 modules. Every calling module already imports
`dyn_expr_owned` in its `use super` line, which stays
textually identical (round-160 lesson (2): the imported name
now denotes the MODULE, and only the call site qualifies);
the two `use super::*;` callers (method_arrays.rs:2,
timestamp.rs:2) need no import change (round-166 lesson
(3)). The audit first failed 6 of its own checks: the two
closure-line indices were off by one (the `|v|` closures
live on the `matches!` lines L15735/L15740, not the guard
lines L15734/L15739), the Expr-enum line above, the bare
total (67, not 68: the module calls sum to 26, not 27 --
recomputed, not assumed), and the layout-preceded-by-close
index (the collect line is L15720, the close L15721) --
all corrected against the real tree before the move.

Move incident (new lesson): `move178.py` spliced hbc.rs and
inserted the `mod` line correctly, then ABORTED pre-qualification
at its first assert (`hbc.rs:503 changed under us`) -- its
qualification loop looked up the call sites at their
PRE-splice line numbers, but the `mod` insert at L158 shifts
every line below it by +1 and the splice shifts every line
below L15747 by -20, so all 38 hbc.rs lines were off (L+1
above the splice, L-19 below it). The tree was left spliced
+ modded, with all 67 call sites still bare and the two live
pointers un-updated -- and nothing else written (the abort
fired at the first hbc.rs line). Repaired by
`~/workspace/hr-gate178/repair178.py` (REPAIR178 OK, 117
checks, repair175.py precedent): preconditions verified the
splice, the 114-line module file (body verbatim vs the 20
expected lines) and every call site at its CURRENT shifted
line before writing; then it qualified all 67 sites and
applied the two pointer updates, and ran the full post-write
verification. Lesson: a move script that inserts a `mod`
line AND splices must remap call-site line numbers (+1 below
the mod, -N below the splice) or qualify by search, never by
pre-splice numbers; if only the splice is wrong, repair with
a dedicated script with verified preconditions, never by
re-running the move script. (Also: the move's own
`new-no-label-marker-in-header` check fired first -- the
header prose mentioned "`.L`" literally; reworded to "label
occurrences", round-149 lesson.)

Live pointers (round-165 lesson (2)): TWO, both already
stale before the move -- src/cg_iif_tagged.rs:46-47
("dyn_expr_owned at hbc.rs:15753 (the fn directly below,
which stays)" -- the fn was at L15728 since round 177's own
splice shifted it up 25 lines without updating this line)
and src/cg_ext_call.rs:36 ("dyn_expr_owned at
hbc.rs:15860;"). Both rewritten by repair178.py to name
src/dyn_expr_owned.rs with no line number. The historical
splice prose in src/cg_iif_tagged.rs:17 ("starts directly at
L15753") describes the ROUND-177 splice itself and stays
untouched, as do the historical notes under docs/.

Gate (`~/workspace/hr-gate178/gate178.sh`, 664 programs =
654 of round 177 + 10 new p178 fixtures): 0 differences in
BOTH modes (instrument 505 with .s, normal 507 with .s).
Build OK (release, 1m 26s full rebuild), cargo test 142/142
before and after. hello byte-exact (50 bytes) and t1711
byte-exact vs expectation in both modes -- the first
bytecheck run from the home directory gave spurious DIFFs
(the script's relative `tests/...` paths did not resolve
there, so no .exe was produced and the .out files held the
shell's "No such file" error, differing by the one byte in
"before" vs "after"); re-run from the repo root passes --
run the bytecheck (and every gate script) from the repo
root. Label audit (tools/audit_labels.py): 533 distinct
templates, 1564 occurrences, 0 collisions. Manifest full:
instrument 1993/1993 before and after; normal 1992/1993
before and after, only t230 (the instrument-only guard).
The instrument manifest before-run was killed mid-way by a
runtime restart at 526/1993 rows (tree verified intact,
hbc.rs still 28,030); re-run whole from scratch in the
background (round-162 precedent) and it completed 1993/1993.
results.tsv byte-identical before/after in BOTH modes (0
lines of diff -- the round-176 standard); the manifest logs
differ only in the record-dir name (r178-before vs
r178-after).

Coverage note: probes in ~/workspace/hr-gate178/probes/,
verified on the before binary (probe178.py, PROBE178 OK, 95
probes x 2 modes) and again after (PROBE178 OK):
p178-memvar-owned -- Var arm TRUE (PRIVATE memvar Dyn,
print load pushes the cell directly, float_clone 0;
cvtsi2sd 36 is memvar-machinery background, stable in both
modes -- round-177 lesson (3): measure the background
before asserting a marker); p178-local-borrowed -- Var arm
FALSE control (LOCAL Dyn, print load clones, float_clone 2);
p178-seq-borrowed -- Seq arm FALSE (Seq ends in the borrowed
local, float_clone 2, same totals as local-borrowed);
p178-bin-owned / p178-bin-local -- Dyn+Dyn `+` dispatch
(`call hbc_dyn_addf`), memvar operands 0 clones vs local
operands 4 (the difference is the operand loads -- the Var
arm on locals; NO clone follows the dispatch in either
fixture, so the Bin arm itself is covered by gate +
manifest); p178-enumvalue -- __enumvalue arm FALSE (FOR
EACH over an array; the loop var must be declared first,
else the checker rejects it: "`for each` loop variable must
be declared first"; print load clones, float_clone 2);
p178-send-owned -- Send arm TRUE (`? o:Get()`, no
float_clone in main; the 1 whole-file clone lives inside
hbc_fn_uno__get, the method body returning Self:text);
p178-data-borrowed -- data-read control (`? o:text`,
float_clone 2, hrobj_retain 2 vs 3 for the Send);
p178-index-borrowed -- default arm FALSE (Dyn Index read,
float_clone 2); p178-seq-owned -- REJECT (a Seq ending in
an owned Dyn Call result is a named limit: "parenthesized
comma expressions support numeric/logical/borrowed-string
results only in the portable subset; ordinary Linux
additionally accepts typed owned strings; owned Dyn, array
and block results remain a named limit"). No admissible run
probe for the Call arm (tried and discarded: `? getdyn()`
is marker-identical to p178-local-borrowed -- the 2 clones
live inside getdyn, returning a borrowed local -- and
`x := getdyn()` vs `x := d` are identical too,
float_clone 4 both) nor for __enumbase / SelfGet / Set
(the S13 __enumbase read is only reachable inside the FOR
EACH machinery; SelfGet only as `Self:x` inside a method
body; Set only as an assignment expression) -- all covered
by gate + manifest. Plus the round-177/176/175/174/173/
172/171/170/169 probes as controls.

Next candidate: `cg_dyn_stack_release` (L15731-L15751
post-move, 21 lines by brace count), with its 2-line
comment L15729-L15730 directly above (no blank between);
calls fresh_lbl() and method_results::active(); needs its
own study. After it, `cg_dyn_clone_if_str` (L15756-L15760,
5 lines). The byref Try/IdxCompound fix from round 171
remains a separate follow-up, not a move.
