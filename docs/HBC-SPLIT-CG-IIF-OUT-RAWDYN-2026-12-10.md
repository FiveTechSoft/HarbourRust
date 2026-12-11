# HBC-SPLIT-CG-IIF-OUT-RAWDYN-2026-12-10

Round 194 (local, not pushed, 2026-12-10): the whole top-level
function `cg_iif_out_rawdyn` moved to new
`src/cg_iif_out_rawdyn.rs` (89 lines: 66-line header + 1
blank + 1 import line + the 4-line comment + the 14-line fn).
The fn (L16608-L16621, 14 lines by brace count) is the pure
predicate for `iif(cond, ownedStrTemp, rawDynCell)` as an
output item: it returns `Some((cond, arm1, arm2, cell1))`
iff `e` is an `iif` call with 3 args, exactly one arm is a
raw Dyn cell (`Expr::Index` into an `AView`/`DArrDyn` var),
the other arm is not a `Var` and types as `StrOwn`, and the
cell types as `Dyn`; else `None`. Its 4-line comment
L16604-L16607 (it names the iif shape and the 4-tuple the
fn returns; it documents this fn, not `cg_print_items` --
lesson 190) moves with it into the module. The blank L16603
above the comment stays; the trailing blank L16622 is
spliced with the fn (round-188 precedent), so the layout
after the splice is `}` / blank / fn `cg_print_items`. The
splice removes exactly 19 lines (comment 4 + fn 14 +
trailing blank 1). One mod line added after
`mod cg_send_discard;` (hbc.rs L169):
`mod cg_iif_out_rawdyn;`. hbc.rs: 27,748 -> 27,730 lines
(-18 net).

COMMENT OWNERSHIP (lesson 190): the 4-line comment above
the fn names the iif shape (`ownedStrTemp`, `rawDynCell`)
and the 4-tuple (`cond`, `true-arm`, `false-arm`,
`true-arm-is-the-cell`); it names nothing about
`cg_print_items` (whose own comment starts INSIDE its body
at L16624, indented, about QOut). The comment moves with
the fn. Nothing below the fn is relocated.

Audit (`~/workspace/hr-gate194/audit194.py`, AUDIT194 OK, 57
checks): braces 7/7 code-only (strings stripped first,
lesson 190); TWO `return` in the span (word-boundary regex,
lesson 119) -- `return None` (L16614, the else arm of the
owned/cell/cell1 chain) and `return Some((...))` (L16616,
inside the guarded if) -- both are returns OF THE FN
ITSELF: the span is the whole top-level fn moved verbatim,
so each return still returns from `cg_iif_out_rawdyn`
(round-186 precedent -- NOT a match-arm slice, where a
return would escape to the dispatcher); the tail expression
is `None`; ZERO `match` keyword (only the `matches!` macro,
lesson 187: `matches!` contains "match" as text), THREE
`matches!`, ZERO `=>`, ZERO `break`, ZERO `continue`, ZERO
nested fn items; TWO closures: `|x: &Expr|` (cell_arm)
capturing ONLY `env`, a fn parameter, and the nested `|l|`
inside it capturing ONLY `v`, a match-bound identifier of
the outer closure's own `matches!` guard (lesson 120) --
both move verbatim (the audit first counted only one
closure: the `|` in `Ty::AView | Ty::DArrDyn` fooled the
first regex, and the nested `|l|` was missed; the
corrected regex requires the ident to be followed by `|`
or by `:` NOT followed by `:`); free names {expr_ty,
is_builtin, Ty, Expr, CgLocal, Sig}, so the module needs
one import line:
`use super::{expr_ty, is_builtin, CgLocal, Expr, Sig, Ty};`
(`box_gtstd.rs` precedent for `is_builtin` in a brace list
-- it is re-exported from hbc.rs line 203 via `pub(crate)
use builtin_names::{... is_builtin ...}`; `cg_send_discard.rs`
precedent for `expr_ty`). Labels: the fn is a pure
predicate -- it EMITS no assembly at all, so ZERO
dot-labels and ZERO numeric labels. The labels it
classifies (`Lprdraw`/`Lprdone` at the eval site,
`Lprs`/`Lprf`/`Lpre` at the render site) are emitted by
`cg_print_items`, not by this fn. The fn gains pub(crate).
It is called from 3 sites, all inside `cg_print_items`:
hbc.rs:16651 (the `pend_kind` closure), 16669 (the eval
branch), 16888 (the render branch), all qualified to the
module path (round-160 lesson (2)):
`cg_iif_out_rawdyn::cg_iif_out_rawdyn(...)`, now at
hbc.rs:16633, 16651 and 16870 (-18: +1 mod, -19 splice).
No other src file uses the fn. No comment mentions of the
name in hbc.rs outside the fn definition itself and the 3
call sites (the fn's own comment mentions
`check_iif_out_rawdyn`, the CHECKER fn -- a different
name). MOVE194: 49/50 checks first pass (move194.py); the
single failure was the script's own wrong expectation, not
the tree -- `post-mod-returns` counted `return None` /
`return Some(` over the whole module file, but the header
lines 25-26 mention both in prose, so the whole-file
counts are 2 each; the fn body has exactly one of each.
Re-verified read-only by verify194.py (VERIFY194 OK, 18
checks; verify193 precedent), including a verbatim
comparison of the moved comment + fn against the
before-tree slice. No repair script was needed.

