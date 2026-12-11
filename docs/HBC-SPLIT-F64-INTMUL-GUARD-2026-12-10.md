# HBC-SPLIT-F64-INTMUL-GUARD-2026-12-10

Round 200 (local, not pushed, 2026-12-10): the whole top-level
function `f64_intmul_guard` moved to new
`src/f64_intmul_guard.rs` (94 lines: 74-line header + 1 blank
+ the `use super::fresh_lbl;` import + 1 blank + the 12-line
comment + the 5-line fn). The fn (L17119-L17123, 5 lines by
brace count) builds the FD2e-a2/a3 loud-stop guard for the
F64 multiply/add/sub route: `test %rdi, %rdi` (summed dec
== 0, both operands integer-like), then the |product| >=
2^53 magnitude test against 0x4340000000000000 /
0xc340000000000000 in %xmm2/%xmm3, jumping to `trap` (with
the `extra` spill-slot `add $N, %rsp` pad) or falling
through to `.Lf64ig{k}`. Its 12-line comment L17107-L17118
DOES move with it (lesson 190 -- verified paragraph by
paragraph in the audit): L17107-L17109 "The jump an
overflowing fixed-i64 operation takes..." names the
overflow jump this guard emits (`jmp {trap}` -- round 199's
note already says this block documents "the ovf jump /
f64_intmul_guard below"); the BI1 paragraph (L17110-L17114)
says "This guard (after the imul) stops loudly when an
operand is outside int32 and |product| > 2^53" -- the guard
itself (its `prod`/`ops` names are bigmul_guard's parameter
names, a pre-existing comment imprecision preserved
verbatim; bigmul_guard below has its OWN comment,
L17125-L17128 FD2e-a, so the block does not document it);
the FD2e-a2/a3 paragraph (L17115-L17118) names `extra`,
%xmm1, %rdi -- this fn's signature and body. The splice
removes comment + fn = 17 lines, leaving exactly one blank
(L17106) between the `CgFrame` enum (L17105) and
bigmul_guard (now L17108). There is NO blank between the fn
close (L17123) and bigmul_guard (L17124), so no blank is
removed below. One mod line added after
`mod stmt_may_raise_or_call;` (hbc.rs L174):
`mod f64_intmul_guard;`. hbc.rs: 27,585 -> 27,569 lines
(-16 net).

Audit (`~/workspace/hr-gate200/audit200.py`, AUDIT200 OK,
252 checks, first pass): braces 3/3 code-only (strings
stripped first, lesson 190 -- the format string holds
`{k}`/`{pad}`/`{t}`); ZERO `return`, ZERO `break`, ZERO
`continue` (word-boundary regex, lesson 119), ZERO closures
(no `|` in code at all), ZERO `match`, ZERO `=>`, ZERO
nested fn items. Free names in code: `fresh_lbl` (1 use)
and `String` (prelude, no import), so the module needs the
one import line `use super::fresh_lbl;` and NO line of the
body changes. Labels: the fn emits TWO label templates per
call, inside one format string: `.Lf64ig{k}` (def + 2
jumps) and `.Lf64it{k}` (def + 2 jumps); raw span counts
`.Lf64ig` 3, `.Lf64it` 3; no other src file emits them. It
is called from 4 sites, all in src/cg_f64_bin.rs, all
qualified to the module path (round-160 lesson (2)):
`f64_intmul_guard::f64_intmul_guard(...)` at L136
(float_var_rhs `+`/`-`, extra 0), L140 (float_var_rhs `*`,
extra 0), L203 (generic `+`/`-`, extra 32), L218 (generic
`*`, extra 32). cg_f64_bin.rs already imports the name via
`use super::{..., f64_intmul_guard, ...}` -- after the move
that import denotes the MODULE, so the import line is
untouched and only the 4 call lines change. No other src
file calls the fn (hbc.rs has only the def).

MOVE200: all checks pass first run, MOVE200 OK. The module
is 94 lines (measured, lesson 123). The splice was verified
directly with sed/grep (lesson 125): `mod
f64_intmul_guard;` at hbc.rs:175, exactly one blank at
L17107 between the `CgFrame` enum (L17106) and bigmul_guard
(L17108), call sites at cg_f64_bin.rs:136/140/203/218, no
def or comment remnant left in hbc.rs.

Coverage (`~/workspace/hr-gate200/probes/`, probe200.py,
PROBE200 OK, 302 probes x 2 modes -- 12 new + 290
round-199/198/197/196/195/194/193/192/191/190/189/188/187/
186/185/184/183/182/181/180/179/178/177/176/175/174/173/
172/171/170/169 controls, verified on the before binary
first, then on the after binary). Markers are whole-file:
the `.Lf64it{k}:` / `.Lf64ig{k}:` defs (1 per guard call)
plus the pad shape: extra 0 emits the def followed
directly by `    jmp hbc_static_overflow`, extra 32 emits
`    add $32, %rsp` then the jmp. The float_var_rhs block
falls through to the generic path in the emitted asm (it
ends with `jmp .Lf64nt`), so a float_var_rhs probe emits
BOTH its own extra-0 guard AND the generic extra-32 guard
for the same op; a generic probe (rhs not a Var) emits only
the generic guard. All four sites pinned: fvr `+` (3.5),
`-` (-0.5), `*` (3.0) -- each it 2, pad0 1, pad32 1;
generic `+` (4.0), `-` (-1.0), `*` (3.00) -- each it 1,
pad32 1; `/` (3.75) and `^` (8.00) emit no guard (controls,
0/0); two-op program (fvr `+` then gen `*`, 7.00) it 3,
pad0 1, pad32 2. The runtime trap IS pinned: p200-trap-val
(`Val("3000000001") * 3000000001`) -- Val is a genuine
double with dec 0, so the summed dec is 0 and |product| =
9e18 >= 2^53: run rc 1, the hbc_static_overflow message
("Limit: integer overflow needs numeric promotion") +
callstack at line 3; the guard's `jmp hbc_static_overflow`
is the only trap source in the .s (2 occurrences of the
name: the jmp and the helper's own label). Non-trapping
shapes documented, not forced: p200-trap-lit (a float
literal carries dec 1, so the summed dec is 1 and the
double-rounded product prints, 9000000006000000000.0) and
p200-trap-var (f turns Dyn after the int assignment, so the
Bin compiles with the imul fast path + the F64 fallback
with both guards; at runtime the imul path wins and prints
the exact product, 9000000006000000001). A scientific-
notation literal (`3000000001e0`) is rejected by the parser
("trailing tokens after expression") -- that fixture was
deleted, not forced.

Verification (all logs in `~/workspace/hr-gate200/`):
release build OK (9 warnings, as after round 11), `cargo
test --release` 142/142, hello (50 bytes) and
t1711_dyn_cstr_collision_pos byte-identical before/after in
both modes (.s and stderr), gate 827 programs 0
differences in both modes (instrument 643 with .s, normal
645 with .s), full manifest instrument 1993/1993
(`gen/linux-full-instrument-r200`, results.tsv 1993 data
rows, all pass=true), full manifest normal 1992/1993
(`gen/linux-full-normal-r200`, results.tsv 1993 data rows;
only t230_registry_guard fails, the known instrument-only
guard, not a regression). Label audit
(`tools/audit_labels.py`): 533 templates, 1568
occurrences, 0 brute-force, 0 syntactic collisions -- the
+4 occurrences vs round 199's 1564 are the module header's
own mentions of the two templates (lesson 120: the audit
counts header-comment text too), not new code.

Accumulated unpushed patch: 15 modified files + 190 docs
(185 HBC-SPLIT notes) + 177 modules; hbc.rs 52,081 (HEAD)
-> 27,569 lines. Remote HEAD still 33e1db8 (ls-remote
2026-12-10, HEAD and main) -- unchanged during round 200;
next push must rebase over 33e1db8. No commit, no push.

Round 201 next candidate: `bigmul_guard_f` (post-move
L17113-L17128, 16 lines, WITH its 4-line FD2e-a comment
L17109-L17112; one internal `return g;` at L17118, last
statement of its own `if !native` -- a whole-fn verbatim
move preserves it, precedent 186; free names
ORDINARY_NATIVE + fresh_lbl + String; labels
`.Lbma`/`.Lbmok`/`.Lbmd`; call sites: hbc.rs L17108 inside
the one-line `bigmul_guard` wrapper -- that call would
qualify -- plus src/cg_bin_expr.rs:248, which already
imports the name. The wrapper `bigmul_guard` itself
(L17108, one line) stays in hbc.rs unless round 201 moves
both; its other callers (cg_bin_expr.rs:280/315,
cg_dyn_dyn_mul.rs:95, cg_index_builtins.rs:107) call the
wrapper, not the `_f` fn.)
