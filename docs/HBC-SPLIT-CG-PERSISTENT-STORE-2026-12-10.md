# HBC-SPLIT-CG-PERSISTENT-STORE-2026-12-10

Round 196 (local, not pushed, 2026-12-10): the whole top-level
function `cg_persistent_store` moved to new
`src/cg_persistent_store.rs` (99 lines: 74-line header + 1
blank + 1 import line + the 23-line fn). The fn (L17103-L17125,
23 lines by brace count) stores an evaluated value into a
persistent (STATIC) slot: if-let ArrLit branch (each
element evaluated via `cg_persistent_scalar` into a
distinct frame scratch, then a `hbc_alloc` header -- free
capacity, refcount 1, logical length -- and the element
copy loop), else-if Var-retain branch
(`module_static::current(&v.name) != Some(Ty::RefDyn)` and
`e` is a `static_dyn` Var: `cg_value` plus the `.Lpretain`
guard -- `cmp $8, %rax`, `jne .Lpretain`, `addq $1,
-16(%rdx)`, `jc hbc_oom`), else branch
(`cg_persistent_scalar`), and the shared tail (push the
pair, `call hbc_persistent_release`, install into `v.off`).
NO comment moves with it: the comment block L17089-L17100
documents the `CgFrame` enum at L17101 (lesson 190), and
the single blank L17102 sits above the fn; the splice
removes the fn plus ONE blank (L17102), leaving exactly one
blank (L17126) between the enum and the
`arena_return_rewind` comment (L17127). One mod line added
after `mod cg_persistent_scalar;` (hbc.rs L170):
`mod cg_persistent_store;`. hbc.rs: 27,719 -> 27,696 lines
(-23 net).

Audit (`~/workspace/hr-gate196/audit196.py`, AUDIT196 OK):
braces 7/7 code-only (strings stripped first, lesson 190);
ZERO `return`, ZERO `break`, ZERO `continue` in the span
(word-boundary regex, lesson 119); ONE closure, the
`AVIEW_FRAME_END` with-closure at L17108, which captures
only `es`, a local binding of the fn's own if-let pattern,
so it moves verbatim with the fn (lesson 120); the word
`match` is ABSENT (only the `matches!` macro at L17118,
lesson 187); ZERO `=>`, ZERO nested fn items. Free names
{`AVIEW_FRAME_END` (thread_local static in hbc.rs),
`static_dyn` (fn in hbc.rs L4245), `fresh_lbl` (fn in
hbc.rs L805), `module_static` (module), `cg_value`
(module), `cg_persistent_scalar` (module, already
qualified at both in-fn call sites), `Ty`, `CgLocal`,
`Expr`, `Sig`, `Target`}, so the module needs one import
line:
`use super::{cg_persistent_scalar, cg_value, fresh_lbl, module_static, static_dyn, AVIEW_FRAME_END, CgLocal, Expr, Sig, Target, Ty};`
(thread-local static by name: `CLASSES` precedent in
`cg_send_discard.rs`; `module_static` by name:
`cg_valtype.rs` / `cg_f64_scalars.rs` precedent;
`fresh_lbl` / `cg_value` by name:
`cg_persistent_scalar.rs` precedent). Labels: the
Var-retain branch emits ONE dot-label definition per call,
`.Lpretain{k}` (fresh_lbl), with 1 `jne` jump to it, 1
`addq $1, -16(%rdx)` retain and 1 `jc hbc_oom`; the ArrLit
branch emits no labels (one `hbc_alloc` call); the shared
tail emits no labels (one `hbc_persistent_release` call);
no numeric labels. The audit passed first pass (the enum
is at L17101 post-round-195, not L17100 as the round-195
note's pre-move numbers said -- the mod-line insert at
L169 shifted it +1). It is called from 1 site, qualified
to the module path (round-160 lesson (2)):
`cg_persistent_store::cg_persistent_store(...)`, now at
hbc.rs:19308 (-23), the fall-through of the static-store
dispatch. No other src file calls the fn
(`cg_persistent_scalar.rs` header mentions the name in
prose only). One prose comment in hbc.rs (L10698,
frame-slot free/store semantics) mentions the name --
comment only, stays.

