# HBC-SPLIT-CG-SEND-DISCARD-2026-12-10

Round 193 (local, not pushed, 2026-12-10): the whole top-level
function `cg_send_discard` moved to new
`src/cg_send_discard.rs` (82 lines: 58-line header + 1
blank + 1 import line + the 22-line fn). The fn (L15984-L16005,
22 lines by brace count) is the discarded-send codegen: cg_value
of the send, then a match on expr_ty -- a Dyn arm that releases
an owned string/object (`call hbc_float_release`, tag-4 test
`cmp $4, %rax` + `call hbc_freestr`, and, only when classes are
in the program, tag-13 test `cmp $13, %rax` + `call
hrobj_release`, numeric assembler-local labels 81/82), an Obj
arm (`mov %rax, %rdi; call hrobj_release`), a StrOwn arm
(`mov %rax, %rdi; call hbc_freestr`), and a default arm
(nothing). There is NO trailing blank: the 3-line comment
below the fn belongs to `cg_cond_jump` (it names true_label, a
cg_cond_jump parameter; relocated there in round 192) and stays
in hbc.rs directly above `fn cg_cond_jump`; the splice removes
exactly the 22 fn lines and keeps the blank above the fn, so
the layout after the splice is `}` / blank / comment / fn
cg_cond_jump. One mod line added after
`mod cg_dbf_scalar_container;` (hbc.rs L168):
`mod cg_send_discard;`. hbc.rs: 27,769 -> 27,748 lines (-21
net).

