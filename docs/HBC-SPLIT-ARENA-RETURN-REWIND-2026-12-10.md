# HBC-SPLIT-ARENA-RETURN-REWIND-2026-12-10

Round 197 (local, not pushed, 2026-12-10): the whole top-level
function `arena_return_rewind` moved to new
`src/arena_return_rewind.rs` (123 lines: 106-line header + 1
blank + the 2-line comment + the 14-line fn). The fn
(L17106-L17119, 14 lines by brace count) rewinds loop arena
slots across a return: early `if marks == 0 { return; }`
(the non-arena identity -- no emitted instructions), the
f64/non-f64 save push (`sub $16, %rsp` + the return-value
pair: `movsd %xmm0, (%rsp)` / `mov %rdi, 8(%rsp)` for f64,
`mov %rax, (%rsp)` / `mov %rdx, 8(%rsp)` otherwise), the
`for _ in 0..marks` loop emitting one `call hbc_arena_rewind`
per mark, and the f64/non-f64 restore push. Its 2-line
comment L17104-L17105 DOES move with it: the comment
documents this fn (lesson 190 -- "The result is already
evaluated and follows the normal return ABI" + "No pending
arena marks means no emitted instructions (non-arena
identity)" name the result-evaluated ABI and the marks==0
identity, which belong to this fn, not to the `CgFrame` enum
above it and not to `expr_may_raise_or_call` below it). The
splice removes the blank (L17103) + the comment + the fn =
17 lines, leaving exactly one blank (L17120) between the
enum (L17102) and the `expr_may_raise_or_call` comment
(L17121). One mod line added after `mod cg_persistent_store;`
(hbc.rs L171): `mod arena_return_rewind;`. hbc.rs: 27,696 ->
27,680 lines (-16 net).

Audit (`~/workspace/hr-gate197/audit197.py`, AUDIT197 OK,
63 checks): braces 7/7 code-only (strings stripped first,
lesson 190); ONE `return` in the span (word-boundary regex,
lesson 119) -- the early `if marks == 0 { return; }`,
internal to the fn's OWN body, so a whole-fn verbatim move
preserves it (precedent 186: a return internal to the moved
fn's own body is kept; both `return;` there were the last
statement of their static `if`, no `match`/`=>` in the
span); ZERO `break`, ZERO `continue`, ZERO closures (no
`|` at all in the span), the word `match` is ABSENT, ZERO
`=>`, ZERO nested fn items. Free names: NONE beyond the
signature types (`usize`, `bool`, `String` -- all prelude),
so the module needs NO import line. Labels: the fn emits
NO labels at all -- no dot-labels, no numeric labels, no
`fresh_lbl`; the only runtime call is the fixed `call
hbc_arena_rewind` (once per mark, inside the for loop). The
audit passed first pass except one own wrong pointer: the
`expr_may_raise_or_call` fn is at L17127, not L17136 as
first written -- corrected, then AUDIT197 OK. It is called
from 4 sites, all qualified to the module path (round-160
lesson (2)): `arena_return_rewind::arena_return_rewind(...)`,
now at hbc.rs:17987 (static-array return, f64=false),
17999 (F64 return, f64 = !dynret), 18073 (general-value
return, f64=false), 18082 (bare-RETURN branch, f64=false),
all in the Stmt::Ret handling of cg_fn, all with
`pending_marks` = count of Loop frames with Some. No other
src file calls the fn (`cg_persistent_store.rs` mentions
the name in prose only). No prose comment in hbc.rs
mentions the name besides the def and the 4 sites.

MOVE197: the first run ABORTED pre-write on one wrong
post-check index (the mod-anchor: `new.insert(170, ...)`
lands the new mod line BEFORE `mod cg_persistent_store;`,
not after it -- the tree was intact, lesson 122 working as
designed); corrected to insert at 171 (after store) with
the anchor checks at 169/170/171, then MOVE197 OK, all
checks pass. The module is 123 lines. The splice was
verified directly with sed/grep (lesson 125): `mod
arena_return_rewind;` at hbc.rs:172, exactly one blank at
L17104 between the `CgFrame` enum (L17103) and the
`expr_may_raise_or_call` comment (L17105), call sites at
17987/17999/18073/18082.

