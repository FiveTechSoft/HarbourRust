# HBC-SPLIT-CG-PERSISTENT-SCALAR-2026-12-10

Round 195 (local, not pushed, 2026-12-10): the whole top-level
function `cg_persistent_scalar` moved to new
`src/cg_persistent_scalar.rs` (82 lines: 69-line header + 1
blank + 1 import line + the 11-line fn). The fn (L17103-L17113,
11 lines by brace count) evaluates an expression with
`cg_value` and tags the result pair for a persistent
(STATIC) slot: I64 via `cg_i64_tagged`, Bool via
`mov $3, %eax`, Dyn via a fresh-label guard that accepts
tags 0, 9, 1 and 3 and otherwise jumps to
`hbc_persistent_scalar_limit`; any other type is
`unreachable!("checked persistent scalar")`, mirroring the
checker. NO comment moves with it: the comment block
L17088-L17099 documents the `CgFrame` enum at L17100
(lesson 190), and the two blanks L17101-L17102 sit above
the fn; the splice removes the fn plus ONE blank (L17102),
leaving exactly one blank between the enum and
`fn cg_persistent_store` (which follows immediately at
L17114 with no blank of its own). One mod line added after
`mod cg_send_discard;` (hbc.rs L169):
`mod cg_persistent_scalar;`. hbc.rs: 27,730 -> 27,719 lines
(-11 net).

Audit (`~/workspace/hr-gate195/audit195.py`, AUDIT195 OK):
braces 3/3 code-only (strings stripped first, lesson 190 --
the Dyn format string's 4 `{}` placeholders are not code
braces); ZERO `return` in the span (word-boundary regex,
lesson 119); the tail is the match expression itself, whose
arms are all expressions; the `match` keyword IS present
(the fn's own match on `expr_ty`, 4 `=>` arms, all inside
the moved span) -- a whole-fn verbatim move, so it moves
with the fn; ZERO `break`, ZERO `continue`, ZERO closures,
ZERO nested fn items. Free names {cg_value (module),
expr_ty (module), cg_i64_tagged (fn in hbc.rs L15222),
fresh_lbl (fn in hbc.rs L804), Ty, Expr, CgLocal, Sig,
Target}, so the module needs one import line:
`use super::{cg_i64_tagged, cg_value, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};`
(`cg_afill_array_builtins.rs` precedent for
`cg_i64_tagged`, `expr_ty` and `fresh_lbl` by name;
`bin_concat.rs` precedent for `cg_value`).
Labels: the Dyn arm emits ONE dot-label definition per
call, `.Lpscalar{k}` (fresh_lbl), with 3 `je` jumps to it
(tags 0, 9, 1; tag 3 falls through to the `jne`) and one
`jne hbc_persistent_scalar_limit`; the I64 and Bool arms
emit no labels; no numeric labels. The audit's first run
had 5 failures, all the audit's own wrong expectations,
not the tree: the comment block starts at L17088 not
L17089, the Dyn guard has 3 `je` (not 4 -- tag 3 has no
`je`), the string-stripped brace count is 3 (not 6), and
the nested-fn regex matched the fn's own signature line;
corrected, AUDIT195 OK. It is called from 3 sites, all
qualified to the module path (round-160 lesson (2)):
`cg_persistent_scalar::cg_persistent_scalar(...)`, now at
hbc.rs:17110 (ArrLit loop inside `cg_persistent_store`),
17122 (else branch inside `cg_persistent_store`) and
20775 (RefDyn branch of the Dyn array-cell store), all
-11. No other src file uses the fn.

MOVE195: all checks pass first pass (move195.py); the
module is 82 lines. The splice was verified directly with
sed/grep (lesson 125): `mod cg_persistent_scalar;` at
hbc.rs:170, exactly one blank at L17102 between the
`CgFrame` enum (L17101) and `fn cg_persistent_store`
(L17103), call sites at 17110/17122/20775.

Coverage (`~/workspace/hr-gate195/probes/`, probe195.py,
PROBE195 OK, 235 probes x 2 modes -- 11 new + 224
round-194/193/192/191/190/189/188/187/186/185/184/183/182/
181/180/179/178/177/176/175/174/173/172/171/170/169
controls, verified on the before binary first, then on the
after binary). The only call site reachable from a
compiling program is the else branch of
`cg_persistent_store` (scalar store into a STATIC NIL var),
and all three arms are pinned by whole-file marker counts
on both binaries: I64 (p195-i64, `imul $9` 1,
`hbc_persistent_release` 2, prints 42), Bool (p195-bool,
`mov $3, %eax` 1, release 2, prints .T.), Dyn holding an
int (p195-dyn, 1 Lpscalar def, 3 je, 1 jne limit, prints
7), Dyn holding NIL (p195-dyn-nul, same markers, prints
NIL), Dyn holding a string (p195-limit, same markers,
runtime limit fires, run rc 1, "Limit: persistent STATIC
stores need owned scalar payloads"), Dyn holding an array
(p195-refdyn-only, `a := arr` with a Dyn-held array, same
markers, same limit, rc 1), I64 via a function call
(p195-funcdyn, `imul $9` 1, prints 33). The checker mirror
of the unreachable arm pins the Str rejection
(p195-str-reject: "persistent tagged STATIC currently
stores integer/logical/NIL scalar values or arrays of
these expressions only"). Control p195-cell pins that the
shared-module-array cell store does NOT call this fn
(0 Lpscalar, `imul $9` 1 from its own inline I64 arm,
prints 10 99 30).

Branches without an admissible probe, documented not
forced (lesson 184/192): the ArrLit loop call site
(L17121 pre-move) -- a NIL STATIC cannot store an array
(p195-arrlit4, checker rejection: "module STATIC NIL
scalar cannot store an array in this increment"), and an
array-initialised STATIC rebuilds via the S4 path
(`hbc_sarr_build`, p195-arrlit7 ran `3 4` with 0
Lpscalar; non-constant elements are rejected: "rebuilding
the shared module array `v` takes a literal of
constants"); the RefDyn cell site (L20786 pre-move) -- an
index store into a RefDyn STATIC is rejected by the
checker (p195-refdyn-cell2: "module STATIC `a`:
owned/container/inline-effect or logical by-reference use
is outside this increment"). So `cg_persistent_scalar`
is exercised in compiling programs only through the else
branch of `cg_persistent_store`.

Gate (`~/workspace/hr-gate195/gate195.sh`, list195.txt =
list194.txt, 804 programs): instrument 804 programs, 620
with .s, 0 differences; normal 804 programs, 622 with .s,
0 differences. Build OK (9 warnings, as after round 11),
cargo test 142/142, hello and t1711 byte-identical
before/after in both modes. Full manifest:
instrument 1993/1993 (gen/linux-full-instrument-r195,
results.tsv 1993 rows, header instrument true); normal
1992/1993 (gen/linux-full-normal-r195, results.tsv 1993 rows,
header instrument false) -- only t230 fails, the known
instrument-only guard, not a regression. Label audit
(tools/audit_labels.py): 533 templates, 1564 occurrences,
0 brute-force, 0 syntactic collisions (unchanged -- the
Lpscalar template only moves files, it is not added or
removed).

Next candidate (round 196): `cg_persistent_store`
(L17103-L17125 post-move, 23 lines): the direct caller of
the fn moved here, single call site (hbc.rs:19331), no
comment above it (the comment at L17127-L17128 documents
`arena_return_rewind` below); its three branches are the
ArrLit loop (now calling the moved fn), the
Var-is-static_dyn retain branch (`.Lpretain` guard), and
the else branch (the moved fn), plus the shared
`hbc_persistent_release` tail.
