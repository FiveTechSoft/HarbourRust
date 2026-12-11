# HBC-SPLIT-BYREF-NAMES-IN-2026-12-10

Round 169 (local, not pushed, 2026-12-10): the whole top-level
function `byref_names_in` moved to new `src/byref_names_in.rs`
(101 lines: 52-line header + 3-line fn-specific comment +
46-line fn). The fn (L15637-L15682, 46 lines by brace count)
is the syntactic walk over a body collecting the names passed
as `@x` anywhere (hk218): those locals need owned-capable
slots from the start, because the callee frees and re-stores
through the borrowed pointer. It carries TWO nested fn items,
`ex` (walks an `Expr`) and `st` (walks `Stmt`s), which move
WITH the body: `ex` recurses on itself and is called by `st`;
`st` recurses on itself. The 3-line fn-specific header comment
L15634-L15636 moves WITH the fn (round-167 precedent: it
documents this fn, not the batch); the splice removes comment
+ fn + trailing blank L15683, so exactly one blank (L15633)
remains between `expr_ty`'s close and the `concat_assigned_in`
comment (round-166/167 splice shape).

Audit (`~/workspace/hr-gate169/audit169.py`, AUDIT169 OK, 32
checks): braces 38/38 on the span (comment + fn, strings and
comments stripped); ZERO return / break / continue, so no
return-equivalence argument is needed at all (round-164/167
shape); ZERO closures -- the 7 `|` bars are all
match-pattern alternation (3 in the `Bin`/`Cmp`/`LAnd`/`LOr`
arm of `ex`, 4 in the
`Local`/`Static`/`Assign`/`Ret`/`CallStmt` arm of `st`);
nested fn items exactly {`ex`, `st`}; parameter use `stmts`
4; free names exactly {`Expr`, `Stmt`} (the `Expr::`/`Stmt::`
variants, the `_` wildcard pattern, the fn's own name, the
`r` pattern binding, method names after `.` and the
`std::collections` path segments are not free names, rounds
159/162/163/164 lessons), so the module needs exactly one
`use super` statement (`use super::{Expr, Stmt};`); 0 labels,
0 `fresh_lbl`, never taken as a value (every occurrence is
followed by `(`). Call-site map by full name over all of
`src/` (comments+strings stripped, definition excluded):
TWO bare calls, both in hbc.rs itself -- L21939 (layout:
`let byref_names_layout = byref_names_in(&f.stmts);`) and
L22051 (codegen: `let byref_names = byref_names_in(&f.stmts);`),
both qualified to `byref_names_in::byref_names_in(...)`; no
import line exists anywhere (the call sites live in hbc.rs
itself); no `_helper` suffix (no same-named fn/module
anywhere). `mod byref_names_in;` at hbc.rs L149, right after
`mod expr_ty;`. No prose update: the only other mention is
the `expr_ty.rs:8-10` header prose, a dated round-168
historical note with no line pointer; the docs mentions are
the round-167/168 notes, also historical. The `byref_names`
(no `_in`) occurrences elsewhere are a different identifier
-- the local variable / checker parameter -- and are
untouched. hbc.rs: 28,317 -> 28,268 lines (-49 net: 50
removed -- 3 comment + 46 fn + 1 trailing blank -- 1 mod
line added).