Coverage (`~/workspace/hr-gate197/probes/`, probe197.py,
PROBE197 OK, 254 probes x 2 modes -- 9 new + 245
round-196/195/194/193/192/191/190/189/188/187/186/185/184/
183/182/181/180/179/178/177/176/175/174/173/172/171/170/
169 controls, verified on the before binary first, then on
the after binary). Markers are counted in the `work`
segment (`hbc_fn_work:` .. `.Lret_work:`) -- whole-file
counts are polluted by the runtime helpers appended to
every .s, so segment counts are the discriminating ones
(measured first with measure197.py on the before binary).
Segment markers: `call hbc_arena_rewind` = loop-end
rewinds (1 per arena loop in Work) + return-path rewinds
(marks per RETURN site); `call hbc_arena_mark` = 1 per
arena loop header; the non-f64 and f64 save/restore
blocks; `call hbc_float_new` (the Dyn-boxing of an F64
return); `call hbc_alloc` (0 in Work: the array
materialization emits `hbc_valloc`); `movq $3, (%rax)` /
`mov $3, %edx` (the Arr materialization, k=3). All four
call sites and both `f64_result` values are pinned:
p197-ret-i64 (FOR loop, `return Asc(s)` -- site 18089,
marks=1: rewind 2, mark 1, save-i64 1, restore-i64 1, f64
0/0, prints 65), p197-ret-f64 (FOR loop, `return
Len(s)*1.5` -- site 18015, dynret=false so f64=true:
rewind 2, mark 1, save-f64 1, restore-f64 1, i64 0/0,
prints 105001.5), p197-ret-nil (FOR loop, `return nil` --
site 18098, marks=1: rewind 2, mark 1, save-i64 1,
restore-i64 1, prints NIL), p197-ret-arr (FOR loop,
`return a` with `local a:={10,20,30}` -- site 18003,
marks=1: rewind 2, mark 1, restore-i64 1, movq3 2, mov3edx
2 -- two Arr materializations: the in-loop return and the
trailing `return a`; the save-i64 block is 0 here because
the Arr branch's own `add $16, %rsp` and the rewind's
`sub $16, %rsp` cancel in a peephole fold, so the save has
no preceding `sub $16` line, while the restore block
survives intact; prints 20, i.e. `r[2]`), p197-ret-nested
(two nested FOR loops, each with its own concat-routed
slot -- marks=2 at the inner return: rewind 4 = 2 loop-ends
+ 2 return-path, mark 2, save-i64 1, restore-i64 1,
prints 67), p197-ret-while (DO WHILE loop, `return Asc(s)`
-- site 18089 via the While frame: rewind 2, mark 1,
save-i64 1, restore-i64 1, prints 65), p197-ret-foreach
(FOR EACH loop, `return Asc(s)` -- site 18089 via the
Foreach frame: rewind 2, mark 1, save-i64 1, restore-i64 2
-- the foreach epilogue emits a second restore block,
prints 65), p197-ret-zero (control, plain `return 42` with
no loop at all -- marks=0 identity: all markers 0, prints
42), p197-ret-dynf64 (FOR loop, `return Len(s)*1.5` under
an `if i==1`, plus a trailing `return nil` -- the bare
return unifies the fn's ret to Dyn, so at site 18015
dynret=true and f64_result=false: rewind 2, mark 1,
save-i64 1, restore-i64 1, float_new 1 for the boxing, f64
0/0, prints 105001.5). The arena idiom comes from
tests/arena/programs/for-0.prg: `local
s:=Replicate("A",70000)+"B"` inside the loop routes the
arena slot, so a RETURN inside the loop has marks>=1.

Branches without an admissible probe, documented not
forced (lesson 184/192): none -- every call site and both
`f64_result` values have a probe above; the marks==0
identity is pinned by p197-ret-zero.

Gate (`~/workspace/hr-gate197/gate197.sh`, list197.txt =
list196.txt + the 9 new probes, 813 programs): instrument
813 programs, 629 with .s, 0 differences; normal 813
programs, 631 with .s, 0 differences. Build OK (9 warnings,
as after round 11), cargo test 142/142, hello and t1711
byte-identical before/after in both modes. Full manifest:
instrument 1993/1993 (gen/linux-full-instrument-r197,
results.tsv 1993 rows, header instrument true); normal
1992/1993 (gen/linux-full-normal-r197, results.tsv 1993 rows,
header instrument false) -- only t230 fails, the known
instrument-only guard, not a regression. Label audit
(tools/audit_labels.py): 533 templates, 1564 occurrences,
0 brute-force, 0 syntactic collisions (unchanged -- the
rewind helper emits no labels, it only moves files).

Next candidate (round 198): `expr_may_raise_or_call`
(L17111-L17164 post-move, 54 lines): the fn immediately
following the moved one, a whole-fn move. Its span has 6
`return`s (all inside the fn's own match arms -- a whole-fn
verbatim move preserves them, precedent 186, but the
round-198 audit must verify each, and the `|v|` closure's
captures: `|t: Ty|` captures nothing), 2 `match` words,
10 `=>`, 0 dot-labels, braces 14/14, free names `expr_ty`,
`cg_memvar_put`, `Ty` plus the signature types (`CgLocal`,
`Expr`, `Sig`). The `|` counts are noisy -- `Ty::A | Ty::B`
alternations in match arms are not closures (lesson 194).
