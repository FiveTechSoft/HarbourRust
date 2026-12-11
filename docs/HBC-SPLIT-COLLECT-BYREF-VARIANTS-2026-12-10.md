# HBC-SPLIT-COLLECT-BYREF-VARIANTS-2026-12-10

Round 171 (local, not pushed, 2026-12-10): the whole top-level
function `collect_byref_variants` moved to new
`src/collect_byref_variants.rs` (117 lines: 68-line header +
1-line own comment + 48-line fn). The fn (L15726-L15773, 48
lines by brace count) is the syntactic walk over all funcs
collecting the (callee, mask) set of `@`-receiving variants
actually used (hk216 family): the codegen driver emits one
`@`-variant body per set entry (cg_func with Some(mask) ->
`hbc_fn_<name>__br<mask>:`). It carries TWO nested fn items,
`ex` (walks an `Expr`) and `st` (walks `Stmt`s), which move
WITH the body: `ex` recurses on itself and is called by `st`;
`st` recurses on itself. The fn HAS a 1-line header comment
of its own (L15725), which moves WITH the fn (round-167/169
precedent: it documents this fn, not the batch); the splice
removes comment + fn + trailing blank L15774 (50 lines), so
exactly one blank (L15724) remains between dyn_live_cg's
close (L15723) and the Layout-pass comment (L15775)
(round-169 splice shape: comment + fn + trailing blank).
Pre-measured in the round-168 note (48 lines, 4 closures,
1 call site) -- all confirmed by the audit.