MOVE196: all checks pass first pass (move196.py); the
module is 99 lines. The splice was verified directly with
sed/grep (lesson 125): `mod cg_persistent_store;` at
hbc.rs:171, exactly one blank at L17103 between the
`CgFrame` enum (L17102) and the `arena_return_rewind`
comment (L17104), call site at 19308. (One own slip in
the move script, caught before running: the post-check
indices were written pre-insert; corrected to the
post-insert positions, then MOVE196 OK.)

Coverage (`~/workspace/hr-gate196/probes/`, probe196.py,
PROBE196 OK, 245 probes x 2 modes -- 10 new + 235
round-195/194/193/192/191/190/189/188/187/186/185/184/183/
182/181/180/179/178/177/176/175/174/173/172/171/170/169
controls, verified on the before binary first, then on the
after binary). All three arms are pinned by whole-file
marker counts on both binaries, and the probes corrected
two round-195 assumptions. Release counts decompose as
(#static stores) + (#STATIC vars): each store tail emits
1 `call hbc_persistent_release`, each STATIC var emits 1
at function exit (measured: 1 store + 1 var = 2, 2 stores
+ 2 vars = 4, 1 store + 2 vars = 3); `call hbc_alloc`
background is 3, the ArrLit branch adds 1. Retain branch
-- reachable ONLY with function-LOCAL STATICs (declared
inside Main): p196-retain-local (1 Lpretain def, 1 jne,
1 addq, 1 jc oom, 0 Lpscalar, release 4, prints 7) and
p196-retain-local-nul (same markers, release 3, prints
NIL). ArrLit branch -- reachable ONLY via a function-local
STATIC NIL (p196-arrlit-local: 4 alloc, 0 Lpretain, 0
Lpscalar, 0 `hbc_sarr_build`, prints 1, i.e. `a[1]`);
this corrects the round-195 note, which called the ArrLit
loop unreachable -- the unreachable shape is only the
MODULE-level one (p195-arrlit4 rejection, kept as a
control). Else branch: p196-else-i64 (`imul $9` 1,
prints 42), p196-else-dyn (1 Lpscalar def, 3 je, 1 jne
limit, prints 7), p196-else-bool (`mov $3, %eax` 1,
prints .T.). Module-level STATICs bind RefDyn, so the
retain guard is false and the else branch runs instead:
p196-retain and p196-retain-nul pin 0 Lpretain, 1
Lpscalar (prints 7 / NIL). The shared-array shape
p196-retain-arr pins the S4 path (2 `hbc_sarr_build`, 1
release, 0 Lpretain, 0 Lpscalar, prints 0) -- no store-fn
arm runs there.

Branches without an admissible probe, documented not
forced (lesson 184/192): the RefDyn-guard distinguishing
case (RefDyn target + a `static_dyn` Var) is a CHECKER
rejection, not a compilable path -- p196-refdyn pins
"persistent tagged STATIC cannot escape, alias, borrow,
or use an effectful index in this increment", so the
guard can only matter where it never changes the outcome
in a compiling program. The module-level ArrLit shape
stays a rejection (p195-arrlit4: "module STATIC NIL
scalar cannot store an array in this increment").

Gate (`~/workspace/hr-gate196/gate196.sh`, list196.txt =
list195.txt, 804 programs): instrument 804 programs, 620
with .s, 0 differences; normal 804 programs, 622 with .s,
0 differences. Build OK (9 warnings, as after round 11),
cargo test 142/142, hello and t1711 byte-identical
before/after in both modes. Full manifest:
instrument 1993/1993 (gen/linux-full-instrument-r196,
results.tsv 1993 rows, header instrument true); normal
1992/1993 (gen/linux-full-normal-r196, results.tsv 1993 rows,
header instrument false) -- only t230 fails, the known
instrument-only guard, not a regression. Label audit
(tools/audit_labels.py): 533 templates, 1564 occurrences,
0 brute-force, 0 syntactic collisions (unchanged -- the
Lpretain template only moves files, it is not added or
removed).

Next candidate (round 197): `arena_return_rewind`
(L17106-L17119 post-move, 14 lines): the fn immediately
following the moved one, 4 call sites in hbc.rs (18003,
18015, 18089, 18098, all return paths), one early
`return;` at the top (`if marks == 0`, preserved by a
whole-fn verbatim move -- round-186 precedent), no free
names beyond the signature types (only `out.push_str` and
the `call hbc_arena_rewind` loop), no labels. Its 2-line
comment (L17104-L17105, result/return ABI and non-arena
identity) documents THIS fn, so per lesson 190 it moves
with the fn -- verify that before splicing.
