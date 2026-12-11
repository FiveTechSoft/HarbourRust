# HBC-SPLIT-CG-STR-CONTAINS-2026-12-10

Round 191 (local, not pushed, 2026-12-10): the whole top-level
function `cg_str_contains` moved to new
`src/cg_str_contains.rs` (78 lines: 68-line header + 1 blank +
the fn's own 5-line comment + the 4-line fn). The fn
(L15987-L15990, 4 lines by brace count) is the `$`
containment scan emitter (oracle hk341): needle in rax/rdx,
haystack in rcx/r8, result 0/1 in rax; empty needle or needle
longer than the haystack is .F. (measured); case-sensitive
byte compare. Its own 5-line comment ("// `$` containment
scan (oracle hk341) ... // adds no ABI surface (no helper
symbol, no canary needed).") moves WITH the fn (round-186
precedent; lesson 190: the comment documents
`cg_str_contains` itself, not the fn above it -- it landed
directly above `fn cg_str_contains` after the round-190
splice). The trailing blank L15991 is SPLICED with the fn,
so 10 lines are removed (comment 5 + fn 4 + blank 1) and 1
mod line added. `mod cg_str_contains;` at hbc.rs L167, right
after `mod cg_str_cmp_inline;`. hbc.rs: 27,783 -> 27,774
lines (-9 net).

