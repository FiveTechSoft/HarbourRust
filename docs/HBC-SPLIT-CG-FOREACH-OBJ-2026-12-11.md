# HBC-SPLIT-CG-FOREACH-OBJ-2026-12-11

Round 208: `cg_foreach_obj` moved whole from `src/hbc.rs` to a
new module `src/cg_foreach_obj.rs` (269 lines, measured), same
shape as rounds 166-207 (one module per fn, shared module/fn
name, free names via `super::`).

## What moved

Pre-move geometry re-measured on the current tree (1a92ed0 +
rounds 201-207 uncommitted, hbc.rs 27,705 lines): CgFrame enum
L17327 (stays), bigmul_guard wrapper L17329 (stays), LIT_ORIGIN
thread_local! L17330 (stays), blanks L17331-L17332 (stay; the
double blank left by the round-207 splice), the ten-line header
comment L17333-L17342 (moves with the fn), the
`#[allow(clippy::too_many_arguments)]` line L17343 (moves), fn
cg_foreach_obj L17344-L17565 (222 lines); fn cg_stmts L17567
(next candidate, stays). Post-splice: `mod cg_foreach_obj;`
after `mod ovf_stmt_end;` (L183), cg_stmts now L17335. hbc.rs:
27,705 -> 27,473 lines (-232 net: 233 comment+allow+fn lines
removed plus 1 mod line). The splice leaves three consecutive
blank lines where the comment+fn stood (the two pre-existing
blanks plus the blank below the fn); left as is, like the
double blanks before it.

The fn emits the object FOR EACH enumeration protocol:
fully-custom (__enumStart/__enumSkip/__enumStop, stop on every
exit -- natural, `exit`, .F.-start) or Harbour's default DATA
enumerator (DATA casillas in declaration order, inherited
first, 1-based counter, DESCEND reversed; a custom __enumStart
gates the loop but its value is replaced by the DATA load; a
custom __enumStop runs on exit). The loop variable is retyped
to a hidden slot for the loop, so the pre-loop value survives
(a string payload is cloned, a pre-loop array is cloned into
the hidden slot and freed on exit); x:__enumindex() is the
hidden 0-based counter. Hidden slot reservation is in lockstep
with the layout_locals ForEach arm.

Audit (~/workspace/hr-gate208/audit208.py, AUDIT208 OK): single
contiguous fn span; 0 return/break/continue in code (the word
"return" occurs once in a body comment, "its return gates the
loop" -- the audit strips `//` comments before the word checks,
round-119 lesson); braces 93/93; 14 closures (`|v|` x7, `|c|`
x7) capturing only parameters, body locals and the
thread-locals, moving verbatim inside the fn; free names are
the types CgFrame / CgLocal / Expr / Sig / Stmt / Target / Ty,
the fns cg_expr / cg_stmts / fresh_lbl / method_lookup (all
still in hbc.rs, resolve via `super::` -- a child module may
use a private item of its parent), the thread-locals CLASSES /
ENUM_OBJ_EMIT / ENUM_SYNTH_SEND, and the already-extracted
sibling modules cg_dyn_clone_if_str / cg_dyn_free_old /
expr_ty (imported via `use super::{...}` so the qualified call
sites stay verbatim). cg_stmts is mutually recursive with this
fn (it calls cg_stmts for the loop body; cg_stmts calls it for
the ForEach statement), which is fine across modules. Label
templates emitted: the loop labels (.Lfec def appears twice in
source -- custom arm and default arm, mutually exclusive at
codegen time -- .Lfee and .Lfes once each) and the array-clone
labels (.Lfosarr, .Lfdarr, once each). One call site, in
cg_stmts inside hbc.rs (L18328 pre-splice, L18096
post-splice), qualified to the module path (round-200
precedent): `cg_foreach_obj::cg_foreach_obj(...)`; no call
sites in other modules (one comment mention in
cg_dyn_clone_if_str.rs). One audit-check slip corrected during
the round: the first label check expected exactly one .Lfec
def in source; there are two (one per arm) -- re-measured, not
assumed.

Verbatim: 0 lines different (inverse check in move208.py,
BEFORE writing hbc.rs -- round-122 lesson).

## Coverage: PASS in both modes, before and after

probe208.py, PROBE208 OK; probe208-before/ vs probe208-after/
byte-identical excluding .bin/.exe/.run per the round-129
lesson: 371 probes (8 new p208 + 363 controls p207...p169).
New probes (~/workspace/hr-gate208/probes/, markers measured
on the before binary with measure208.py, mode-stable; label
DEFINITIONS, round-135 lesson; markers are the .Lfec/.Lfee/
.Lfes loop-label defs, the .Lfosarr/.Lfdarr array-clone label
defs and `call hbc_darrclone` -- the custom arm has no .Lfdarr
def and 2 darrclone calls, the default arm 1 .Lfdarr def and
3):