Coverage (probes in `~/workspace/hr-gate194/probes/`,
verified on the before binary, PROBE194 OK on both
binaries, 224 probes x 2 modes -- 8 new + 216 round-193
controls, 448 probe runs per binary). The arms are pinned
by whole-file marker counts on the before binary (eval
labels `Lprdraw`/`Lprdone`, render labels `Lprs`/`Lprf`/
`Lpre`, `call hbc_print_dyncell`, pad labels `Lppev`/
`Lppcatch`):
- p194-cell-true: 4 items, both orientations x both cond
  values (t1498 shape) -- Some both ways: 4 of each label,
  4 `print_dyncell` -- run rc 0, prints canary / 1 / 1 /
  canary.
- p194-cell-multi: iif raw cell in a loop over all 6 cell
  tags (t1489 shape) -- one emission site: 1 of each label,
  1 `print_dyncell` -- run rc 0, prints
  1|x|NIL|.T.|.F.|22|.
- p194-none-plain: plain iif, no cell arm -- the codegen
  None path, compiles: 0 markers -- run rc 0, prints a / 2.
- p194-pad-iif: the iif item is FIRST in a 2-item `?` --
  `pend_kind` returns 0 for it (the L16651 `is_some()`
  site), so NO landing pad: `Lppev` 0 -- run rc 0, prints
  canary + 1.
- p194-pad-dyn: control for p194-pad-iif -- a Dyn first
  item DOES emit a pad: `Lppev` 1, `Lppcatch` 2 -- run rc 0,
  prints 7 + 1.