Coverage: PASS in both modes, before and after
(probe169.py, FAILURES: 0): 9 new probes in
~/workspace/hr-gate169/probes/ -- one per walk arm reachable
by the checker (Call/ByRef, pass-on, nested Call, If, While,
For, Bin, Index, numeric) plus a by-value negative control,
exact stdout in both modes with measured `.s` marker totals
(the owned-slot `hbc_strcpy` traffic: 3-4 in the byref string
probes, 0 in the numeric probes); probe directories
byte-identical before vs after (incl. `.s`, excl. `.bin`) +
10 round-168 controls. The byref effect itself is proved by
the stdout: a string local passed as `@s` MUST be an
owned-capable slot, because the callee frees and re-stores
through the borrowed pointer -- with a borrowed rodata slot
the re-store would corrupt or crash (`p169-byref-str`:
`setstr(@s)` reassigns the caller's `"ab"` to `"xyz"`;
`p169-byref-passon`: `outer(@s)` passes `@p` on to `inner`
(hk220); `p169-byref-nested`: `show(getlen(@s))` walks the
Call through `other => ex(other, out)`; `p169-byref-if`:
`setit(@s)` in the then-branch, `setit(@t)` in a never-run
`while .F.` body -- walked syntactically, `t` stays `"no2"`;
`p169-byref-num`: `bump(@n)` -> 12,12 then `bump(n)` ->
22,12; `p169-nobyref`: by-value `bump(n)` returns 12 but `n`
stays 2; `p169-byref-bin`: `getlen(@s) + 1` -> 8;
`p169-byref-index`: `a[getidx(@s)]` -> `a[2]` = 20;
`p169-byref-for`: `setit(@s)` in a for-body).
Defensive arms with NO admissible probe (round-151
precedent, documented, not forced): the checker REJECTS
`@s` inside a block literal ("`@s` names no visible
variable"), so the `BlockLit` arm of `ex` is unreachable
for ByRef; array elements must be integers or logicals in
this increment, so no Call carrying `@` can sit in an
`ArrLit`/`HashLit`. Harness slips while measuring: (1)
`endwhile` is not a keyword -- `while` loops end with
`enddo`; (2) a by-value string call MOVES the string, so
the negative control is numeric (`bump(n)`), not a string
call followed by `? s` (use of moved value).

Verified: build OK release, before (touch src/hbc.rs only,
build169-before.log 1m28s) and after (build169-after.log
1m23s), 9 warnings identical in both (before binary sha
0198d85a..., identical to the round-168 after binary since
the tree was unchanged; after binary sha 1db7b8ca...),
cargo test 142/142 (cargotest169.log), hello byte-exact
(50 bytes) and t1711 byte-exact in both modes
(bytecheck169.log), instrument manifest 1993/1993 before and
after (header instrument true; results.tsv 1998 lines = 5
header + 1993 rows; rows identical before vs after modulo
the compiler header line), normal 1992/1993 before and after
(header instrument false; results.tsv 1998 lines; only FAIL
t230_registry_guard; rows identical before vs after modulo
the compiler header line), remote verified at end: 920a742,
no changes; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate169/.
Assembler gate 549/549 PASS in both modes (list169.txt =
list168.txt 540 + 9 probe169 probes; 418 .s instrument,
419 .s normal, 0 differences). New note
docs/HBC-SPLIT-BYREF-NAMES-IN-2026-12-10.md. Label-collision
audit (tools/audit_labels.py): 533 templates, 1564
occurrences, 0 collisions -- identical to rounds 160-168;
the moved fn emits no labels. Harness slips: (1) the first
audit run failed 4 of its own checks -- `HashSet::new`
counted as a free name (the method check only handled `.`
calls, not `::` methods), the bare-call count included the
definition line (round-168 lesson (2) in the audit's own
per-line method), and the live-line-pointer check scanned
the docs notes (dated historical records, not live
pointers) -- audit-script miscounts, fixed before the move;
(2) move169.py's post-splice `comment-only-7-after` check
failed with 8 -- the count missed the new `mod
byref_names_in;` line itself (same class as round 168's
post-hoc fix); the tree was correct (all other 45 checks
PASS), and the full post-splice verification re-run as
verify169.py (VERIFY169 OK, 20 checks); move169.py was NOT
re-run. Accumulated unpushed patch: 13 modified files +
159 new notes + 145 new modules; real figure hbc.rs 52,081
(HEAD) -> 28,268 lines. Round 170 started (next candidates
by position, post-splice lines: `concat_assigned_in`
(L15723, 30 lines, carries TWO nested fn items
`owned_assign`/`st` that move with the body), then
`collect_byref_variants` (L15755, 48 lines, nested fns `ex`
/`st`); the twins `dyn_live_ck`/`dyn_live_cg` (L15717/L15720,
3 lines each) remain the smallest fallbacks;
`cg_expr`/`cg_stmts` remain the known blocked cases).
