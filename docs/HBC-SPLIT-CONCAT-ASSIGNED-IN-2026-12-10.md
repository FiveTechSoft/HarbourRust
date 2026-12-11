# HBC-SPLIT-CONCAT-ASSIGNED-IN-2026-12-10

Round 170 (local, not pushed, 2026-12-10): the whole top-level
function `concat_assigned_in` moved to new `src/concat_assigned_in.rs`
(95 lines: 65-line header + 30-line fn). The fn (L15723-L15752, 30
lines by brace count) is the syntactic walk over a body collecting
the string locals later assigned a `+`/`-` concat or `freadstr(...)`
result (issue #1 3.3): those locals need owned slots from the
declaration on, because the reassignment frees the old buffer -- a
borrowed rodata slot would be freed. It carries TWO nested fn items,
`owned_assign` (walks an `Expr`, recurses on itself through the Seq
arm, passed as a fn reference to `map_or`) and `st` (walks `Stmt`s,
recurses on itself), which move WITH the body: `owned_assign` is
called by `st`'s Assign guard. The fn has NO header comment of its
own (the DYNSEND2b comment L15714-L15716 documents dyn_live_ck/cg);
the splice removes exactly the 30 fn lines and keeps the trailing
blank L15753, so exactly one blank remains between dyn_live_cg's
close and the collect_byref_variants comment (splice shape differs
from rounds 166/167/169: no blank before the fn, blank after it).

Audit (`~/workspace/hr-gate170/audit170.py`, AUDIT170 OK, 37
checks): braces 15/15 on the span (strings and comments stripped);
ZERO return / break / continue, so no return-equivalence argument
is needed at all (round-164/167 shape); ZERO closures -- the 3 `|`
bars are all match-pattern alternation (While|For|ForEach|
ForEachMulti in the `st` walk); nested fn items exactly
{`owned_assign`, `st`}; parameter use `stmts` 4; free names
exactly {`Expr`, `Stmt`, `is_builtin`} (the `Expr::`/`Stmt::`
variants, the `_` wildcard pattern, the fn's own name, the pattern
bindings, method names after `.`, the `::new` method and the
`std::collections` path segments are not free names, rounds
159/162/163/164/169 lessons), so the module needs exactly one
`use super` statement (`use super::{Expr, Stmt, is_builtin};` --
`is_builtin` is re-exported at hbc.rs L178, so `super::is_builtin`
resolves); 0 labels, 0 `fresh_lbl`, never taken as a value (every
occurrence is followed by `(`). Call-site map by full name over all
of `src/` (comments+strings stripped, definition excluded): FIVE
bare calls, all in hbc.rs itself -- L11534 (check_stmts: the
checker-side StrOwn widening), L16199 (layout_locals: the
layout-side widening), L18349 (cg_stmts: the codegen-side
widening), L27959 and L27961 (seq_owned_tests: the Seq unit test,
whose module has `use super::*;`, so the module name is in scope
there too), all qualified to
`concat_assigned_in::concat_assigned_in(...)`; no import line
exists anywhere (the call sites live in hbc.rs itself); no
`_helper` suffix (no same-named fn/module anywhere). `mod
concat_assigned_in;` at hbc.rs L150, right after
`mod byref_names_in;`. No prose update: the only other mention is
the `byref_names_in.rs:8` header prose, a dated round-169
historical note with no line pointer; the docs mentions are the
round-169 note, also historical. hbc.rs: 28,268 -> 28,239 lines
(-29 net: 30 removed, 1 mod line added).

Coverage: PASS in both modes, before and after
(probe170.py, FAILURES: 0): 12 new probes in
~/workspace/hr-gate170/probes/ -- one per walk arm reachable by
the checker (plus, minus, if, while, for, foreach, switch, try,
seq-final, seq-prefix negative, plain-literal negative,
freadstr) plus the 9 round-169 controls -- exact stdout in both
modes with measured `.s` marker totals (the owned-slot strcpy
total: 1 in every widened probe, 0 in both negatives; flat
totals, round-156 lesson (3)); probe directories byte-identical
before vs after (incl. `.s`, excl. `.bin`). The concat effect
itself is proved by the stdout plus the owned traffic: a string
local later assigned a concat MUST be an owned slot, because the
reassignment frees the old buffer. `p170-concat-plus`: `s := s +
"x"` -> "abx" (alloc 2 / strcpy 1 / freestr 3);
`p170-concat-minus`: `s := "ab  " - "cd"` is "abcd  " (Len 6,
verified separately) -- `?` trims trailing spaces, so its
stdout is "abcd" (strminus 1); `p170-concat-if`: both branches
walked, s widened in the then-branch, t in the else-branch
("ab1", "xy"; strcpy 2); `p170-concat-while`: "abxx";
`p170-concat-for`: "abxxx"; `p170-concat-foreach`: "abxx"
(`for each x in a` ... `end`); `p170-concat-switch`: switch
FALLS THROUGH (t1541 precedent): case 2 runs, then otherwise
runs, so "ab20"; `p170-concat-try`: "abx" (freestr 7, the
unwind paths); `p170-concat-seq`: `s := ("q", "a" + "b")` ->
"ab" (strcat 1); `p170-concat-seqneg`: prefix concat, final
literal "q" -- s NOT widened (strcpy 0; alloc 2 / freestr 1 /
strcat 1 is the discarded prefix concat temporary), mirrors
the unit test; `p170-concat-neg`: plain literal reassignment
"cd" -- s NOT widened, 0 of everything; `p170-concat-freadstr`:
`s := FReadStr(h, 7)` reads "abcdefg" from p170.dat (created by
the probe itself; the binary runs with cwd=OUT so the file lands
in OUT, not the repo). Harness slips: (1) the first audit run
failed its own `owned_assign` count (2, not 3: the Seq arm
passes `owned_assign` as a fn reference to `map_or`, no paren)
-- audit-script miscount, fixed before the move; (2) the
bytecheck script run from the gate dir failed all four cases
(the relative `tests/...` paths need the repo root as cwd) --
re-run from the repo root, all four byte-exact.

Verified: build OK release, before (touch src/hbc.rs only,
build170-before.log 1m28s, 9 warnings, binary sha 1db7b8ca... --
identical to the round-169 after binary, tree unchanged since)
and after (build170-after.log 1m24s, 9 warnings, binary sha
bf1824ab...), cargo test 142/142 (cargotest170.log), hello
byte-exact (50 bytes) and t1711 byte-exact in both modes
(bytecheck170.log), instrument manifest 1993/1993 before and
after (header instrument true; results.tsv 1998 lines = 5
header + 1993 rows; rows identical before vs after modulo the
compiler header line), normal 1992/1993 before and after
(header instrument false; results.tsv 1998 lines; only FAIL
t230_registry_guard; rows identical before vs after modulo the
compiler header line), remote checked at end: main has MOVED --
72a9782, 4 commits ahead of 920a742 (TYPES-1 work by Instinct
Agent, 2026-12-10: 948348e cli version expectation 0.11.8,
544f92d TYPES-1 (1/2) DBF field type F, 4d9f059 TYPES-1 (2/2)
fixtures, 72a9782 refresh generated/relocations.txt) -- no
rebase or merge in this round; the next push must rebase over
72a9782, not 920a742. No commit, no push. Gate inputs and
before binary in ~/workspace/hr-gate170/. Assembler gate
561/561 PASS in both modes (list170.txt = list169.txt 549 + 12
probe170 probes; 430 .s instrument, 431 .s normal, 0
differences). New note
docs/HBC-SPLIT-CONCAT-ASSIGNED-IN-2026-12-10.md. Label-collision
audit (tools/audit_labels.py): 533 templates, 1564
occurrences, 0 collisions -- identical to rounds 160-169;
the moved fn emits no labels. Accumulated unpushed patch: 13
modified files + 160 new notes + 146 new modules; real figure
hbc.rs 52,081 (HEAD) -> 28,239 lines. Round 171 started (next
candidates by position, post-splice lines:
`collect_byref_variants` (L15726, 48 lines, nested fns `ex` /
`st`); the twins `dyn_live_ck`/`dyn_live_cg` (L15718/L15721, 3
lines each) remain the smallest fallbacks; `cg_expr`/`cg_stmts`
remain the known blocked cases).