COMMENT OWNERSHIP (lesson 190): NO comment sits above this
fn (L15983 is blank, L15982 is the previous fn's `}`), so
nothing moves with it and nothing is relocated. The comment
below it documents cg_cond_jump, not this fn, and stays
exactly where it is.

Audit (`~/workspace/hr-gate193/audit193.py`, AUDIT193 OK, 61
checks): braces 7/7 code-only (strings stripped first,
lesson 190); ZERO `return` / ZERO `break` / ZERO
`continue` (word-boundary regex, lesson 119), so no
return-equivalence argument is needed at all (round-164/167
shape); the match on expr_ty is the last statement of the
fn, but with zero returns that is moot; ONE `match`
expression, ZERO `matches!`, ZERO nested fn items, 4 arms;
one closure `|c| !c.borrow().is_empty()` capturing NOTHING
(c is its own parameter), moves verbatim (lesson 120/135);
free names {CLASSES, cg_value, dyn_expr_owned, expr_ty, Ty,
Expr, CgLocal, Sig, Target}, so the module needs one import
line:
`use super::{cg_value, dyn_expr_owned, expr_ty, CLASSES, CgLocal, Expr, Sig, Target, Ty};`
(same combination as cg_date_math_builtins.rs). Labels: the
fn EMITS no dot-labels -- only the numeric assembler-local
labels 81 and 82 (forward refs 81f/82f), scoped per emission
site by the assembler and emitted verbatim like every other
numeric label in the tree (15 pre-existing 81:/82: hits in
hbc.rs). Defs in the span: `81:` twice (once per push_str),
`82:` once; forward refs `81f` three times, `82f` once. The
fn gains pub(crate). It is called from 2 sites: hbc.rs:17692
(Stmt::SendStmt), qualified to the module path (round-160
lesson (2)): `cg_send_discard::cg_send_discard(...)`, now at
hbc.rs:17671 (+1 mod, -22 splice); and the LIVE POINTER
(round-192 note), src/cg_dynchain.rs:133 (the @dynchain_d
disc branch), whose import is re-pointed at the module path:
`cg_send_discard` leaves the brace list at L105 and a new
line `use super::cg_send_discard::cg_send_discard;` is added
after it (dbf_scan.rs precedent for a
`use super::<module>::...` import), so the call-site text
stays byte-identical; the header comment at L30-L31, which
said the name is imported via the brace list, is corrected
in the same two lines (no line-count change there; the L70
comment only describes behaviour and stays untouched).
No comment mentions of the name in hbc.rs. MOVE193: 53/54
checks first pass (move193.py); the single failure was the
script's own wrong expectation, not the tree -- it expected
the corrected header line 30 to still mention the name, but
the name moved entirely to line 31, so the true mention
lines in cg_dynchain.rs are [31, 70, 106, 134] (4 lines).
Re-verified read-only by verify193.py (VERIFY193 OK, 20
checks; verify173/175/182/189/191 precedent). No repair
script was needed.

Coverage (probes in `~/workspace/hr-gate193/probes/`,
verified on the before binary, PROBE193 OK on both
binaries, 216 probes x 2 modes -- 8 new + 208 round-192
controls, 432 probe runs per binary). The arms are pinned
by differential .s analysis on the before binary (each
probe compiled with and without its discarded send; the
`.s` embeds the source path, so the diffs were filtered
for `.byte` trace lines and path-length constants):
- p193-dynclass-discard: `o:GetD()` statement, GetD returns
  a Dyn local -- Dyn arm, owned, CLASSES non-empty: the
  full classes tail verbatim (`call hbc_float_release; cmp
  $4, %rax; jne 82f; mov %rdx, %rdi; call hbc_freestr; jmp
  81f; 82:; cmp $13, %rax; jne 81f; mov %rdx, %rdi; call
  hrobj_release; 81:`) -- run rc 0, prints 0.
- p193-enumvalue-writeback: `v:__enumvalue(...)` hash
  write-back, no classes (copy of
  tests/foreach-enumvalue-linux/enumvalue_hash_writeback.prg)
  -- Dyn arm, owned, CLASSES empty: the 81-only tail
  (`call hbc_float_release; cmp $4, %rax; jne 81f; mov
  %rdx, %rdi; call hbc_freestr; 81:`) -- run rc 0, prints
  11 12.
- p193-enumvalue-discard: `x:__enumvalue()` read as a
  statement (copy of enumvalue_discard_string.prg) -- Dyn
  arm, NOT owned (the read is the container's own cell, the
  fn's own comment): no release from the send -- run rc 0,
  prints 'one two'.
- p193-enumkey-discard: `v:__enumkey()` as a statement on a
  hash FOR EACH var -- StrOwn arm: exactly one extra `mov
  %rax, %rdi` before the shared `call hbc_freestr` vs the
  `? v:__enumkey()` variant -- run rc 0, prints 1 2.
- p193-ctor-discard: `o:New()` (constructor send, Ty::Obj
  via the ctor branch of expr_ty's Send arm) and `o:Add(5)`
  (RETURN Self) as statements -- Obj arm twice (`mov %rax,
  %rdi; call hrobj_release` after each vtable call) -- run
  rc 0, prints 5.
- p193-dynchain-discard: `o:&m(5)` statement, Add returns
  Self (copy of the round-135 dyn_discard probe) -- Obj arm
  via the live-pointer site (cg_dynchain.rs:133): each
  `.Ldyny` candidate block ends `mov %rax, %rdi; call
  hrobj_release` -- run rc 0, prints 5. The dyndisp
  fixture family also passes whole on the after binary
  (`bash tests/dyndisp/check.sh ./target/release/hbc`: ALL
  GREEN, 23 PASS -- `dyndisp193-after.log`).
- p193-sendstr-discard: `o:Name()` statement, Name returns
  a string literal (the send types as Str, not StrOwn) --
  default arm: no release at all from the send (the
  discarded-vs-`?` diff shows only the print sequence) --
  run rc 0, prints 0.
- p193-dynchain-dyn: `o:&m(5)` statement with the
  dyn_varname shape (candidates return their I64 parameter;
  the sig ret is inferred from `RETURN k` with k=5) --
  default arm via the dynchain site: candidate blocks end
  with the scalar cleanup (`xor %edx, %edx`), no release --
  run rc 0, prints 5. (First attempt failed the checker:
  a candidate taking a string arg while Twice infers an
  integer parameter -- "parameter `k` ... is an integer by
  its body but a call passes a string"; all candidates must
  accept the same args.)
- Whole-file marker counts (float_release / freestr /
  hrobj_release / cmp $4 / cmp $13 / 81: / 82: defs) are
  identical in both modes for every probe; the 81:/82:
  def counts are background, not arm-pinning on their own
  (the FOR EACH machinery also emits numeric labels -- the
  classless writeback probe has 82: defs 2).

Verification (logs in `~/workspace/hr-gate193/`):
- Build OK after the move (1m 26s, 9 warnings -- same count
  as before; a real rebuild after the source change, not a
  no-op; the before binary was built from a clean rsync
  copy in 1m 31s, also 9 warnings);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build193-before.log`, `build193-after.log`,
  `cargotest193-after.log`).
- PROBE193 OK on the before binary and on the after binary
  (216 probes x 2 modes, 432 runs each;
  `probe193-before.log`, `probe193-after.log`).
- Assembler-identity gate over 796 programs (777 from round
  192, deduplicated to 773 -- list192.txt itself carried 4
  duplicate p184 probe lines -- + the 15
  foreach-enumvalue-linux fixtures + the 8 new probes):
  0 differences in both modes -- instrument 615 with `.s`,
  normal 617 with `.s`; hello and t1711 byte-identical in
  both modes, also checked explicitly with cmp
  (`gate193-instrument-after.log`,
  `gate193-normal-after.log`). Gate scripts and lists in
  `~/workspace/hr-gate193/` (`gate193.sh`, `list193.txt`);
  the manifest runner binary now lives there too
  (`run-manifest193`) -- the /tmp copy was wiped by my own
  setup cleanup this round (lesson 64: /tmp does not
  survive; keep persistent tools in the workspace).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 192). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; both files byte-identical to
  the round-192 `results.tsv` (`manifest193-instrument-after.log`,
  `manifest193-normal-after.log`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 192
  (`audit-labels193-after.log`).
- Accumulated patch (local, not pushed): 15 files modified +
  183 untracked docs files (178 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 170
  new modules; hbc.rs 52,081 (HEAD) -> 27,748 lines.
  Remote HEAD MOVED during the round: cdcb3aa -> a664553
  ("TYPES-13: create and read DBFNTX four-byte memo fields
  on Linux"), verified via ls-remote + fetch at the end of
  the round; next push must rebase over a664553, NOT
  cdcb3aa.

Next candidate (round 194): `cg_iif_out_rawdyn`
(L16608-L16621 post-move, 14 lines) -- the fn directly
below the round-193 splice point, after the 615-line
`cg_cond_jump` (L15988-L16602, too big for one move). It is
a pure predicate helper: `iif(cond, ownedStrTemp,
rawDynCell)` as an output item, returning `Option<(&Expr,
&Expr, &Expr, bool)>` (cond, true-arm, false-arm,
true-arm-is-the-cell); it mirrors the checker exactly. Two
`return`s, both inside the fn body proper (L16614 `else {
return None }`, L16616 `return Some(...)`) -- conserved
verbatim by a whole-fn move (round-186 precedent: a return
internal to a whole fn moved verbatim keeps its meaning;
there is no `match` and no `=>` in the span). Two closures:
`|x: &Expr|` binding cell_arm (captures only `env`, a fn
parameter) and `|l|` inside the matches! guard (captures
only `v`, bound by the same expression) -- both move
verbatim (lesson 120). Free names {expr_ty, is_builtin,
Ty, Expr, CgLocal, Sig}. Three call sites, all in hbc.rs
(L16651, L16669, L16888, all inside cg_print_items) --
qualify to the module path (module name == fn name). Its
own 4-line comment (L16604-L16607, "ains piece 1b step
(c)-next ... Returns (cond, true-arm, false-arm,
true-arm-is-the-cell)") documents the fn itself and moves
WITH it (lesson 190); the trailing blank L16622 is spliced
with the fn. The follow-up fixes (not moves) from rounds
171/188 are still open: the three byref walks lack a
Stmt::Try arm and `scan_byref_expr` lacks IdxCompound; and
the dead `hash_cell_borrow` guards (round 188 finding) are
a separate cleanup, not a move.
