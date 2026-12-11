# HBC-SPLIT-CG-STR-CMP-INLINE-2026-12-10

Round 190 (local, not pushed, 2026-12-10): the whole top-level
function `cg_str_cmp_inline` moved to new
`src/cg_str_cmp_inline.rs` (130 lines: 68-line header + 1 `use
super` line + 1 blank + the fn's own 11-line comment + the
49-line fn). The fn (L15997-L16045, 49 lines by brace count)
is the inline word-wise string compare emitter for borrowed
operands (no owned temporaries): same xBase semantics as the
hbc_str_eq / hbc_str_xeq / hbc_str_cmp helpers, but without
the call, emitting the jump to true_label itself. Its own
11-line comment ("// Inline word-wise string comparison for
borrowed operands ... // Emits the jump to true_label itself;
the false path falls through.") moves WITH the fn
(round-186 precedent). The 5-line comment directly above it
(the `$` containment scan) documents `cg_str_contains` --
the fn BELOW this one -- so it STAYS in hbc.rs, where after
the splice it lands directly above `fn cg_str_contains`,
which is the fn it documents. The trailing blank L16046 is
SPLICED with the fn, so 61 lines are removed (comment 11 +
fn 49 + blank 1) and 1 mod line added. `mod
cg_str_cmp_inline;` at hbc.rs L166, right after `mod
const_array_init;`. hbc.rs: 27,843 -> 27,783 lines (-60
net).

Audit (`~/workspace/hr-gate190/audit190.py`, AUDIT190 OK, 43
checks): braces 8/8 code-only; ZERO `return` / ZERO `break` /
ZERO `continue` (word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all (round-164/167
shape); the fn is a plain sequence of push_str calls ending
in a `match op` with 3 arms (EqEq / Eq|Ne / `_` ordering),
the ordering arm holding a nested `match op` with 5 arms
(Lt / Le / Gt / Ge / `_` unreachable); ONE `matches!` (the
Eq test inside the Eq|Ne arm); ZERO closures (the single
`|` is the or-pattern `CmpOp::Eq | CmpOp::Ne`, lesson 187);
ZERO nested fn items; free names exactly {`CmpOp`}, so the
module needs exactly one `use super` statement (`use
super::CmpOp;`). Labels: the fn EMITS ten label families,
all with the `{k}` counter -- Lsiw / Lsit / Lsipd / Lsicb /
Lsin / Lsiy / Lsib / Lsim / Lsiz / Lsig -- definitions per
arm: EqEq emits Lsiw, Lsit, Lsiy, Lsin (no pad block); Eq|Ne
emits Lsiw, Lsit, Lsipd, Lsicb, Lsiy, Lsin; ordering emits
Lsiw, Lsit, Lsipd, Lsicb, Lsib, Lsim, Lsiz, Lsig. The `{k}`
comes from the call-site `fresh_lbl()`. The three shared
strings (word_phase / byte_tail / pad_block) are defined
once at the fn top and reused by the Eq|Ne and ordering
arms -- the audit measures them separately from each arm's
inline strings. The fn gains pub(crate). It is called from
1 site, qualified to the module path (round-160 lesson
(2)): hbc.rs:16533 (the `!a_tmp && !b_tmp &&
!matches!(op, CmpOp::Contains)` branch of the Str Cmp
codegen), plus a comment mention at :16531-16532 that stays
as-is. ZERO live pointers to rewrite -- no other src file
mentions the fn.

Correction caught by the move script's own pre-write checks
(move190.py, no repair script needed): the first draft's
module-brace check stripped only `//` comments and counted
65 phantom opens -- the body is string-heavy (`{k}` /
`{true_label}` inside format strings). The check was fixed
to strip string literals first, then comments (the audit's
`code_only` shape), and now expects 8/8. The tree was never
touched: the abort happened before any write, which is
exactly what the pre-write gate is for (lesson 122). The
module body is assembled from the VERBATIM slice read from
the live file (only the sig gains `pub(crate) `), never
retyped, and the header names the label families WITHOUT a
leading dot (lesson 149).

Coverage (probes in `~/workspace/hr-gate190/probes/`,
verified on the before binary, PROBE190 OK on both
binaries, 175 probes x 2 modes -- 12 new + 163 round-189
controls, 350 probe runs per binary): all are IF/ELSE over
two LOCAL string vars (borrowed operands, so the inline
path fires), one comparison per probe except ord-rest (4)
and ord-prefix (2).
- p190-eq-long: `=` true, "abcdefghij"="abcdefghij" (Eq arm,
  word phase + byte tail; stdout 'eq-yes').
- p190-eq-short: `=` true, "ab"="ab" (Eq arm, short;
  'eq-yes').
- p190-eq-false: `=` false, "abcdefghij"="abcdefghik" (Eq
  arm, last-byte diff; 'eq-no').
- p190-eq-pad: `=` false, "abc"="abcdef" (Eq arm, lhs
  shorter -- the NUL-pad path decides; 'eq-no').
- p190-ne-true: `#` true, "abcdefghij"#"abcdefghik"
  ('ne-yes').
- p190-ne-false: `#` false, equal strings ('ne-no').
- p190-xeq-true: `==` true, "abcdefghij"=="abcdefghij"
  (EqEq arm, no pad block: Lsipd/Lsicb 0; 'xeq-yes').
- p190-xeq-false: `==` false, "abcdefghij"=="abc" (EqEq arm,
  length check first; 'xeq-no').
- p190-lt-true: `<` true, "abcdefghij"<"abcdefghik"
  (ordering arm, word-mismatch byte scan via Lsib; 'lt-yes').
- p190-lt-false: `<` false, "abcdefghik"<"abcdefghij"
  ('lt-no').
- p190-ord-rest: `>`, `>=`, `<=`, `<` over "abcdefghij" vs
  "abcdefghik" (all four ordering exit arrangements; stdout
  'gt-no', 'ge-no', 'le-yes', 'lt-yes').
- p190-ord-prefix: `a<b`, `a>b` over "abc" vs "abcdef" (the
  byte-tail ordering path: prefix equal, tail decides;
  stdout 'lt-yes', 'gt-no').
Marker signature (whole .s, both modes identical): label
DEFINITIONS only (lesson 135) + pstrt (each `? "lit"` prints
via pstrt; strcpy/freestr/print_dyn are 0 -- the operands
are borrowed literals). Eq/Ne probes Lsiw/Lsit/Lsipd/Lsicb/
Lsin/Lsiy 1 each, Lsib/Lsim/Lsiz/Lsig 0, pstrt 2; EqEq probes
Lsiw/Lsit/Lsin/Lsiy 1, Lsipd/Lsicb/Lsib/Lsim/Lsiz/Lsig 0,
pstrt 2; ordering probes Lsiw/Lsit/Lsipd/Lsicb/Lsib/Lsim/
Lsiz/Lsig 1, Lsin/Lsiy 0, pstrt 2 (ord-rest: all 4, pstrt 8;
ord-prefix: all 2, pstrt 4).

Verification (logs in `~/workspace/hr-gate190/`):
- Build OK after the move (1m 29s, 9 warnings -- same count
  as before; `touch` of the two touched sources first, so
  the log is a real rebuild, lesson 129);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build190-before.log`, `build190-after.log`,
  `cargotest190-after.log`).
- PROBE190 OK on the before binary and on the after binary
  (175 probes x 2 modes; `probe190-before.log`,
  `probe190-after.log`).
- Bytecheck: hello 50 bytes byte-exact and t1711 byte-exact
  vs its Linux expectation, both modes
  (`bytecheck190.log`, run from the repo root, lesson 185).
- Assembler-identity gate over 744 programs (732 from round
  189 + the 12 new probes): 0 differences in both modes --
  instrument 572 with `.s`, normal 574 with `.s`
  (`gate190-instrument-after.log`,
  `gate190-normal-after.log`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 189). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-189 `results.tsv` (`manifest190-instrument-after.log`,
  `manifest190-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 189
  (`audit-labels190-after.log`).
- Accumulated patch (local, not pushed): 15 files modified +
  180 untracked docs files (175 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 167
  new modules; hbc.rs 52,081 (HEAD) -> 27,783 lines.
  Remote HEAD still 5f578a9 ("TYPES-11: admit a typed string
  variable or concatenation as the dbCreate file name"),
  verified via ls-remote at the end of the round; next push
  must rebase over the remote head vigente then.

Next candidate (round 191): `cg_str_contains`
(L15987-L15990 post-move, 4 lines: sig + 1 push_str line --
the `$` containment scan emitter, `.Lsct_*` labels) --
the fn directly below the round-190 splice point. Its own
5-line comment (the `$` containment scan block) stayed in
hbc.rs this round and moves WITH it in round 191. It has 3
call sites (hbc.rs:16144, :16461, :16488) and no free names
besides std. The follow-up fixes (not moves) from rounds
171/188 are still open: the three byref walks lack a
Stmt::Try arm and `scan_byref_expr` lacks IdxCompound; and
the dead `hash_cell_borrow` guards (round 188 finding) are
a separate cleanup, not a move.