- p208-custom (full custom protocol, x:__enumindex() 0-based,
  stop runs, pre-loop "keepme" restored): 1/1/1/1/0 defs,
  2 darrclone; prints 10 0 / 20 1 / 30 2 / stop / keepme.
- p208-custom-nostop (custom start/skip, no stop, EXIT at
  index 2): 1/1/1/1/0, 2 darrclone; prints start ran, lDes =
  .F. / 0 => 99 / skip ran / 1 => 77 / skip ran / 2 => 77.
- p208-default (default enumerator over string DATA a/b/c):
  1/1/1/1/1, 3 darrclone; prints 1 => A / 2 => B / 3 => C /
  after NIL.
- p208-default-descend (default enumerator DESCEND over
  numeric DATA): 1/1/1/1/1, 3 darrclone; prints 3 => 30 /
  2 => 20 / 1 => 10.
- p208-default-stop (default enumerator + custom __enumStop,
  EXIT after the first item, stop still runs): 1/1/1/1/1,
  3 darrclone; prints 1 / stop ran / after.
- p208-empty-custom (custom start returns .F.; skip never
  runs, stop runs, "keepme" restored): 1/1/1/1/0,
  2 darrclone; prints start / stop / after keepme.
- p208-restore-array (pre-loop array value cloned into the
  hidden slot and restored): 1/1/1/1/0, 2 darrclone; prints
  1 / A 9 9.
- p208-startgate (custom __enumStart returning .F. gates the
  default enumerator; body never runs): 1/1/1/1/1,
  3 darrclone; prints start ran / end.

## Assembler gate 897/897 PASS in both modes

gate208.sh/list208.txt: the 889-program list of round 207 plus
the 8 new p208 probe files, appended (not sed-renamed,
round-206 lesson); 713 with .s in --instrument, 715 in normal,
0 differences; before binary 06e6e694... (the round-207 after
binary, rebuilt from the current tree with a full `touch`
rebuild and compared -- same sha, tree unchanged between
rounds) -- after ce607f16... Every path in the list was
checked to exist from the repo root: the absent ones are the
same ten pre-existing entries as round 207 (nine p181/p184
probe paths plus tests/t184_md_lit_read.prg) -- all
both-sides-absent, identical per the round-56 lesson. Extra
identity gate over the object-FOR-EACH test directory
(list208-foreach.txt, tests/foreach-obj-linux/*.prg, 56
programs): 43 with .s, 0 differences in both modes.

## Verification

Verified: build OK 1m34s rustc 1.100.1, 9 warnings
(build208-after.log; full rebuild via `touch src/*.rs`,
round-129 lesson), cargo test 142/142 (cargotest208.log),
hello byte-exact (50 bytes), t1711 (41 bytes), t1523
(73 bytes), t1534 (26 bytes) in both modes (bytecheck208.log),
label audit 0 collisions (539 templates, 1600 occurrences --
unchanged vs round 207; the new module header mentions no
label template), instrument manifest 2010/2010 row-audited
(header instrument true; results.tsv 2015 lines = 5 header +
2010 rows, all pass=true), normal 2009/2010 (header instrument
false; 2015 lines; 2009 rows pass=true, only FAIL
t230_registry_guard). Remote verified at start (5b76d65) and end: the remote MOVED
during the round to 23ec8f9 ("Fold literal string joins in
SWITCH CASE labels"); no rebase or merge -- the next push is
prepared with a rebase over 23ec8f9. No
commit, no push.

Gate inputs and before binary in ~/workspace/hr-gate208/.
On top of 1a92ed0 (remote main now 23ec8f9), uncommitted:
8 modified files (src/hbc.rs, src/cg_bin_expr.rs,
src/cg_cstr_dyn.rs, src/cg_hb_cstr.rs,
src/cg_index_builtins.rs, src/cg_str_dyn_helper.rs,
src/cg_str_hbntos.rs, src/cg_cell_inc_builtins.rs) + 8 new
modules + 8 new notes (24 git status entries; gen/ ignored).
Rounds keep accumulating locally; the next push is prepared
with a rebase over remote main (now 23ec8f9). Round 209 candidate:
cg_stmts (now L17335, ~3,457 lines to collect_blocks_expr
L20793 -- the statement dispatcher, needs its own arm-by-arm
study like the cg_expr_inner rounds; the next plain top-level
fn after it is collect_blocks_expr L20793).
