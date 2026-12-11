# HBC-SPLIT-CG-STMT-ARRSET-2026-12-11

Round 220: the ArrSet family ArrSet..ArrSet4 (4 arms, 408
lines) of `cg_stmts` moved together from `src/hbc.rs` to a
new module `src/cg_stmt_arrset.rs` (479 lines, measured),
same method as rounds 14-219. Twelfth and last arm
extraction from `cg_stmts`, the statement dispatcher.

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-219 uncommitted, hbc.rs 25,716 lines): fn
cg_stmts L17346-L19033 (1,688 lines, 28 top-level match
arms). ArrSet L18622-L18890 (269), ArrSet2 L18891-L18939
(49), ArrSet3 L18940-L18983 (44), ArrSet4 L18984-L19029
(46); the hash replacement arm ends L18621 above and the
match closes L19030 below. No arm in the span carries a
guard. Post-splice: `mod cg_stmt_arrset;` after
`mod cg_stmt_hash;` (L195), a single or-pattern
replacement arm at L18623 where ArrSet stood, cg_stmts now
L17347-L18627 (1,281 lines, 25 top-level arms). hbc.rs:
25,716 -> 25,310 lines (-406 net: 408 arm lines removed, 1
replacement arm and 1 mod line added).

The single or-pattern replacement arm preserves match
order and exhaustiveness exactly. A `handles` guard would
break exhaustiveness: cg_stmts has no wildcard arm
(round-209 lesson).

407 lines are code (indent 12-36) and dedent four spaces;
the one blank line moves as-is and the span carries no
multiline-string continuations, so the emitted assembler
is unchanged. The inverse check in move220.py re-indents
and compares 0 lines different, BEFORE writing hbc.rs
(round-122 lesson).

ArrSet covers child overwrite on an array of dynamic
arrays (literal child built fresh, variable child copied
or moved, old child freed once after the new value
exists), element overwrite on an array of strings (value
first, rodata copied, owned moved, old owned copy freed
once), the shared module array cell store (RHS first, then
index, then the tag guard and bounds; root loaded after
both), the scalar store into a Dyn-held array (RHS tagged
first, tag guard before the count word, old owned payload
freed once), the hash store h[k] := v (value first, then
key, both waiting across the hput call, owned temporaries
freed after), and the dynamic array write (value first,
bounds from the slot word, borrowed Dyn values cloned at
the boundary, the owned pair guarded across the index
evaluation). ArrSet2, ArrSet3 and ArrSet4 walk two, three
and four index levels with a bounds check per level, the
innermost store landing in the owner's cell; out of range
at any level is the clean bound error.

Audit (~/workspace/hr-gate220/audit220.py, OK): 0
return/break/continue in code (comments stripped), braces
98/98 without strings, 11 closures capturing only arm
parameters and locals. Free names via super::: types
CgFrame/CgLocal/Expr/Sig/Stmt/Target/Ty, fns
cg_dyn_int_trunc/cg_expr/cg_hash_key/cg_i64_tagged/
cg_loaded_int_trunc/cg_sarr_store/fresh_lbl/is_sarr,
thread-locals CURDIR_LINUX_NATIVE/ENUM_ARRBASE_USED,
sibling modules cg_dbf_scalar_container/
cg_dyn_clone_if_str/cg_dyn_stack_release/
cg_persistent_scalar/cg_value/dyn_expr_owned/expr_ty/
module_static. Seven dispatcher parameters the arms do not
use are underscore-prefixed in the new fn signature so the
warning count stays at 9 (label is shadowed by a local
binding inside the span, so the parameter itself is
unused).

## Verification

Coverage: PASS in both modes, before and after
(probe220.py, PROBE220 OK; probe220-before/ vs
probe220-after/ byte-identical excluding .bin/.exe/.run):
512 probes (12 new p220 + 500 controls). New probes
(markers measured on the before binary, mode-stable;
bound/freestr/strcpy/hput/alloc/float_release/
dyn_to_i64/aux_push call counts): arrset-int
(10/9/-5/3), arrset-mixed (hi/.F./NIL/5), arrset-dyn-val
(st/42/.T.), arrset-child-lit (8/3/3/7/6),
arrset-child-var (6/2/1), arrset-strarr (zz/qw/lit),
arrset-hash (2/7/2), arrset2 (1/31/30/4),
arrset2-str-dyn (new/var/w), arrset3 (30/60/8), arrset4
(7/9/NIL), arrset-loop-idx (91/40). A Dyn RHS, an
owned-concat RHS and a Dyn index into a Dyn-held array are
checker-rejected from .prg probes ("storing into a cell of
a dynamic array takes an integer, logical, string or NIL
value in this stage"; "array index must be an integer"),
and a mixed literal's cells are likewise rejected, so
those branches are covered only by the assembler gate; the
Dyn-held store is reached via an uninitialized local
assigned an array literal.

Assembler gate 1038/1038 PASS in both modes (854 with .s
in --instrument, 856 in normal; list 220 is the 1026 of
round 219 + the 12 p220 probes appended, not sed-renamed;
the 10 absent paths are the same pre-existing ones).
Before binary 8f70282c... (the round-219 after binary,
rebuilt with a full touch, same sha), after d7f0cb77...

Build OK (full rebuild via touch src/*.rs), 9 warnings,
cargo test 142/142, hello byte-exact (50 bytes), t1711
(41 bytes), t1523 (73 bytes), t1534 (26 bytes) in both
modes, label audit 0 collisions (539 templates, 1600
occurrences, unchanged vs round 219 — the moved span
relocates verbatim with its 16 label templates / 53
occurrences, the new header mentions none and the
replacement arm adds none), instrument manifest 2010/2010
(header instrument true; results.tsv 2015 lines, 2010
rows pass=true), normal 2009/2010 (header instrument
false; 2015 lines; only FAIL t230_registry_guard).

Remote verified 9a41a10 at start and end, unmoved during
the round; no rebase or merge. No commit, no push. Gate
inputs and before binary in ~/workspace/hr-gate220/. On top
of 1a92ed0, uncommitted: 8 modified files + 20 new modules
+ 20 new notes (48 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 9a41a10).

Next candidates, re-measured on the post-move tree
(hbc.rs 25,310 lines): cg_stmts is down to 1,281 lines /
25 arms, of which only Assign (504 lines, L17986, 19
`continue` to the cg_stmts loop) and AAdd (128 lines,
L18490, 1 `continue`) remain inline — neither separable
whole verbatim; extracting them needs a continue-to-status
transformation, a separate non-verbatim study. The other
giants of hbc.rs (top-level fn spans to the next top-level
item): type_expr 4,405 lines at L5903,
funcs_have_shared_arrays 3,096 at L19579, parse_stmts
2,468 at L1181, check_stmts 2,258 at L11574, real_main
1,411 at L23405, then cg_stmts itself, cg_cond_jump 623
at L16219 and cg_print_items 498 at L16842. The round-48
figures for type_expr/parse_stmts/check_stmts are obsolete.
