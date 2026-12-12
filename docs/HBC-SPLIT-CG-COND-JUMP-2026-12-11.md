# HBC-SPLIT-CG-COND-JUMP-2026-12-11

Round 231: the whole top-level fn `cg_cond_jump`
(622 lines) plus its three-line header comment moved
from `src/hbc.rs` to a new module
`src/cg_cond_jump.rs` (693 lines, measured), same
method as rounds 14-230, one-module-per-fn as in rounds
166-200 and 230. Local only, on top of bfe6bb1 (rounds
201-225, already pushed as remote 25a4e22; rounds
226-230 accumulated uncommitted): no commit, no push,
no rebase, no merge.

## Choice

Giants re-measured on the post-230 tree (hbc.rs 22,708
lines): type_expr 3,302 (L6062-L9363), parse_stmts
2,494 (L1264-L3757), real_main 1,420 (L20755-L22174),
cg_stmts 1,282 (L14696-L15977), cg_cond_jump 622
(L14054-L14675); check_stmts 935/14 still has no clean
contiguous run (Assign 191 with one loop continue,
SendStmt..Print, ForEach 307 and AAdd 99
continue-blocked).

cg_cond_jump, deferred in round 230, was studied and
chosen: it is the smallest remaining giant and a whole
top-level fn, so the split is clean despite its 8
recursive self-calls (they stay unqualified inside the
module) and its five importing sibling modules plus
one hbc.rs call site (all qualified to the module
path; the sibling `use super::{cg_cond_jump, ...}`
imports are unchanged and now name the module).

## What moved

The whole fn and its fn-specific three-line header
comment, verbatim: the body keeps its original indent
(no dedent; indent histogram {0: 2, 4: 7, 8: 36,
12: 188, 16: 155, 20: 71, 24: 112, 28: 47, 32: 4}),
no blank lines, no multiline-string continuations.
The only changed line is the signature, which gains
`pub(crate)`. The inverse check in move231.py compares
0 lines different BEFORE writing hbc.rs. The CgFrame
comment after the fn stays in hbc.rs. The module
header contains no hbc.rs line numbers.

Post-splice: `mod cg_cond_jump;` after
`mod cg_print_items;` (L207). Call sites qualified to
the module path (module and fn share the name,
round-200 precedent): one in hbc.rs and six in
cg_dynchain (1), cg_iif (1), cg_land_lor_cmp (1),
cg_lnot_dyn (1) and cg_stmt_if_while (2) -- those five
files are the extra modified files this round, one
line each except cg_stmt_if_while with two. hbc.rs:
22,708 -> 22,083 lines (-625 net: 622 fn lines, the
3 comment lines and 1 of the 2 surrounding blank
lines removed, 1 mod line added).

Audit (~/workspace/hr-gate231/audit231-before.log):
3 return (owned-Dyn path, immediate-rhs and
scalar-slot-rhs integer compares), 0 break, 0
continue; braces 155/155; closures capture only
parameters and locals. Free names via super::: types
CgLocal, CmpOp, Expr, Sig, Target, Ty; fns
aview_scratch, cg_expr, cg_f64_load, cg_f64_operand,
cg_i64_tagged, fresh_lbl, num_temps; sibling modules
cg_str_cmp_inline, cg_str_contains, cg_value,
dyn_expr_owned, expr_ty, shared_local, timestamp
(qualified at the use sites); thread-locals
CURDIR_LINUX_NATIVE, DBF_USED. The thread-locals stay
defined in hbc.rs (shared with other fns; none is
exclusive to this cluster, so none moves with it).

The fn emits a conditional jump to true_label for
every condition shape the checker accepts: owned Dyn
comparison operands materialized in frame scratch with
a TRY landing pad (recursive re-entry on the
materialized pair), logical literal / .not. / .and. /
.or. (recursive), NIL against string/date and
DArr2/DArr3 casilla against NIL folds, the
CurDir-native contains scan, Dyn against string
dispatch, Dyn numeric boxing and tag-dispatch
equality/ordering, string compares (inline borrowed,
helper with owned temporaries), array/hash identity
==, NumLocal int/float split (recursive on both
typings), F64 ucomisd with NaN guards, the integer
immediate / scalar-slot / generic compare, and the
logical-value fallthrough (Dyn via hbc_dyn_to_log).

## Verification

Coverage: PASS in both modes, before and after
(probe231.py, PROBE231 OK; probe231-before/ vs
probe231-after/ byte-identical excluding .bin, diff 0
lines; probe logs identical): 674 probes (17 new p231
+ 657 controls). New probes (markers measured on the
before binary, mode-stable; hbc_str_eq/xeq/cmp,
hbc_dyn_eq/dynxcmp/dynxeq_dd, freestr, ucomisd,
hbc_dyn_to_log and float_release call counts plus
exact raw stdout with 231-specific strings): int-imm
(immediate rhs, ==), int-var (scalar-slot and generic
rhs, while), logic (literal, .and./.or./.not./!,
nested), str (borrowed eq/==/ordering/#, $ contains),
strtmp (owned temporaries, contains), dyn-str (Dyn
vs string both orientations, ==, NIL casilla),
dyn-num (Dyn vs int/float), dyn-dyn (ordering,
equality, ==, NIL=NIL), float (ucomisd scalar-slot
and generic), numlocal (int/float split), nil
(string/date vs NIL both orientations), ident
(DArr/hash == identity), casilla (DArr2 child vs
NIL), owned (owned Dyn call operands, string and
numeric), iif-while (cg_iif and cg_stmt_if_while call
sites), date-bool (date and bool compares) and
dynlog (Dyn logical value, .not., .or.).

Assembler gate 1261/1261 PASS in both modes (989 with
.s in --instrument, 991 in normal, 0 differences; list
231 is the 1244 of round 230 plus the 17 p231 probes
appended; a .s absent on both sides counts as
identical, *.stdout excluded). Before binary
66d564de... (the post-230 tree, rebuilt with a full
touch, same sha as the round-230 after binary), after
4cb71a9d...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged before/after --
tools/audit_labels.py on both trees), instrument
manifest 2010/2010 (header instrument true;
results.tsv 2015 lines), normal 2009/2010 (header
instrument false; 2015 lines; only FAIL
t230_registry_guard, the instrument-only guard, not
fixed).

Remote verified 25a4e22 at start and end, unmoved
during the round; no rebase or merge. No commit, no
push. Gate inputs, before-tree copy (rsync excluding
target/.git/gen) and before binary in
~/workspace/hr-gate231/. On top of bfe6bb1,
uncommitted: 7 modified files (src/hbc.rs,
src/cg_dynchain.rs, src/cg_iif.rs,
src/cg_is_output_call.rs, src/cg_land_lor_cmp.rs,
src/cg_lnot_dyn.rs, src/cg_stmt_if_while.rs) + 6 new
modules + 6 new notes (19 git status entries; gen/
ignored). Rounds keep accumulating locally; the next
push is prepared with a rebase over remote main (now
25a4e22) and Antonio's direct order in chat.

Next candidates, re-measured on the post-move tree
(hbc.rs 22,083 lines): cg_stmts 1,282 at
L14071-L15352 is the smallest remaining giant (a
tramo of it, or the whole fn); then real_main 1,420
at L20130-L21549, parse_stmts 2,494 at L1265-L3758,
type_expr 3,302 at L6063-L9364. Inside check_stmts
(935 lines, 14 arms, L10724-L11658) still no clean
contiguous run: Assign (191, 1 continue),
SendStmt..Print, ForEach (307) and AAdd (99) stay
continue-blocked.