Audit (`~/workspace/hr-gate191/audit191.py`, AUDIT191 OK, 49
checks): braces 1/1 code-only (strings stripped first,
lesson 190); ZERO `return` / ZERO `break` / ZERO
`continue` (word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all (round-164/167
shape); the fn is a single push_str of one format string --
ZERO `match` expressions, ZERO `matches!`, ZERO closures
(no `|` at all once string literals are stripped), ZERO
nested fn items; free names NONE besides the params
(`out`, `k`) and std (`String`, `usize`, `format!`), so the
module needs NO `use super` statement at all. Labels: the
fn EMITS five label families, all with the `{k}` counter --
Lsct_o / Lsct_i / Lsct_n / Lsct_f / Lsct_d -- one
DEFINITION each per emission, plus jumps (je + ja to f, jb
to i, jne to n, jmp to d, jnz to o). The `{k}` comes from
the call-site `fresh_lbl()`, so no two emissions collide.
The fn gains pub(crate). It is called from 3 sites, all
qualified to the module path (round-160 lesson (2)):
hbc.rs:16144 (the Str-literal `$` Dyn-Var arm of the Cmp
codegen, with the `.Ldcstring{k}` type prologue), hbc.rs:16461
(the a_tmp || b_tmp branch of the Str Cmp codegen, owned
temporaries), hbc.rs:16488 (the borrowed-operands Contains
arm). No comment mentions of the name in hbc.rs. ZERO live
pointers to rewrite -- no other src file uses the fn; the
only other src mention is the round-190 header comment in
src/cg_str_cmp_inline.rs (2 lines), a historical record.

Correction caught by the move script's own post-checks
(move191.py): the `post-mod-no-use-super` check failed
because the module HEADER prose mentions the words "use
super" ("the module needs NO use super statement") -- the
check tested substring membership in the whole module text.
The tree was already correct (27774 lines, mod line,
3 qualified call sites), so per the verify173/175/182/189
precedent it was re-verified read-only instead of
re-running the move script: `~/workspace/hr-gate191/verify191.py`,
VERIFY191 OK, 20 checks, with the corrected check looking
for an actual `use super` statement line (none exists).
One further false positive in that verify script itself
(the blank-inside-fn index, line 76 not 73) was fixed
before the OK run. The tree was never re-written after the
move.

Coverage (probes in `~/workspace/hr-gate191/probes/`,
verified on the before binary, PROBE191 OK on both
binaries, 188 probes x 2 modes -- 13 new + 175 round-190
controls, 376 probe runs per binary): all are IF/ELSE over
`$`, one comparison per probe.
- p191-loc-true: `"bc" $ "abcd"` over two LOCAL string vars
  (site 3, borrowed operands; stdout 'yes').
- p191-loc-false: `"zz" $ "abcd"` ('no').
- p191-loc-empty: `"" $ "abcd"` ('no'; the empty literal
  takes a copy: strcpy 1, freestr 2 -- the only loc probe
  with non-zero strcpy/freestr).
- p191-loc-longer: `"abcdefg" $ "abcd"` ('no').
- p191-loc-end: `"cd" $ "abcd"` ('yes').
- p191-loc-case: `"BC" $ "abcd"` ('no' -- case-sensitive).
- p191-dyn-true: `"bc" $ c` with `c` a Dyn var (site 1;
  Ldcstring 1, strcpy 2, freestr 6; 'yes').
- p191-dyn-false: `"zz" $ c` ('no').
- p191-dyn-empty: `"" $ c` ('no').
- p191-dyn-longer: `"abcdefg" $ c` ('no').
- p191-dyn-memvar-reject: `PRIVATE c := "abcd"; "bc" $ c`
  -- compile rejection, rc 1, the hk341
  "string-in-string only" diagnostic (both modes).
- p191-tmp-hay: `a $ ("ab" + "cd")` (site 2, owned-temp
  haystack; freestr 1, strcat 1; 'yes').
- p191-tmp-needle: `("a" + "b") $ b` (site 2, owned-temp
  needle; freestr 1, strcat 1; 'yes').
Marker signature (whole .s, both modes identical): label
DEFINITIONS only (lesson 135) + pstrt 2; str_eq/str_cmp/
print_dyn 0 throughout. Every run probe has Lsct_o/i/n/f/d
definitions 1 each.
Site-1 admissibility (measured, not assumed): the Dyn var
must be a LOCAL seeded NIL then assigned the string
(`LOCAL c := NIL; c := "abcd"`). A PRIVATE/PUBLIC memvar
does NOT admit the site: the checker arm requires
`!shared_local::active()` and any memvar activates
shared_local, so that shape is a compile reject (the
-memvar-reject probe above); a `LOCAL c := d` from a memvar
is rejected the same way. A function parameter also does
not admit it: the param is inferred Str from its call site
(and defaults Str with no call site), so it routes through
the borrowed-operands arm instead (verified: the `.s` has
no `.Ldcstring` prologue, push/pop save instead). Site 2
was confirmed by the `sub $16, %rsp` stack save + freestr
after the compare in the `.s`, not just by the Lsct
markers, which are identical across all three sites.

Verification (logs in `~/workspace/hr-gate191/`):
- Build OK after the move (1m 28s, 9 warnings -- same count
  as before; `touch` of the sources first, so the log is a
  real rebuild, lesson 129);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build191-before.log`, `build191-after.log`,
  `cargotest191-after.log`).
- PROBE191 OK on the before binary and on the after binary
  (188 probes x 2 modes; `probe191-before.log`,
  `probe191-after.log`).
- Assembler-identity gate over 757 programs (744 from round
  190 + the 13 new probes): 0 differences in both modes --
  instrument 584 with `.s`, normal 586 with `.s`; hello and
  t1711 byte-identical in both modes, also checked
  explicitly with cmp (`gate191-instrument-after.log`,
  `gate191-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 190). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-190 `results.tsv` (`manifest191-instrument-after.log`,
  `manifest191-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 190
  (`audit-labels191-after.log`).
- Accumulated patch (local, not pushed): 15 files modified +
  181 untracked docs files (176 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 168
  new modules; hbc.rs 52,081 (HEAD) -> 27,774 lines.
  Remote HEAD moved during the round: 5f578a9 -> cdcb3aa
  ("TYPES-12: create and read DBFNTX modification stamps
  without admitting record writes"), verified via ls-remote
  + fetch at the end of the round; next push must rebase
  over cdcb3aa, not 5f578a9.

Next candidate (round 192): `cg_dbf_scalar_container`
(L15986-L15991 post-move, 6 lines: sig + if + push_str +
close -- the DBF scalar-container guard emitter, no labels,
no return/break/continue) -- the fn directly below the
round-191 splice point. Its own 3-line comment ("// Emits
the comparison and jumps to true_label when it holds. //
rcx = lhs, rax = rhs; ...") moves with it. It has 12 call
sites in hbc.rs (all `cg_dbf_scalar_container(v/e,env,sigs,out);`)
and free names {DBF_USED, expr_ty, Ty} (plus Expr/CgLocal/
Sig in the signature), so the module needs one `use super`
statement. Probes must cover the DBF guard: the push only
fires with DBF_USED active (a program using dbf) and a Dyn
operand. The follow-up fixes (not moves) from rounds
171/188 are still open: the three byref walks lack a
Stmt::Try arm and `scan_byref_expr` lacks IdxCompound; and
the dead `hash_cell_borrow` guards (round 188 finding) are
a separate cleanup, not a move.