- p194-none-lit / p194-none-var / p194-both-cells: REJECT
  probes (compile rc 1, "argument 1 of `show` must be a
  dynamic array, got a dynamic array"). A string-literal
  owned arm (Ty::Str, not StrOwn), a Var owned arm (the
  !Var guard) and two cell arms (no owned arm) are all
  rejected by the CHECKER -- its mirror of the predicate
  (`check_iif_out_rawdyn`) returns None first, and the
  failure surfaces as that parameter-type diagnostic at
  the `show(a)` call (the identical call compiles in
  p194-cell-true, so the iif shape is the cause). Those
  codegen None branches are therefore unreachable in a
  compiling program; the three probes pin the checker
  mirror instead. The compilable codegen None path is
  p194-none-plain (no cell arm). No admissible probe exists
  for a cell arm whose `expr_ty` is not Dyn: the cell_arm
  closure already requires an `AView`/`DArrDyn` var, whose
  index always types Dyn -- documented, not forced
  (lesson 184).
- The dyndisp fixture family also passes whole on the
  after binary (`bash tests/dyndisp/check.sh
  ./target/release/hbc`: ALL GREEN, 23 PASS --
  `dyndisp194-after.log`).

Verification (logs in `~/workspace/hr-gate194/`):
- Build OK after the move (1m 30s, 9 warnings -- same count
  as before; a real rebuild after touching the sources, not
  a no-op; the before binary was built from the pre-move
  tree, also 9 warnings);
  `cargo test --release` 142/142; `git diff --check` clean
  (`build194-before.log`, `build194-after.log`,
  `cargotest194-before.log`, `cargotest194-after.log`).
- PROBE194 OK on the before binary and on the after binary
  (224 probes x 2 modes, 448 runs each;
  `probe194-before.log`, `probe194-after.log`).
- Assembler-identity gate over 804 programs (list193.txt's
  796 -- which itself carries 10 stale paths, already
  missing in round 193 and identical-absent on both sides
  -- + the 8 new probes): 0 differences in both modes --
  instrument 620 with `.s`, normal 622 with `.s`; hello and
  t1711 byte-identical in both modes, also checked
  explicitly with cmp (`gate194-instrument-after.log`,
  `gate194-normal-after.log`). Gate scripts and lists in
  `~/workspace/hr-gate194/` (`gate194.sh`, `list194.txt`).
- Full manifest: instrument 1993/1993; normal 1992/1993,
  the single miss being the known instrument-only guard
  t230_registry_guard (row 230, `false`, "legacy pos trims
  final LF only" -- not a regression, not fixed; the same
  single miss as round 193). Both `results.tsv` have 1998
  lines (5 header + 1993 rows); headers `instrument\ttrue` /
  `instrument\tfalse` verified; per-row counts re-checked
  with awk (1993 / 1992 `true` rows)
  (`manifest194-instrument-after.log`,
  `manifest194-normal-after.log`,
  `gen/linux-full-instrument-r194/`,
  `gen/linux-full-normal-r194/`).
- Label audit (`tools/audit_labels.py`):
  533 distinct templates, 1564 occurrences, 0 brute-force
  and 0 syntactic collisions -- unchanged from round 193,
  identical before and after
  (`audit-labels194-before.log`,
  `audit-labels194-after.log`).
- Accumulated patch (local, not pushed): 15 files modified +
  184 untracked docs files (179 HBC-SPLIT split notes,
  this one included, + 5 other verification notes) + 171
  new modules; hbc.rs 52,081 (HEAD) -> 27,730 lines.
  Remote HEAD MOVED during the round: a664553 -> f0f038c
  ("Require REX for byte ALU memory-to-register
  destinations"), verified via ls-remote + fetch at the end
  of the round; next push must rebase over f0f038c, NOT
  a664553.

Next candidate (round 195): `cg_persistent_scalar`
(L17103-L17113 post-move, 11 lines) -- the small fn just
below `cg_print_items`, after the `enum CgFrame` line. It
is the persistent-scalar codegen: `cg_value` of the
expression, then a match on `expr_ty` -- an I64 arm
(`cg_i64_tagged`), a Bool arm (`mov %rax, %rdx; mov $3,
%eax`), a Dyn arm (fresh-label `Lpscalar` guard: tags 0/9/1
pass, anything else jumps to
`hbc_persistent_scalar_limit`), and a default
`unreachable!("checked persistent scalar")`. ZERO `return`
expected (verify by audit); free names {cg_value,
cg_i64_tagged, expr_ty, fresh_lbl, Ty, Expr, CgLocal, Sig,
Target}. Call sites: 3 in hbc.rs -- L17121 and L17133
(both inside `cg_persistent_store`, directly below it)
and L20786. No comment sits above it (L17101-L17102 are
two blank lines after the `enum CgFrame` line -- the
splice must keep exactly one blank). The `Lpscalar`
template moves verbatim like every other fresh-label
template; the label audit must stay at 533 templates /
1564 occurrences / 0 collisions (the template only moves
files, it is not added or removed).