Audit (`~/workspace/hr-gate171/audit171.py`, AUDIT171 OK, 49
checks): braces 39/39 on the span (strings and comments
stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); FOUR closures, all moving verbatim with the body
(round-120): `|a|` (map, captures nothing), `|b|` (any,
captures nothing), `|c|` (EXTERNS.with, captures `id`, bound
by the Call pattern in this same fn), `|m|`
(ROOT_VARIANTS.with, captures `out`, the fn's own local) --
no closure captures anything outside the moved fn; the 7
remaining `|` bars are all match-pattern alternation (3 in
the Bin/Cmp/LAnd/LOr arm of `ex`, 4 in the
Local/Static/Assign/Ret/CallStmt arm of `st`); nested fn
items exactly {`ex`, `st`}; parameter use `funcs` 2; free
names exactly {`Expr`, `Stmt`, `Func`, `EXTERNS`,
`ROOT_VARIANTS`, `is_builtin`} (the `Expr::`/`Stmt::*`
variants, the `_` wildcard pattern, the fn's own name, the
pattern bindings, method names after `.`, the `::new`
method, the `matches!` macro -- an ident followed by `!`
is a macro, not a free name -- and the `std::collections`
path segments are not free names, rounds 159/162/163/164
lessons), so the module needs exactly one `use super`
statement (`use super::{Expr, Stmt, Func, EXTERNS,
ROOT_VARIANTS, is_builtin};` -- `is_builtin` is re-exported
at hbc.rs L179; EXTERNS is a thread_local already imported
by expr_ty.rs via super, and ROOT_VARIANTS is a thread_local
of the same kind); 0 labels, 0 `fresh_lbl`, never taken as
a value (every occurrence is followed by `(`). Call-site
map by full name over all of `src/` (comments+strings
stripped, definition excluded): ONE bare call, in hbc.rs
itself -- L22430 (codegen driver: `let mut byref_emit =
collect_byref_variants(funcs);`), qualified to
`collect_byref_variants::collect_byref_variants(...)`; no
import line exists anywhere (the call site lives in hbc.rs
itself); no `_helper` suffix (no same-named fn/module
anywhere). `mod collect_byref_variants;` at hbc.rs L151,
right after `mod concat_assigned_in;`. No prose update:
the only other mentions are the
cg_generic_call_builtins.rs:373 comment (no line pointer)
and the concat_assigned_in.rs:11 header prose, a dated
round-170 historical note with no line pointer; the docs
mentions are historical. hbc.rs: 28,239 -> 28,190 lines
(-49 net: 50 removed -- 1 comment + 48 fn + 1 trailing
blank -- 1 mod line added).

Coverage: PASS in both modes, before and after
(probe171.py, FAILURES: 0): 19 new run probes in
~/workspace/hr-gate171/probes/ -- one per walk arm
reachable by the checker (call, seq, cmp, land, lor,
lnot, idxcompound, set, index2/3/4, local, assign, ret,
print, foreach, foreachmulti, switch, fnamesplit
negative) -- plus the 21 round-169/170 controls -- exact
stdout in both modes with measured `.s` marker totals
(the `hbc_fn_<callee>__br<mask>:` variant-label
definitions: 1 per collected variant, 0 for fnamesplit;
flat alloc/strcpy/freestr totals, round-156 lesson (3));
probe directories byte-identical before vs after (incl.
`.s`, excl. `.bin`). The byref effect itself is proved by
the stdout plus the variant labels: a call carrying `@`
emits a second body `hbc_fn_<name>__br<mask>:` and the
callee re-stores through the borrowed pointer --
`p171-byref-call`: `setstr(@s)` reassigns the caller's
`"ab"` to `"xyz"`; `p171-byref-seq`: `(getlen(@s), 9)` ->
`9`, `"longer-string"`; `p171-byref-cmp/land/lor/lnot`:
`getlen(@s) == 7` under `==`, `.and.`, `.or.`, `.not.`;
`p171-byref-idxcompound`: `a[1] += getlen(@s)` -> `17`,
`17`, `"longer-string"` (see the checker gap below);
`p171-byref-set`: `(y := getlen(@s), y)` inline `:=`
(t1370 idiom); `p171-byref-index2/3/4`: `a[1,
getidx(@s)]` -> `20` / `22` / `42`, then `"indexed"`;
`p171-byref-local/assign/ret/print`: `getlen(@s)` as a
local init, an assignment RHS, a return value, a print
argument; `p171-byref-foreach/foreachmulti`: `setit(@s)`
in `for each v in a` / `for each x, y in a, b` bodies;
`p171-byref-switch`: one distinct callee per arm
(seta/setb/setc) -- all three variants collected
syntactically (case 1 never runs), and the runtime falls
through (t1541 precedent): case 2 runs, then otherwise
runs, so `"a B C"`; `p171-byref-fnamesplit`: the builtin
exclusion -- `hb_fnamesplit("/a/b/c.txt", @d, @p, @n, @e)`
works (stdout `"/a/b/ c .txt"`) with ZERO variant labels.

Findings (all PRE-EXISTING, none fixed in this round --
the move is verbatim; the gate proves byte-identical
behavior):
(1) MISSING Stmt::Try arm -- the sharpest find. The
walk's `st` has no `Stmt::Try` arm (`_ => {}` swallows
it), so `@`-calls in try/catch/finally bodies are never
collected, while the call sites still emit `call
hbc_fn_<callee>__br1`: the program compiles to `.s`
but the link fails with "simbolo no definido:
hbc_fn_sett__br1" (p171-byref-try.prg, catch + finally)
and likewise for a `@`-call in the try body itself
(`hbc_fn_setit__br1`, verified separately). The same
gap is in the checker-side `scan_byref_stmts` and in
`byref_names_in` -- all three byref walks lack Try.
The try probe is therefore a LINK-FAIL probe, not a
pass: it asserts compile rc=0, 0 variant labels, link
rc=1 with that symbol, identically before/after.
(2) The checker-side `scan_byref_expr` has NO
IdxCompound arm either, so a plain `local s := "x"`
followed by `a[1] += getlen(@s)` is rejected at check
time ("`@s` needs an owned string slot; `s` holds a
borrowed (rodata) string") -- the idxcompound probe
works around it with the concat widening (`s := s +
"y"`), which types `s` StrOwn from the declaration; the
collect arm itself works (variant emitted). The
`? a[9]` out-of-bounds constant index in the first try
probe was likewise a compile rejection (bounds folded
by the checker) -- the probe uses a variable index
`i := 9`.
(3) The Send arm has NO admissible probe: the parser
rejects `@` in a method-call argument list
("unexpected token At in expression", p171-byref-send
is a compile-rejection probe). (4) The Static arm has
NO admissible probe either: a static initializer must
be a literal (NIL / folded i64 / literal
float/logical/string / constant shared array), so no
Call can sit in a Stmt::Static init (p171-byref-static
is a compile-rejection probe). (5) Defensive arms with
NO admissible probe (round-169 precedent, documented,
not forced): the checker REJECTS `@s` inside a block
literal, so the BlockLit arm is unreachable for ByRef;
array elements must be integers or logicals in this
increment, so no Call carrying `@` can sit in an
ArrLit/HashLit. The EXTERNS exclusion has no probe (no
C extension handy); the other builtin exclusions
(__defaultnil, hb_default, fread, hb_threadjoin,
hb_mutex*, hb_threadonce) share the guard the
fnamesplit probe exercises.

Verified: build OK release, before (touch src/hbc.rs
only, build171-before.log 3m25s, 9 warnings, binary sha
bf1824ab... -- identical to the round-170 after binary,
tree unchanged since) and after (build171-after.log
1m32s, 9 warnings, binary sha 658d7d22...), cargo test
142/142 (cargotest171-before/after.log), hello
byte-exact (50 bytes) and t1711 byte-exact in both modes
(bytecheck171.log), instrument manifest 1993/1993 before
and after (header instrument true; results.tsv 1998
lines; rows identical before vs after modulo the
compiler header line), normal 1992/1993 before and after
(header instrument false; results.tsv 1998 lines; only
FAIL t230_registry_guard; rows identical before vs
after modulo the compiler header line), remote checked
at end: main has MOVED AGAIN -- b229508, 2 more commits
on top of c61b28d (TYPES-3 work, 2026-12-10: 9071c8f DBF
field type I of width 8, b229508 refresh
generated/relocations.txt; 9 commits ahead of 920a742)
-- no rebase or merge in this round; the next push must
rebase over b229508, not c61b28d (nor 920a742 or
72a9782). No commit, no push. Gate inputs and before
binary in ~/workspace/hr-gate171/. Assembler gate
583/583 PASS in both modes (list171.txt = list170.txt
561 + 22 probe171 probes; 450 .s instrument, 451 .s
normal, 0 differences). New note
docs/HBC-SPLIT-COLLECT-BYREF-VARIANTS-2026-12-10.md.
Label-collision audit (tools/audit_labels.py): 533
templates, 1564 occurrences, 0 collisions -- identical
to rounds 160-170; the moved fn emits no labels.
Accumulated unpushed patch: 13 modified files + 161 new
notes + 147 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,190 lines. Round 172 started (next
candidates by position, post-splice lines: the twins
`dyn_live_ck`/`dyn_live_cg` (L15719/L15722, 3 lines
each); `cg_expr`/`cg_stmts` remain the known blocked
cases; follow-up fix (not a move): the missing
Stmt::Try arm in the three byref walks --
collect_byref_variants, scan_byref_stmts,
byref_names_in -- plus the missing IdxCompound arm in
scan_byref_expr).
